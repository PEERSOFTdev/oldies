"""The collection's data files read as devkit/reference/data-formats.md says."""

import struct
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]


def files(pattern):
    found = sorted(REPO.glob(pattern))
    assert found, pattern  # an empty loop would pass without testing anything
    return found


def text_part(path):
    """What comes before the first 1Ah; old buffer contents can follow it."""
    return path.read_bytes().split(b"\x1a")[0]


class FormatTest(unittest.TestCase):
    def test_basic(self):
        for path in files("std_bas/*.bas"):
            with self.subTest(path.name):
                data = path.read_bytes()
                self.assertEqual(data[0], 0xC2)
                length = int.from_bytes(data[1:3], "little")
                at, last = 3, -1
                while data[at:at + 2] != b"\0\0":
                    number = int.from_bytes(data[at + 2:at + 4], "little")
                    self.assertGreater(number, last)
                    last, at = number, data.index(0, at + 4) + 1
                # the length may count more than the program
                self.assertLessEqual(at + 2, 3 + length)
                self.assertLessEqual(3 + length, len(data))

    def test_mel(self):
        for path in files("music/*.mel"):
            with self.subTest(path.name):
                data = path.read_bytes()
                key, tempo, instrument = data[:3]
                records = []
                at = 3
                while data[at:at + 4] != bytes(4):
                    records.append(data[at:at + 8])
                    at += 8
                    self.assertLess(at + 8, len(data) + 1)
                # the opening pair of bars repeats the header in another order
                self.assertEqual([records[0][0], records[1][0]], [0xFF, 0xFF])
                self.assertEqual(tuple(records[1][5:8]),
                                 (key, instrument, tempo + 1))
                for record in records:
                    if record[0] not in (0xFF, 0xFE):
                        self.assertTrue(all(p & 63 <= 47 for p in record[:4]))

    def test_sng(self):
        for path in files("music/*.sng"):
            with self.subTest(path.name):
                lines = text_part(path).split(b"\r\n")
                self.assertEqual(lines.pop(), b"")
                count = int(lines[3])
                self.assertEqual(len(lines), 4 + 2 * count)
                self.assertIn(int(lines[2]), range(10))
                self.assertTrue(all(len(s) <= 12 for s in lines[4:4 + count]))
                self.assertTrue(all(len(s) == 1 for s in lines[4 + count:]))

    def test_sav(self):
        for path in files("music/*.sav"):
            with self.subTest(path.name):
                data = path.read_bytes()
                count, size, instrument, _ = struct.unpack_from("<HHBH", data)
                self.assertEqual((count, size), (1, 1 + 2 + 8 * 4 * 2))
                self.assertIn(instrument, range(10))
                self.assertGreaterEqual(len(data), 4 + size)

    def test_grf(self):
        for path in files("graphics/*.grf"):
            with self.subTest(path.name):
                rows = text_part(path).split(b"\r")
                self.assertEqual(rows.pop(), b"")
                self.assertLessEqual(len(rows), 65)
                self.assertTrue(all(0 < len(row) <= 65 for row in rows))
                self.assertFalse(any(b"\n" in row for row in rows))


if __name__ == "__main__":
    unittest.main()
