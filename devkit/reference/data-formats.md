# Data formats

Source: manual appendix D, the sources of this collection, and the ROM. Each
section says how it was confirmed:

- **Checked**: shown in the emulator by `devkit/tools/check_reference.py`.
- **Collection**: `devkit/tests/test_formats.py` reads the collection's own
  files this way. It shows what the files look like, not that the machine
  accepts a new one.
- **Not checked**: from the manual or existing code only.

Numbers of two bytes are stored low byte first. A CP/M file is a whole number
of 128 byte records, so most files are padded at the end.

**Stop at the first 1Ah in text files.** Turbo Pascal writes its whole buffer
when it closes a file, so old data can follow the 1Ah (collection:
`music/computer.sng`).

## Text documents

The word processor's own files. Not checked.

- Lines end with CR (0Dh) alone. Some other programs expect CR LF; an Advanced
  model saves CR LF.
- A line broken by the word processor ends with 8Dh, a "soft" CR. The text
  files of this collection also hold 18h inside lines, the soft line break of
  the Eureka's editor (the maintainer). `tools/kam.py` shows it as `␘`.
- A Standard model writes the spaces of a left margin as A0h.
- Bold 02h, underline 13h, superscript 14h, subscript 16h, italics 19h. The
  same code switches the attribute on and off.
- The file ends with 1Ah.

In the Kamenický code page 8Dh and A0h are also letters (A0h is á). How a Czech
machine tells them apart is not known here.

## BASIC programs (.BAS, the built-in BASIC)

Checked on a Standard model: BASIC loads and runs a file built on a PC, and
saves the same layout.

1. One byte: C2h (Standard) or E2h (Advanced). Each model loads only its own.
2. Two bytes: the length of what follows, including the two zeros at the end.
3. The lines.
4. Two zero bytes.

A line is: two bytes of link to the next line, two bytes of line number, the
text, and a zero byte. The link is recalculated on loading, so any value but 0
will do. BASIC itself writes 0101h plus the offset of the next line from the
first.

In the text, each keyword is one byte from 80h up, and everything else is
stored as typed. `10 PRINT "A"` is, after the header:
`0B 01 0A 00 96 20 22 41 22 00`.

**The token values** of a Standard model are in `source/asc2bas.pas`, a
converter from text to `.BAS` that runs on the Eureka. Use its names: the ROM
spells them `LDE`, `TIME$` and `DATE$`, where the manual has LGD, TIME and DATE
(checked). The Advanced model numbers its tokens differently; they are not
listed here.

Files saved by BASIC can have more bytes after the two zeros, and a length that
counts them (collection).

To make a program without a token list, type it into BASIC, in the emulator or
on the machine, and `SAVE` it.

The `.mbs` files in `m_bas/` are a different thing: programs for Microsoft
BASIC under CP/M.

## Music (.MEL, the music composer)

Checked: the composer loads a file built on a PC. In the composer, Shift+F5
loads from the disk. Collection: the layout of the header, records and bars.
The meaning of pitches and lengths is not checked.

Three bytes of header:

1. Key, 0 to 11: C, G, D, A, E, B, F#, C#, Ab, Eb, Bb, F.
2. Tempo, 0 to 6: presto, vivace, allegro, moderato, andante, adagio, lento.
3. Instrument, 0 to 2: organ, flute, trumpet.

Then records of 8 bytes, one for each position in the music. The music ends at
a record whose first four bytes are 0.

**A note record** has four pitch bytes, one per voice, then four length bytes
in the same order.

- Pitch: bits 0 to 5 are the note, 1 to 47, 0 for none. Bit 6 is a rest on the
  upper stave, bit 7 a rest on the lower one. The manual gives the range as F6
  down to F1. **1 to 23 are the upper stave, 24 to 47 the lower one**
  (`source/sm.pas`, which splits a song into its two staves).
- Note names are inferred from that and the manual's range, not checked. Each
  stave counts down one staff step at a time: the upper from 1 = F6 to 23 = E3,
  the lower from 24 = A4 to 47 = F1. The staves therefore overlap in pitch.
  Read so, the first chords of `music/country.mel` are a C chord: 16, 14, 11
  are E4, G4, C5, and 36, 32 are C3, G3.
- Length: bits 0 to 2 are 1 whole, 2 half, 3 quarter, 4 eighth, and so on to
  7 for a sixty-fourth. Bits 4 and 5 are the accidental: 0 none, 1 natural,
  2 sharp, 3 flat. Bit 7 makes the note dotted.

