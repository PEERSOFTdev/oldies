# Files

Source: manual ch. 6 to 8, `a4lib_13/fiolib.inc`, and the ROM itself. Checks
are on a Standard model in the emulator. "From the ROM" means read in the
ROM's code and not exercised.

## How the disk stores files

- Names are 8 characters and a 3 character extension. Write them in capitals.
  Do not use `? * = \ / . , : ; < > + | [ ]` in a name.
- A disk holds 800K in 2K blocks, 4 of the 400 blocks being the directory, with
  256 directory entries. A file of any size takes whole blocks, and a new
  entry for every 16K.
- The length of a file is kept **in records of 128 bytes, not in bytes**
  (checked).
- A text file marks its end with Ctrl-Z (1Ah) inside the last record, and fills
  the rest with it. Stop reading at the first Ctrl-Z. A binary file that needs
  its exact length must store it itself.
- Line ends: CR, optionally followed by LF.
- Files have a user number from 0 to 31. The built-in programs see only user 0,
  so leave it alone.

## Which way to choose

- **Turbo Pascal**: the normal file procedures work (checked: text file
  written, read back and erased; `{$I-}` and `IOResult` catch a missing file).
  `a4lib_13/fiolib.inc` wraps FILEIO when you need more, see below.
- **Assembly**: use FILEIO. It reads and writes any number of bytes.
- **BDOS** when a program must also run on an ordinary CP/M computer.

## Calling FILEIO from assembly: use stubs

**This is the preferred way.** Write one small routine for each function you
use, and call it like any other: load the registers, then `CALL`. The manual
does the same with a library macro. Checked in both assemblers.

GNU as, with `eureka.inc`: name the functions once, at a place execution
cannot run into, such as after the last routine.

```
    .include "eureka.inc"

    call fio_INIT
    ld   de,name
    ld   a,O_RDONLY
    call fio_OPEN
    ...

    fileio  INIT, OPEN, READ, CLOSE

name: .asciz "DATA.TXT"
```

The names are those of the `FIO_` constants, in capitals. Use the macro once;
it takes up to 24 functions.

PAsm: paste `devkit/include/fileio-pasm.asm` at the end of your program and
delete the stubs you do not use, keeping `f_enter`. The calls are `f_init`,
`f_open` and so on. They start with `f_` because PAsm ignores letter case, so
`fio_open` would clash with the constant `FIO_OPEN`.

A stub costs 5 bytes per function, plus 4 bytes once, and each call is then 3
bytes instead of 7. Functions you do not name cost nothing.

## What a stub does

FILEIO is a set of file functions in the ROM, in the manner of Unix, called at
0008h. You load the arguments in the registers listed for the function and call
its stub. The stub does this; write it out yourself only for a single call:

```
    ex  af,af'          ; PAsm: EX AF,AF
    ld  a,number        ; which function
    exx
    call 0008h
```

Do not touch the registers between loading the arguments and these four
instructions. Results come back in the normal registers. The include files
name the numbers `FIO_OPEN` and so on. Names and masks are strings ending
with 0.

**Call function 0 (initialise) once, before anything else.** It clears
FILEIO's variables, including the error code (checked). From the ROM: it
forgets open files without closing them, and it sets the BDOS error mode to
FFh, so disk errors return instead of ending your program.

## Errors

A is FFh (-1) on an error, and the byte at **CAA5h** (Standard model,
`SV_ERRNO`) usually holds the reason.

The manual names `get_errno` and `set_errno`. **The ROM has no function for
either**, and the developer disk has no code for them, so read and write the
byte yourself; `fiolib.inc` declares it as `ERRNO`. The address on the
Advanced model is not known here.

Set the byte to 0 before a call if you want to tell an old error from a new
one: protecting a file that does not exist fails without setting it
(checked).

Codes: 16 bad sector, 17 disk read only, 18 file read only (checked), 28 write
protected, 29 no disk, 30 low battery, 32 not found (checked), 33 bad file
number (checked), 34 access denied (checked), 35 exists (checked), 36 bad
argument, 37 too many open files (checked). The full list is in `fiolib.inc`.

A disk or file error is often also **spoken** by the system, for example
"soubor nelze najít" when opening a file that does not exist (checked). Test
with function 2 first if your program should stay quiet.

## Files by name

- 2, does it exist: DE = name. A = 1 if it does, otherwise 0. Silent.
- 3, rename: DE = old name, HL = new name. A = 0.
- 4, delete: DE = name. **A = 0 even if there was no such file** (checked), so
  ask with function 2 first if it matters.
