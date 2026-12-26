#!/usr/bin/env python3
"""Check in the emulator what devkit/reference/ marks as checked.

  check_reference.py

Needs A4ROM and EA4_EMULATOR as a4build.py does, and z80-unknown-coff-as.
The expected words are those of a Czech ROM of the Standard model.

Exit status: 0 all held, 1 something did not, 2 nothing was verified.
"""

import argparse
import contextlib
import io
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import a4build

DEVKIT = Path(__file__).resolve().parent.parent
PROBES = DEVKIT / "probes"
INCLUDE = DEVKIT / "include"
PREFIX = "z80-unknown-coff-"
BUDGET = 60_000_000


def press(*keys):
    """Probe tokens that push these membrane keys down and let all go."""
    return [f"+{key}" for key in keys] + ["-b", ".", "."]


SYSTEM_TOKENS = ["?READY", ".", "x", "."]
# Punctuation, numbers, then C4D6h to C4DBh, after M3 N0 C1 S1 D1 G1 O1 X1,
# each given alone and undone before the next.
SPEECH_VARIABLES = [
    "03 01 00 00 00 00 00 00",
    "00 00 00 00 00 00 00 00",
    "00 01 01 00 00 00 00 00",
    "00 01 00 01 00 00 00 00",
    "00 01 00 00 01 00 00 00",
    "00 01 00 00 00 01 00 00",
    "00 01 00 00 00 00 01 00",
    "00 01 00 00 00 00 00 01",
]

KEYBOARD_TOKENS = [
    "?ready", ".",
    *press("f1"), *press("bh", "f2"), *press("f8"),
    *press("ku"), *press("kd"), *press("kl"), *press("kr"),
    *press("ku", "kl"), *press("kd", "kr"), *press("bh", "ku"),
    *press("b1"), *press("b1", "b2"),
    *press("bs", "f1"), *press("bs", "b4"),
    "q", ".", "?again", ".",
    *press("f1"), ".", *press("f2"), ".", *press("f3"), ".",
    *press("f4"), ".", *press("bs", "f1"),
    # The waits before "n" let the second question finish: a key typed while
    # the machine speaks can be lost.
    "q", ".", ".", "y", ".", ".", ".", ".", ".", "n", ".", ".", ".",
]
# Exactly these, in this order: a key that types nothing adds no code.
KEYBOARD_CODES = (
    "C0 D1 C7 81 82 84 88 81 85 82 8A 91 61 62 "
    "61 62 63 64 "
    "01 41"
).split()


def spoken(transcript):
    """Everything the machine said, without the probe's token labels."""
    said = []
    for line in transcript.splitlines():
        label, arrow, rest = line.partition(" -> ")
        if arrow:
            said.append(rest.replace("[nezastavil sa na vstupe]", "").strip())
    return " ".join(said)


def check_system(transcript):
    """Failed claims of the system probe."""
    said = spoken(transcript)
    failed = [
        claim for claim, pattern in [
            ("console control 0 says a string", r"said by console control"),
            ("BIOS warm boot is at C103h; CBAR D0h, BBR 70h",
             r"VEC 03 C1 D0 70"),
            ("speech control 4 returns the default settings", r"PARAM 0A AC"),
            ("a string keeps its accented letters", r"nežli konec"),
            ("with the stack at CFA0h the jump table speaks a string",
             r"said by jump table"),
        ] if not re.search(pattern, said)
    ]
    variables = [" ".join(found.split()) for found in
                 re.findall(r"VARS ((?:[0-9A-F]{2} +){8})", said)]
    if variables != SPEECH_VARIABLES:
        failed.append("each speech command changes its own variable: got "
                      + "; ".join(variables))
    # The words are written before the key is read, without a CR, and may be
    # said only in answer to the key, which brings the CR.
    before, key, after = transcript.partition("\nx ")
    if not key or "hidden words" in before or "hidden words" not in after:
        failed.append("text without a carriage return stays silent")
    return failed


