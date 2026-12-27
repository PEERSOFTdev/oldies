# Instructions for agents

This repository is Peer's Oldies, software for the Eureka A4, a portable CP/M
computer for blind people. The development kit in `devkit/` is for writing and
changing Eureka programs. `devkit/README.md` shows how to set it up;
`HANDOFF.md` holds the state of the kit itself.

## Hard rules

- **Never edit a Eureka text file directly.** Sources and documents of the
  collection use the Kamenický code page, CR or CRLF line ends and Ctrl-Z
  padding. The exceptions, which are UTF-8 and edited directly, are
  `README.md`, `THIRD-PARTY.md`, `LICENSE`, `list.utf8.txt`,
  `whatsnew.utf8.txt`, `.gitattributes`, `AGENTS.md`, `CLAUDE.md`,
  `HANDOFF.md`, `run-tests`, `.github/`, `.beads/` and `devkit/`.
  `kam.py` is for text only: tokenised `.bas`, `.mel`, `.grf`, `.com` and
  other binary files are not edited this way. For a Eureka text file, edit a
  UTF-8 copy and pack it back:
  1. `python3 devkit/tools/kam.py unpack source/x.pas WORK/x.pas`
  2. edit `WORK/x.pas`
  3. `python3 devkit/tools/kam.py pack WORK/x.pas source/x.pas --like source/x.pas`

  Characters such as `␘` stand for control bytes of the original; keep them.
  A **new** Eureka text file is written the same way, without the original:
  `python3 devkit/tools/kam.py pack WORK/new.pas source/new.pas`. Packing it
  again needs `--like source/new.pas`. The rule covers `.s` files in `source/`
  too, also when they are maintained on a PC; `a4build.py gas` reads both.
  `list.txt` and `whatsnew.txt` are made from their UTF-8 copies, so edit the
  copy and run `python3 devkit/tools/kam.py pack list.utf8.txt list.txt
  --like list.txt`.
- **No third-party material.** Do not copy the Eureka A4 Technical Manual, its
  developer disk or the ROM into the repository. State technical facts in your
  own words and name the chapter they come from.
- **The emulator is a separate project.** Use it, do not edit it.
- **No ROM, no verification.** Without the ROM or the emulator's probe, report
  the program as not verified; never count that as a pass.
- **Language.** Developer documentation and code comments are in English, in
  Czech only when the developer asks. Existing Czech documents stay Czech.

## Before writing a program

- Read `devkit/conventions.md`: how a Eureka program behaves and how its
  source looks. `devkit/examples/tp/shop.pas` and `devkit/examples/gas/menu.s`
  show it.
- Ask, if it was not said: in which language the program should speak, and
  whether its source will be edited on the Eureka (compact) or on a PC.
- Read `devkit/reference/README.md`, then the pages the task needs. Constants
  are in `devkit/include/`, Turbo Pascal libraries in `a4lib_13/`. A fact
  marked "Not checked" may be wrong: test it before relying on it.

## Choosing the toolchain

- Changing a program: keep its language and its style.
- New program: Turbo Pascal unless it needs assembly.
- New assembly: GNU as. PAsm when it is to be edited on the Eureka, or when the
  developer asks for it.

Read the guide of the toolchain in `devkit/toolchains/`. Never use
undocumented Z80 instructions: they end the program on the Eureka.

## Building and checking

`devkit/tools/a4build.py --help` builds all three and runs `.com` files inside
the emulator. All but the gas build need `A4ROM` and `EA4_EMULATOR`. Exit
status 2 means nothing was verified. `devkit/testing.md` tells how to press
keys, give files and a command line, and read back what was written.

## Where things go

Sources in `source/`, programs in `comprog/`, data in the matching directory,
with a paragraph in `list.txt` and `list.utf8.txt` and a line in `whatsnew.txt`
and `whatsnew.utf8.txt`.

## Done means

1. The program builds without warnings.
2. It was run in the emulator and said what it should, including when
   something goes wrong; or you said plainly that it was not verified.
3. Its documentation is updated.
4. You told the developer what you could not test, such as real hardware or
   the Advanced model.

## Changing the kit itself

Run `./run-tests`. It checks an exact test count; raise `EXPECTED` in it when
you add tests. After changing a probe, an example, an include file or a
"Checked" mark in the reference, run `devkit/tools/check_reference.py` (needs
the ROM).
