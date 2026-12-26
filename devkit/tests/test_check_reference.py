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

    def test_file_claims_survive_broken_up_speech(self):
        said = " ".join(words for _, words
                        in check_reference.FILE_CLAIMS)
        broken = transcript(*said.replace("first", "fir st.").split(" "))
        self.assertEqual(check_reference.check_claims(
            check_reference.FILE_CLAIMS, broken), [])

    def test_a_different_value_fails_its_claim(self):
        claims = check_reference.PASCAL_FILE_CLAIMS
        said = [words for _, words in claims]
        said[0] = "version 0022"
        self.assertEqual(check_reference.check_claims(claims, transcript(*said)),
                         [claims[0][0]])

    def test_an_empty_run_passes_nothing(self):
        self.assertEqual(len(check_reference.check_keyboard("")), 8)
        self.assertEqual(len(check_reference.check_system("")), 7)


if __name__ == "__main__":
    unittest.main()