def check_keyboard(transcript):
    """Failed claims of the keyboard probe."""
    said = spoken(transcript)
    failed = []
    codes = re.findall(r"=([0-9A-F]{2})", said)
    if codes != KEYBOARD_CODES:
        failed.append(f"key codes: got {' '.join(codes)}, "
                      f"expected {' '.join(KEYBOARD_CODES)}")
    for claim, pattern in [
        ("with FK_ECHO at 0 a function key is silent", r"ready +=C0"),
        ("the echo table is spoken", r"echo of key one"),
        ("a key that types but has no echo entry is announced as unused",
         r"nepoužito\W+=63"),
        ("Where-Am-I says the WHERE string", r"you are in the probe"),
        ("without a help table the system says unused", r"nepoužito"),
        ("the help table is spoken", r"help for key one"),
        ("the question is added to the text", r"go on, ano nebo ne\?"),
    ]:
        if not re.search(pattern, said):
            failed.append(claim)
    return failed


def assemble_gas(source, target):
    work = target.parent
    for command in (
        [PREFIX + "as", "-march=z180", "-I", INCLUDE, "-o", work / "p.o",
         source],
        [PREFIX + "ld", "-Ttext=0x100", "-o", work / "p.elf", work / "p.o"],
        [PREFIX + "objcopy", "-O", "binary", "-j", ".text", work / "p.elf",
         target],
    ):
        done = subprocess.run(command, capture_output=True, text=True)
        if done.returncode:
            raise a4build.BuildFailed(f"{source.name}: {done.stderr.strip()}")


def run(emulator, program, tokens):
    with emulator.work_folder() as folder:
        (Path(folder) / "T.COM").write_bytes(program.read_bytes())
        return emulator.sequence(folder, BUDGET, ["kD6", ".", "T~", *tokens])


def check_paste(emulator, work):
    """The PAsm block, assembled by PAsm as a user would paste it."""
    source = work / "paste.asm"
    source.write_text((PROBES / "paste.asm").read_text(encoding="utf-8")
                      + (INCLUDE / "eureka-pasm.asm").read_text("utf-8"))
    args = argparse.Namespace(
        command="pasm", source=str(source), compiler=str(a4build.PASM),
        out=str(work / "out"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    transcript = run(emulator, work / "out" / "paste.com", ["?ok", "."])
    if re.search(r"paste block\s*ok", spoken(transcript)):
        return []
    print(transcript)
    return ["the PAsm paste block speaks"]


def check_pascal(emulator, work):
    """Turbo Pascal's BIOS call numbers."""
    args = argparse.Namespace(
        command="tp", source=str(PROBES / "tpbios.pas"), include=[],
        compiler=str(a4build.TPA), out=str(work / "out"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    transcript = run(emulator, work / "out" / "tpbios.com",
                     ["?ready", ".", "x", *["."] * 24])
    said = spoken(transcript)
    failed = [claim for claim, words in [
        ("Pascal bios 1, 2 and 3 are status, input and output", "got x"),
        # speech may break this sentence before its last letter
        ("Pascal bios 18 is device output", "said by devic"),
        ("bioshl returns all of HL", "settings hl 0AAC"),
        ("bios returns A only", "settings a 00AC"),
        ("select disk returns a table address", "drive a has a table"),
        ("select disk returns 0 for a missing drive", "drive p has none"),
    ] if words not in said]
    if "did not happen" in said:
        failed.append("Pascal bios 0 is warm boot")
    if failed:
        print(transcript)
    return failed


def main():
    argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter).parse_args()
    try:
        if not shutil.which(PREFIX + "as"):
            raise a4build.NotVerified(f"{PREFIX}as is not installed")
        emulator = a4build.Emulator()
        failed = []
        with tempfile.TemporaryDirectory(prefix="reference-") as work:
            work = Path(work)
            for name, tokens, check in [
                ("system", SYSTEM_TOKENS, check_system),
                ("keyboard", KEYBOARD_TOKENS, check_keyboard),
            ]:
                print(f"running the {name} probe", flush=True)
                assemble_gas(PROBES / f"{name}.s", work / f"{name}.com")
                transcript = run(emulator, work / f"{name}.com", tokens)
                found = check(transcript)
                if found:
                    print(transcript)
                failed += found
            print("running the PAsm paste block", flush=True)
            failed += check_paste(emulator, work)
            print("running the Turbo Pascal probe", flush=True)
            failed += check_pascal(emulator, work)
    except a4build.NotVerified as error:
        print(f"check_reference: NOT VERIFIED: {error}", file=sys.stderr)
        return 2
    except a4build.BuildFailed as error:
        print(f"check_reference: FAILED: {error}", file=sys.stderr)
        return 1
    sys.stdout.flush()
    for claim in failed:
        print(f"check_reference: did not hold: {claim}", file=sys.stderr)
    if failed:
        return 1
    print("All checked claims of the reference held.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