- 24, switch write protection: DE = name. A = 80h if the file is now read only,
  0 if it is now writable, FFh on an error. Checked.

## Open files

At most **four** files can be open; a fifth open fails with error 37 (checked).

- 11, create: DE = name. A = file number.
- 12, open: DE = name, A = mode. A = file number.
- 13, read: A = file number, DE = buffer, BC = count. HL = bytes read, less
  than asked for only at the end of the file, 0 after it. A = 0 if all went
  well, also at the end (checked), FFh on an error (manual; not checked).
- 14, write: A = file number, DE = buffer, BC = count. HL = bytes written.
- 9, seek: A = file number, HL and DE = offset (high, low), C = 0 from the
  start, 1 from here, 2 from the end. Returns A = 0 and the new position in HL
  and DE. A negative offset is in two's complement: -128 is HL = FFFFh,
  DE = FF80h. All three checked.
- 5, size in bytes: A = file number. The size is in HL (high) and DE (low), and
  is a multiple of 128.
- 8, name: A = file number. HL = a string such as `A:ALPHA.TXT` (checked).
- 10, close: A = file number.

Open modes, added together: 1 read, 2 write, 3 both, 10h empty the file, 20h
fail if it exists, 40h create it, 80h append. Checked: 1, 2, 3, 10h, 20h with
40h, 40h and 80h.

Two things to know (both checked):

- A write-protected file **opens** for writing. The write then fails with
  A = FFh and error 18, the system says so, and HL is meaningless.
- Writing to a file opened only for writing is fine, but reading from it fails
  with error 34.

## Checking a name

`CHECKFN` does not refuse a name that is too long: it cuts it to 8 characters
and an extension of 3, and drops a drive letter (checked). `A*B.TXT` is
refused. Use the name it returns, and pass it the whole typed name.

## Finding files

- 6, find first: DE = mask, which may contain `?` and `*`, A = 0 (any other
  value returns an entry for every 16K of a big file, from the ROM). A = 0 if
  found, FFh if not. HL = the name, in small letters without a drive
  (checked). From the ROM: DE points at the directory entry.
- 7, find next: the same results. No "not found" error code is set at the end.

The name is in a buffer that the next find, or function 8, overwrites.

```
    ld  de,mask         ; "*.TXT",0
    xor a
    ; call function 6
again:
    cp  0FFh
    jr  z,done
    ; HL = the name
    ; call function 7
    jr  again
```

## The spoken directory

Function 1 is the Disk Directory of the main menu: it says the files one by
one and lets the user choose. Checked, except where noted.

- DE = mask, or 0 for `*.*`.
- HL = extensions to leave out, three characters each, run together and ending
  with 0, or 0 for none. **Write them in small letters**: `"com"` works,
  `"COM"` leaves nothing out.
- A = 0 to say whole names, 1 to say only the part before the dot.

It returns:

- A = FFh: the user chose a file with Enter or F8, and HL is its name, such as
  `alpha.txt`.
- A = 0: the user left with any other key, or went past the last file.
- A = FDh: a disk error, **or no file matched**. The manual says FEh for no
  match; that did not happen.

Keys while it runs:

- down next file, up previous; space with up says the name again
- left previous character of the name, right next. Which way each goes is from
  the ROM.
- Space with left says the present character again, space with right spells it
  with the radio alphabet (from the ROM).
- Ctrl-X, Ctrl-E, Ctrl-S and Ctrl-D work as down, up, left and right (from the
  ROM).
- `d` delete, after a question
- `p` switch write protection
- `r` rename: the user types the new name. **The extension of your mask is
  kept**: under `*.TXT` renaming to `omega.doc` gives `omega.txt`.

On the braille keyboard use F8 for Enter.

## One buffered stream

Functions 15 to 21 read or write one file a character at a time.

- 15, open: DE = name, A = `'R'` to read or `'W'` to write a new file (small
  letters are accepted). A = 0, or 2 for another letter, FFh if the file cannot
  be opened.
- 16, close: A = FFh if nothing was open.
- 17, write the buffer out: A = 0.
- 18, write a character: A = character. A = 0.
- 19, read a character: L = it and A = 0; A = FFh at the end of the file.
- 20, write a block: DE = buffer, BC = count. HL = bytes written.
- 21, read a block: DE = buffer, BC = count. HL = bytes read. **Judge by HL
  only**: A stays 0 when the file ends early.

