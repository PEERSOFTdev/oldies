# Instructions for agents

This repository is Peer's Oldies, software for the Eureka A4, a portable CP/M
computer for blind people. A development kit for writing and changing Eureka
programs is being built in `devkit/`. Read `HANDOFF.md` for its state; this
file grows into the full guide in step 5.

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
- **No third-party material.** Do not copy the Eureka A4 Technical Manual, its
  developer disk or the ROM into the repository. State technical facts in your
  own words and name the chapter they come from.
- **The emulator is a separate project.** Use it, do not edit it.
- **No ROM, no verification.** Without the ROM or the emulator's probe, report
  the program as not verified; never count that as a pass.
- **Language.** Developer documentation and code comments are in English, in
  Czech only when the developer asks. Existing Czech documents stay Czech.
- **Where things go.** Sources in `source/`, programs in `comprog/`, data in
  the matching directory, with a paragraph in `list.txt` and `list.utf8.txt`.
- **Style.** When changing an existing program, follow its style.

## Building and checking programs

`devkit/tools/a4build.py --help` builds Turbo Pascal, PAsm and GNU as sources
and runs `.com` files inside the emulator. All but the gas build need `A4ROM`
and `EA4_EMULATOR`. Exit status 2 means nothing was verified. Read the guide
of the toolchain you use in `devkit/toolchains/`. Never use undocumented Z80
instructions: they end the program on the Eureka.

## Programming the machine

Read `devkit/reference/README.md` before writing Eureka code. Constants are in
`devkit/include/`. After changing a probe, an example, an include file or a
"Checked" mark in the reference, run `devkit/tools/check_reference.py` (needs the ROM).

## Tests

Run `./run-tests`. It checks an exact test count; raise `EXPECTED` in it when
you add tests.
