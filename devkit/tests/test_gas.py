"""What the toolchain guides promise, as far as no ROM is needed."""

import argparse
import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "devkit" / "tools"))

import a4build  # noqa: E402

EXAMPLE = REPO / "devkit" / "examples" / "gas"


class GasBuildTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.work = Path(folder.name)

    def build(self, data, name="p.s"):
        (self.work / name).write_bytes(data)
        built = a4build.build_gas([self.work / name], self.work / "out")
        return built.read_bytes()

    def test_example_builds_with_data_after_code_and_without_bss(self):
        built = a4build.build_gas([EXAMPLE / "main.s", EXAMPLE / "say.s"],
                                  self.work)
        data = built.read_bytes()
        self.assertEqual(data[0], 0x21)  # main.s starts with "ld hl,"
        self.assertTrue(data.endswith(b"Hello from the Eureka.\0"))
        self.assertIn("say_line", (self.work / "main.map").read_text())
        self.assertTrue((self.work / "say.lst").is_file())

    def test_menu_example_builds(self):
        built = a4build.build_gas([EXAMPLE / "menu.s"], self.work)
        self.assertIn(b"Drinks menu.\0", built.read_bytes())

    def test_line_counter_example_builds_and_speaks_czech_in_its_code(self):
        built = a4build.build_gas([EXAMPLE / "radky.s"], self.work)
        self.assertIn("Soubor nenalezen.".encode("ascii"), built.read_bytes())
        self.assertNotIn("řádků".encode("utf-8"), built.read_bytes())

    def test_text_is_converted_and_eureka_line_ends_accepted(self):
        expected = b"\x87\xa9\xc9"  # č, ř and ret
        for source in ('\t.ascii "čř"\r\n\tret\r\n\x1a\x1a'.encode("utf-8"),
                       b'\t.ascii "\x87\xa9"\r\tret\r'):
            with self.subTest(source):
                self.assertEqual(self.build(source), expected)

    def test_included_files_are_converted_too(self):
        (self.work / "text.inc").write_bytes(
            '\t.ascii "č"\r\n'.encode("utf-8"))
        self.assertEqual(self.build(b'\t.include "text.inc"\n'), b"\x87")

    def test_an_unconvertible_neighbour_fails_only_if_included(self):
        (self.work / "old.inc").write_bytes("; a — dash\n".encode("utf-8"))
        self.assertEqual(self.build(b"\tret\n"), b"\xc9")
        with self.assertRaisesRegex(a4build.BuildFailed, "old.inc: line 1"):
            self.build(b'\t.include "old.inc"\n')

    def test_an_unconvertible_neighbour_is_not_taken_as_binary_data(self):
        (self.work / "old data.inc").write_bytes("a — dash\n".encode("utf-8"))
        with self.assertRaisesRegex(a4build.BuildFailed, "old data.inc: line"):
            self.build(b'\t.incbin "old data.inc"\n')

    def test_an_unconvertible_source_is_named(self):
        with self.assertRaisesRegex(a4build.BuildFailed, "p.s: line 1"):
            self.build("; a — dash\n".encode("utf-8"))

    def test_instructions_the_cpu_traps_are_refused(self):
        for line in (b"\tld ixh,1\n", b"\tinc iyl\n", b"\tld a,ixh\n"):
            with self.subTest(line), self.assertRaises(a4build.BuildFailed):
                self.build(line)

    def test_numbers_and_characters_as_the_guide_says(self):
        source = b"\t.byte 0b101, %101, 0x1f, 1fh, $1f, 017, 'a'\n"
        self.assertEqual(self.build(source),
                         bytes([5, 5, 31, 31, 31, 17, 97]))
        # double quotes do not make a character: this is "ld a,a"
        self.assertEqual(self.build(b'\tld a,"a"\n'), b"\x7f")

    def test_turbo_pascal_refuses_a_long_name_before_running(self):
        args = argparse.Namespace(command="tp", source="abcdefgh.pas")
        with self.assertRaisesRegex(a4build.BuildFailed, "at most 7"):
            a4build._build(None, args)

    def test_command_needs_no_rom(self):
        (self.work / "p.s").write_bytes(b"\tret\n")
        with contextlib.redirect_stdout(io.StringIO()):
            status = a4build.main(
                ["gas", str(self.work / "p.s"), "--out", str(self.work)],
                environ={})
        self.assertEqual(status, 0)


if __name__ == "__main__":
    unittest.main()
