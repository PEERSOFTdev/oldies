import contextlib
import io
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "devkit" / "tools"))

import kam  # noqa: E402


def tracked_files():
    listed = subprocess.check_output(["git", "-C", str(REPO), "ls-files", "-z"])
    return [REPO / name for name in listed.decode().split("\0") if name]


class RoundTrip(unittest.TestCase):
    def test_every_tracked_file_survives_unpack_and_pack(self):
        files = tracked_files()
        self.assertGreater(len(files), 200, "git ls-files returned too little")
        for path in files:
            with self.subTest(path=str(path.relative_to(REPO))):
                data = path.read_bytes()
                text = kam.decode(data)
                self.assertEqual(kam.encode(text, data), data)

    def test_every_byte_value_survives(self):
        data = bytes(b for b in range(256) if b != 0x1A) * 2
        self.assertEqual(kam.encode(kam.decode(data), data), data)

    def test_unpacked_text_has_no_control_characters(self):
        text = kam.decode(bytes(b for b in range(256) if b != 0x1A))
        self.assertEqual({ch for ch in text if ch < " "}, {"\t", "\n"})


class Editing(unittest.TestCase):
    ORIGINAL = b"one\rtwo\r" + b"\x1a" * 120

    def test_czech_letters_use_kamenicky_codes(self):
        self.assertEqual(kam.encode("Čřž", b"x"), bytes([0x80, 0xA9, 0x91]))

    def test_edited_file_keeps_cr_line_ends_and_is_repadded(self):
        packed = kam.encode("one\nthree\n", self.ORIGINAL)
        self.assertEqual(packed, b"one\rthree\r" + b"\x1a" * 118)

    def test_crlf_typed_by_an_editor_is_not_doubled(self):
        self.assertEqual(kam.encode("a\r\nb", b"x\r\ny"), b"a\r\nb")

    def test_new_file_gets_crlf_and_padding(self):
        packed = kam.encode("a\nb\n")
        self.assertEqual(packed, b"a\r\nb\r\n" + b"\x1a" * 122)

    def test_leftover_bytes_after_ctrl_z_are_kept_when_unchanged(self):
        data = b"END.\x1aold junk"
        self.assertEqual(kam.encode(kam.decode(data), data), data)

    def test_unencodable_character_is_reported_with_its_place(self):
        with self.assertRaisesRegex(kam.KamError, "line 2, column 3: .*U\\+20AC"):
            kam.encode("ok\nab€")


class CommandLine(unittest.TestCase):
    def run_kam(self, *args):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = kam.main([str(a) for a in args])
        return code, err.getvalue()

    def test_unpack_edit_pack(self):
        with tempfile.TemporaryDirectory() as work:
            source, text = Path(work, "A.PAS"), Path(work, "a.txt")
            source.write_bytes(b"begin\r\n\x87au\r\n")
            self.assertEqual(self.run_kam("unpack", source, text)[0], 0)
            self.assertEqual(text.read_text("utf-8"), "begin\nčau\n")
            self.assertEqual(self.run_kam("pack", text, source, "--like", source)[0], 0)
            self.assertEqual(source.read_bytes(), b"begin\r\n\x87au\r\n")

    def test_pack_refuses_to_overwrite_without_like(self):
        with tempfile.TemporaryDirectory() as work:
            text, dest = Path(work, "a.txt"), Path(work, "A.PAS")
            text.write_text("x", "utf-8")
            dest.write_bytes(b"original")
            code, message = self.run_kam("pack", text, dest)
            self.assertEqual(code, 1)
            self.assertIn("--like", message)
            self.assertEqual(dest.read_bytes(), b"original")

    def test_utf8_source_is_refused(self):
        with tempfile.TemporaryDirectory() as work:
            source = Path(work, "list.utf8.txt")
            source.write_text("čau", "utf-8")
            code, message = self.run_kam("unpack", source, Path(work, "a.txt"))
            self.assertEqual(code, 1)
            self.assertIn("UTF-8", message)

    def test_utf8_original_is_refused_by_pack(self):
        with tempfile.TemporaryDirectory() as work:
            text, dest = Path(work, "a.txt"), Path(work, "README.md")
            text.write_text("x", "utf-8")
            dest.write_text("čau", "utf-8")
            code, message = self.run_kam("pack", text, dest, "--like", dest)
            self.assertEqual(code, 1)
            self.assertIn("UTF-8", message)
            self.assertEqual(dest.read_text("utf-8"), "čau")

    def test_binary_file_is_refused(self):
        with tempfile.TemporaryDirectory() as work:
            source = Path(work, "A.COM")
            source.write_bytes(b"\xc3\x00\x01")
            code, message = self.run_kam("cat", source)
            self.assertEqual(code, 1)
            self.assertIn("binary", message)


if __name__ == "__main__":
    unittest.main()
