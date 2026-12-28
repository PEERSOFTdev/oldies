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
import sys
import tempfile
from pathlib import Path

import a4build

DEVKIT = Path(__file__).resolve().parent.parent
PROBES = DEVKIT / "probes"
INCLUDE = DEVKIT / "include"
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


spoken = a4build.spoken
compact = a4build.compact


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
    with tempfile.TemporaryDirectory() as out:
        built = a4build.build_gas([source], out, includes=[PROBES])
        target.write_bytes(built.read_bytes())


def run(emulator, program, tokens, budget=BUDGET):
    with emulator.work_folder() as folder:
        (Path(folder) / "T.COM").write_bytes(program.read_bytes())
        return emulator.sequence(folder, budget, ["kD6", ".", "T~", *tokens])


def run_from_ccp(emulator, program, command):
    """Start the program from the command processor the collection ships."""
    with emulator.work_folder() as folder:
        (Path(folder) / "T.COM").write_bytes(program.read_bytes())
        ccp = a4build.REPO / "a4lib_13" / "ccpcs.com"
        (Path(folder) / "CCP.COM").write_bytes(ccp.read_bytes())
        return emulator.sequence(
            folder, 200_000_000,
            ["kD6", ".", "CCP~", ".", ".", ".", f"{command}~"] + ["."] * 50)


# The file probes say "NAME values"; see devkit/probes/files.s.
FILE_CLAIMS = [
    ("a program starts with SP at C000h, 0 on top, and BDOS at C006h",
     "SP C000 RET 0000 TOP C006"),
    ("a program started from the menu has an empty command tail", "TAIL 00"),
    ("BDOS 9, 2 and 6 keep accented letters",
     "NINE nežli TWO nežli SIX nežli"),
    ("a missing file gives A=FFh, H=0 under error mode FFh", "MISSING 00FF"),
    ("BDOS 32 gives user 0", "USER 00"),
    ("BDOS 35 gives the number of records", "SIZE 01 00"),
    ("error mode FFh returns a bad drive to the program", "BADDRIVE FF"),
    ("make, write and close succeed", "MAKE 01 WRITE 00 CLOSE 01"),
    ("the record reads back and the end of file gives 1",
     "OPEN 01 READ 00 first record END 01"),
    ("rename and delete work, a second delete fails",
     "RENAME 00 DELETE 00 AGAIN FF"),
    ("the allocation map gives the free blocks", "FREE 018B"),
    ("FILEIO creates, writes and closes", "CREAT 00 PUT 00 0005 SHUT 00"),
    ("FILEIO knows the size only to 128 bytes, reads and seeks",
     "LENGTH 0000 0080 GOT 0064 hello SEEK ell"),
    ("FILEIO renames, finds and deletes", "MOVE 00 THERE 01 GONE 00"),
    ("asking whether a missing file exists is silent; opening it speaks",
     "GONE 00 ABSENT 00 soubor nelze najít NOFILE FF 20"),
    ("the jump table writes and reads RAM at D000h", "BANKED 5A"),
    ("with CBR set to BBR, D000h is the same RAM", "REMAP 5B"),
    # "ahoj" is the system greeting the user back from the program.
    ("RET ends the program", "DONE ahoj"),
]
PASCAL_FILE_CLAIMS = [
    ("bdoshl numbers are the assembly ones", "version 0023"),
    ("a program from the menu has no parameters", "params 0000"),
    ("bdoshl returns A and the error byte", "missing 00FF"),
    ("Pascal writes and reads a text file", "read kept line"),
    ("IOResult catches a missing file", "open failed done"),
]


PASSWORD_FILES = {
    # 140 + the "t" of "tajne" is 256: the last byte is coded to zero.
    "a byte coded to zero at the end": b"x" * 255 + bytes([140]),
    "zeros at the end": b"x" * 200 + bytes(56),
    "a file over one buffer of 16K":
        bytes(n * 7 % 256 for n in range(20096)),
}


