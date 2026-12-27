# GNU as: assembly on a PC

The GNU binutils are a free assembler and the tools around it. On a PC they are
the better choice over PAsm: macros, include files, several source files,
clear error messages and a listing. Everything here was tried with version
2.38, from the package `binutils-z80` of Debian and Ubuntu, where the commands
start with `z80-unknown-coff-`. Other builds may use another prefix; they were
not tried.

## One command

```
python3 devkit/tools/a4build.py gas devkit/examples/gas/main.s \
    devkit/examples/gas/say.s --out OUT
```

This writes `OUT/main.com`, named after the first source, a listing `.lst` for
each source and a map `main.map`. It needs no ROM. To hear the program in the
emulator:

```
python3 devkit/tools/a4build.py run OUT/main.com --expect "Hello"
```

The build also turns UTF-8 text into the Eureka's Kamenický code page, so you
can write Czech in strings. **gas itself does not:** it copies bytes. It also
needs LF or CR LF line ends and no Ctrl-Z, which the build sees to.

## The tools

- **as** turns each source into an object file (`.o`), with addresses still
  open.
- **ld** joins the objects and fixes the addresses.
- **objcopy** keeps the bytes only, which is what a `.com` file is.
- **objdump** turns bytes back into instructions.

By hand, for two files:

```
z80-unknown-coff-as -march=z180 --fatal-warnings -I devkit/include \
    -I devkit/examples/gas -al=main.lst -o main.o devkit/examples/gas/main.s
z80-unknown-coff-as -march=z180 --fatal-warnings -I devkit/include \
    -I devkit/examples/gas -o say.o devkit/examples/gas/say.s
z80-unknown-coff-ld -Ttext=0x100 -Map=main.map -o main.elf main.o say.o
z80-unknown-coff-objcopy -O binary main.elf main.com
```

- `-Ttext=0x100`: CP/M loads a program at 0100h.
- **The object named first comes first in memory**, so the program starts
  there.

## Always use -march=z180

The Eureka's processor is an HD64180, a Z180. It does not run the undocumented
instructions of the Z80: **reaching one ends the program** and returns to the
system (checked). Without `-march=z180`, gas accepts some of them, such as
`ld ixh,1` or `inc iyl`, and refuses the Z180's own `mlt`, `in0`, `out0`,
`tst`, `slp` and `otim`.

With it, watch for one trap: in `ld a,ixh`, gas takes `ixh` for the name of a
symbol and says nothing. The linker then reports an undefined reference.

## The example

`devkit/examples/gas/` holds `main.s`, `say.s` and `macros.inc`. It says a
greeting and counts to three. `radky.s` beside them is a whole small program:
it counts the lines of a file through FILEIO.

**Include files.** `.include "eureka.inc"` brings the constants. `-I` names the
folders to search.

**Macros** save typing, with parameters after `\`:

```
    .macro  conout char
    ld      e,\char
    ld      c,BDOS_CONOUT
    call    BDOS
    .endm
```

A macro is copied out at every use; use a routine for anything long.

**Local labels** are numbers. `1b` means the nearest `1:` backwards and `2f`
the nearest `2:` forwards, so short loops need no invented names.

**Because of this, a binary number cannot end in `b`.** Write `0b101` or
`%101`. Hexadecimal is `0x1f`, `1fh` or `$1f`; a leading `0` changes nothing,
so `017` is 17. A character is `'a'`, with apostrophes: **`ld a,"a"` silently
assembles `ld a,a`.**

**Conditional assembly** builds variants from one source:

```
    .equ CZECH, 0
    ...
    .if CZECH
    .asciz  "Ahoj z Eureky."
    .else
    .asciz  "Hello from the Eureka."
    .endif
```

**Several files.** A name is visible to other files only after `.global`. A
name a file uses but does not define is looked for elsewhere when linking.

**Sections.** `.text` holds code, `.data` initialised data, `.bss` reserved
space. The linker puts all code first, then all data, then the reserved space.
`.bss` is not stored in the `.com` file and **nothing clears it**: give every
variable its value before use.

**Strings.** `.ascii` stores the characters, `.asciz` adds a zero byte. For
BDOS 9 end the string with `$`.

## Listing and map

The listing shows each line with its bytes, at addresses that start at 0 in
every file. The map says where each file and each global name ended up, so
address in memory = start in the map + offset in the listing.

`.include "eureka.inc"` leaves its contents out of the listing.

## Looking at a .com file

```
z80-unknown-coff-objdump -D -b binary -m z180 --adjust-vma=0x100 main.com
```

It works for programs of any toolchain, and decodes data as if it were code.

For a disassembly that tells the two apart, there is `mdz80`, part of the
separate, optional [MZT tools](https://github.com/PEERSOFTdev/mzt) (GPL; build
them with `make`, which needs CMake, bison and C and C++ compilers; the program
is then `build/mdz80/mdz80` there):

```
mdz80 -1 -l -t -x100 prog.com
```

`-1` selects the Eureka's processor, `-t` follows the program's jumps and calls
to find the code, and `-x100` sets the load address, without which the listing
starts at 0. It writes `prog.com.180` with the listing and `prog.com.ctl`, so
work on a copy outside the repository.

Check its guesses. Tried on `comprog/passwrd.com`, it found the program's
messages, but also took part of the Turbo Pascal runtime's opening text for
code. Correct such places in the `.ctl` file and run it again; its manual is
`mdz80/manual.html`. In a Turbo Pascal program the runtime library comes first,
and the program itself starts where the jump at 100h leads.

## Useful to know

- Expressions follow the usual precedence and allow parentheses: `2+3*4` is 14.
- A `jr` that cannot reach is an error, not a silent wrong byte.
- `ex af,af'` is written with the apostrophe.
- Turbo Pascal and PAsm spell some things differently; do not mix the include
  files.

To go on: [BIOS and devices](../reference/bios-devices.md),
[speech](../reference/speech.md) and [files](../reference/files.md).
