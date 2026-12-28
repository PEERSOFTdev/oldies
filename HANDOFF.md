# Handoff: Eureka A4 development kit

## Goal

A kit that lets agents and newcomers write and change Eureka A4 programs and
data files with Turbo Pascal 3, PAsm or GNU binutils, and check them in
[EurekaA4Emulator](https://github.com/lpintes/EurekaA4Emulator).

## Steps and state

Open work is tracked in beads (`bd list`).

1. Skeleton and Kamenický converter: done.
2. Prove the headless build loop for all three toolchains: done, see
   "Headless build loop".
3. Fix PAsm: done, version 1.26, see "PAsm 1.26"; 1.27 followed.
4. API reference and constants: done, in three parts:
   - 4a BIOS and devices, speech, keyboard: done, see "Reference checks".
   - 4b memory, system calls, BDOS and files: done, see "Reference checks".
   - 4c data formats: done, `reference/data-formats.md`. Left unchecked: text
     documents, `.TEL`, `.DIA`, `.DEF`/`.DAT`, saved screens, the Advanced
     model, and `.MEL` note names and lengths (the composer's cursor plays
     notes without naming them). The stave boundary, 23/24, comes from
     `source/sm.pas`.
5. Guides, in three parts:
   - 5a the toolchain guides in `devkit/toolchains/`, with one example each:
     done.
   - 5b `examples/tp/shop.pas`, `examples/gas/menu.s` and `conventions.md`:
     done.
   - 5c getting started (`devkit/README.md`), full `AGENTS.md`, root
     `README.md` pointer, `THIRD-PARTY.md`: done. The maintainer's `mzt` is
     mentioned in `gnu-as.md` as an optional disassembler, tried on
     `passwrd.com`. Their `cpm_img` is left out: it is a Total Commander
     plugin, no Eureka disk definition was found in it, and it was not tried
     with Eureka disks.
   - The probe build command of `devkit/README.md` works from a clean copy of
     the emulator's tracked files. Not tried: a second machine, the msys2
     route, and Windows without WSL.
   The same `UnLink` fault in `a4lib_13/a4proc.inc` was fixed at the
   maintainer's request (`tpproc.pas`); no tracked program includes it but
   the demonstration `a4.pas`, of which no `.com` is tracked. Both libraries'
   `UnLink` also check that the file exists, because FILEIO's delete reports
   success and leaves `errno` 0 for a missing one (protected files and
   wildcards already give FFh).
6. Trial run with a fresh agent: done on 2026-12-27, on a throwaway clone.
   It completed a change to `passwrd.pas` and two new programs (GNU as and
   PAsm). The maintainer kept all three: the question before overwriting is in
   `source/passwrd.pas` (which now needs `ldecl.inc` and `conlib.inc`), and
   the two programs are kit examples, `radky.s` and `keycode.asm`. All three
   were then run in the emulator. Fixed after the trial:
   `shop.pas` took Escape as an item; `a4build.py run` could not press keys,
   pass files or a command line (`devkit/testing.md`); gaps in the reference.

**PAsm 1.27 (2026-12-27) assembles 8000h.** Up to 1.26 the `.COM` stayed empty
for that value in any spelling. Turbo Pascal 3 stops on two conversions at
-32768 (checked with test programs): `trunc(-32768.0)` at the end of
`getexpr`, and integer to real, which `i2r` and the plain number path did.
The first also stopped fractional results such as `$FFFF/2`; a result is now
cut to its integer part before it is wrapped. The audit passes (752 valid
forms), and the sources of the collection that assembled before give the same
bytes. `/I` output, compared through `a4lib_13/ccpcs.com` for the collection's
ten other `.asm` files and `psinit.asm`, is identical to 1.26, and a test file
with 8000h and a Pascal variable gives the expected `InLine`.

**PAsm 1.28 (2026-12-27) reads `!`.** `list.txt` describes it as negating the
following operand, but `getexpr` treated it as an operator between two values
and then did not list it among those, so it was refused everywhere. It is now a
prefix on one operand and gives all 16 bits turned over, unsigned: `!0` is
`$FFFF`. PAsm's range rules apply to what follows, so `!0+1` is refused like
`$FFFF+1`, and `LD A,!$FF` (FF00h) does not fit a byte.

**PAsm 1.29 (2026-12-27): three older faults from the branch review.**

- `EX AF,AF'` hung PAsm, as `list.txt` said, and so did any unclosed
  apostrophe. The standard spelling is now accepted there and only there;
  elsewhere an odd apostrophe is an error.
- `JR` took its operand for a distance when the last number read in it was a
  literal, so `JR $` could fail after any line with a number. Now `$` or a
  label makes it an address.
- An instruction without operands ignored what followed it (`RET !Z` gave
  `RET`); that is now an error.

Writing it met a Turbo Pascal trap: `or` evaluates both sides, so
`(i=7) or (copy(s,i-7,1)=':')` stops with error 17 (string index).

A second review, before anything was pushed, found that with `/I` the new `JR`
rule let a mistyped label become a jump of distance 0, that a missing comma
could still hang on apostrophes, and that extra operands were still ignored.
All fixed in the same version.

**PAsm's limits (measured 2026-12-28).** In the 1.29 layout the compiler was
nearly full: error 99 (compiler overflow) comes from its room for names, where
one more global variable fitted and two did not. The messages and variable
names in 1.29 are short for that reason.

`tpa.com` keeps the main file in memory and reads includes from disk, so a
smaller main file leaves more room. With `twooperandinst`, `oneoperandinst` and `nooperandinst` moved
from `pasm.pas` to an include, the main file shrinks from 16.4 to 4.8 KB, room
for names grows from 1 extra variable to 391, and the `.com` is byte for byte
the shipped one. Done that way in `source/pasm/asminst.inc`, as the first step
of PAsm 1.30. The maintainer had suggested moving procedures or splitting
includes.

1.30 is that split, the fixes of 6.8 and the packed label table below. Opcodes computed from register
numbers, which the maintainer raised as a saving, are not part of it and were
not measured.

Two other limits, also measured:

- About 730 more simple statements compile (to a 41600-byte `.com`); beyond
  that comes error 98 (memory overflow). Measured before the length check
  below was added; `pasm.com` 1.30 is now 33280 bytes.
- The tightest one is label capacity, as labels live in what memory is left:
  `pasm.com` 1.29 (32768 bytes) takes 362 labels when started directly, whatever
  their length. 1.30 packs the table (length byte, name, two bytes of value,
  instead of 23 bytes each) and takes 878 names of 6 characters, 526 of 12 on
  average (4 to 20), 343 of 20. The values read back right up to the last label.
  From the command processor (`/I`) was not measured.

An earlier note here said PAsm is close to the `.com` size limit. The maintainer
had said that of the Eureka program (`eureka.com`, 35712 bytes), not of PAsm.
Their ways around that limit, should PAsm ever need them: messages in a file
loaded into memory, further `.com` files that load the main one back, and
overlays made of chains of procedures (Eur does this).

After step 5, at the maintainer's request: the examples and conventions follow
the way of leaving (`ahoj` only after an expected end) and use the system's own
routines (yes or no, cancel, line editor). `shop.pas` therefore builds with
`a4lib_13/ldecl.inc` and `conlib.inc`, whose calls go to the Standard model's
address C142h. The other `conlib` routines the conventions name were tried
before making the kit public (`devkit/probes/tpcon.pas`): `Con_Ctl_Wait`,
`Con_Ctl_Fn` and `Con_Ctl_GetUKey` work. `ReadNumber` returned a leftover
number for an empty line, because TP3's `Val` reports no error for an empty
string and sets nothing, and Escape could not leave it. It now asks again, and
the new `AskNumber` returns false for both. `a4proc.inc` has the empty-line fix
only. The own versions in `ed.pas` and `okiprn.pas` had the same fault and got
the same fix; in `wfphigh.pas` an empty line cancels, and now returns the value
it was handed. All three built byte for byte to the shipped programs before the
change. Their edited functions were run cut out of the sources; the programs
themselves were not driven to those questions.

TPA does not find a main source whose name has 8 characters: it echoes the
whole name and says "Nelze najít" (7 work, includes may have 8). Why is not
known; `a4build.py tp` refuses such names. Whether the original `TP.COM`
behaves the same was not tried.

PAsm 1.29, the library fixes and the kit are pushed to `origin` (`0ef948a`),
and CI passed there. CI has no ROM, so it skips the emulator checks.

The build tool was checked with an accented scratch folder (`Tomáš-řž`), which
the probe opens. A name outside the Windows code page was not tried.

**PASSWRD 1.3 (2026-12-27)** codes every byte it reads. Up to 1.2 it skipped
trailing zeros of the last block, including bytes its own coding had turned
into zero, so those did not come back. A file coded by an older version that
ended in zeros must be decoded with that version (the maintainer's choice);
text files code to the same bytes as before. `check_password` in
`check_reference.py` checks the round trip.

It also checks the count `blockwrite` returns: writing a protected file gives
no `IOResult` error, only 0 records written. A read-only file of the host is no
test for this, as the Eureka does not see the attribute.

**A4LIB after the second review (2026-12-27).** The disk functions of
`a4proc.inc` shifted the name list by bytes instead of names after a delete,
and FIOLIB's `EOF` field never changed because `Read` and `Close` took the file
variable by value. Both fixed; `check_disk_functions` and the `tpfio` probe
cover them.

## Decisions

- Developer documentation and code comments are English; existing Czech files
  stay Czech.
- New programs and data follow the existing directory structure. Teaching
  examples are the exception and live in `devkit/examples/`.
- PAsm: fix wrong opcodes, leave `EX AF,AF'` as it is.  Changed on 2026-12-27:
  1.29 accepts it, since writing it hung the assembler.
- PAsm gets no file name argument. The maintainer wants it only if it helps
  development, and it would not: the prompt can be driven, and an argument
  would need a command processor loaded first.
- Spoken messages of new programs use the language the developer chooses.

## Known facts

### Text files (proven by `devkit/tests/test_kam.py` and a survey of the tree)

- Line ends are CRLF in some files and CR alone in others.
- Bytes after the first Ctrl-Z are not always padding; several files carry old
  record contents there. The converter keeps them unless the text changes.
- Byte 18h inside lines of documents is the soft line break of the Eureka
  editor, and Ctrl-Z is the usual CP/M end mark for record-sized files
  (confirmed by the maintainer).
- The Eureka has no problem with CRLF (maintainer), so new files use CRLF.
- The character table matches `src/text_codec.cpp` of the emulator, including
  no-break space at FFh.

### Headless build loop (in the emulator, 2026-12-26)

`devkit/tools/a4build.py` does this for Turbo Pascal and PAsm and runs a built
program (`tp`, `pasm`, `run`); it needs `A4ROM` and `EA4_EMULATOR`. All three
commands were tried in the emulator, success and failure. `run-tests` covers
only its verdicts, with no ROM. `gas` was added in step 5 and needs no ROM;
`test_gas.py` covers it.

The underlying recipe. Common form: `diag_probe.exe ROM FOLDER seq BUDGET TOKEN...`, started from WSL.

- `FOLDER` must be a Windows path on a Windows drive (a directory in the
  Windows temp works). A WSL folder fails to mount.
- `kD6 . NAME~` runs a program from the folder.
- Files written by a program reach the folder only after the diskette is
  swapped out: end the sequence with `ram`. `BUDGET` was 8000000, and
  60000000 for PAsm, which needs about 19 emulated seconds to show its prompt.
- `?text` waits for speech, `@text` for the console and also prints the
  console collected so far.
- The probe exits 0 even when a wait fails; the only sign is
  `[NEDOCKAL SA]` or `[nezastavil sa na vstupe]` in its output. A runner must
  pass only on the expected success text, never on the exit code or on a
  `.COM` existing.

gas, assembled and linked as in the emulator's `tools/dumprom/build.sh`
(`as -march=z180`, `ld -Ttext=0x100`, `objcopy -O binary`): the COM ran, and
its BDOS function 9 output was spoken.

Turbo Pascal, with `a4lib_13/tpa.com` as `TPA.COM` and `turbo.msg`. It calls
itself "TPascal Advanced" because of the maintainer's patches; it is not tied
to the Advanced Eureka model:

- Tokens: `kD6 . TPA~ . SOURCE~ '?řádek' . ram`, without the `.PAS`
  extension.
  A failed compile reports `v řádce`, not `řádek`. The wait then ends before
  the budget does (about 208 million instructions of 600 million in one run).
- Success prints `5 řádek přeloženo.` (the number of lines); the COM ran.
- Failure prints `Chyba 41 v řádce 2: ...` and still leaves a `.COM` behind,
  so the message must be checked, not the file.

PAsm, with `comprog/pasm/pasm.com`:

- Tokens:
  `kD6 . PASM~ ?filename . . spin:10000000 . SOURCE~ '?assembly complete' . ram`.
  The `spin:` lets the spoken prompt finish; without it the first letter is
  lost (6.6). A runner must still check that the console echoes the exact
  source name. Source extension `.ASM`.
- Success prints `assembly complete`; the COM ran.
- Failure prints `Error:  unknown instruction in line     2 column     1` and
  leaves a `.COM` of zero bytes.
- `PASM PHI` typed at the ROM's program-name question did not load anything.
- From `a4lib_13/ccpcs.com` a command line works, for switches only:
  `PASM /?` printed the usage, `PASM /O` went on to ask for the file name, and
  `PASM PHI` printed the usage and assembled nothing.

### PAsm 1.26 (2026-12-26)

`devkit/tools/pasm_audit.py` compares PAsm with GNU as: 780 valid forms, 83
invalid ones and a program with labels. 1.30 passes all of them (exit 0) and
builds the collection's `.asm` files to the same `.com` bytes as 1.29. The
`/I` output of the eleven `.asm` files compared (`source/`,
`source/ps/psinit.asm`, and `bios`, `pdemo` and `tb` in `comprog/pasm/`) is the
same as 1.29's, as was 1.29's against 1.28. Each earlier version passed the
forms the audit then had. The comparison, the audit and `check_reference.py`
together took 69 minutes on 2026-12-28. 1.25
produced wrong bytes without a message, refused many real instructions and
accepted impossible ones; `whatsnew.txt` tells users what changed. Run the audit after any change of PAsm.

One defect the form table could not show, found by looking at why
`delete.asm` failed: 1.25 dropped a final `B` even from text that was not
binary (`$1B` gave 1, `FCB` was looked up as `FC`) and cut binary numbers to
12 digits, all without a message.

Also fixed in 1.26, found while writing the reference: character constants
were capitalised (`LD A,'x'` gave 88), also a single character in `DB` and
`DW`.

Also checked:

- All eleven tracked `.asm` files. Those 1.25 built give the same bytes,
  except `HALT` in `pdemo.asm` and `LD (nn),BC` in `wait.asm`. `delete.asm`
  now builds (its program was not run). `scanpage.asm` and `psinit.asm` are
  for `/I` and name Pascal variables, so a `.com` build fails by design.
- `/I` inline output (not covered by the audit) was compared through
  `a4lib_13/ccpcs.com`: `psinit.asm` gives identical output; elsewhere, apart
  from corrected bytes, only the prefix of `LD A,(IX+d)` moved to a line of its
  own.
- Nothing was tried on a real Eureka.

Behaviour to know:

- `I` and `R` are register names in `LD` only; elsewhere they are symbols.
- Bytes are -128 to 255. PAsm computes in 16 bits, so `$FF80` to `$FFFF` pass
  as negative bytes.
- `RST` takes the target as written; 10, 18, 20, 28, 30 and 38 without `H`
  keep the old hexadecimal reading.
- `EX AF,AF` was written without the apostrophe up to 1.28.

The shipped `wait.com` is an older build, not made from `source/wait.asm`, and
was left alone.

For the gas guide: with `-march=z180`, `ld a,ixh` is not refused. `ixh` is
taken for a symbol and only the linker reports it.

### Reference checks (2026-12-26, step 4a)

`devkit/tools/check_reference.py` runs `devkit/probes/` in the emulator and
backs every "Checked" mark in `devkit/reference/`. The ROM is a Standard model
with Czech speech (CBAR D0h). It takes about a minute and needs the ROM, so CI
does not run it.

Where the ROM differs from the manual, or the manual does not say:

- Function key strings end with 0 and the table with 80h, not with top bits.
  An empty or missing entry types nothing instead of the default code.
- With `QHELP_PTR` at 0, space with a function key says "unused" and the
  program gets no code.
- `C62Ah` disables screen browsing when nonzero.
- The yes-or-no control says only the question suffix.
- "Run Disk Program" sets up the function key table itself: F6 08h, F7 07h,
  F8 0Dh, shift F6 19h, shift F7 14h, the rest empty (`fkdef.s`). The page
  first said the tables were inherited and advised zeroing them without saying
  that this takes Enter from braille users. F1 gives the bytes at 0000h when
  it is the first function key read; why is not known.

Turbo Pascal's `bios` numbers count from warm boot, one less than the table
entry (maintainer's correction of the first draft, then checked with
`devkit/probes/tpbios.pas`). The reference gives both numbers; keep doing so.

Found in step 4b (same ROM, `files.s` and `tpbdos.pas`):

- A program from disk starts with SP at C000h and 0 on top, so `RET` ends it,
  although the manual calls SP undefined.
- A program started by "Run Disk Program" gets no parameters; from `CCP.COM`,
  or from a program that fills 0080h and calls `execute`, it does. `T.COM one
  two` at the menu starts the program with none, and `T one two` there is taken
  as a file name and not found.
- Turbo Pascal's `port[]` reaches the internal registers, against the note in
  the emulator's `hardware-map.md`. Setting CBR = BBR maps the telephone
  directory area at D000h (same byte as through the jump table).
- A4LIB `SetSpeed` writes timer 1's reload (ports 16h, 17h), which the manual
  says never to reprogram. The maintainer confirms it sets the braille
  keyboard speed (default 4096, see the comment in `conlib.inc`). Not checked
  in the emulator.
- Sequential read returns 1 at the end of a file; the manual's table says FFh.
- BDOS 2, 6 and 9 keep accented letters; the manual says bit 7 is cleared.
- FILEIO says "soubor nelze najít" when an open fails, and knows file sizes
  only to 128 bytes.
- Not produced: disk faults, the date (the emulator returns zeros).

FILEIO, keyboard and the rest of BDOS, after the maintainer's review of the
pages (2026-12-26; `fileio.s`, `scan.s`, `more.s`, `keys.s`, `tpfio.pas`,
`tpkeys.pas`):

- The ROM's FILEIO table (at 1C012h, 28 entries) has function 27, `checkfn`,
  which the manual's library does not number. 25 and 26 are a bare `RET`.
  There is no entry for `get_errno`, `set_errno`, `system` or `expand`, and no
  code for them on the developer disk; an earlier note here said only that
  they had no number.
- Against the manual: `setfcb` takes the buffer in IX; a scan with no match
  returns FDh; the stream's append mode can never match (the code compares A
  after overwriting it) and returns 2.
- The disk buffer is not at 0080h when a program starts from the menu.
- F9, F10, F11 and the space chords for them never reach a program; F12 gives
  CBh. Enter on the braille keyboard is F8 with the default table, or space
  with dots 4, 5, 6, then `m`.
- Function 4 returns success for a missing file.
- A waiting key is lost if the program speaks before reading it.
- `a4lib_13/fiolib.inc` had faults in `UnLink`, `CheckFn` and `LSeek`, and,
  found while fixing those, in `FSize` and in `LSeek` above 32767. All were
  reproduced and then fixed at the maintainer's request; `tpfio.pas` checks
  them. No tracked program includes the library, so nothing was rebuilt.

The preferred way to call FILEIO from assembly is one stub per function used
(maintainer's decision): the `fileio` macro in `eureka.inc`, and
`include/fileio-pasm.asm`. PAsm ignores letter case, so its stubs are `f_open`
and so on, not `fio_open`.

For probe writers: a probe that seems to hang with the same instruction count
each time has run out of `.` waits while the machine was busy with the disk
without speaking. Give disk work hundreds of them. Chords built with several
`+` tokens are accepted part-way when they include the space bar.

For probe writers: injected raw key codes (`kXX`) do not behave like key
presses; use the membrane tokens (`+f1`, `-b`).

## Open questions

- 6.1 Can `tpa.com` and `pasm.com` be driven headlessly? Yes, answered; see
  "Headless build loop".
- 6.2 Does `source/pasm/pasm.pas` rebuild to the shipped `pasm.com`?
  Answered: yes, byte for byte (1.25 as it was, 29952 bytes), compiled in the
  emulator with
  `a4lib_13/tpa.com`:
  `a4build.py tp source/pasm/pasm.pas source/pasm/asmproc.inc
  source/pasm/asminst.inc --out DIR`.
- 6.3 Does the HD64180 trap the undocumented Z80 opcodes that PAsm accepts?
  Answered: yes. The emulator's `hardware-map.md` reports it confirmed on a
  real machine (`ED 77` ends the program as if it had exited). For the PAsm
  guide in step 5; not repeated here with PAsm's own instructions.
- 6.4 Do `RunOff` and `GenError` in A4LIB depend on one compiler build?
  Answered: it does not matter. `GenError` calls fixed addresses in the
  runtime, but to the maintainer's knowledge there is no other version of the
  compiler: `TPA.COM` is the `TP*.COM` of the Technical Manual, patched
  (`source/tpa.diff`).
- 6.5 What does byte 18h in text files mean? Answered: a soft line break.
- 6.6 Why was the first character typed at PAsm's file name prompt lost?
  Answered: it was typed while the prompt was still being spoken. The probe's
  `.` waits for the console only. The emulator's `HANDOFF.md` records the same
  for a `y` sent during speech. PAsm itself reads the name with BDOS function
  10 and takes it complete. Not checked on real hardware.
- 6.7 Why did calls to the system jump table reset or hang the machine?
  Answered: the manual (ch. 11) requires the stack between C000h and CFFFh on
  the Standard model. With SP at CFA0h the probe's calls work.
- 6.8 Did PAsm drop text without a message? Answered: yes, fixed in 1.30.
  - `DB 1 23` gave 1 and 3, and `DB 'a''b'` or `LD A,'a'5` gave 61h. A `DB` or
    `DW` item is now followed by a comma or nothing, and a constant holds one
    character (four apostrophes are one quote).
  - A character stuck to an instruction name was lost: `JR-5` jumped forward,
    ` .DB 1` was skipped.
  - With `/I`, a `DW` item after a Pascal name repeated the name, `DB` of a name
    put out 0, and `DW` of a name moved the address by the name's length.
    `check_inline` in `check_reference.py` covers these.
  - Names, numbers and `/I` expressions were cut at 20 characters: two labels
    differing after that were one, and the duplicate check missed even equal
    ones (1.29 too). Longer ones are an error now.
