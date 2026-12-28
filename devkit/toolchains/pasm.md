# PAsm: assembly on the Eureka

PAsm is this collection's assembler (`comprog/pasm/pasm.com`, source
`source/pasm/pasm.pas`, version 1.30). **It is the choice for writing on the
Eureka itself**, or when the GNU binutils cannot be had. On a PC, prefer
[GNU as](gnu-as.md). The Czech description is in `list.txt`.

## Building

On the Eureka: run `PASM` and give the name of the source, extension `.ASM`.
It writes a `.COM` of the same name. With `/I` it writes a `.INC` file of
`InLine` code for Turbo Pascal instead; a command line needs a command
processor, such as `a4lib_13/ccpcs.com`.

On a PC, in the emulator:

```
python3 devkit/tools/a4build.py pasm devkit/examples/pasm/hello.asm --out OUT
python3 devkit/tools/a4build.py run OUT/hello.com --expect "Hello"
```

The messages name the line, as in `Error: jump too far by -75 bytes in line
202 column 1`. A failed run still leaves an empty `.COM`.

**Use 1.27 or newer for the value 8000h.** Older copies, which may still be on
a Eureka, stop without a message on it and leave an empty `.COM`.

## The language

- Z80 and Z180 mnemonics, one instruction to a line, comments after `;`.
- Constants are written `EQU name,value`.
- Labels end with a colon.
- Letter case is ignored in names, so `next` and `NEXT` are the same.
- Names and numbers are up to 20 characters. From 1.30 a longer one is an
  error, also a longer Pascal expression under `/I`; before, the rest was cut
  off, so two long labels could be one.
- How many labels fit depends on their length, from 1.30: about 870 of 6
  characters, about 340 of 20 (1.29: 362 of any length).
- Numbers: decimal; `$1F` or `1FH` hexadecimal, the second form starting with
  a digit (`0BH`); `101B` binary.
- Strings and characters in apostrophes: `DB 'text',0`.
- **Expressions run strictly left to right** and have no parentheses: `2+3*4`
  is 20.
- Operators: `+ - * /`, `%` remainder, `<` and `>` shifts, and `!` before one
  operand, which turns over its 16 bits (from 1.28): `!0` is `$FFFF`. Sums are
  not wrapped, so `!0+1` is out of range.
- `$` is the address of the current instruction.
- `DB` bytes, `DW` words, `DS count,fill` space, which **is stored in the
  file**. For a large buffer use the memory after the program instead.
- `ORG` sets the address; without it the program starts at 0100h.
- `EX AF,AF'` may be written with its apostrophe from 1.29. Older copies hang
  on it; `EX AF,AF` works in all.
- A relative jump takes `$` or a label as an address and a plain number as a
  distance (from 1.29; before, a number earlier in the source could confuse
  `JR $`). With `/I`, a relative jump cannot reach a Pascal name.
- Anything left after an instruction's operands is an error. Up to 1.28 it
  was ignored, so `LD A,5,6` gave `LD A,5`.
- The items of `DB` and `DW` need commas between them, from 1.30. Up to 1.29
  `DB 1 23` gave 1 and 3, and `DB 'a''b'` only the `a`. A quote cannot be
  doubled inside a string: write its code, 39. `''''` alone is one quote.
- Put a blank after an instruction's name. From 1.30 anything else there is an
  error; before, the character was lost and `JR-5` jumped forward. So is a
  line that starts with such a character, such as `.DB 1` or a ruled line
  without `;`, which used to be skipped.
- With `/I`, a Pascal name in `DW` gives its address; `DB` cannot take one.
  Up to 1.29 the items after it repeated the name, and `DB` put out 0.
- In `LD`, `I` and `R` are registers, so they cannot be names there.

There are no include files, macros or conditions. Paste what you need at the
end of the source: `devkit/include/eureka-pasm.asm` (constants and BIOS calls)
and `fileio-pasm.asm` (file functions), then delete what you do not use.

## Beware: undocumented instructions

PAsm also accepts the undocumented Z80 instructions, such as those with `IXH`.
**Do not use them.** The Eureka's processor does not run them: reaching one
ends the program.

## PAsm's own examples

Next to the assembler in `comprog/pasm/`, with Czech comments, in the
Kamenický code page (read them with `tools/kam.py cat`):

- `bios.asm`: how to use BIOS and BDOS calls.
- `pdemo.asm`: a tour of what the assembler accepts. **Assemble it only**:
  running the result will probably hang or reset the Eureka.
- `tb.asm`: TB, a small but complete file viewer.

All three assemble with PAsm 1.30; they were not run.

## The example

`devkit/examples/pasm/hello.asm` says one sentence through BDOS and ends with
BDOS call 0. Note that a BDOS call keeps no registers, and that nothing is spoken
until the carriage return.

`keycode.asm` beside it says the code of each key, Escape ends. It is written
compact, and shows how to take the function and cursor keys over and give them
back.
