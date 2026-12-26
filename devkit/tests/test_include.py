"""The constants for gas and PAsm: same values, and the gas ones assemble."""

import re
import subprocess
import tempfile
import unittest
from pathlib import Path

INCLUDE = Path(__file__).resolve().parent.parent / "include"
PROBES = INCLUDE.parent / "probes"


def gas_constants():
    """Plain numbers only; expressions are checked by assembling."""
    text = (INCLUDE / "eureka.inc").read_text(encoding="utf-8")
    found = re.findall(r"^\.equ (\w+),\s*(0x[0-9A-Fa-f]+|\d+)\b", text, re.M)
    return {name: int(value, 0) for name, value in found}


def pasm_constants():
    text = (INCLUDE / "eureka-pasm.asm").read_text(encoding="utf-8")
    found = re.findall(r"^EQU (\w+),(\$?[0-9A-F]+)\b", text, re.M)
    return {name: int(value.replace("$", "0x"), 0) for name, value in found}


class IncludeTest(unittest.TestCase):
    def test_pasm_values_match_gas(self):
        gas, pasm = gas_constants(), pasm_constants()
        shared = set(gas) & set(pasm)
        self.assertGreater(len(shared), 60)
        self.assertEqual({name: pasm[name] for name in shared},
                         {name: gas[name] for name in shared})
        # Only these are computed or PAsm specific.
        self.assertLessEqual(set(pasm) - set(gas),
                             {"K_HOME", "K_END", "K_PGUP", "K_PGDN"})

    def test_pasm_symbols_fit_and_table_is_complete(self):
        text = (INCLUDE / "eureka-pasm.asm").read_text(encoding="utf-8")
        labels = re.findall(r"^(\w+):", text, re.M)
        for name in [*labels, *pasm_constants()]:
            self.assertLessEqual(len(name), 20, name)
        entries = re.findall(r"^eu_\w+: JP 0$", text, re.M)
        self.assertEqual(len(entries), gas_constants()["BIOS_ENTRIES"])

    def test_pasm_fileio_stubs_number_every_function(self):
        text = (INCLUDE / "fileio-pasm.asm").read_text(encoding="utf-8")
        stubs = re.findall(r"^f_(\w+): EX AF,AF\n\tLD A,(\d+)\n\tJR f_enter$",
                           text, re.M)
        numbers = {f"FIO_{name.upper()}": int(n) for name, n in stubs}
        wanted = {name: value for name, value in gas_constants().items()
                  if name.startswith("FIO_")}
        self.assertEqual(numbers, wanted)

    def test_fileio_macro_reaches_24_functions_and_refuses_more(self):
        names = [name[4:] for name in gas_constants()
                 if name.startswith("FIO_")]
        for count, assembles in ((24, True), (25, False)):
            with self.subTest(count), tempfile.TemporaryDirectory() as out:
                source = Path(out) / "p.s"
                source.write_text('\t.include "eureka.inc"\n'
                                  f"\tfileio\t{', '.join(names[:count])}\n")
                done = subprocess.run(
                    ["z80-unknown-coff-as", "-I", str(INCLUDE), "-o",
                     str(Path(out) / "p.o"), str(source)],
                    capture_output=True, text=True)
                self.assertEqual(done.returncode == 0, assembles, done.stderr)

    def test_gas_programs_assemble(self):
        # Fails, rather than skips, without binutils: a skip would go unnoticed.
        for source in sorted(PROBES.glob("*.s")):
            with self.subTest(source.name), tempfile.TemporaryDirectory() as out:
                done = subprocess.run(
                    ["z80-unknown-coff-as", "-march=z180", "-I", str(INCLUDE),
                     "-I", str(PROBES), "-o", str(Path(out) / "p.o"),
                     str(source)],
                    capture_output=True, text=True)
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertEqual(done.stderr, "")


if __name__ == "__main__":
    unittest.main()
