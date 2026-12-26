# Keyboard

Read keys with BIOS entry 3 (waits) and entry 2 (is one waiting), which are
`bios(2)` and `bios(1)` in Turbo Pascal, or with the console device. The Eureka has a braille keyboard with function and cursor
keys, and can take a PC keyboard.

## Codes

Source: manual ch. 12 and `KB.H`. Checked, except where noted.

- Letters typed in braille arrive as ASCII letters (dot 1 gives `a`).
- A cursor key acts as soon as it is pressed: pressing up and then left
  delivers 81h and then 85h.
- Cursor keys: 80h plus a bit for each held key, up 1, down 2, left 4,
  right 8. So up is 81h, down 82h, left 84h, right 88h, up with left 85h,
  down with right 8Ah.
- Function keys F1 to F8: C0h to C7h.
- Shift adds 10h: shift with up is 91h, shift with F2 is D1h.
- The braille space bar acts as Alt, which adds 20h (not checked).
- F9 (C8h) is the MODE key and F10 (C9h) the Where-Am-I key (not checked).

Some chords the system takes itself and the program never sees. In a trial
run, pressing space with braille dots opened the MODE menu and reported the
battery, and no code reached the program. Not in `check_reference.py`.

The two library files of the manual give different names to some cursor
chords (insert, delete and others). Use the bit values.

## Set up the function keys before reading

What F1 does depends on tables left behind by whatever ran before. In the
emulator a freshly started program got three unrelated bytes from F1. So set
all of these at the start. Addresses are Standard model (appendix A), checked.

- C622h `FK_TABLE`: what the keys type. **0 gives the plain codes above**,
  which is the simplest and safest choice.
- C624h `FK_ECHO`: what is said on a press. 0 for silence.
- C628h `QHELP_PTR`: help spoken for space with a function key. With 0, the
  system says "unused" (the manual says the program receives a code instead;
  it did not).
- C666h `WHERE`: a string ending with 0, said for space with dot 4.

Save the old values and put them back before ending.

## Own function key strings

Source: manual ch. 12. Checked on the Czech ROM.

The manual describes two formats. English ROMs end each string by setting the
top bit of its last character. **This Czech ROM does not**: it needs the other
format, because Czech letters use that bit.

- Each string ends with 0.
- A byte 80h ends the table.
- A key with an empty string or past the end types nothing. The manual says
  such keys give their default codes; they did not.

For example, F1 types `ab`, F2 nothing, F3 types `cd`:
`"ab",0, 0, "cd",0, 80h`.

The echo and help tables use the same format. With an echo table set, a key
that types something but has no echo entry is announced as "unused"; a key
that types nothing is silent.

A program that must run on English ROMs too should keep `FK_TABLE` at 0 and
handle the codes itself.

## Cursor keys and screen browsing

Up and down normally start the system's screen browsing, and the program then
receives nothing until the user leaves it. To get the keys, put FFh into
C62Ah, and 0 to allow browsing again. Checked (FFh disables). The manual
states the opposite sense; A4LIB's `Screen` procedure agrees with the ROM.

## Echo and braille grade

Source: appendix A. Not checked, except that the addresses hold these values
at start.

- C835h braille grade, 0, 1 or 2
- C836h key echo: 0 click, 1 characters, 2 words
- C839h nonzero: no click on cursor keys
