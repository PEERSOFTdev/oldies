# Turbo Pascal 3

Most programs of this collection are written in Turbo Pascal 3 for CP/M. Use
`a4lib_13/tpa.com` with `a4lib_13/turbo.msg`: the maintainer's Czech version of
`TP.COM`, which also accepts accented letters typed in strings. It calls itself
"TPascal Advanced"; that does not tie it to the Advanced Eureka model.

## Building

On the Eureka: run `TPA`. It asks "Vlož jméno překládaného programu". Give the
name without `.PAS`; the `.COM` is written beside it. Instead of a name you can
type `?`, pick the file in the disk directory with the cursor keys and confirm
with F8 (from the library's readme; not checked).

**Keep the source name to 7 characters.** TPA does not find a source with a
longer one (checked). Include files may have 8.

On a PC, in the emulator:

```
python3 devkit/tools/a4build.py tp devkit/examples/tp/hello.pas --out OUT
python3 devkit/tools/a4build.py run OUT/hello.com --expect "Hello"
```

Name include files after the source: `a4build.py tp prog.pas lib.inc --out
OUT`. UTF-8 text is converted to the Eureka's code page on the way.

A failed compile says `Chyba 41 v řádce 2` (error number and line) and may
still leave a `.COM` behind. Even a tiny program is about 8 KB, the size of
the Pascal run-time.

## Speaking and keys

- `write` and `writeln` speak; nothing is said until a line ends, see
  [speech](../reference/speech.md).
- `bios(2)` waits for a key and returns its code, see
  [keyboard](../reference/keyboard.md).
- **`bios()` numbers count from warm boot**, one less than the entry number
  in the manual's tables.
- `port[]` reaches the processor's internal registers, see
  [ports](../reference/ports.md).

`a4lib_13/predecl.txt` describes the predeclared devices and variables.

## The library, A4LIB

`a4lib_13/` holds include files; `readme.txt` there describes them (Czech).
Include one with `{$I name.inc}`. An include file cannot include another.

Each of the libraries below compiles, whole, in an empty program. These need
`ldecl.inc`, the common types, included before them:

- `basutil.inc`: routines like those of BASIC.
- `conlib.inc`: keyboard, virtual screen and speech control.
- `diskutl.inc`: low level disk routines.
- `mathutil.inc`: mathematics.
- `msrlib.inc`: time, date, temperature, voltage.
- `strutil.inc`: strings.

These stand alone:

- `fiolib.inc`: files through FILEIO. Declares its own string type. Use the
  copy in this repository, see [files](../reference/files.md).
- `syslib.inc`: system routines and error handling.
- `epson.inc`: graphics on an Epson printer.

Only take what you use. The readme suggests `smlsrc.com`, which strips the
comments from a library, when a large one does not compile on the machine.

`a4proc.inc` belongs to the demonstration `a4.pas` and holds copies of library
routines. Take routines from the libraries instead.

## Run-time errors

A run-time error ends the program with a short message. `runtime.txt` lists the
codes and `ioerror.txt` those of disk operations (`{$I-}` and `IOResult` let a
program handle the latter itself).

**-32768 is a trap** (checked): `Trunc(-32768.0)` and an integer holding -32768
used as a real both stop the program with error 92. It bites with 32 bit
numbers from the system, whose halves can be `$8000`.

`syslib.inc` has `RunOff` to run your own procedure instead, and `GetError` to
get the code. Checked with `tpa.com`: a division by zero arrives as code 2.
They patch fixed addresses of the run-time, which sit at the same places in
`tpa.com` and in the `TP.COM` of the developer disk; another compiler or
version may differ. `GenError` was not tried.

## Inline code

Small assembly routines go in `InLine(...)`, as in `fiolib.inc`. PAsm's `/I`
option produces such code from assembly source.