Things to know:

- **`'A'` for append does not work on this ROM**: it returns 2 (checked). Use
  function 12 with mode 82h.
- The stream's buffer is at **0080h to 00FFh** (checked), so it overwrites the
  command line, and BDOS work of your own can overwrite it.
- From the ROM: whole records are written and no Ctrl-Z is added. End a text
  file yourself.
- A second open is not refused (checked), though there is only one stream.
  Close the first.

## Other functions

- 22, select the drive: A = 1 for A:. From the ROM.
- 23, make an FCB from a name: DE = name, **IX** = a buffer of 42 bytes. The
  manual says HL; the ROM fills the one at IX (checked).
- 25, 26: do nothing (from the ROM).
- 27, check a file name: DE = name, A = flags, HL = a new extension if wanted.
  A = 0 if the name is legal, and HL then points at it in capitals; otherwise
  A is nonzero (1, or 20h for an empty name). The flags are:
  - 1: replace the extension with the **three letters** at HL, without a dot
    (checked: `.BAS` gives `NEW..BA`)
  - 2: allow `?` and `*`; `*.TXT` becomes `????????.TXT`
  - 4: when the name is refused, say a message; it speaks of accented letters,
    whatever was wrong (from the ROM). Not in the manual.

## What the ROM does not have

The manual also lists `system` (run a command line) and `expand` (walk a list
of wildcard names). Neither is a ROM function, and neither is on the developer
disk in a form to use.

- To run another program from Turbo Pascal use `execute`, see
  [memory](memory.md).
- The Advanced model has a `.run_disk_program` entry in its jump table (manual
  ch. 11, not checked). The Standard model has none.
- For wildcards use functions 6 and 7.

## Notes on fiolib.inc

Its comments are the best description of FILEIO in Czech. **Use the copy in
this repository.** Copies from releases up to 1.3 have these faults, fixed
since (checked):

- `UnLink` could return TRUE and leave the file, and returned TRUE for a file
  that did not exist. It now returns FALSE, with `ERRNO` 32. FILEIO's own
  delete still reports success there.
- `CheckFn` refused valid names.
- `FSize` stopped the program for a file of exactly 32768 bytes, and `LSeek`
  for a position such as 32768.
- The `EOF` field of a file variable never changed. It is now FALSE after
  `Open`, TRUE once `Read` gets nothing, and FALSE again after `LSeek`.
- `STRN` held 13 characters, too few for a full name with a drive; it holds 15.
- `FSize` was wrong, even negative, for files over 32767 bytes.
- `LSeek` did not work with negative positions, and stopped the program with
  run-time error 92 for larger ones.

`CheckFn` takes the new extension with or without its dot. Turbo Pascal's
`Trunc` only covers -32767 to 32767, so convert a 32 bit number in two halves,
as `LSeek` does. **-32768 stops the program** both ways: `Trunc(-32768.0)`, and
an integer holding -32768 used as a real; see `FSize` and `LSeek`.

## BDOS file calls

A file control block (FCB) is 36 bytes: drive (0 = current), 8 characters of
name and 3 of extension padded with spaces, extent, two more bytes, record
count, 16 bytes of block numbers, the current record, and 3 bytes of record
number for random access. Zero everything from byte 12 on before you open or
create.

DE points to the FCB. **Set the 128 byte buffer with call 26 before you use
it.** A program started from the menu does not have it at 0080h (checked).

Checked: 15 to 23, 26, 27, 30, 33 to 35.

- 15 open, 16 close, 22 create: A is 0 to 3 on success, FFh on failure.
- 20 read next record, 21 write next record: A is 0 on success. **At the end of
  the file the ROM returns 1** (checked), where the manual's table says FFh.
  Treat any nonzero value as "stop".
- 33 and 34 read and write the record whose number is in the last 3 bytes.
  Reading a record never written gives 1. 35 puts the number of records there.
- 17 and 18 find files; `?` in the FCB matches any character. The matching
  directory record is copied to the buffer and A (0 to 3) says which of its
  four 32 byte entries it is. A is FFh when there are no more.
- 19 delete: A = FFh if nothing matched.
- 23 rename: the old name at the start of the FCB, the new one 16 bytes later.
- 27: HL points to a map of 50 bytes, one bit per 2K block, set if used. Count
  the zero bits for the free space; call 13 first if the disk may have been
  changed.
- 30: copy the attribute bits to the file. The top bit of the first extension
  letter means read only; deleting such a file gives A = FFh, H = 3.
