"""The build tool's decisions, checked without a ROM or the emulator.

The transcripts are cut from real probe runs.  The point of most tests is that
a failure is never taken for a success: the probe exits 0 even when a wait
fails, and failed compiles leave a .COM behind.
"""

import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "devkit" / "tools"))

import a4build  # noqa: E402

PASM_OK = (
    "@Generating -> [316477 cyklov = 0.05 s, z toho v programe 0.01 s] "
    "HELLO.Generating\n"
    "?assembly complete -> g symbol table..assembly complete\n"
)


class Verdicts(unittest.TestCase):
    def test_turbo_pascal_success(self):
        self.assertIsNone(a4build.tp_verdict("?řádek     -> ..5 řádek\n"))

    def test_turbo_pascal_error_is_reported(self):
        transcript = (
            "?řádek     -> ..Chyba 41 v řádce 2: neznamy identifikator"
            "ahoj!  [NEDOCKAL SA]\n"
        )
        self.assertEqual(a4build.tp_verdict(transcript), "Chyba 41 v řádce 2")

    def test_turbo_pascal_silence_is_not_success(self):
        self.assertIsNotNone(a4build.tp_verdict("?řádek     -> [NEDOCKAL SA]\n"))
        self.assertIsNotNone(a4build.tp_verdict(""))

    def test_pasm_success(self):
        self.assertIsNone(a4build.pasm_verdict(PASM_OK, "HELLO"))

    def test_pasm_lost_first_letter_is_not_success(self):
        cut = PASM_OK.replace("HELLO.", "ELLO.")
        self.assertIsNotNone(a4build.pasm_verdict(cut, "HELLO"))

    def test_pasm_error_is_reported(self):
        transcript = (
            "@Generating -> [1 cyklov] BAD.Generating\n"
            "?assembly complete ->      Error:  unknown instruction in line"
            "     2 column     1..  [NEDOCKAL SA]\n"
        )
        self.assertEqual(
            a4build.pasm_verdict(transcript, "BAD"),
            "Error: unknown instruction in line 2 column 1",
        )

    def test_pasm_unfinished_assembly_is_not_success(self):
        transcript = PASM_OK.replace(
            "..assembly complete\n", "  [NEDOCKAL SA]\n")
        self.assertIsNotNone(a4build.pasm_verdict(transcript, "HELLO"))

    def test_run_needs_the_expected_words(self):
        said = "?Hello     -> Hello from gas\n"
        self.assertIsNone(a4build.run_verdict(said, ["Hello", "from gas"]))
        self.assertIsNotNone(a4build.run_verdict(
            said.replace("\n", "  [NEDOCKAL SA]\n"), ["Hello"]))
        self.assertIsNotNone(a4build.run_verdict(said, ["Goodbye"]))
        self.assertIsNotNone(a4build.run_verdict(said, ["gas", "Hello"]))

    def test_run_sends_the_keys_and_the_command_line(self):
        keys = a4build.key_script("?Name\n\n\\e\n+f8\n-b\n")
        self.assertEqual(keys, ["?Name", "\x1b", "+f8", "-b"])
        tokens = a4build.run_tokens("COUNT", keys, "A.TXT")
        self.assertIn("CCP~", tokens)
        self.assertEqual(tokens[tokens.index("COUNT A.TXT~") + 1], "?Name")
        self.assertNotIn("CCP~", a4build.run_tokens("COUNT"))


class Sources(unittest.TestCase):
    def test_eureka_files_are_copied_unchanged(self):
        for data in (b"begin\rend.\r\x1a\x1a", b"x := '\x98';\r\n"):
            self.assertEqual(a4build.disk_text(data), data)

    def test_pc_text_is_converted(self):
        converted = a4build.disk_text("writeln('Č');\n".encode("utf-8"))
        self.assertTrue(converted.startswith(b"writeln('\x80');\r\n\x1a"))

    def test_long_names_are_refused(self):
        with self.assertRaises(a4build.BuildFailed):
            a4build.disk_name("toolongname.pas")


class MissingTools(unittest.TestCase):
    def test_no_environment_is_not_verified_rather_than_passed(self):
        errors = io.StringIO()
        with contextlib.redirect_stderr(errors):
            status = a4build.main(
                ["run", "x.com", "--expect", "x"], environ={})
        self.assertEqual(status, 2)
        self.assertIn("NOT VERIFIED", errors.getvalue())


class Paths(unittest.TestCase):
    def test_an_accented_windows_temp_folder_is_decoded(self):
        asked = []

        def cmd(command, **_):
            asked.append(command)
            return "C:\\Users\\Tomáš\\Temp\r\n".encode("utf-16-le")

        with tempfile.TemporaryDirectory() as folder, \
                mock.patch.object(a4build.shutil, "which", lambda _: "x"), \
                mock.patch.object(a4build.subprocess, "check_output", cmd), \
                mock.patch.object(a4build, "_host_path",
                                  lambda value: Path(folder) / value[9:14]):
            (Path(folder) / "Tomáš").mkdir()
            emulator = a4build.Emulator.__new__(a4build.Emulator)
            with emulator.work_folder() as work:
                self.assertEqual(Path(work).parent.name, "Tomáš")
        self.assertIn("/u", asked[0])


    def test_the_probe_gets_the_rom_as_a_windows_path(self):
        with tempfile.TemporaryDirectory() as folder:
            rom = Path(folder) / "rom.dmp"
            rom.write_bytes(b"")
            probe = Path(folder) / "bin" / "diag_probe.exe"
            probe.parent.mkdir()
            probe.write_bytes(b"")
            # stands in for wslpath, which CI does not have
            with mock.patch.object(a4build.shutil, "which", lambda _: "x"), \
                    mock.patch.object(a4build, "_windows_path",
                                      lambda path: f"W:{path.name}"):
                emulator = a4build.Emulator(
                    {"A4ROM": str(rom), "EA4_EMULATOR": folder})
        self.assertEqual(emulator.rom, "W:rom.dmp")


if __name__ == "__main__":
    unittest.main()
