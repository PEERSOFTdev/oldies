#!/usr/bin/env python3
"""Compare what PAsm and GNU as make of every instruction form PAsm may accept.

  pasm_audit.py [--compiler PASM.COM]

PAsm runs inside the emulator, so this needs A4ROM and EA4_EMULATOR as
a4build.py does, and z80-unknown-coff-as.

Exit status: 0 everything agrees, 1 something differs, 2 nothing was verified.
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

PREFIX = "z80-unknown-coff-"
# Three bytes after each instruction, so a wrong length shifts only its own
# part of the output.  No instruction in the table produces them.
MARKER = bytes([0xA5, 0x5A, 0xC3])
MARKER_LINE = "  DB $A5,$5A,$C3"
# Budget for one assembly of the whole table.
BUDGET = 2_000_000_000

R8 = ["b", "c", "d", "e", "h", "l", "(hl)", "a"]
PLAIN = ["b", "c", "d", "e", "h", "l", "a"]
R16 = ["bc", "de", "hl", "sp"]
INDEX = ["ix", "iy"]
FLAGS = ["nz", "z", "nc", "c", "po", "pe", "p", "m"]
ALU = ["add a,", "adc a,", "sbc a,", "sub ", "and ", "xor ", "or ", "cp "]
SHIFTS = ["rlc", "rrc", "rl", "rr", "sla", "sra", "srl"]
SIMPLE = (
    "nop rlca rrca rla rra daa cpl scf ccf halt exx di ei ret reti retn neg "
    "rrd rld ldi ldd ldir lddr cpi cpd cpir cpdr ini ind inir indr outi outd "
    "otir otdr otim otdm otimr otdmr slp"
).split()


UNDOCUMENTED = re.compile(r"\b(ix|iy)[hl]\b|\bin f,|\bout \(c\),0\b")


def pasm_spelling(gas):
    """PAsm writes hexadecimal as $12 and the mnemonics the same way."""
    return re.sub(r"0X", "$", gas.upper())


def valid_forms():
    """(gas source, PAsm source) pairs that both should turn into one code."""
    gas = list(SIMPLE)
    # 8-bit loads.
    gas += [f"ld {d},{s}" for d in R8 for s in R8 if not d == s == "(hl)"]
    gas += [f"ld {d},0x12" for d in R8]
    for x in INDEX:
        for sign in ("+0x05", "-0x05", ""):
            gas += [f"ld a,({x}{sign})", f"ld ({x}{sign}),a",
                    f"ld ({x}{sign}),0x34"]
        gas += [f"ld {r},({x}+0x05)" for r in PLAIN]
        gas += [f"ld ({x}+0x05),{r}" for r in PLAIN]
    gas += ["ld a,(bc)", "ld a,(de)", "ld (bc),a", "ld (de),a",
            "ld a,(0x1234)", "ld (0x1234),a",
            "ld a,i", "ld a,r", "ld i,a", "ld r,a",
            "ld a,-1", "ld a,0xff"]
    # 16-bit loads.
    for rr in R16 + INDEX:
        gas += [f"ld {rr},0x1234", f"ld {rr},(0x1234)", f"ld (0x1234),{rr}"]
    gas += ["ld sp,hl", "ld sp,ix", "ld sp,iy", "ld bc,-1"]
    for rr in ["bc", "de", "hl", "af"] + INDEX:
        gas += [f"push {rr}", f"pop {rr}"]
    gas += ["ex de,hl", "ex (sp),hl", "ex (sp),ix", "ex (sp),iy"]
    # Arithmetic and logic.
    memory = [f"({x}+0x05)" for x in INDEX]
    for op in ALU:
        gas += [f"{op}{s}" for s in R8 + memory + ["0x12"]]
    for op in ("inc", "dec"):
        gas += [f"{op} {s}" for s in R8 + memory + R16 + INDEX]
    gas += [f"add hl,{rr}" for rr in R16]
    gas += [f"adc hl,{rr}" for rr in R16]
    gas += [f"sbc hl,{rr}" for rr in R16]
    for x in INDEX:
        gas += [f"add {x},{rr}" for rr in ("bc", "de", x, "sp")]
    # Rotates, shifts and bits.
    for op in SHIFTS:
        gas += [f"{op} {s}" for s in R8 + memory]
    for op in ("bit", "set", "res"):
        gas += [f"{op} {n},{s}" for n in (0, 3, 7) for s in R8 + memory]
    # Jumps and calls.  Relative jumps with labels are in LABEL_PROGRAM.
    gas += ["jp 0x1234", "jp (hl)", "jp (ix)", "jp (iy)", "call 0x1234"]
    gas += [f"jp {f},0x1234" for f in FLAGS]
    gas += [f"call {f},0x1234" for f in FLAGS]
    gas += [f"ret {f}" for f in FLAGS]
    # Ports, including the Z180 ones.
    gas += ["in a,(0x12)", "out (0x12),a"]
    gas += [f"in {r},(c)" for r in PLAIN]
    gas += [f"out (c),{r}" for r in PLAIN]
    gas += [f"in0 {r},(0x12)" for r in PLAIN]
    gas += [f"out0 (0x12),{r}" for r in PLAIN]
    gas += [f"tst {r}" for r in R8]
    gas += ["tst 0x12", "tstio 0x12"]
    gas += [f"mlt {rr}" for rr in R16]
    gas += ["im 0", "im 1", "im 2"]
    # Undocumented Z80 forms.
    for x in INDEX:
        halves = [f"{x}h", f"{x}l"]
        for half in halves:
            gas += [f"ld {half},0x12", f"ld a,{half}", f"ld {half},a",
                    f"ld b,{half}", f"ld {half},b",
                    f"inc {half}", f"dec {half}"]
            gas += [f"{op}{half}" for op in ALU]
        gas += [f"ld {a},{b}" for a in halves for b in halves]

    # Negative bytes, and displacements other than the +5 used above.
    gas += ["ld b,-128", "ld (hl),-1", "ld (ix+0x05),-1", "add a,-1", "sub -1",
            "cp -128", "tst -1"]
    for place in ("(ix-0x05)", "(iy)", "(ix+0x7f)", "(iy-0x80)"):
        gas += [f"inc {place}", f"dec {place}", f"add a,{place}",
                f"cp {place}", f"rlc {place}", f"srl {place}",
                f"bit 1,{place}", f"set 6,{place}", f"res 5,{place}"]

    # A final B is the binary suffix only where the rest is binary.
    gas += ["ld a,0x1b", "ld a,0xab", "ld hl,0x123b"]

    pairs = [(line, pasm_spelling(line)) for line in gas]
    # PAsm's own spellings.
    pairs += [("ld a,0x1b", "LD A,1BH"), ("ld a,0x34", "LD A,00110100B"),
              ("ld hl,0xf0f0", "LD HL,1111000011110000B"),
              (".db 0x0b", "DB $0B")]
    # Character constants keep their case, whatever surrounds them.
    pairs += [("ld a,0x78", "LD A,'x'"), ("ld a,0x58", "LD A,'X'"),
              ("ld a,0x78", "ld a,'x'"), ("cp 0x3b", "CP ';'"),
              ("ld a,0x20", "LD A,' ' ; a space, 'quoted' in a comment"),
              (".db 0x61", "DB 'a'"), ('.ascii "aB;c"', "DB 'aB;c'"),
              (".dw 0x61", "DW 'a'")]
    pairs += [("ex af,af'", "EX AF,AF"), ("jr $+7", "JR 5"),
              ("jr nz,$-1", "JR NZ,-3"), ("jr c,$+2", "JR C,0"),
              ("djnz $-1", "DJNZ -3"),
              ("out (c),0", "OUT (C),0"), ("in f,(c)", "IN (C)")]
    # 8000h, on which PAsm up to 1.26 stopped, however it came about.
    for spelling in ("$8000", "8000H", "32768", "-32768", "$7FFF+1",
                     "1000000000000000B"):
        pairs.append(("ld hl,0x8000", f"LD HL,{spelling}"))
    pairs += [(".dw 0x8000", "DW $8000"), ("ld (0x8000),a", "LD ($8000),A"),
              ("jp 0x8000", "JP $8000"), ("ld hl,0x7fff", "LD HL,$FFFF/2"),
              ("ld hl,0xfffe", "LD HL,$FFFE")]
    # ! turns over the 16 bits of the operand after it; PAsm up to 1.27 could
    # not read it at all.
    for value, spelling in (
            ("0xffff", "!0"), ("0x8000", "!$7FFF"), ("0x7fff", "!$8000"),
            ("0", "!$FFFF"), ("0xfffe", "!1"), ("0xfffd", "!1-1"),
            ("0x7fff", "!0/2"), ("0xff00", "!255"), ("0x00ff", "!!255"),
            ("0", "!-1"), ("0x100f", "$1000+!$FFF0"), ("0xffff", "! 0")):
        pairs.append((f"ld hl,{value}", f"LD HL,{spelling}"))
    pairs += [("ld a,0xf0", "LD A,!$0F"), ("ld a,0xbe", "LD A,!'A'"),
              (".dw 0xffff", "DW !0"), (".db 0xfe", "DB !1")]
    # The apostrophe of AF', and $ as the target of a relative jump.
    pairs += [("ex af,af'", "EX AF,AF'"),
              ("ex af,af'", "  EX AF,AF'   ; the other set, isn't it"),
              ("ex af,af'", "ex af,af'"),
              ("jr $", "JR $"), ("jr nz,$", "JR NZ,$"),
              ("djnz $", "DJNZ $"), ("jr $+5", "JR $+5")]
    # RST, both as PAsm has always read it and as everybody writes it.
    for target in range(0, 0x40, 8):
        pairs.append((f"rst 0x{target:02x}", f"RST {target:02X}"))
        pairs.append((f"rst 0x{target:02x}", f"RST {target:02X}H"))
        pairs.append((f"rst 0x{target:02x}", f"RST {target}"))
    # Data.
    pairs += [(".db 1,2,0x34", "DB 1,2,$34"), ('.ascii "Ab"', "DB 'Ab'"),
              (".dw 0x1234,5", "DW $1234,5"), (".ds 3", "DS 3"),
              (".ds 3,7", "DS 3,7")]
    # What the refusal of text left over in DB and DW must not take with it.
    pairs += [(".db 0x27", "DB ''''"), (".db 0x62", "DB 'a'+1"),
              (".db 3", "DB 1 + 2"), (".db 1,2,3", "DB 1,2 ,3 ; note"),
              (".db 0x61,0x62,0x63,0", "DB 'ab','c',0   ")]
    return list(dict.fromkeys(pairs))


# Forms that are no instruction.  PAsm should refuse each.
INVALID = [
    "LD (HL),(HL)", "LD (IX+5),(HL)", "LD (IX+5),(IY+5)", "LD (HL),(IX+5)",
    "ADD IX,HL", "ADD IX,IY", "ADD HL,IX", "ADC IX,BC", "SBC IX,BC",
    "LD IXH,H", "LD L,IXL", "LD IXH,IYL", "LD (HL),IXH", "LD IXH,(HL)",
    "EX DE,IX", "OUT (C),(HL)", "IN (HL),(C)", "LD A,$100", "RST 1",
    "RST 40H", "IM 3", "BIT 8,A", "JR PO,0", "LD IX,IY", "LD HL,IX",
    "ADC HL,IX", "SBC HL,IY", "MLT IX", "PUSH IXH", "TST IXH", "RLC IXH",
    "BIT 0,IXL", "IN IXH,(C)", "OUT (C),IXH", "IN0 IXH,($12)",
    "IN0 (HL),($12)", "OUT0 ($12),(HL)", "LD IXH,(IX+5)", "LD (IX+5),IXH",
    "LD A,(B)", "LD A,(I)", "LD (C),A", "JP (IX+5)", "LD A,-129", "ADD A,-129",
    "LD HL,!", "LD HL,1+!", "LD HL,!A", "LD HL,!HL", "LD A,!$FF",
    # !0 is $FFFF, and PAsm does not wrap a sum: as $FFFF+1 is refused.
    "LD HL,!0+1", "LD HL,$FFFF+1",
    # What up to 1.28 hung on, or took for something else.
    "PUSH AF'", "LD A,'A", "DB 'abc", "LD A,'''", "RET !Z", "RET )",
    "LDIR FOO", "NOP 1+", "EQU !NAME,5", "DB 13,10 'Hello'",
    "LD A,5,6", "LD A,B,C", "LD A,(HL) X", "INC (HL) 5", "INC A,",
    "RES 0,(IX+1),B",
    # Up to 1.29 a character after a value was dropped without a word.
    "DB 1 23", "DW 1 23", "DB 'a' 5", "DB 'a'5", "DB 'a''b'", "LD A,'a'5",
    "LD A,'ab'",
    # A character stuck to the instruction name was taken and forgotten.
    "JR-5", "DB-1", "DB$41", "JP$100", ".DB 1",
    # Only 20 characters were kept, so two longer names could be one.
    "ABCDEFGHIJKLMNOPQRSTU:", "EQU ABCDEFGHIJKLMNOPQRSTU,5",
    "LD A,000000000000000000001",
]

# Symbolic jumps, which only make sense with their addresses.
LABEL_PROGRAM = [
    ("L1:", "L1:"),
    ("jr L1", "JR L1"), ("jr nz,L1", "JR NZ,L1"), ("jr z,L2", "JR Z,L2"),
    ("jr nc,L2", "JR NC,L2"), ("jr c,L1", "JR C,L1"), ("djnz L1", "DJNZ L1"),
    ("jp L2", "JP L2"), ("jp c,L1", "JP C,L1"), ("call L2", "CALL L2"),
    ("call m,L1", "CALL M,L1"), ("ld hl,L2", "LD HL,L2"),
    ("ld bc,L1", "LD BC,L1"), ("ld (L1),bc", "LD (L1),BC"),
    ("ld (L1),hl", "LD (L1),HL"), ("ld a,(L2)", "LD A,(L2)"),
    ("L2:", "L2:"), ("ret", "RET"),
    # A literal in the expression once made the address look like a distance.
    ("L3:", "L3:"), ("ld a,5", "LD A,5"), ("jr L3+1", "JR L3+1"),
    ("ld a,5", "LD A,5"), ("jr $", "JR $"), ("jr nz,L3+2", "JR NZ,L3+2"),
    # A label ending in B beside one spelled the same without it.
    ("FC:", "FC:"), ("nop", "NOP"), ("FCB:", "FCB:"),
    ("ld de,FCB", "LD DE,FCB"), ("jp FCB", "JP FCB"),
    # The longest name there is.
    ("ABCDEFGHIJKLMNOPQRST:", "ABCDEFGHIJKLMNOPQRST:"), ("nop", "NOP"),
    ("jp ABCDEFGHIJKLMNOPQRST", "JP ABCDEFGHIJKLMNOPQRST"),
    # EQU may repeat a name, and the last value is the one that counts.
    (".set TWICE,1", "EQU TWICE,1"), (".set TWICE,2", "EQU TWICE,2"),
    ("ld a,TWICE", "LD A,TWICE"),
]


def gas_bytes(lines, work):
    """Bytes of a program assembled at 0100h, or None if GNU as refuses it."""
    source = work / "a.s"
    source.write_text("".join(f" {line}\n" if not line.endswith(":")
                              else f"{line}\n" for line in lines))
    # Chosen by the source, not by what assembles: with -march=z180 "ld a,ixh"
    # is accepted as a load of a symbol named ixh.
    march = "z80+full" if UNDOCUMENTED.search("\n".join(lines)) else "z180"
    done = subprocess.run(
        [PREFIX + "as", f"-march={march}", "-o", work / "a.o", source],
        capture_output=True)
    if done.returncode:
        return None
    done = subprocess.run(
        [PREFIX + "ld", "-Ttext=0x100", "-o", work / "a.elf", work / "a.o"],
        capture_output=True, text=True)
    if done.returncode:
        raise a4build.NotVerified(f"ld refused {lines}: {done.stderr.strip()}")
    subprocess.run([PREFIX + "objcopy", "-O", "binary", "-j", ".text",
                    work / "a.elf", work / "a.bin"], check=True)
    return (work / "a.bin").read_bytes()


class Pasm:
    def __init__(self, emulator, compiler, work):
        self.emulator = emulator
        self.compiler = compiler
        self.work = work

    def assemble(self, lines):
        """(bytes, None) or (None, PAsm's error message)."""
        source = self.work / "aud.asm"
        source.write_text("".join(f"{line}\n" for line in lines))
        args = argparse.Namespace(
            command="pasm", source=str(source), compiler=self.compiler,
            out=str(self.work / "out"), budget=BUDGET)
        quiet = io.StringIO()
        try:
            with contextlib.redirect_stdout(quiet), \
                    contextlib.redirect_stderr(quiet):
                a4build._build(self.emulator, args)
        except a4build.BuildFailed as error:
            return None, str(error)
        return (self.work / "out" / "aud.com").read_bytes(), None


def error_line(message):
    found = re.search(r"Error: .* in line (\d+) column", message)
    return int(found.group(1)) if found else None


def split_output(data, count):
    """The bytes of each of count instructions, or None if they do not add up."""
    parts = data.split(MARKER)
    return parts[:count] if len(parts) == count + 1 else None


def assemble_each(pasm, forms):
    """Assemble all forms, dropping those PAsm refuses one at a time.

    PAsm stops at its first error.  Returns ({form: bytes}, {form: message}).
    """
    pending, refused = list(forms), {}
    while pending:
        lines = [text for form in pending for text in (f"  {form}", MARKER_LINE)]
        data, message = pasm.assemble(lines)
        if message is None:
            parts = split_output(data, len(pending))
            if parts is None:
                raise a4build.NotVerified("PAsm's output lost track of markers")
            return dict(zip(pending, parts)), refused
        line = error_line(message)
        if line is None or not line % 2 or line > 2 * len(pending):
            raise a4build.NotVerified(f"cannot tell what failed: {message}")
        refused[pending.pop(line // 2)] = message
        print(f"refused: {list(refused)[-1]}", flush=True)
    return {}, refused


def spaced(data):
    return data.hex(" ").upper() or "nothing"


def report(title, rows):
    print(f"\n{title}: {len(rows)}")
    for row in rows:
        print(f"- {row}")


def audit(pasm, work):
    pairs = valid_forms()
    expected = {}
    for gas, text in pairs:
        expected[text] = gas_bytes([gas], work)
        if expected[text] is None:
            raise a4build.NotVerified(f"GNU as refuses the reference {gas!r}")
    print(f"{len(pairs)} valid and {len(INVALID)} invalid forms", flush=True)

    made, refused = assemble_each(pasm, [text for _, text in pairs])
    wrong = [f"{form}: PAsm {spaced(made[form])}, should be "
             f"{spaced(expected[form])}"
             for form in made if made[form] != expected[form]]
    unsupported = [f"{form} (should be {spaced(expected[form])})"
                   for form in refused]
    accepted, _ = assemble_each(pasm, INVALID)

    print("checking jumps to labels", flush=True)
    good = gas_bytes([gas for gas, _ in LABEL_PROGRAM], work)
    data, message = pasm.assemble(
        [text if text.endswith(":") else f"  {text}"
         for _, text in LABEL_PROGRAM])
    labels = []
    if message:
        labels.append(message)
    elif data[:len(good)] != good:
        labels.append(f"PAsm {spaced(data[:len(good)])}, "
                      f"should be {spaced(good)}")

    report("Wrong bytes", wrong)
    report("Valid forms PAsm refuses", unsupported)
    report("Invalid forms PAsm accepts",
           [f"{form}: {spaced(code)}" for form, code in accepted.items()])
    report("Differences in the program with labels", labels)
    return 1 if wrong or unsupported or accepted or labels else 0


def main(argv=None):
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--compiler", default=str(a4build.PASM),
                        help="the PASM.COM to audit")
    args = parser.parse_args(argv)
    try:
        if not shutil.which(PREFIX + "as"):
            raise a4build.NotVerified(f"{PREFIX}as is not installed")
        emulator = a4build.Emulator()
        with tempfile.TemporaryDirectory(prefix="pasm-audit-") as work:
            work = Path(work)
            return audit(Pasm(emulator, args.compiler, work), work)
    except a4build.NotVerified as error:
        sys.stdout.flush()
        print(f"pasm_audit: NOT VERIFIED: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
