# BDOS calls

The BDOS is the CP/M 2.2 style interface: function number in C, parameter in
DE, `CALL 0005h`. It works on both models. In Turbo Pascal it is `bdos(n, de)`,
which returns A, and `bdoshl(n, de)`, which returns HL. **The numbers are the
same as in assembly**, unlike those of `bios`.

Source: manual ch. 8. Checked (Standard): 2, 6, 9, 10, 12, 14 to 23, 26, 27,
30, 32 to 35, 45. The others are not checked.

**Set the disk buffer with call 26 before any call that reads or writes the
disk or searches the directory.** A program started from the menu does not
have it at 0080h, where CP/M programs expect it (checked).

Registers are not preserved. For the jump table and the BIOS, see
[BIOS and devices](bios-devices.md).

## Console

- 1: wait for a key, A is its code.
- 2: say or show the character in E.
- 6: with E = FFh return a key or 0 without waiting, with E = FEh return only
  whether one waits, otherwise output E.
- 9: output the string at DE, which ends with `$`.
- 10: let the user type a line with the Eureka's usual editing keys. Put the
  maximum length in the first byte of the buffer; the second byte returns the
  length and the text follows. **Escape ends the input with a line of one
  character, 1Bh**, whatever was typed before it (checked): test for it, or it
  is taken as text. See below for offering a text to edit.
- 11: A is nonzero if a key is waiting.

Accented Kamenický letters come through 2, 6 and 9 on the Czech ROM
(checked), although the manual says the top bit is cleared. An English ROM may
garble them.

Text is spoken when a carriage return or other control character arrives, see
[speech](speech.md).

## Editing an existing line with call 10

Call 10 can offer a text for the user to change, instead of an empty line.
Build the buffer yourself: the room for characters, the **present length**,
then the text. Point the disk buffer at it with call 26, and call 10 with
DE = 0. The Eureka says the line, and the cursor stands at its end (checked:
typing `x` after `abc` gives `abcx`).

```
var buf: array[0..41] of byte;
    s: string[40];
...
buf[0] := 40;                       { room }
move(s, buf[1], length(s) + 1);     { length and text }
bdos(26, addr(buf));
bdos(10, 0);
bdos(26, $80);                      { disk buffer back to normal }
move(buf[1], s, buf[1] + 1);
```

**Call 26 sets the address that disk reads and writes use.** Set it again
before any BDOS file call or directory search, or they overwrite your line.
`GetLine` in `a4lib_13/a4proc.inc` does this prefilling.

## Other devices

- 3: input from the auxiliary device. 4: output to it. By default nothing is
  connected.
- 5: the character in E to the printer.

## Files

The calls 13 to 40 are described in [files](files.md). The important setting:

- 45: the error mode. With E = 0, the default, a disk error such as no disk or
  write protection **ends your program** with a message. With E = FFh the call
  returns FFh in A and the error in H instead; with FEh it also says the
  message. A file that is not found gives A = FFh, H = 0, and selecting a
  drive that does not exist (call 14) returns FFh under mode FFh (checked). H
  means something only when A is FFh. Disk faults were not produced.

## System

- 0: end the program, see below.
- 12: version number; L is 23h (checked). Look only at L.
- 105: date and time. DE points to 4 bytes: a word counting days with
  1 January 1978 as day 1, then hours and minutes in BCD. The seconds come back
  in A, also in BCD. Not checked: in the emulator it returns all zeros, and
  there is no BDOS call to set the clock.
