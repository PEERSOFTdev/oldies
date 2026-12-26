"""The verdicts of check_reference.py, without a ROM."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

import check_reference  # noqa: E402


def transcript(*said):
    return "".join(f"k{n:<9} -> {words}\n" for n, words in enumerate(said))


PHRASES = ("you are in the probe", "help for key one", "go on, ano nebo ne?",
           "echo of key one")


def keyboard_run(*extra):
    codes = [f"={code}." for code in check_reference.KEYBOARD_CODES]
    before_63 = codes.index("=63.")
    return transcript("ready", *codes[:before_63], "nepoužito",
                      *codes[before_63:], *extra, *PHRASES)


class Verdicts(unittest.TestCase):
    def test_the_expected_keyboard_run_holds(self):
        self.assertEqual(check_reference.check_keyboard(keyboard_run()), [])

    def test_one_extra_key_code_fails(self):
        failed = check_reference.check_keyboard(keyboard_run("=C1."))
        self.assertEqual(len(failed), 1)

    def test_an_empty_run_passes_nothing(self):
        self.assertEqual(len(check_reference.check_keyboard("")), 8)
        self.assertEqual(len(check_reference.check_system("")), 7)


if __name__ == "__main__":
    unittest.main()
