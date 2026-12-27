# Writing programs for the Eureka A4

The Eureka A4 is a portable CP/M computer for blind people, with a braille
keyboard and speech. This kit helps you, or a coding agent working for you,
write programs for it in Turbo Pascal 3, in PAsm or with the GNU assembler.
You do not need the Technical Manual.

Run every command below in the top folder of the repository.

## What you need

For the GNU assembler alone, on any Linux:

- Python 3
- the Z80 binutils, on Debian and Ubuntu the package `binutils-z80`

For Turbo Pascal and PAsm, and for running any program from the command line,
you also need:

- Windows with WSL. The kit was developed there; Windows without WSL has not
  been tried, and plain Linux cannot run the emulator's test program.
- [EurekaA4Emulator](https://github.com/lpintes/EurekaA4Emulator), with its
  test program `bin/diag_probe.exe` built.
- An image of a Eureka ROM. It is not part of this repository and must not be
  passed on. The emulator's README (in Slovak) tells how to save one from your
  own Eureka with `DUMPROM`.

`diag_probe.exe` is built either by `build-tests.bat` in the emulator (needs
msys2 with mingw64), or in WSL with the cross compiler packages
`g++-mingw-w64-x86-64` and `binutils-mingw-w64-x86-64`:

```
make CXX=x86_64-w64-mingw32-g++ CC=x86_64-w64-mingw32-gcc \
    RC=x86_64-w64-mingw32-windres bin/diag_probe.exe
```

Do not run the emulator's whole test suite just to get this program: some of
those tests play sound, which can get in the way of a screen reader.

Then say where the two things are. A Windows path or a WSL path will do:

```
export EA4_EMULATOR=/path/to/EurekaA4Emulator
export A4ROM='C:\path\to\your-rom.dmp'
```

## First programs

Each command puts its results into the folder given after `--out`. The `run`
command starts a program in the emulator and checks that it says something.

GNU assembler, which needs no ROM to build:

```
python3 devkit/tools/a4build.py gas devkit/examples/gas/main.s \
    devkit/examples/gas/say.s --out OUT/gas
```

Turbo Pascal:

```
python3 devkit/tools/a4build.py tp devkit/examples/tp/hello.pas --out OUT/tp
python3 devkit/tools/a4build.py run OUT/tp/hello.com --expect Hello
```

PAsm:

```
python3 devkit/tools/a4build.py pasm devkit/examples/pasm/hello.asm \
    --out OUT/pasm
python3 devkit/tools/a4build.py run OUT/pasm/hello.com --expect Hello
```

Exit status 0 means success and 1 means the build or the run failed. **2 means
that nothing was verified**, because something needed for it is missing; the
message says what.

To press keys, supply files or pass a command line, see
[testing](testing.md).

## Hearing your program

In the emulator a diskette is a folder. Copy the `.com` file into a folder,
insert that folder as a diskette (Ctrl+I), press Shift+F7 (run disk program)
and type
the name.

To use it on a real Eureka, see "Přenos na Eureku" in the
[top README](../README.md) (in Czech).

## Choosing a language

- **Turbo Pascal** for most programs. Most of this collection is written in it.
- **GNU assembler** for assembly written on a PC: it has include files, macros,
  several source files, listings and clear errors.
- **PAsm** for writing on the Eureka itself, or where there are no binutils.

## Reading further

- [Conventions](conventions.md): how a Eureka program behaves. Read this first.
- Two fuller examples that follow them: a shopping list,
  [shop.pas](examples/tp/shop.pas), and a menu,
  [menu.s](examples/gas/menu.s).
- Two more: [radky.s](examples/gas/radky.s) counts a file's lines (FILEIO,
  command line, Czech speech), [keycode.asm](examples/pasm/keycode.asm) says
  key codes (system variables, PAsm).
- [Turbo Pascal](toolchains/turbo-pascal.md),
  [GNU assembler](toolchains/gnu-as.md), [PAsm](toolchains/pasm.md).
- [Reference](reference/README.md): speech, keyboard, files, devices, memory.
- The collection itself: [list.utf8.txt](../list.utf8.txt), in Czech, says what
  each program does. Its sources are real examples of almost everything.

## Working with a coding agent

Open the repository with the agent and describe the program. It finds its
instructions in [AGENTS.md](../AGENTS.md). Say in which language the program
should speak, and whether you will edit its source on the Eureka or on a PC.
