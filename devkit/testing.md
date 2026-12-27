# Testing a program in the emulator

`tools/a4build.py run` starts a `.com` file from a scratch diskette and checks
what the Eureka says. Test the failures too, not only the good case.

```
python3 devkit/tools/a4build.py run OUT/shop.com --keys keys.txt \
    --expect "New item" --expect "Added" --save AFTER
```

- `--expect` words must be spoken; repeat it for several, in that order.
  Spaces and full stops are ignored, since speech breaks anywhere. Choose words
  only your program says: what you type is spoken back and counts too.
- `--file DATA` puts a file on the diskette, byte for byte. Make a text file
  with `tools/kam.py pack` first.
- `--args "A.TXT"` gives a command line. The program then starts from the
  command processor, `a4lib_13/ccpcs.com`, instead of "Run Disk Program".
  Keep it under about 80 characters: a line of 90 did not start the program.
- `--keys SCRIPT` presses keys, see below.
- `--save DIR` copies the diskette's files out after the run.
- `--budget N` allows more instructions for each wait in a slow program.

## The key script

One step a line, in UTF-8.

- `?text` waits until the Eureka says the text. It hears only what no earlier
  step has reported: a key step already waits for the answer to that key, so
  waiting for the same words again fails.
- `spin:10000000` lets it finish talking. **Put it after a `?text` and before
  the keys:** a key pressed during speech is lost.
- `.` waits until the machine is quiet. Use several after a slow action.
- Any other text is typed; `~` is Enter and `\e` is Escape.
- `+f1` to `+f8`, `+ku`, `+kd`, `+kl`, `+kr`, `+b1` to `+b6`, `+bs` (space)
  and `+bh` (shift) press and hold a braille keyboard key; `-b` releases all.
  A cursor key is `+kd` then `-b`: plain `kd` types two letters.
- `kXX` sends one key code in hexadecimal, such as `kC0` for F1.

For example, add an item to the shopping list, ending the line with F8, and
leave:

```
?Items
spin:10000000
+f1
-b
spin:10000000
milk
spin:10000000
+f8
-b
.
.
.
\e
.
.
```

## Limits

- A run shows the emulator's behaviour on the ROM you have. It is not real
  hardware.
- Exit status 2 means nothing was verified.
- For anything these options cannot do, `tools/check_reference.py` shows how to
  drive the emulator from Python.
