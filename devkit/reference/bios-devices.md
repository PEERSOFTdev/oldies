# BIOS and devices

## Ways to reach the system

Source: manual ch. 9 to 12.

- **BDOS**, `CALL 0005h` with the function in C, as in CP/M. Works on both
  models. Its console output (functions 2 and 9) is spoken.
- **FILEIO**, `CALL 0008h`: file functions, see [files](files.md).
- **BIOS**, a table of jumps. Works on both models if the table is found at
  run time, see below. This is the way to the devices.
- **System jump table** (the manual's SYSJUMPS, ch. 11), direct entries into
  the firmware. Addresses differ between models. Prefer the BIOS; if you need
  an entry, see below.

## The system jump table

Source: manual ch. 11. Checked: the two speech entries named here, with the
stack at CFA0h (Standard).

On the Standard model **the stack must be between C000h and CFFFh** before
most of these calls, or the machine crashes. A program run from disk does not
start that way (calls made without moving the stack reset or hung the
emulator), so save SP, load it, call, and restore it:

```
    ld  (old_sp),sp
    ld  sp,0CFA0h       ; just under the table
    call 0CFDFh         ; say the string at HL
    ld  sp,(old_sp)
```

The table starts at CFA0h; CFDFh says the string at HL and CFB2h says the
character in A. The Advanced model has another table elsewhere.

## Finding the BIOS table

Source: manual ch. 9. Checked (Standard).

The word at 0001h is the address of the second entry, warm boot. The first
entry is 3 bytes lower, and entry n is at first entry + 3*n.

- Standard: the table starts at C100h.
- Advanced: at F100h. Not checked.

`eu_init` in the include files builds a local table this way, so that the same
program runs on both. A4LIB instead calls C142h, which is right on the
Standard model only.

## Two ways of numbering

- **Table entry**, counted from cold boot, which is entry 0. Assembly programs
  and the include files use this (`BIOS_CONIN` is 3).
- **Turbo Pascal number**, the first parameter of `bios` and `bioshl`, counted
  from warm boot. It is **one less** than the table entry: `bios(2)` reads a
  key. So cold boot has no Pascal number. The second parameter arrives in BC.

Checked in Pascal: 0, 1, 2, 3, 8, 18 and 21.

## `bios` or `bioshl`

Both make the same call with the same numbers. They differ in what they give
back:

- `bios(n, p)` returns register A, one byte: keys, status, result of a read or
  write.
- `bioshl(n, p)` returns the register pair HL, for calls that answer there.
  Used with `bios`, such an answer is cut to a byte or lost.

Calls that answer in HL:

- select disk: `bioshl(8, drive)` gives the address of the drive's parameter
  table, 0 if there is no such drive (A is drive 0, B is 1). Checked: A has a
  table, P has none.
- sector translation, `bioshl(15, sector)`: it returns BC unchanged, so there
  is nothing to translate (checked, Standard)
- reading the speech settings: `bioshl(21, $0404)` on a Standard model, see
  [speech](speech.md). Checked: it gives 0AACh with the default settings,
  where `bios` gives only ACh.

## Entries

Each line gives the table entry and then the Pascal number. Source: manual
ch. 9. Checked: entries 1 to 4, 19 and 22; the others not.

- cold boot: entry 0, no Pascal number
- warm boot, which ends the program: entry 1, Pascal 0
- console status, A nonzero if a key is waiting: entry 2, Pascal 1
- console input, waits, A is the key: entry 3, Pascal 2
- console output, the character in C: entry 4, Pascal 3
- printer output, C: entry 5, Pascal 4
- auxiliary output: entry 6, Pascal 5
- auxiliary input: entry 7, Pascal 6
- home: entry 8, Pascal 7
- select disk: entry 9, Pascal 8
- set track (BC): entry 10, Pascal 9
- set sector (BC): entry 11, Pascal 10
- set transfer address (BC): entry 12, Pascal 11
- read: entry 13, Pascal 12
- write: entry 14, Pascal 13
- printer status: entry 15, Pascal 14
- sector translation: entry 16, Pascal 15
- device calls, below: entries 17 to 23, Pascal 16 to 22

Disk facts for the disk entries: 160 tracks (80 cylinders, two sides), 40
sectors of 128 bytes per track. Read and write return 0 in A on success, 2
for a write protected disk, 3 for no disk, 1 or 4 for a fault. The Advanced
model asks the user itself whether to give up.

## Ending a program

A program ends with BDOS call 0, with `JP 0`, or with `RET` from the top level
if the stack is still the one the program was given, see
[memory](memory.md). The system then says goodbye, "ahoj" on a Czech Eureka
and "bye" on an English one, or ends silently:

- **BDOS call 0** always says it.
- **`JP 0`, `RET`, `RST 0` and BIOS warm boot** say it only when **register A
  is 0**. So set A on purpose; a leftover value decides otherwise.
- In Turbo Pascal, **`bdos(0)`** says it, and so does `bios(0)`. **`halt`** and
  running into the final `end.` are silent.
- A runtime error of Turbo Pascal prints its message and says no goodbye.

Checked (Standard, started by "Run Disk Program"): all of the above. The
manual (ch. 11) describes the same choice for the system's own "exit
application" jump, at CFD6h: A = 0 says "bye" (checked). Not checked: the
English word, and a program started from a command line.

## Device calls

Source: manual ch. 10. B holds the device number. The calls are:

- cold start: entry 17, Pascal 16 (the system does this itself)
- input a character, waits: entry 18, Pascal 17
- output the character in C: entry 19, Pascal 18
- input status, A nonzero when ready: entry 20, Pascal 19
- output status: entry 21, Pascal 20
- control, the function number in C, parameters in HL or DE: entry 22,
  Pascal 21
- warm start: entry 23, Pascal 22 (the system does this itself)

From Pascal the second parameter is the device number times 256, plus the
character or function: `bios(18, $0400 + ord('a'))` sends `a` to speech on a
Standard model. `bios` cannot load HL or DE, so a control function that takes
them needs `inline` code.

## Device numbers

Source: manual ch. 10 and its library files. Checked: speech (4) and console
(11) on the Standard model.

On the Standard model: 0 modem, 1 serial port, 2 keyboard, 3 virtual screen,
4 speech, 5 clock, 6 thermometer, 7 voltmeter, 8 battery, 9 floppy drive,
10 telephone, 11 console.

The Advanced model inserts a printer device as number 3, so everything from
the screen up is one higher (console is 12), and adds a device for custom
tables after the console. Not checked. `eu_device` makes the adjustment.

## Telling the models apart

Source: manual, `A4.INC`, and the emulator's `hardware-map.md`.

A program run from disk sees CBAR = F0h and BBR = 40h on the Advanced model.
Read them with `IN0 A,(3Ah)` and `IN0 A,(39h)`. On the Standard model in the
emulator CBAR is D0h and BBR is 70h (checked); the Advanced values are not
checked.

## Console device

Source: manual ch. 10. Checked: 0, 1, 5, 7, 8, 10 and 11. With 10, a `?` was
also returned to the program, and whether the string was said could not be
seen.

- 0 say the string at HL, ending with 0. On the Czech ROM accented letters are
  fine (checked). The manual also allows a string ended by the top bit of its
  last character, so an English ROM may stop at the first accented letter.
- 1 the same, buffered; 2 and 3 the same two with a length in DE
- 4 flush speech
- 5 yes or no: says ", Yes or No?" in the ROM's language and waits. It adds
  no text of its own, so put your question in the buffer first, with control 1.
  After `Y` or `y` the carry flag is set and Z clear, and "yes" is said. After
  **any other key**, among them `n`, Enter (F8), Escape, space and `a`, carry
  and Z are both set, "no" is said, and then "Command cancelled" if the byte at
  C8E4h (`SV_CANCEL_FLAG`, Standard) is 0. A `?` returns carry clear with Z
  set, meaning ask again. Where-Am-I works while it waits (all checked). The
  flag stays as it was left, so set it before you ask. In assembly, `eu_getyn`
  of the include files does the asking.
- 6 "command cancelled"
- 7 to 10 get a key: plain, upper case, control letters upper case, the last
  with a Where-Am-I string in DE
- 11 is a key waiting
- 12 say one character, 13 add one to the speech buffer
- 14 "please wait", 15 say the file name at HL, ending with 0 (both checked)
- 16 and 17 switch number reading to automatic and back

## Speech device

Source: manual ch. 10. Checked: 4 and 5.

- 0 discard the speech buffer, 1 speak it
- 2 speak the conversion buffer, 3 how much was left unspoken
- 4 read the settings into HL, 5 set them from DE, see [speech](speech.md)

## Other devices

Source: manual ch. 10. Not checked. In short:

- **Keyboard** (2): flush, direction and speed of the PC keyboard port,
  reading and setting echo and braille grade.
- **Virtual screen** (3): takes cursor codes 08h, 0Ah to 0Dh, 1Ah (clear),
  1Eh (home) and Televideo 912 escape sequences. Saving, loading and printing
  the screen are Advanced only.
- **Clock** (5): input reads the clock registers into a buffer; control
  functions include a wait of DE milliseconds.
- **Thermometer, voltmeter, battery** (6 to 8): input returns the converter's
  value.
- **Floppy drive** (9): status of the disk, format, move the head.
- **Telephone** (10): hang up, line status, dial for data or voice, wait for
  the carrier.
- **Serial port** (1) and **modem** (0): speed, format, errors.
