# Speech

The user of a Eureka program hears it and sees nothing. Anything a program
does that is not said did not happen for them.

## Ways to speak

Source: manual ch. 9, 10, 14.

- **Ordinary console output** (BDOS 2 and 9, BIOS entry 4, which is Pascal `bios(3,c)`, and Pascal `write`).
  Characters collect in a buffer and are spoken when a control character such
  as a carriage return arrives or the buffer fills (80 to 90 characters).
  Checked: text without a carriage return stays silent.
- **Console control 0** says a whole string at once. Checked.
- **Speech device** output and control, see
  [BIOS and devices](bios-devices.md).

So end every message with CR (13), or use the control call.

Accented letters are spoken correctly through BDOS 2, 6 and 9 on the Czech ROM
(checked).

## Writing messages

- Use the language the program's user expects. The voice belongs to the ROM:
  a Czech ROM reads English words by Czech rules, and the other way round.
- Czech text is in the Kamenický code page, as everywhere on the machine.
- Keys typed while the machine is still speaking can be lost. Say what you
  want before you wait for input, and keep it short.

## Commands inside the text

Text containing `!%` followed by a letter and a number changes the voice
instead of being read. Source: manual ch. 14. Checked through BIOS output,
one command at a time: C, D, G, M, N, O, S and X each change the variable
listed. The sounds of E, F, P, T and W were not checked.

- `!%M0` to `!%M3` punctuation read: none of the usual marks, some, most, all
  with spaces (variable at C837h)
- `!%N0` digits one by one, `!%N1` as numbers (default), `!%N2` numbers
  always (C838h)
- `!%C1` count repeated characters (C4D6h)
- `!%S1` spell everything (C4D7h)
- `!%D1` read `- * / ^` as arithmetic (C4D8h)
- `!%G1` group equal digits, as in "triple two" (C4D9h)
- `!%O1` read zero as the letter (C4DAh)
- `!%X1` spell with the radio alphabet (C4DBh; the manual prints another
  address)
- `!%P48` to `!%P70` pitch, high to low; `!%P0` default
- `!%E0` to `!%E19` a click or beep
- `!%Tf1:f2:f3:f4/length*wave` a tone of up to four voices, frequencies about
  500 to 5000
- `!%W` with a number, a pause
- `!%F` followed by phoneme codes (the manual's own code; English)

The addresses are those of the Standard model. A command stays in effect, so
**put a setting back** when your program changes one.

## Reading and setting the parameters

Source: manual ch. 10. Checked (Standard): reading, and setting the
punctuation field and putting the old value back.

Speech control 4 returns the settings in HL, control 5 sets them from DE. Each
field has its value bits and above them one "enable" bit: set only changes
fields whose enable bit is 1, and get returns all enable bits as 1.

- bits 0 and 1 punctuation, bit 2 its enable
- bits 3 and 4 numbers, bit 5 enable
- bit 6 counting, bit 7 enable
- bit 8 grouping, bit 9 enable
- bit 10 zero, bit 11 enable

The defaults read back as 0AACh.

In Turbo Pascal, on a Standard model:
`settings := bioshl(21, $0404);`
Setting them needs DE, which `bios` and `bioshl` cannot load, so it takes
`inline` code.

## Clicks and single characters

Source: manual ch. 14. Not checked.

Console control 12 says one character immediately. The codes 10 to 19 given to
the speaking of single characters make key click sounds rather than speech.
