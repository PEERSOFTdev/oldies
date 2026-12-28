# Conventions

Two questions: how a program should behave on the Eureka, and how its source
should look.

## How a Eureka program behaves

The user hears the program and sees nothing. The programs of this collection
share these habits, and new ones should keep them.
`examples/tp/shop.pas` shows them in Turbo Pascal, `examples/gas/menu.s` in
assembly.

**Say what happens.**

- Announce the program when it starts.
- Confirm every action: "Added.", "Cancelled.", "Kept."
- Say every failure in plain words. A failure the user cannot notice is a bug.
- Keep messages short, and end each with a line end, or it stays unspoken.
- Mark the end of a list with a tone, so that it differs from a repeated item.
- **Let the way of leaving tell how it went.** After an expected end, leave so
  that the system says "ahoj" ("bye" on an English Eureka): `bdos(0)` in
  Pascal, BDOS call 0 in assembly. It replaces a goodbye of your own.
- When an error ends the program, say what happened and leave silently: `halt`
  in Pascal; in assembly, put a nonzero value in A and `jp 0`. See
  [ending a program](reference/bios-devices.md#ending-a-program).

**Use the system's own routines before writing your own.** They speak the
ROM's language, behave as the built-in programs do, and spare you the code.
They are console device controls
([reference](reference/bios-devices.md#device-calls)); in Turbo Pascal take
them from `a4lib_13/conlib.inc` (after `ldecl.inc`).

- Yes or no: `Con_Ctl_GetYN`, in assembly `eu_getyn`. It takes only Y as yes,
  repeats on `?`, and can say "Command cancelled" after anything else.
- A cancelled action: `Con_Ctl_Cancel`.
- "Please wait" before something slow: `Con_Ctl_Wait`.
- A file name: `Con_Ctl_Fn`, which says the dot too.
- A line of text: `GetLine`, or BDOS call 10. Escape gives a line holding only
  1Bh: treat it as cancelled.
- One key, in upper case: `Con_Ctl_GetUKey`.
- A number within limits: `AskNumber`, which speaks your prompt and the
  limits and returns false on an empty line or Escape. `ReadNumber` is for a
  number the program cannot go on without: it asks until it gets one.

Write your own only when these do not do what you need, and say why.

**Keys.**

- Escape leaves the program, or the question being asked. An empty line cancels.
- Up and down walk through items; function keys are commands.
- **Accept F8 (C7h) as Enter** wherever Enter is accepted: a braille keyboard
  has no Enter key once you take the function keys.
- Give each function key a help text (space with the key), and set the
  Where-Am-I string (space with dot 4).
- Read a key first and speak afterwards: a key typed while the machine talks
  can be lost.

**Care.**

- Ask before destroying anything, and take only a clear yes; the system's
  yes-or-no prompt does exactly that.
- Save after every change: the machine can be switched off at any moment.
- Put back whatever you changed in the system before ending.
- The system variable addresses used here are those of the Standard model. Say
  in the program if it needs that model.

**Language.** Use the language of the people who will use the program; the
voice belongs to the ROM. Keep the messages together at the top of the source,
so that they are easy to translate.

## Changing an existing program

Follow the style that is there, even where this page says otherwise. The
collection is mostly written **compactly: no indentation, very few comments**,
keywords in lower case, short helpers such as `getkey`, messages in Czech. This
is deliberate. These programs were written to be typed and edited on the Eureka
itself, where every space and comment has to be typed and listened through.

So do not reindent or comment code you were not asked to change, and keep your
additions in the same manner. Edit Eureka text files only through
`tools/kam.py`, as `AGENTS.md` says.

## Writing a new program

**Choose the style by where the program will be edited.** For editing on the
Eureka, write compactly as the collection does, and put the explanation in the
program's documentation. For editing on a PC, use the style below, which is
easier for newcomers to follow. Ask if it was not said.

Turbo Pascal:

- Indent by two spaces. `begin` ends the line it belongs to.
- Lower-case keywords, `CamelCase` for your own names.
- Constants for key codes, limits, file names and messages.
- Comment why, not what, in `{ }`.
- Check input and output with `{$I-}` and `IOResult`.

Assembly:

- Labels in the first column, instructions indented by a tab, operands after
  another tab. Lower case in GNU as; PAsm ignores case, so follow the file.
- Names in `lower_case`, constants in `UPPER_CASE`.
- Say above each routine what it takes, returns and changes.
- Use the constants of `include/` instead of bare numbers.
- A BDOS or BIOS call keeps no registers: push what you need.

File names:

- At most 8 characters and 3 of extension; **7 for a Turbo Pascal source**.
- Sources `.pas` and `.asm` as in the collection; `.s` for GNU as.

## Where things go

- Sources in `source/`, in a folder of their own when there are several files.
- Programs in `comprog/`.
- Data in the folder of its kind, such as `music/` or `graphics/`.
- A paragraph about the program in `list.txt` and `list.utf8.txt`, and a line
  in `whatsnew.txt` and `whatsnew.utf8.txt`.
- Files are stored as the Eureka reads them: Kamenický, CR LF.
- The programs under `devkit/examples/` are teaching examples, not part of the
  collection.
