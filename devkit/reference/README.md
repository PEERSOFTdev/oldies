# Eureka A4 programming reference

What a program needs to know about the machine, restated in our own words. It
is meant to be enough without the Technical Manual.

- [BIOS and devices](bios-devices.md): calling the system on both models.
- [Speech](speech.md): making the Eureka talk.
- [Keyboard](keyboard.md): key codes, function keys, Where-Am-I.
- [Memory and program start](memory.md): what a program finds, command line
  parameters, and how the memory map and its remapping work.
- [I/O ports](ports.md).
- [BDOS calls](system-calls.md).
- [Files](files.md): the disk, FILEIO and the BDOS file calls.
- [Data formats](data-formats.md): the files of the built-in applications and
  of this collection's programs.

## The two models

- **Standard**: the model the sources of this collection were written for.
- **Advanced English** (the "Advanced User Option"): more memory, other
  addresses for the BIOS table and the system variables, and one more device.

## How to read the marks

Each section names its source, for example "manual ch. 9", and says one of:

- **Checked**: `devkit/tools/check_reference.py` runs a program in the emulator
  that shows it. The ROM used is a Standard model with Czech speech.
- **Not checked**: taken from the manual or from existing code only.
- **From the ROM**: read in the ROM's own code, not exercised by a program.
- **Collection**: `devkit/tests/test_formats.py` reads the collection's data
  files as described.

Nothing here was checked on an Advanced model or on real hardware.

Where the ROM and the manual disagree, the text says so. The manual describes
the English machines; a localised ROM can differ, above all in strings.

## Constants

- GNU as: `devkit/include/eureka.inc` and `eureka-bios.inc`.
- PAsm: paste `devkit/include/eureka-pasm.asm` at the end of the program.
- Turbo Pascal: its `bios` numbers are one less than the table entries, see
  [BIOS and devices](bios-devices.md). Use the libraries in `a4lib_13/`. They call Standard model
  addresses directly, so programs using them are for the Standard model.