**A bar record** starts with FFh. Its last byte says what kind: FFh end of
repeat, FEh start of repeat, FDh first time only, anything lower a plain bar.

**A change of settings** is two bar records in a row, the second one ending in
a byte from 1 to 7. Its bytes 6, 7 and 8 are key, instrument and tempo: **the
order differs from the header**, and the tempo is one higher (1 is presto).
Every song in `music/` starts with such a pair, repeating the header. Other
pairs of bar records occur too, such as a bar followed by a repeat mark; they
change no settings.

A record starting with FEh holds ties, as the pitches in bytes 2 to 5, and also
counts as a bar (manual).

## Telephone directory (.TEL)

Not checked. Records of three fields: name, number, address. Two forms:

- First byte D4h, then the length of the directory in two bytes. The last
  character of each field has bit 7 set; an empty field is the byte 80h.
- First byte F4h, then the length. Each field ends with 0, and FFh follows the
  last record. The manual calls this the Japanese form.

`source/sdf_tel.pas` writes the F4h form; its length counts everything after
the three header bytes, the FFh included. Accented Kamenický letters have bit 7 set already, so the D4h form cannot
hold them.

## Diary (.DIA)

Not checked. No header. Each entry is five bytes, then the message with bit 7
set on its last character:

1. Year minus 1900, 85 to 184.
2. Month.
3. Day.
4. Hour, 0 to 23.
5. Minute.

A year byte of 0 ends the diary. Entries are in order of time.

The manual also describes a second form, for machines whose letters use bit 7:
the message ends with the byte FFh instead. Which form a Czech machine writes
is not checked; with the bit 7 form, accented letters would end a message
early.

## Database (.DEF and .DAT)

Not checked.

`.DEF` is a text file, one field to a line: `name: type index length`.

- type: `ST` string, `DA` date (4 bytes), `TE` telephone number (20 bytes).
- index: `I` indexed, `N` not.
- length: for `ST` only. In a record the field takes one byte more, for the
  zero that ends it.

`.DAT` has a header of 128 bytes:

1. 4 bytes: time of the last change, in seconds since 1970.
2. 2 bytes: number of records, deleted ones included.
3. 2 bytes: size of a record.
4. 2 bytes: number of deleted records.
5. 2 bytes: number of the first deleted record.

The rest is used internally. Records follow from offset 128, numbered from 0.
Each starts with two bytes: FFFFh for a live record, otherwise the number of
the next deleted one. A record's size is 2 plus the sizes of its fields.

`DATABASE.LST` holds the name of the database in use. The index files (`.X0`,
`.X1`) are not described.

## Saved screen

Not checked. 24 rows of 80 characters. A Standard model writes no line ends, an
Advanced one writes CR LF after each row.

## Formats of this collection's programs

### .GRF, drawings of GRAPH.COM

Source `source/graph.pas`. Collection.

A drawing is 65 columns by 65 rows. The file is the rows, each ending with CR
and no LF, with 1Ah after the last. A cell is one byte: a character, a box
drawing code, or 7Fh for empty. The program as it is now leaves out empty cells
at the end of a row, but `graphics/kalkul.grf` has all rows full width, so
accept both.

What follows from how the program saves and loads:

- A wholly empty row is not written, so the rows below it move up.
- Loading starts at the current row and does not clear the drawing first.
- A file you generate with all 65 rows of 65 cells keeps its empty rows, and
  loaded at the first row it replaces the old drawing completely.

### .SNG, songs of SING.COM

Source `source/sing.pas`. Collection.

A text file with CR LF line ends:

1. Pause between tones, in milliseconds.
2. Length of a tone, in milliseconds.
3. Instrument, 0 to 9.
4. Number of syllables, n, at most 1000.
5. n lines, one syllable each, at most 12 characters.
6. n lines, one note each.

The notes: `c d e f g a h` and `m` for the high c; `č ď š ň % á ť` for the
sharps of c, d, e, f, g, a, h; `x n y` for high c sharp, d and d sharp; `p` for
a rest. They are Kamenický bytes. The program accepts `ě` when typing but does
not play it, and plays `š` but refuses it when typing.

### .SAV, chords of KLAVIR.COM

Source `source/klavir.pas`. Collection. A Turbo Pascal typed file with one
record:

1. 4 bytes: Turbo Pascal 3's header, record count (1) and record size (67).
2. 1 byte: instrument, 0 to 9.
3. 2 bytes: length of a chord in milliseconds.
4. 64 bytes: eight chords of four frequencies in hertz, two bytes each, 0 for
   silence. The chords are those of F1 to F8.
