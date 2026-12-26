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
3. Fix PAsm: done, version 1.26, see "PAsm 1.26".
4. API reference and constants, split in three:
   - 4a BIOS and devices, speech, keyboard: done, see "Reference checks".
   - 4b memory, system calls, BDOS and files: next.
   - 4c data formats.
5. Guides, examples, conventions, full `AGENTS.md`. Also `THIRD-PARTY.md`
   for the kit.
6. Trial run with a fresh agent.

PAsm 1.26 and the kit up to step 4a are committed, not pushed. The maintainer
asks for commits.

## Decisions

- Developer documentation and code comments are English; existing Czech files
  stay Czech.
- New programs and data follow the existing directory structure. Teaching
  examples are the exception and live in `devkit/examples/`.
- PAsm: fix wrong opcodes, leave `EX AF,AF'` as it is.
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
only its verdicts, with no ROM. gas is not in it yet.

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

`devkit/tools/pasm_audit.py` compares PAsm with GNU as: 741 valid forms, 45
invalid ones and a program with labels. 1.26 passes all of it (exit 0). It
takes about 8 minutes. 1.25
produced wrong bytes without a message, refused many real instructions and
accepted impossible ones; `whatsnew.txt` and `list.txt` tell users what
changed. Run the audit after any change of PAsm.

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
- `EX AF,AF` is still written without the apostrophe.

The shipped `wait.com` is an older build, not made from `source/wait.asm`, and
was left alone.

For the gas guide: with `-march=z180`, `ld a,ixh` is not refused. `ixh` is
taken for a symbol and only the linker reports it.

### Reference checks (2026-12-26, step 4a)

`devkit/tools/check_reference.py` runs `devkit/probes/` in the emulator and
backs every "Checked" mark in `devkit/reference/`. The ROM is a Standard model
with Czech speech (CBAR D0h). It takes a few minutes and needs the ROM, so CI
does not run it.

Where the ROM differs from the manual, or the manual does not say:

- Function key strings end with 0 and the table with 80h, not with top bits.
  An empty or missing entry types nothing instead of the default code.
- With `QHELP_PTR` at 0, space with a function key says "unused" and the
  program gets no code.
- `C62Ah` disables screen browsing when nonzero.
- The yes-or-no control says only the question suffix.
- A started program inherits function key tables; F1 typed three stray bytes.

Turbo Pascal's `bios` numbers count from warm boot, one less than the table
entry (maintainer's correction of the first draft, then checked with
`devkit/probes/tpbios.pas`). The reference gives both numbers; keep doing so.

For probe writers: injected raw key codes (`kXX`) do not behave like key
presses; use the membrane tokens (`+f1`, `-b`).

## Open questions

- 6.1 Can `tpa.com` and `pasm.com` be driven headlessly? Yes, answered; see
  "Headless build loop".
- 6.2 Does `source/pasm/pasm.pas` rebuild to the shipped `pasm.com`?
  Answered: yes, byte for byte (29952 bytes), compiled in the emulator with
  `a4lib_13/tpa.com`:
  `a4build.py tp source/pasm/pasm.pas source/pasm/asmproc.inc --out DIR`.
- 6.3 Does the HD64180 trap the undocumented Z80 opcodes that PAsm accepts?
- 6.4 Do `RunOff` and `GenError` in A4LIB depend on one compiler build?
- 6.5 What does byte 18h in text files mean? Answered: a soft line break.
- 6.6 Why was the first character typed at PAsm's file name prompt lost?
  Answered: it was typed while the prompt was still being spoken. The probe's
  `.` waits for the console only. The emulator's `HANDOFF.md` records the same
  for a `y` sent during speech. PAsm itself reads the name with BDOS function
  10 and takes it complete. Not checked on real hardware.
- 6.7 Why did calls to the system jump table reset or hang the machine?
  Answered: the manual (ch. 11) requires the stack between C000h and CFFFh on
  the Standard model. With SP at CFA0h the probe's calls work.
