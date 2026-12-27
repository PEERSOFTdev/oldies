"""The UTF-8 copies of the collection's lists say what the originals say."""

import sys
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "devkit" / "tools"))

import kam  # noqa: E402


def lines(text):
    # the files differ only in how many blank lines they end with
    return text.replace("\r\n", "\n").rstrip("\n").split("\n")


class Copies(unittest.TestCase):
    def test_utf8_copies_match_the_originals(self):
        for name in ("list", "whatsnew"):
            original = (REPO / f"{name}.txt").read_bytes()
            body = kam.split_tail(original)[0]
            copy = (REPO / f"{name}.utf8.txt").read_text(encoding="utf-8")
            with self.subTest(name):
                self.assertEqual(lines(kam.decode(body)), lines(copy))


if __name__ == "__main__":
    unittest.main()
