"""The audit's own logic, without the emulator or binutils."""

import sys
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "devkit" / "tools"))

import pasm_audit  # noqa: E402

M = pasm_audit.MARKER


class Audit(unittest.TestCase):
    def test_output_is_split_per_instruction(self):
        data = b"\x76" + M + b"\xed\x41" + M + b"\x00\x00"
        self.assertEqual(
            pasm_audit.split_output(data, 2), [b"\x76", b"\xed\x41"])

    def test_a_missing_marker_is_not_silently_misaligned(self):
        self.assertIsNone(pasm_audit.split_output(b"\x76" + M, 2))

    def test_the_failing_line_is_taken_from_pasms_message(self):
        message = "Error: unknown instruction in line 5 column 1"
        self.assertEqual(pasm_audit.error_line(message), 5)
        self.assertIsNone(pasm_audit.error_line("PAsm did not echo"))

    def test_hexadecimal_is_respelled_for_pasm(self):
        self.assertEqual(
            pasm_audit.pasm_spelling("ld a,(ix+0x05)"), "LD A,(IX+$05)")

    def test_each_pasm_form_is_listed_once(self):
        forms = [text for _, text in pasm_audit.valid_forms()]
        self.assertEqual(len(forms), len(set(forms)))
        self.assertGreater(len(forms), 600)

    def test_undocumented_forms_get_the_wider_instruction_set(self):
        for line in ("ld a,ixh", "in f,(c)", "out (c),0"):
            self.assertTrue(pasm_audit.UNDOCUMENTED.search(line), line)
        for line in ("ld a,(ix+0x05)", "out (c),a", "in0 a,(0x12)"):
            self.assertFalse(pasm_audit.UNDOCUMENTED.search(line), line)


if __name__ == "__main__":
    unittest.main()