def check_password(emulator, work):
    """source/passwrd.pas gives a file back byte for byte."""
    libraries = [str(a4build.REPO / "a4lib_13" / name)
                 for name in ("ldecl.inc", "conlib.inc")]
    args = argparse.Namespace(
        command="tp", source=str(a4build.REPO / "source" / "passwrd.pas"),
        includes=libraries, compiler=str(a4build.TPA),
        out=str(work / "password"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    program = (work / "password" / "passwrd.com").read_bytes()
    pause = a4build.SPEECH_PAUSE
    failed = []
    for claim, plain in PASSWORD_FILES.items():
        with emulator.work_folder() as folder:
            (Path(folder) / "T.COM").write_bytes(program)
            data = Path(folder) / "DATA.BIN"
            data.write_bytes(plain)
            states = []
            for direction in "+-":
                emulator.sequence(folder, BUDGET, [
                    "kD6", ".", "T~", "?input", pause, "data.bin~",
                    "?password", pause, "tajne~", pause, direction, pause,
                    "y", pause] + ["."] * 40 + ["ram"])
                states.append(data.read_bytes())
        coded, back = states
        if coded == plain or back != plain:
            failed.append(f"PASSWRD restores {claim}")

    args.source, args.includes = str(PROBES / "tpprot.pas"), []
    args.out = str(work / "tpprot")
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    protect = (work / "tpprot" / "tpprot.com").read_bytes()
    plain = b"secret text " * 20
    for claim, name, typed, before, words in [
        ("PASSWRD says when it cannot write a protected file", "DATA.BIN",
         "data.bin",
         ["PROT~", "?protected", pause, ".", "spin:30000000", "kD6", "."],
         "File write error"),
        ("PASSWRD takes a name of 14 characters with its drive",
         "ABCDEFGH.TXT", "a:abcdefgh.txt", [], "Done"),
    ]:
        with emulator.work_folder() as folder:
            (Path(folder) / "T.COM").write_bytes(program)
            (Path(folder) / "PROT.COM").write_bytes(protect)
            data = Path(folder) / name
            data.write_bytes(plain)
            transcript = emulator.sequence(folder, BUDGET, ["kD6", "."] + before + [
                "T~", "?input", pause, typed + "~", "?password", pause,
                "tajne~", pause, "+", pause, "y", pause] + ["."] * 40 + ["ram"])
            untouched = data.read_bytes() == plain
        found = check_claims([(claim, words)], transcript)
        if found or untouched != (words != "Done"):
            print(transcript)
            failed.append(claim)
    return failed


def check_disk_functions(emulator, work):
    """a4lib_13/a4proc.inc keeps its list of names right after a delete."""
    library = a4build.REPO / "a4lib_13"
    args = argparse.Namespace(
        command="tp", source=str(library / "a4.pas"),
        includes=[str(library / "a4proc.inc")], compiler=str(a4build.TPA),
        out=str(work / "a4"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    program = (work / "a4" / "a4.com").read_bytes()
    names = ["A.TXT", "BBBBBBB.DAT", "CC.PAS", "DDDD.BIN"]
    failed = []
    # The program itself, T.COM, is the last name of the list.  kC4 deletes,
    # kA1 says the current name, k81 goes back and k82 forward.
    for claim, files, keys, words in [
        ("the next names are right after the first file is deleted", names,
         ["kC4", "y", "kA1", "k82"], "bbbbbbb.dat cc.pas"),
        ("the place stays in the list after the last file is deleted", names,
         ["k81", "kC4", "y", "kA1", "k82"], "dddd.bin a.txt"),
        ("the disk functions end when no file is left", ["ONLY.DAT"],
         ["k81", "kC4", "y", "kA1", "kC4", "y", ".", ".", "."],
         "disk je prázdný"),
    ]:
        with emulator.work_folder() as folder:
            (Path(folder) / "T.COM").write_bytes(program)
            for name in files:
                (Path(folder) / name).write_bytes(b"x")
            tokens = ["kD6", ".", "T~", ".", "spin:30000000", ".",
                      "kD5", ".", "spin:10000000"]
            for key in keys:
                tokens += [key, ".", "spin:10000000"]
            transcript = emulator.sequence(folder, BUDGET, tokens)
        found = check_claims([(claim, words)], transcript)
        if found:
            print(transcript)
        failed += found
    return failed


def check_inline(emulator, work):
    """pasm /I: a relative jump to an unknown name is an error."""
    source = work / "lopp.asm"
    source.write_bytes(b" LD B,5\r\n DJNZ LOPP\r\n")
    with emulator.work_folder() as folder:
        (Path(folder) / "PASM.COM").write_bytes(a4build.PASM.read_bytes())
        (Path(folder) / "CCP.COM").write_bytes(a4build.CCP.read_bytes())
        (Path(folder) / "LOPP.ASM").write_bytes(source.read_bytes())
        transcript = emulator.sequence(folder, BUDGET, a4build.run_tokens(
            "PASM",
            ["?filename", a4build.SPEECH_PAUSE, "lopp~"] + ["."] * 40, "/I"))
    found = check_claims(
        [("pasm /I refuses DJNZ to a mistyped label", "unknown label in line")],
        transcript)
    if found:
        print(transcript)
    return found + check_inline_data(emulator)


def check_inline_data(emulator):
    """pasm /I: a Pascal name in DW takes two bytes and only its own item."""
    # The DJNZ distance shows how far DW of a name moved the address.
    source = (b" LD HL,COUNT\r\n DW 5\r\n DW COUNT,5\r\n"
              b"HERE: DW ABCDEF\r\n DJNZ HERE\r\n")
    wanted = (b"InLine(\r$21/COUNT/\r$05/$00/\rCOUNT/\r$05/$00/\rABCDEF/\r"
              b"$10/$FC/\r$00);\r")
    found = []
    for claim, text, expect, message in (
            ("pasm /I writes each DW item once", source, wanted, None),
            ("pasm /I refuses DB of a Pascal name", b" DB COUNT\r\n", None,
             "unknown label in line"),
            ("pasm /I refuses a Pascal expression it would cut",
             b" LD HL,COUNT+100000000000000\r\n", None,
             "name or number too long")):
        with emulator.work_folder() as folder:
            folder = Path(folder)
            (folder / "PASM.COM").write_bytes(a4build.PASM.read_bytes())
            (folder / "CCP.COM").write_bytes(a4build.CCP.read_bytes())
            (folder / "DATA.ASM").write_bytes(text)
            transcript = emulator.sequence(folder, BUDGET, a4build.run_tokens(
                "PASM",
                # "ram": written files reach the folder only then
                ["?filename", a4build.SPEECH_PAUSE, "data~"] + ["."] * 40,
                "/I") + ["ram"])
            made = folder / "DATA.INC"
            data = made.read_bytes() if made.is_file() else b""
        if expect is None:
            ok = not check_claims([(claim, message)], transcript)
        else:
            ok = data.rstrip(b"\x1a\x00") == expect
        if not ok:
            print(transcript)
            print(f"DATA.INC: {data!r}")
            found.append(claim)
    return found


def check_conlib(emulator, work):
    """The conlib routines the conventions name and no example uses."""
    args = argparse.Namespace(
        command="tp", source=str(PROBES / "tpcon.pas"),
        includes=[str(a4build.REPO / "a4lib_13" / name)
                  for name in ("ldecl.inc", "conlib.inc")],
        compiler=str(a4build.TPA), out=str(work / "tpcon"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    wait = ["spin:10000000"]
    tokens = ["?key", *wait, "a", "?key", *wait, "+f8", "-b", "?key", *wait,
              "\x1b", "?pick", *wait]
    # ReadNumber: two refused, 7; then an empty line and Escape before 5.
    # AskNumber: an empty line, Escape, then one refused before 3.
    for answer in ("99~", "x~", "7~", "~", "\x1b~", "5~",
                   "~", "\x1b~", "99~", "3~"):
        tokens += [answer, ".", ".", *wait]
    transcript = run(emulator, work / "tpcon" / "tpcon.com",
                     tokens + ["."] * 10, 1_500_000_000)
    prompt = "pick 1 - 10 items: "
    asked = "ask 1 - 10 items: "
    found = check_claims([
        ("Con_Ctl_Wait and Con_Ctl_Fn speak", "prosím počkej NOTES.TXT key"),
        ("Con_Ctl_GetUKey returns A, F8 as 13 and Escape",
         "got 65 key got 13 key got 27"),
        ("ReadNumber asks again after an empty line and Escape",
         "value 7 " + prompt * 3 + "value 5"),
        ("AskNumber gives up on an empty line and Escape",
         "left 0 " + asked + "left 0 " + asked * 2 + "took 3"),
    ], transcript)
    if found:
        print(transcript)
    return found


def check_claims(claims, transcript):
    said = compact(spoken(transcript))
    return [claim for claim, words in claims if compact(words) not in said]


MAPPING_CLAIMS = [
    ("port[] reads the mapping registers",
     "port cbr 00FD port bbr 0070 port cbar 00D0"),
    ("BIOS output works while the top 12K is remapped, and keeps CBR",
     "spoken while mapped was 00FD mapped 0070 seen 00A5 restored 00FD"),
    ("BDOS 10 offers the given line with the cursor at its end",
     "length 0004 line abcx"),
]
EXECUTE_CLAIMS = [
    ("execute passes parameters, which survive file work",
     "early count 2 early ONE early two late count 2 late ONE late two "
     "child done"),
]


def build_pascal(emulator, work, stem):
    args = argparse.Namespace(
        command="tp", source=str(PROBES / f"{stem}.pas"), include=[],
        compiler=str(a4build.TPA), out=str(work / stem), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    return (work / stem / f"{stem}.com").read_bytes()


def check_mapping(emulator, work):
    """Ports, remapping, line editing and starting another program."""
    built = {stem: build_pascal(emulator, work, stem)
             for stem in ("tpmem", "tpexec", "tpchild")}
    failed = []
    for claims, files, tokens in [
        (MAPPING_CLAIMS, {"T.COM": built["tpmem"]},
         ["?edit", ".", ".", "x~"] + ["."] * 20),
        (EXECUTE_CLAIMS,
         {"T.COM": built["tpexec"], "T2.COM": built["tpchild"]}, ["."] * 60),
    ]:
        with emulator.work_folder() as folder:
            for name, data in files.items():
                (Path(folder) / name).write_bytes(data)
            transcript = emulator.sequence(
                folder, 200_000_000, ["kD6", ".", "T~", *tokens])
        found = check_claims(claims, transcript)
        if found:
            print(transcript)
        failed += found
    return failed


# The key list of keyboard.md: what is pressed, and the codes it gives.  Keys
# joined by spaces are held together; "sXX" is a PC keyboard scan code.
KEY_LIST = [
    ("ku", "81"), ("kd", "82"), ("kl", "84"), ("kr", "88"),
    ("ku kd", "81 83"), ("ku kl", "81 85"), ("ku kr", "81 89"),
    ("kd kl", "82 86"), ("kd kr", "82 8A"), ("kl kr", "84 8C"),
    ("ku kd kl", "81 83 87"), ("ku kd kr", "81 83 8B"),
    ("ku kl kr", "81 85 8D"), ("kd kl kr", "82 86 8E"),
    ("ku kd kl kr", "81 83 87 8F"),
    ("bh ku", "91"), ("bh kd", "92"), ("bh kl", "94"), ("bh kr", "98"),
    ("bs ku", "A1"), ("bs kd", "A2"), ("bs kl", "A4"), ("bs kr", "A8"),
    ("bs bh ku", "B1"),
    ("f1", "C0"), ("f2", "C1"), ("f3", "C2"), ("f4", "C3"), ("f5", "C4"),
    ("f6", "C5"), ("f7", "C6"), ("f8", "C7"), ("bh f1", "D0"),
    ("bh f8", "D7"), ("bs f2", ""), ("bs", "20"), ("bh bs", "1B"),
    # space with dots 4, 5, 6 and then a letter: a control code
    ("bs b4 b5 b6", ""), ("b1 b3 b4", "0D"),
    ("bs b4 b5 b6", ""), ("b1 b2 b5", "08"),
    ("bs b4 b5 b6", ""), ("b2 b4", "09"),
    ("s1C", "0D"), ("s01", "1B"), ("s0E", "08"), ("s0F", "09"),
    ("s39", "20"), ("s48", "81"), ("s50", "82"), ("s4B", "84"),
    ("s4D", "88"), ("s47", "85"), ("s4F", "86"), ("s49", "89"),
    ("s51", "8A"), ("s52", "8D"), ("s53", "8E"), ("s3B", "C0"),
    ("s42", "C7"), ("s58", "CB"),
]
# Keys the system takes: what it says instead.  Each is pressed in its own run,
# since it leaves the machine busy or in a menu.
SYSTEM_KEYS = [
    ("F9 opens the MODE menu", ["s43"], "režim"),
    ("F10 says the WHERE string", ["s44"], "you are in the probe"),
    ("space with dot 4 says the WHERE string", press("bs", "b4"),
     "you are in the probe"),
    ("space with dot 1 opens the MODE menu", press("bs", "b1"), "režim"),
    ("F11 gives ROM information", ["s57"], "ROM operačního systému"),
    ("space with dots 4 and 5 runs the self-check",
     press("bs", "b4", "b5"), "sebekontrola"),
]

FILEIO_CLAIMS = [
    ("init clears the error byte", "INIT 00"),
    ("find first and next give the names", "FIND alpha.txt beta.txt 00"),
    ("function 8 gives drive and name; a bad number is error 33",
     "NAME A:ALPHA.TXT BADFD FF 21"),
    ("make an FCB fills the buffer at IX, not at HL",
     "SETFCB HL 00 IX ALPHA TXT"),
    ("a protected file opens for writing, the write fails with 18",
     "LOCK 80 OPEN 00 chráněný soubor 03FF FF 12"),
    ("protect toggles; a missing file fails without an error code",
     "UNLOCK 00 NOLOCK FF 00"),
    ("check a name, with and without a new extension",
     "CHECK 00 NEW.TXT 00 NEW.BAS"),
    ("wildcards need flag 2", "WILD 01 00 ????????.TXT"),
    ("a slash is refused with 1, an empty name with 20h", "BAD 01 20"),
    ("flag 4 speaks about accents",
     "DIA jméno souboru nesmí obsahovat háčky a čárky 01 QUIET 01"),
    ("an extension given with a dot comes out wrong", "DOT NEW..BA"),
    ("create-new fails on an existing file", "EXCL FF 23 CREAT 00"),
    ("append adds after the first record", "APPENDED 0000 0100"),
    ("seek works from the end and from here",
     "SEEK 0000 0080 B 0000 0000 A"),
    ("open can empty a file", "EMPTIED 0000"),
    ("reading a write-only file is error 34", "ACCESS FF 22"),
    ("four files at most", "MANY 00 01 02 03 FF 25"),
    ("the stream writes, and closing twice fails",
     "WSTREAM 00 00 0004 00 00 00 FF"),
    ("the stream reads through 0080h; only the count tells the end",
     "RSTREAM 00 00 x x 0003 yzz 007C 00 FF"),
    ("append mode is refused; a second open is not",
     "MODES A 02 X 02 TWICE 00 00"),
    ("deleting a missing file reports success", "NODELETE 00 00"),
    ("the probe finishes", "DONE"),
]
MORE_CLAIMS = [
    ("the disk buffer is not at 0080h until set", "UNSET 5A SET 54"),
    ("BDOS 17 and 18 find files with ?", "FIRST 01 MOREA 02 MOREB FF"),
    ("a read only file cannot be deleted", "SETATTR 00 PROTECTED FF 03"),
    ("random records, and 1 for one never written",
     "WRITE 00 READ 00 R HOLE 01"),
    ("the emulator's clock reads as zeros", "DATE 0000 00 00 00"),
    ("sector translation returns BC", "SECTRAN 0005 0002"),
    ("a ? answers yes-or-no with carry clear, Z set", "ANSWER 40"),
]
FIOLIB_CLAIMS = [
    ("fiolib's UnLink removes a short name after a long one",
     "long 1 short 1 exists 0"),
    ("fiolib's UnLink fails for a file that is not there",
     "missing 0 errno 32"),
    ("fiolib's CheckFn accepts, completes and refuses names",
     "name A.TXT name A.BAS name A.BAS name A.C name ????????.TXT refused"),
    ("fiolib's FSize is right above 32767 bytes", "size 40960"),
    ("fiolib's LSeek lands where asked, both signs and above 32767",
     "at 1 at 68 at 67 at 61 at 7 before start 0"),
    ("fiolib takes a name of 13 and of 14 characters with its drive",
     "thirteen 1 1 fourteen 1 1"),
    ("fiolib's LSeek takes a position with 8000h as its low half",
     "at 5 at 64"),
    ("fiolib's FSize takes a file of exactly 32768 bytes",
     "full size 32768 done"),
    ("fiolib's EOF field ends a loop of either shape, also on an empty file",
     "while 4 repeat 4 empty 1"),
]
CONTROL_CLAIMS = [
    ("speech control 5 sets and restores what control 4 reads",
     "PARAM 0AAC 0AAE 0AAC"),
    ("console control 11 says whether a key waits", "IDLE 00"),
    ("console controls 11 and 7: a waiting key is read", "HIT 01 KEY 61"),
    ("console control 8 gives the letter in capitals", "UPPER 42"),
    ("console control 10 returns a ? as it is", "AFTER 3F"),
    ("BDOS 1 returns the BIOS codes", "ONE 84"),
    ("BDOS 6 returns the BIOS codes", "SIX 81"),
]
# The function key strings Run Disk Program leaves, from F1; see fkdef.s.
DEFAULT_KEYS = ("t 00 00 00 00 00 08 00 07 00 0D 00 00 00 00 00 00 19 00 "
                "14 00 00")


def check_controls(emulator, work):
    """Speech and console controls, BDOS key codes, default function keys."""
    wait = ["."] * 6
    failed = []
    for name, claims, tokens in [
        ("ctl", CONTROL_CLAIMS,
         ["?ready", *wait, "a", *wait, "b", *wait, "?", *wait,
          *press("kl"), *wait, *press("ku"), *wait]),
        ("fkdef", [
            ("Run Disk Program leaves this function key table", DEFAULT_KEYS),
            ("F1 as the first function key gives the bytes at 0000h",
             "=C3 =03 =C1"),
            ("then F8 types Enter, shift F6 and F7 type 19h and 14h",
             "=0D =19 =14"),
        ], ["?ready", *wait, *wait, *press("f1"), *wait, *wait,
            *press("f8"), *wait, *press("bh", "f6"), *wait,
            *press("bh", "f7"), *wait, "q", "."]),
    ]:
        assemble_gas(PROBES / f"{name}.s", work / f"{name}.com")
        transcript = run(emulator, work / f"{name}.com", tokens, 400_000_000)
        # "nepoužito" is what an empty entry says when pressed
        said = transcript.replace("nepoužito", "")
        found = check_claims(claims, said)
        if found:
            print(transcript)
        failed += found
    return failed


def check_fileio(emulator, work):
    """files.md: the FILEIO functions, the BDOS rest and fiolib."""
    assemble_gas(PROBES / "fileio.s", work / "fileio.com")
    assemble_gas(PROBES / "more.s", work / "more.com")
    failed = []
    for name, claims, tokens in [
        ("fileio", FILEIO_CLAIMS, ["."] * 400),
        ("more", MORE_CLAIMS,
         ["?go on"] + ["."] * 150 + ["?"] + ["."] * 20),
    ]:
        transcript = run(emulator, work / f"{name}.com", tokens, 400_000_000)
        found = check_claims(claims, transcript)
        if found:
            print(transcript)
        failed += found

    fiolib = a4build.REPO / "a4lib_13" / "fiolib.inc"
    args = argparse.Namespace(
        command="tp", source=str(PROBES / "tpfio.pas"),
        includes=[str(fiolib)], compiler=str(a4build.TPA),
        out=str(work / "tpfio"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    # many waits: the probe writes 40K to the disk without speaking
    transcript = run(emulator, work / "tpfio" / "tpfio.com", ["."] * 1500,
                     400_000_000)
    found = check_claims(FIOLIB_CLAIMS, transcript)
    if found:
        print(transcript)

    a4proc = a4build.REPO / "a4lib_13" / "a4proc.inc"
    args.source, args.includes = str(PROBES / "tpproc.pas"), [str(a4proc)]
    args.out = str(work / "tpproc")
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    transcript = run(emulator, work / "tpproc" / "tpproc.com", ["."] * 100)
    removed = check_claims([
        ("a4proc's UnLink removes a short name after a long one",
         "proc gone"),
        ("a4proc's UnLink fails for a file that is not there",
         "missing false"),
        ("a4proc's UnLink takes a full name with its drive",
         "full name gone")], transcript)
    if removed:
        print(transcript)
    return failed + found + removed


def check_scan(emulator, work):
    """files.md: the spoken directory."""
    wait = ["."] * 16
    tokens = [
        *wait, *wait, "~", *wait,
        # down, up, say again, right, left, down, F8
        *press("kd"), *wait, *press("ku"), *wait, *press("bs", "ku"), *wait,
        *press("kr"), *wait, *press("kl"), *wait, *press("kd"), *wait,
        *press("f8"), *wait, "x",
        *wait, *wait, "p", *wait, "p", *wait, "x", *wait, "d", *wait, "y",
        *wait, *wait, "r", *wait, "omega.doc~", *wait, *wait, "x", *wait,
        "+kd", "-b", *wait, "+kd", "-b", *wait, "+kd", "-b", *wait, "x",
        *wait, *wait, *wait,
    ]
    assemble_gas(PROBES / "scan.s", work / "scan.com")
    transcript = run(emulator, work / "scan.com", tokens, 400_000_000)
    found = check_claims([
        ("Enter returns FFh and the name", "BACK FF alpha.txt"),
        ("down, up, space with up, left, right and F8 work",
         "beta.txt alpha.txt alpha.txt beta.txt BACK FF beta.txt"),
        ("a small-letter exclude list works, type 1 omits the extension",
         "adresář disku alpha opouštím adresář BACK 00"),
        ("no match returns FDh", "BACK FD"),
        ("p protects and unprotects", "chráněn"),
        ("p protects and unprotects", "ochrana zrušena"),
        ("d asks and deletes", "smazáno"),
        ("r renames and keeps the mask's extension",
         "soubor je přejmenován omega.txt"),
        ("a capital exclude list leaves nothing out", "adresář disku t.com"),
    ], transcript)
    if found:
        print(transcript)
    return found


def check_key_list(emulator, work):
    """keyboard.md: every code, from assembly and from Turbo Pascal."""
    tokens = ["?ready", ".", "."]
    for keys, _ in KEY_LIST:
        tokens += [keys, ".", "."] if keys[0] == "s" else press(*keys.split())
    assemble_gas(PROBES / "keys.s", work / "keys.com")
    transcript = run(emulator, work / "keys.com", tokens, 600_000_000)
    got = re.findall(r"=([0-9A-F]{2})", spoken(transcript))
    expected = [code for _, codes in KEY_LIST for code in codes.split()]
    failed = []
    if got != expected:
        print(transcript)
        failed.append(f"key list: got {' '.join(got)}, "
                      f"expected {' '.join(expected)}")

    for claim, keys, words in SYSTEM_KEYS:
        transcript = run(
            emulator, work / "keys.com",
            ["?ready", ".", ".", *keys] + ["."] * 8, 400_000_000)
        said = spoken(transcript)
        if compact(words) not in compact(said) or "=" in said:
            print(transcript)
            failed.append(claim)

    # word echo: the word is spoken when the space after it is typed
    transcript = run(emulator, work / "keys.com",
                     ["?ready", ".", ".", "w", ".", "a", ".", ".", "b", ".",
                      ".", " ", ".", ".", "q", "."], 600_000_000)
    failed += check_claims(
        [("with C836h at 2 the word is spoken", "ab =20")], transcript)

    built = build_pascal(emulator, work, "tpkeys")
    (work / "tpkeys.com").write_bytes(built)
    wait = ["."] * 5
    transcript = run(
        emulator, work / "tpkeys.com",
        ["?ready", *wait, "+ku", "+kl", "-b", *wait, "s47", *wait, "s1C",
         *wait, "s4B", *wait, "+f8", "-b", *wait, "s01", *wait, "q", *wait],
        400_000_000)
    found = check_claims(
        [("read(kbd) returns the BIOS codes",
          "=129 =133 =133 =13 =132 =199 =27")], transcript)
    if found:
        print(transcript)
    return failed + found


def check_files(emulator, work):
    assemble_gas(PROBES / "files.s", work / "files.com")
    transcript = run(emulator, work / "files.com", ["."] * 150, 200_000_000)
    failed = check_claims(FILE_CLAIMS, transcript)
    args = argparse.Namespace(
        command="tp", source=str(PROBES / "tpbdos.pas"), include=[],
        compiler=str(a4build.TPA), out=str(work / "out"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    pascal = run(emulator, work / "out" / "tpbdos.com", ["."] * 60,
                 200_000_000)
    failed += check_claims(PASCAL_FILE_CLAIMS, pascal)
    started = run_from_ccp(emulator, work / "out" / "tpbdos.com", "T one two")
    failed += check_claims(
        [("a program started from CCP.COM gets its arguments", "params 0002")],
        started)
    if failed:
        print(transcript)
        print(pascal)
        print(started)
    return failed


def check_paste(emulator, work):
    """The PAsm blocks, assembled by PAsm as a user would paste them."""
    source = work / "paste.asm"
    source.write_text("".join(
        path.read_text(encoding="utf-8") for path in (
            PROBES / "paste.asm", INCLUDE / "eureka-pasm.asm",
            INCLUDE / "fileio-pasm.asm")))
    args = argparse.Namespace(
        command="pasm", source=str(source), compiler=str(a4build.PASM),
        out=str(work / "out"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    transcript = run(emulator, work / "out" / "paste.com",
                     ["?ok"] + ["."] * 100)
    found = check_claims([
        ("the PAsm paste block speaks", "paste block ok"),
        ("the PAsm FILEIO stubs work", "ok 10"),
    ], transcript)

    assemble_gas(PROBES / "stubs.s", work / "stubs.com")
    stubs = run(emulator, work / "stubs.com", ["."] * 100)
    found += check_claims([("the fileio macro's stubs work",
                            "STUBS 0005 01 00")], stubs)
    if found:
        print(transcript)
        print(stubs)
    return found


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


def check_formats(emulator, work):
    """data-formats.md: what the built-in BASIC and music composer accept."""
    # Line links of 1 show that BASIC recalculates them.
    body = (b"\x01\x00\x0a\x00\x96 \"ahoj\"\0"
            b"\x01\x00\x14\x00\x80\0"
            b"\0\0")
    program = b"\xc2" + len(body).to_bytes(2, "little") + body
    with emulator.work_folder() as folder:
        (Path(folder) / "U.BAS").write_bytes(program.ljust(128, b"\x1a"))
        loaded = emulator.sequence(
            folder, BUDGET,
            ["kC5", ".", 'LOAD "U"~', ".", ".", "RUN~", ".", ".",
             '10 PRINT LDE(1);TIME$;DATE$~', ".", ".", 'SAVE "T"~',
             ".", ".", ".", ".", "folder"])
        saved_file = Path(folder) / "T.BAS"
        saved = saved_file.read_bytes() if saved_file.exists() else b""
    failed = check_claims(
        [("BASIC runs a program file built on a PC", "ahoj")], loaded)
    # link 0101h + line length, then PRINT and the three keywords as tokens
    line = b"\x96 \xcb(1);\xea;\xeb\0"
    wanted = ((0x0101 + 4 + len(line)).to_bytes(2, "little")
              + b"\x0a\x00" + line)
    if wanted not in saved:
        failed.append("BASIC saves its lines and tokens as described")
        print(saved.hex(" "))

    # one bar pair, one quarter note over a rest, the end
    song = bytes([0, 3, 0, 0xFF, 0, 0, 0, 0, 0, 0, 0,
                  0xFF, 0, 0, 0, 0, 0, 0, 4,
                  12, 0x80, 0, 0, 3, 3, 0, 0]) + bytes(8)
    with emulator.work_folder() as folder:
        (Path(folder) / "U.MEL").write_bytes(song.ljust(128, b"\x1a"))
        # +kr -kr is the cursor key; the answer comes only after it
        music = emulator.sequence(
            folder, BUDGET,
            ["kC6", ".", "kD4", ".", "u~", ".", ".", "+kr", "-kr"])
    accepted = check_claims(
        [("the music composer loads a file built on a PC",
          "nahrávám skladbu z disku oukej")], music)
    if failed or accepted:
        print(loaded)
        print(music)
    return failed + accepted


def check_toolchains(emulator, work):
    """The examples of devkit/toolchains/ and what the guides say was run."""
    examples = DEVKIT / "examples"
    out = work / "guides"
    failed = []

    def built(command, source):
        args = argparse.Namespace(
            command=command, source=str(source), includes=[],
            compiler=str(a4build.PASM), out=str(out / command), budget=None)
        with contextlib.redirect_stdout(io.StringIO()):
            a4build._build(emulator, args)
        return out / command / (source.stem + ".com")

    def expect(claims, transcript):
        found = check_claims(claims, transcript)
        if found:
            print(transcript)
        failed.extend(found)

    gas = a4build.build_gas(
        [examples / "gas" / "main.s", examples / "gas" / "say.s"], out / "gas")
    expect([("the gas example speaks",
             "Hello from the Eureka 1 2 3")],
           run(emulator, gas, ["."] * 20))
    expect([("the Turbo Pascal example reads a key",
             "Key code 120 ahoj")],
           run(emulator, built("tp", examples / "tp" / "hello.pas"),
               ["?Press", ".", a4build.SPEECH_PAUSE, ".", "x", ".", ".", "."]))
    expect([("the PAsm example speaks", "Hello from PAsm")],
           run(emulator, built("pasm", examples / "pasm" / "hello.asm"),
               ["."] * 20))
    expect([("RunOff catches a division by zero", "caught 2")],
           run(emulator, built("tp", PROBES / "runoff.pas"), ["."] * 20))

    assemble_gas(PROBES / "trap.s", work / "trap.com")
    said = run(emulator, work / "trap.com", ["."] * 20)
    expect([("the program reaches the undocumented instruction", "before")],
           said)
    if "after" in spoken(said):
        print(said)
        failed.append("an undocumented instruction ends the program")
    return failed


def check_examples(emulator, work):
    """The programs that devkit/conventions.md holds up as examples."""
    pause = [a4build.SPEECH_PAUSE, "."]
    wait = ["."] * 10

    def key(*names):
        return [*press(*names), *pause]

    args = argparse.Namespace(
        command="tp", source=str(DEVKIT / "examples" / "tp" / "shop.pas"),
        includes=[str(a4build.REPO / "a4lib_13" / name)
                  for name in ("ldecl.inc", "conlib.inc")],
        compiler="", out=str(work / "shop"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    # F8 ends the typed lines: that is how a braille user presses Enter
    tokens = [
        *wait, *key("f1"), "milk~", *wait, *key("f1"), "bread", *pause,
        *key("f8"), *wait, *key("ku"), *key("ku"), *key("kd"), *key("f3"),
        *key("bs", "f1"), *key("bs", "b4"),
        *key("f1"), *key("f8"), *wait,              # an empty line cancels
        *key("f1"), "egg", *pause, "\x1b", *wait,   # and so does Escape
        *key("f2"), "n", *wait, *key("f2"), "y", *wait, "\x1b", *wait, "ram",
    ]
    with emulator.work_folder() as folder:
        program = work / "shop" / "shop.com"
        (Path(folder) / "T.COM").write_bytes(program.read_bytes())
        said = emulator.sequence(folder, BUDGET, ["kD6", ".", "T~", *tokens])
        saved = Path(folder) / "SHOP.TXT"
        kept = saved.read_bytes() if saved.exists() else b""
        again = emulator.sequence(folder, BUDGET, ["kD6", ".", "T~", *wait])
    failed = check_claims([
        ("the list starts empty", "Shopping list Items: 0"),
        ("items are added, F8 ending the line", "New item? Added New item?"),
        ("the cursor keys walk the list, with a tone at its end",
         "milk !%t300/100*1 milk bread Items: 2"),
        ("space with a function key and with dot 4 give help and the place",
         "add an item shopping list"),
        ("an empty line and Escape are cancelled in the system's words",
         "New item? příkaz zrušen New item? příkaz zrušen"),
        ("deleting asks in the system's words, and no keeps the item",
         "Delete bread, ano nebo ne? ne příkaz zrušen"),
        ("yes deletes", "ano nebo ne? ano Deleted"),
        ("Escape leaves, and the system says goodbye", "Deleted ahoj"),
    ], said)
    if not kept.startswith(b"milk\r\n") or b"bread" in kept.split(b"\x1a")[0]:
        failed.append("the list is saved after each change")
    failed += check_claims(
        [("the saved list is read back", "Items: 1")], again)
    if failed:
        print(said, again, kept, sep="\n")

    def items(count):
        return b"".join(b"item %d\r\n" % n for n in range(count))

    for listed, claim, words in [
        (items(50), "a list of exactly 50 items is loaded", "Items: 50"),
        (items(51), "a longer list is refused", "too long, nothing was changed"),
        (b"x" * 40 + b"\r\n", "a line of exactly 40 characters is loaded",
         "Items: 1"),
        (b"milk\r\n" + b"x" * 41 + b"\r\n", "a longer line is refused",
         "A line is too long, nothing was changed"),
    ]:
        with emulator.work_folder() as folder:
            program = work / "shop" / "shop.com"
            (Path(folder) / "T.COM").write_bytes(program.read_bytes())
            (Path(folder) / "SHOP.TXT").write_bytes(listed)
            loaded = emulator.sequence(
                folder, BUDGET, ["kD6", ".", "T~", *wait, "\x1b", *wait])
            after = (Path(folder) / "SHOP.TXT").read_bytes()
        broken = check_claims([(claim, words)], loaded)
        if after != listed:
            broken.append(claim + ": the file is left as it was")
        if broken:
            print(loaded)
        failed += broken

    radky = a4build.build_gas([DEVKIT / "examples" / "gas" / "radky.s"],
                              work / "radky")
    with emulator.work_folder() as folder:
        (Path(folder) / "T.COM").write_bytes(radky.read_bytes())
        (Path(folder) / "MIX.TXT").write_bytes(b"a\rb\r\nc\nd\x1a\r\n")
        counted = emulator.sequence(folder, BUDGET, [
            "kD6", ".", "T~", "?soubor", a4build.SPEECH_PAUSE,
            "mix.txt~", *wait])
    args = argparse.Namespace(
        command="pasm", source=str(DEVKIT / "examples" / "pasm" / "keycode.asm"),
        compiler=str(a4build.PASM), out=str(work / "keycode"), budget=None)
    with contextlib.redirect_stdout(io.StringIO()):
        a4build._build(emulator, args)
    with emulator.work_folder() as folder:
        program = work / "keycode" / "keycode.com"
        (Path(folder) / "T.COM").write_bytes(program.read_bytes())
        keyed = emulator.sequence(folder, BUDGET, [
            "kD6", ".", "T~", "?Key codes", a4build.SPEECH_PAUSE, "a", *pause,
            *key("f1"), *key("ku"), "\x1b", *wait])
    more = check_claims(
        [("radky counts CR, CR LF, LF and an unfinished line", "řádků: 4 ahoj")],
        counted) + check_claims(
        [("keycode says the codes of a letter, F1 and up",
          "code 97 code 192 code 129 ahoj")], keyed)
    if more:
        print(counted, keyed, sep="\n")
    failed += more

    menu = a4build.build_gas(
        [DEVKIT / "examples" / "gas" / "menu.s"], work / "menu")
    said = run(emulator, menu, [
        *wait, *key("kd"), *key("kd"), *key("kd"), *key("ku"), *key("f8"),
        "n", *wait, *key("f8"), "y", *wait,
        *key("bs", "b4"), "\x1b", *wait])
    found = check_claims([(
        "the menu moves, stops at its end, asks, and leaves",
        "Drinks menu Coffee Water !%t300/100*1 Water Coffee "
        "Order this drink, ano nebo ne? ne příkaz zrušen Coffee "
        "Order this drink, ano nebo ne? ano Ordered Coffee Drinks menu ahoj")],
        said)
    if found:
        print(said)
    return failed + found


# (name, last instructions, does the system say goodbye)
LEAVE_GAS = [
    ("BDOS 0 with A nonzero", "ld a,1\n ld c,0\n call BDOS", True),
    ("JP 0 with A = 0", "xor a\n jp 0", True),
    ("JP 0 with A nonzero", "ld a,1\n jp 0", False),
    ("RET with A = 0", "xor a\n ret", True),
    ("RET with A nonzero", "ld a,1\n ret", False),
    ("RST 0 with A = 0", "xor a\n rst 0", True),
    ("exit application with A = 0", "xor a\n jp 0xCFD6", True),
    ("exit application with A nonzero", "ld a,1\n jp 0xCFD6", False),
]
LEAVE_TP = [
    ("bdos(0)", "bdos(0)", True),
    ("bios(0)", "bios(0)", True),
    ("halt", "halt", False),
    ("the final end", "", False),
    ("a runtime error", "i := 0; i := 1 div i", False),
]


def check_leaving(emulator, work):
    """Which ways of ending a program make the system say goodbye."""
    failed = []

    def judge(name, program, greets):
        said = run(emulator, program, ["?marker", ".", ".", "."])
        words = spoken(said)
        after = words[words.find("marker"):]
        if "marker" not in words or ("ahoj" in after) != greets:
            print(said)
            failed.append(f"leaving by {name}")

    for number, (name, code, greets) in enumerate(LEAVE_GAS):
        source = work / f"l{number}.s"
        source.write_text(
            f' .include "eureka.inc"\n .include "say.inc"\n say "marker"\n'
            f' call newline\n {code}\n .include "sayfn.inc"\n',
            encoding="ascii")
        program = work / f"l{number}.com"
        assemble_gas(source, program)
        judge(name, program, greets)

    for number, (name, code, greets) in enumerate(LEAVE_TP):
        source = work / f"p{number}.pas"
        source.write_bytes(
            f"program p;\r\nvar i: integer;\r\nbegin\r\n"
            f"writeln('marker');\r\n{code}\r\nend.\r\n".encode("ascii"))
        args = argparse.Namespace(
            command="tp", source=str(source), includes=[], compiler="",
            out=str(work / f"p{number}"), budget=None)
        with contextlib.redirect_stdout(io.StringIO()):
            a4build._build(emulator, args)
        judge(name, work / f"p{number}" / f"p{number}.com", greets)
    return failed


def main():
    argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter).parse_args()
    try:
        if not shutil.which(a4build.BINUTILS + "as"):
            raise a4build.NotVerified(f"{a4build.BINUTILS}as is not installed")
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
            print("running the file probes", flush=True)
            failed += check_files(emulator, work)
            print("running the mapping probes", flush=True)
            failed += check_mapping(emulator, work)
            print("running the FILEIO probes", flush=True)
            failed += check_fileio(emulator, work)
            print("running the spoken directory probe", flush=True)
            failed += check_scan(emulator, work)
            print("running the key list probes", flush=True)
            failed += check_key_list(emulator, work)
            print("running the control probes", flush=True)
            failed += check_controls(emulator, work)
            print("running the data format probes", flush=True)
            failed += check_formats(emulator, work)
            print("running the toolchain guide examples", flush=True)
            failed += check_toolchains(emulator, work)
            print("running the larger examples", flush=True)
            failed += check_examples(emulator, work)
            print("ending programs in every way", flush=True)
            failed += check_leaving(emulator, work)
            print("coding and decoding with PASSWRD", flush=True)
            failed += check_password(emulator, work)
            print("deleting files in the A4 demo", flush=True)
            failed += check_disk_functions(emulator, work)
            print("PAsm's inline output", flush=True)
            failed += check_inline(emulator, work)
            print("conlib's questions and messages", flush=True)
            failed += check_conlib(emulator, work)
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
