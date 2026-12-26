# Memory and program start

This page is about a program started from "Run Disk Program" on a Standard
model. Source: manual ch. 5. Checks are marked; the Advanced values are from
the manual only.

## The program area

- A program is loaded at 0100h.
- The word at 0006h is the BDOS entry, C006h on the Standard model (checked).
  Keep your data below it, and below C000h.
- On the Advanced model the program area is 12K larger (not checked). Read
  0006h if you need the limit; do not build in a number.

## The stack

At start SP is C000h and the word there is 0000h (checked), so the stack grows
down from the top of the program area and a `RET` from the top level ends the
program (checked). `JP 0` also ends it. The manual calls SP undefined, so an
assembly program that uses much stack, or wants to be careful, sets its own
and ends with `JP 0`. Turbo Pascal sets up its stack itself.

## The first 256 bytes

- 0000h: warm boot. A jump here ends the program.
- 0005h: BDOS. 0008h: FILEIO, see [files](files.md).
- 005Ch and 006Ch: CP/M's two default file control blocks.
- 0080h: the command tail. On CP/M it is also the default disk buffer, but a
  program started from the menu does not have it there, so set it with BDOS
  26 (see [BDOS calls](system-calls.md)).

## Command line parameters

**Who gets them.** The menu's "Run Disk Program" takes only a file name: the
tail at 0080h is empty and `ParamCount` is 0 (checked). A program gets
parameters when started from `CCP.COM` (the collection has
`a4lib_13/ccpcs.com`) with a line such as `KLAVIR D-MOL.SAV` (checked), or
from another program that prepared them. So ask for whatever you were not
given.

**The format.** At 0080h a length byte, at 0081h a space and then the text,
and a 0 after it. The length counts the space, not the 0. Turbo Pascal reads
it with `ParamCount` and `ParamStr`.

**Passing them to another program** from Turbo Pascal, as
`source/eur/proc.inc` does (checked, also from a program started by the menu):

```
var f: file;
    tail: string[126] absolute $80;
...
assign(f, 'OTHER.COM');
tail := ' ONE two';                 { begins with a space }
mem[$81 + length(tail)] := 0;
{$i-} execute(f); {$i+}
if ioresult <> 0 then writeln('not started')
```

- Fill the tail **last**: 0080h can also be the disk buffer, so file work or a
  directory search may overwrite it.
- The case of letters is passed as you write it. A command processor turns
  them into capitals, so a program may expect capitals.
- The default FCBs at 005Ch and 006Ch are not filled. A program written for
  CP/M that reads file names from there will not find them.
- In the program that was started, `ParamStr` still worked after it had
  written and read a file (checked).

Starting another program from assembly language is not covered yet.

## Above C000h

- **C000h to CFFFh**: system RAM, always visible. It holds the system's own
  code, stacks and variables. Writing to the wrong place can require a full
  reset that erases the Eureka's notes, diary and telephone directory. Change
  only the variables this reference names.
- **D000h and up** is switched between ROM and RAM. The RAM there holds, on a
  Standard model, the telephone directory (D000h), the diary (DE00h), the note
  taker (E600h), the virtual screen (F000h), speech work space (F800h) and the
  disk buffer (FE00h).

To read or write that RAM, use two entries of the
[system jump table](bios-devices.md), with the stack between C000h and CFFFh:

- CFA3h reads the byte at HL into A.
- CFA6h writes A to HL.

HL must be C000h or higher, and DE is destroyed. Checked: a byte written at
D000h reads back (Standard). The Advanced model moves these buffers to a
second bank and has other routines (not checked). For more than a few bytes,
remap the top 12K instead, see below.

## Interrupts and timers

- A heartbeat interrupt, 75 times a second, scans the keyboard, echoes keys
  and switches the machine off when unused. Do not leave interrupts disabled.
- It runs on timer channel 1. The manual says never to reprogram it; the one
  known use is changing the keyboard speed, see [ports](ports.md).
- Timer channel 0 drives speech. A program that takes it cannot speak.

For delays, use the clock device's wait function, see
[BIOS and devices](bios-devices.md).

## How the memory map works

Source: manual ch. 5. Values checked on a Standard model in the emulator.

The processor reaches 512K of physical memory through a 64K window. The window
is cut into three areas, in steps of 4K (a "page"):

- **common area 0**, from 0000h, always shows physical memory from 0;
- **the bank area**, shifted by the register BBR (port 39h);
- **common area 1**, at the top, shifted by the register CBR (port 38h).

CBAR (port 3Ah) says where the areas begin. Its **low** digit is the first
page of the bank area, its **high** digit the first page of common area 1.

In a shifted area, physical address = logical address + register × 1000h.
BBR and CBR hold 7 bits, so the result stays within 512K.

A program from disk sees (checked):

- CBAR = D0h: the bank area starts at 0000h, so there is no common area 0;
  common area 1 starts at D000h.
- BBR = 70h: 0000h to CFFFh is RAM from physical 70000h.
- CBR = FDh: D000h is physical 0A000h, which is ROM. Writes there are lost.

## Remapping the top 12K

Giving CBR the same value as BBR makes D000h to FFFFh continue the program's
own RAM bank. That is where the telephone directory, diary, note taker and
screen buffers live. Several programs of the collection do this
(`source/commun.pas`, `a4lib_13/conlib.inc`).

**Standard model only.** On the Advanced model CBAR is F0h, common area 1 is
the visible system RAM with the interrupt code, and moving it crashes the
machine. Test CBAR first.

```
    in0  a,(3Ah)        ; CBAR
    cp   0D0h
    jr   nz,not_here
    in0  a,(38h)        ; keep the old CBR
    ld   (old_cbr),a
    in0  a,(39h)        ; BBR
    out0 (38h),a        ; D000h-FFFFh is now RAM
    ; ... use it ...
    ld   a,(old_cbr)
    out0 (38h),a
```

In Turbo Pascal `port[]` reads these registers (checked), and `inline` writes
them:

```
if port[$3A] = $D0 then begin
  inline($ED/$38/$38/$32/oldcbr    { IN0 A,(38h), LD (oldcbr),A }
        /$ED/$38/$39               { IN0 A,(39h) }
        /$ED/$39/$38);             { OUT0 (38h),A }
  { ... use mem[$D000] and up ... }
  inline($3A/oldcbr/$ED/$39/$38)   { LD A,(oldcbr), OUT0 (38h),A }
end;
```

- Always put back the value you found. The collection writes FDh; reading it
  first also covers a ROM that uses another.
- Copying BBR, instead of the 70h the collection writes, should also suit a
  machine whose RAM is elsewhere (not checked).
- Speech and BIOS output work while remapped, and keep your CBR (checked).
  BDOS file calls while remapped were not checked.
- F800h to FDFFh is the speech work space and FE00h to FFFFh the disk buffer:
  what you put there will not last.
- Your program, its stack and its variables stay where they are, below C000h.

Another way to move data is DMA channel 0, which takes physical addresses and
needs no remapping: see `dma0move` in `source/dupdisk.pas`.

The registers BBR and CBAR describe where your program itself runs. Do not
write them.
