# Keyboard

Read keys with BIOS entry 3 (waits) and entry 2 (is one waiting), which are
`bios(2)` and `bios(1)` in Turbo Pascal, or with the console device. The
Eureka has a braille keyboard with function and cursor keys, and can take a
PC keyboard.

## Codes

**The codes below are the bytes the system gives your program**: BIOS entry 3,
the BDOS console calls and, in Turbo Pascal, `read(kbd,ch)` return the same
ones (checked). The braille and the PC keyboard share them. They are not what
you see when you scan the keyboard yourself through the I/O ports, which gives
rows of held keys, see [ports](ports.md).

Source: manual ch. 12, `KB.H`, and the emulator's `hardware-map.md`. Checked,
except where noted. The include files name the common ones `K_UP`, `K_F1` and
so on.

### Cursor keys, braille keyboard

Each is 80h plus a bit for every held key: up 1, down 2, left 4, right 8.

- 81h: up
- 82h: down
- 84h: left
- 88h: right
- 83h: up and down
- 85h: up and left (Home)
- 89h: up and right (Page Up)
- 86h: down and left (End)
- 8Ah: down and right (Page Down)
- 8Ch: left and right
- 87h: up, down and left
- 8Bh: up, down and right
- 8Dh: up, left and right (Insert)
- 8Eh: down, left and right (Delete)
- 8Fh: all four

**A cursor key acts as soon as it is pressed**, so a chord delivers every
stage: pressing up and then left gives 81h and then 85h. Holding a cursor key
repeats it (seen, not in `check_reference.py`).

With shift add 10h, and with the space bar (which acts as Alt) add 20h: shift
with up is 91h, space with up A1h, space, shift and up B1h.

### Function keys

- C0h to C7h: F1 to F8
- D0h to D7h: shift with F1 to F8

The space bar with F1 to F8 gives no code: it asks for help on that key.

### Other keys, PC keyboard

- Up 81h, Down 82h, Left 84h, Right 88h
- Home 85h, End 86h, Page Up 89h, Page Down 8Ah
- Insert 8Dh, Delete 8Eh. `KB.H` says 8Bh and 8Ch, which is wrong.
- F1 to F8: C0h to C7h; F12: CBh
- Enter 0Dh, Escape 1Bh, Backspace 08h, Tab 09h, space 20h

### Braille keyboard: space, Escape, Enter and control codes

- The space bar alone: 20h. With shift: 1Bh (Escape).
- **There is no Enter key of its own.** F8 types Enter (0Dh) as long as your
  program leaves the function keys as it found them, see below.
- Space with dots 4, 5 and 6, let go, then a letter gives that letter's control
  code: `m` 0Dh (Enter), `h` 08h (Backspace), `i` 09h (Tab).
- Space with `v` (dots 1, 2, 3, 6) turns capitals on, space with `m` off (not
  checked here; from `hardware-map.md`).

### Keys the system takes itself

Your program never sees these (checked, the battery one excepted):

- F9, the MODE key (space with dot 1, or F9 on a PC keyboard), opens the MODE
  menu.
- F10, Where-Am-I (space with dot 4), says the `WHERE` string.
- Space with dots 1, 2: battery. Space with dots 4, 5: self-check. Space with
  dots 1, 4, 5 (from `hardware-map.md`), or F11 on a PC keyboard: ROM
  information.

## The function keys before you change anything

A program started by "Run Disk Program" finds the keys set up to type text,
not to give the codes above (checked):

- F1 to F5 type nothing
- F6 types 08h (Backspace), F7 07h, **F8 0Dh (Enter)**
- shift with F6 types 19h, shift with F7 14h; the other shifted keys nothing

So a program that only reads lines or waits for Enter can leave them alone.
One exception was seen: when F1 was the first function key the program read,
it gave three unrelated bytes, those at address 0000h.

## Choosing what the function keys do

To use F1 to F8 yourself, set these at the start. Addresses are Standard model
(appendix A), checked.

- C622h `FK_TABLE`: what the keys type. **0 gives the plain codes above.**
  F8 then arrives as C7h, so **accept C7h as Enter too**, or your braille users
  lose their Enter key.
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

## Keys typed ahead

A key that is waiting can be lost when your program says something before it
reads the key (checked: console control 11 saw the key, the program spoke, and
the key was gone). Read first, then speak. Read **every** key that is waiting
before you speak: a chord of cursor keys delivers several codes in a row, and
speaking after the first can lose the rest. Keys pressed while the machine is
talking can be lost too.

## Echo and braille grade

Source: appendix A.

- C836h key echo: 0 click, 1 characters, 2 words. Checked: with 2 the word is
  spoken when you type the space after it. The other two were not checked.
- C835h braille grade, 0, 1 or 2. Not checked.
- C839h nonzero: no click on cursor keys. Not checked.
