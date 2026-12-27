#!/usr/bin/env python3
"""Build Eureka A4 programs, and run them inside EurekaA4Emulator.

  a4build.py tp   SOURCE.pas [INCLUDE ...] --out DIR
  a4build.py pasm SOURCE.asm --out DIR
  a4build.py gas  SOURCE.s [SOURCE.s ...] [-I DIR] --out DIR
  a4build.py run  PROGRAM.com --expect TEXT [--keys SCRIPT] [--file DATA]
                  [--args "COMMAND LINE"] [--save DIR]

gas needs only GNU binutils for Z80.  The others run in the emulator:
  A4ROM         the Eureka A4 ROM image
  EA4_EMULATOR  an EurekaA4Emulator checkout with bin/diag_probe.exe built

Exit status: 0 success, 1 the build or the run failed, 2 nothing was verified
(something needed for it is missing).
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import kam

REPO = Path(__file__).resolve().parents[2]
TPA = REPO / "a4lib_13" / "tpa.com"
TURBO_MSG = REPO / "a4lib_13" / "turbo.msg"
PASM = REPO / "comprog" / "pasm" / "pasm.com"
INCLUDE = REPO / "devkit" / "include"
BINUTILS = "z80-unknown-coff-"
GAS_SUFFIXES = (".s", ".inc")

# Upper limit of instructions the probe may spend on one wait.  A failed build
# never prints the awaited message, so it may cost all of it.
TP_BUDGET = 600_000_000
PASM_BUDGET = 60_000_000
RUN_BUDGET = 60_000_000
# Lets a spoken prompt finish.  A key typed during speech is lost, and the
# probe's "." waits for the console only (HANDOFF.md 6.6).
SPEECH_PAUSE = "spin:10000000"
FAILED_WAITS = ("[NEDOCKAL SA]", "[nezastavil sa na vstupe]")

_NAME = re.compile(r"[A-Z0-9_$-]{1,8}(\.[A-Z0-9_$-]{1,3})?")


class NotVerified(Exception):
    pass


class BuildFailed(Exception):
    pass


def disk_name(path):
    """The CP/M name a host file gets on the emulated diskette."""
    name = Path(path).name.upper()
    if not _NAME.fullmatch(name):
        raise BuildFailed(f"{Path(path).name} is not a CP/M 8.3 file name")
    return name


def disk_text(data):
    """A source file as the Eureka reads it.

    Files of the collection are already in that form and are copied as they
    are.  Text written on a PC, with UTF-8 letters or bare LF, is converted.
    """
    body = kam.split_tail(data)[0]
    pc_line_ends = b"\n" in body and b"\r" not in body
    if body.isascii() and not pc_line_ends:
        return data
    try:
        text = body.decode("utf-8")
    except UnicodeDecodeError:
        return data
    try:
        return kam.encode(text)
    except kam.KamError as error:
        raise BuildFailed(str(error)) from None


def _converted(convert, path):
    """``convert`` of the file's bytes, with its name on a failure."""
    try:
        return convert(path.read_bytes())
    except BuildFailed as error:
        raise BuildFailed(f"{path.name}: {error}") from None


def gas_text(data):
    """A source file as GNU as needs it, with strings in the Eureka's code.

    gas copies the bytes of a string as they are, so UTF-8 text must become
    Kamenický.  It does not take CR alone as a line end, nor the Ctrl-Z.
    """
    body = kam.split_tail(data)[0]
    try:
        body = kam.split_tail(kam.encode(body.decode("utf-8")))[0]
    except UnicodeDecodeError:
        pass  # already in the Eureka's code
    except kam.KamError as error:
        raise BuildFailed(str(error)) from None
    return body.replace(b"\r\n", b"\n").replace(b"\r", b"\n")


def _tool(cwd, name, *args):
    try:
        done = subprocess.run([BINUTILS + name, *map(str, args)], cwd=cwd,
                              capture_output=True, text=True, errors="replace")
    except FileNotFoundError:
        raise NotVerified(f"{BINUTILS}{name} is not installed") from None
    if done.returncode:
        raise BuildFailed(done.stderr.strip())


def build_gas(sources, out, includes=()):
    """Assemble and link into OUT/name.com, named after the first source.

    The first source comes first in memory, so execution starts in it.  Files
    to .include are looked for beside the sources, in `includes`, and in
    devkit/include.  Leaves a listing per source and a map file in OUT.
    """
    sources = [Path(source) for source in sources]
    stem = disk_name(sources[0].with_suffix(".com")).partition(".")[0].lower()
    if len({source.stem for source in sources}) != len(sources):
        raise BuildFailed("two sources have the same name")
    out = Path(out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="a4build-") as work:
        work = Path(work)
        search = []
        unconverted = {}  # stand-in path, as gas names it -> what to say
        folders = [*(source.parent for source in sources), *map(Path, includes)]
        for number, folder in enumerate(dict.fromkeys(folders)):
            copy = work / str(number)
            copy.mkdir()
            search += ["-I", copy.name]
            for path in folder.iterdir():
                if path.is_file() and path.suffix.lower() in GAS_SUFFIXES:
                    try:
                        text = _converted(gas_text, path)
                    except BuildFailed as error:
                        # Fails only the build that includes this file.
                        unconverted[f"{copy.name}/{path.name}"] = str(error)
                        quoted = str(error).replace("\\", "/").replace('"', "'")
                        quoted = quoted.encode("ascii", "replace").decode()
                        text = f'\t.error "{quoted}"\n'.encode()
                    (copy / path.name).write_bytes(text)
        objects = []
        for source in sources:
            # short relative names keep the temporary folder out of listings
            (work / source.name).write_bytes(_converted(gas_text, source))
            objects.append(f"{source.stem}.o")
            # without -march=z180 gas accepts instructions the CPU traps
            _tool(work, "as", "-march=z180", "--fatal-warnings", *search,
                  "-I", INCLUDE, f"-al={out / (source.stem + '.lst')}",
                  "--MD", "deps.d", "-o", objects[-1], source.name)
            # .incbin would take the stand-in's .error line for its data
            used = (work / "deps.d").read_text(errors="replace")
            used = re.split(r"(?<!\\)\s+", used.replace("\\\n", " "))
            for name in used:
                if name.replace("\\ ", " ") in unconverted:
                    raise BuildFailed(unconverted[name.replace("\\ ", " ")])
        _tool(work, "ld", "-Ttext=0x100", "--fatal-warnings",
              f"-Map={out / (stem + '.map')}", "-o", "p.elf", *objects)
        _tool(work, "objcopy", "-O", "binary", "p.elf", out / f"{stem}.com")
    return out / f"{stem}.com"


def answer(transcript, token):
    """The probe's report line for a token, or None."""
    for line in transcript.splitlines():
        if line.startswith(token.ljust(10) + " -> "):
            return line
    return None


def waited(line):
    return line is not None and not any(mark in line for mark in FAILED_WAITS)


def tp_tokens(stem):
    return ["kD6", ".", "TPA~", ".", f"{stem}~", "?řádek", ".", "ram"]


def tp_verdict(transcript):
    """None if Turbo Pascal compiled, otherwise what went wrong."""
    # Only the number and line: speech runs on into whatever is said next.
    error = re.search(r"Chyba \d+ v řádce \d+", transcript)
    if error:
        return error.group()
    if not waited(answer(transcript, "?řádek")):
        return "Turbo Pascal never reported the compiled line count"
    return None


def pasm_tokens(stem):
    # "@Generating" makes the probe print the console, with the echoed name.
    return [
        "kD6", ".", "PASM~", "?filename", ".", ".", SPEECH_PAUSE, ".",
        f"{stem}~", "@Generating", "?assembly complete", ".", "ram",
    ]


def pasm_verdict(transcript, stem):
    """None if PAsm assembled the named file, otherwise what went wrong."""
    error = re.search(r"Error: [^\[\n]*?column\s+\d+", transcript)
    if error:
        return " ".join(error.group().split())
    if "file not found" in transcript:
        return "PAsm did not find the source file"
    # The probe's "spin:" has discarded the prompt by now, so the console dump
    # starts with the echo.  A lost first letter must not pass as a shorter name.
    echo = answer(transcript, "@Generating")
    if not echo or not re.search(rf"\] [.: ]*{re.escape(stem)}\.+Generating", echo):
        return "PAsm did not echo the source file name it was given"
    if not waited(answer(transcript, "?assembly complete")):
        return "PAsm never reported that the assembly was complete"
    return None


CCP = REPO / "a4lib_13" / "ccpcs.com"


def run_tokens(stem, keys=(), arguments=None):
    """Probe tokens that start the program and drive it.

    A command line needs the command processor, so ``arguments`` starts the
    program from there instead of "Run Disk Program".
    """
    if arguments is None:
        start = ["kD6", ".", f"{stem}~"]
    else:
        start = ["kD6", ".", "CCP~", ".", ".", ".", f"{stem} {arguments}~"]
    # Not "?words": that misses what an earlier answer already held.  The
    # words are looked for in everything said, after the run.
    return [*start, *keys, *["."] * (5 if keys else 20)]


def key_script(text):
    """Probe tokens from a key script: one a line, "\\e" stands for Escape."""
    return [line.replace("\\e", "\x1b")
            for line in text.splitlines() if line.strip()]


def spoken(transcript):
    """Everything the machine said, without the probe's token labels."""
    said = []
    for line in transcript.splitlines():
        label, arrow, rest = line.partition(" -> ")
        if arrow:
            # a "spin:" token reports the probe's own counters, not speech
            rest = re.sub(r"\[citani BIOSu[^\]]*\]", "", rest)
            said.append(rest.replace("[nezastavil sa na vstupe]", "").strip())
    return " ".join(said)


def compact(text):
    """Speech may break anywhere, so compare without spaces and full stops."""
    return re.sub(r"[\s.]+", "", text)


def run_verdict(transcript, expect):
    """None if every wait happened and the words came in the order given."""
    if "[NEDOCKAL SA]" in transcript:
        return "something the run waited for was never said"
    said, position = compact(spoken(transcript)), 0
    for words in expect:
        found = said.find(compact(words), position)
        if found < 0:
            return f"the program never said {words!r}"
        position = found + len(compact(words))
    return None


def _host_path(value):
    """A path from the environment, which on WSL may be a Windows path."""
    if re.match(r"[A-Za-z]:[\\/]", value) and shutil.which("wslpath"):
        value = subprocess.check_output(["wslpath", "-u", value], text=True).strip()
    return Path(value)


def _windows_path(path):
    if not shutil.which("wslpath"):
        return str(path)
    return subprocess.check_output(["wslpath", "-w", str(path)], text=True).strip()


class Emulator:
    def __init__(self, environ=os.environ):
        for name in ("A4ROM", "EA4_EMULATOR"):
            if not environ.get(name):
                raise NotVerified(f"the {name} environment variable is not set")
        rom = _host_path(environ["A4ROM"])
        if not rom.is_file():
            raise NotVerified(f"no ROM at {environ['A4ROM']}")
        # the probe is a Windows program: it cannot open a WSL path
        self.rom = _windows_path(rom)
        self.probe = _host_path(environ["EA4_EMULATOR"]) / "bin" / "diag_probe.exe"
        if not self.probe.is_file():
            raise NotVerified(f"no probe at {self.probe}; build the emulator tests")
        if os.name != "nt" and not shutil.which("wslpath"):
            raise NotVerified("the probe is a Windows program; use Windows or WSL")

    def work_folder(self):
        """A scratch diskette folder the Windows probe can mount.

        It cannot mount a folder inside WSL, so WSL uses the Windows temp.
        """
        base = None
        if shutil.which("wslpath"):
            try:
                # /u: otherwise accented letters come in the OEM code page
                out = subprocess.check_output(
                    ["cmd.exe", "/u", "/c", "echo %TEMP%"],
                    cwd="/mnt/c", stderr=subprocess.DEVNULL,
                )
                base = _host_path(out.decode("utf-16-le").strip())
            except (OSError, UnicodeError, subprocess.CalledProcessError) as e:
                raise NotVerified(f"no Windows temporary folder: {e}") from None
        try:
            return tempfile.TemporaryDirectory(prefix="a4build-", dir=base)
        except OSError as error:
            raise NotVerified(f"no scratch folder in {base}: {error}") from None

    def sequence(self, folder, budget, tokens):
        """Run a probe sequence and return its report without the diagnostics."""
        command = [str(self.probe), self.rom, _windows_path(folder), "seq",
                   str(budget), *tokens]
        try:
            done = subprocess.run(command, capture_output=True, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as error:
            raise NotVerified(f"the probe did not finish: {error}") from None
        output = done.stdout.decode("utf-8", errors="replace")
        if done.returncode != 0:
            message = done.stderr.decode("utf-8", errors="replace")
            raise NotVerified(f"the probe exited {done.returncode}: {output}{message}")
        return output.split("=== Diagnostika")[0]


def _build(emulator, args):
    source = Path(args.source)
    stem, _, _ = disk_name(source).partition(".")
    if args.command == "tp" and len(stem) > 7:
        # TPA echoes an eight letter name and then does not find the file
        raise BuildFailed(f"{source.name}: Turbo Pascal finds only source "
                          "names of at most 7 characters")
    if args.command == "tp":
        tools = {"TPA.COM": TPA, "TURBO.MSG": TURBO_MSG}
        product = f"{stem}.COM"
        tokens, budget = tp_tokens(stem), args.budget or TP_BUDGET
    else:
        tools = {"PASM.COM": Path(args.compiler)}
        product = f"{stem}.COM"
        tokens, budget = pasm_tokens(stem), args.budget or PASM_BUDGET

    sources = [source, *map(Path, getattr(args, "includes", []))]
    files = {}
    for path in sources:
        name = disk_name(path)
        if name in tools or name in files or name == product:
            raise BuildFailed(f"{path.name} collides with another file on the disk")
        files[name] = _converted(disk_text, path)

    with emulator.work_folder() as work:
        work = Path(work)
        for name, path in tools.items():
            (work / name).write_bytes(path.read_bytes())
        for name, data in files.items():
            (work / name).write_bytes(data)
        transcript = emulator.sequence(work, budget, tokens)
        verdict = (tp_verdict(transcript) if args.command == "tp"
                   else pasm_verdict(transcript, stem))
        built = work / product
        if verdict is None and not (built.is_file() and built.stat().st_size):
            verdict = f"success was reported but {product} was not written"
        if verdict:
            print(transcript, file=sys.stderr)
            raise BuildFailed(verdict)
        out = Path(args.out)
        out.mkdir(parents=True, exist_ok=True)
        data = built.read_bytes()
        (out / product.lower()).write_bytes(data)
    print(f"Built {out / product.lower()}, {len(data)} bytes")


def _run(emulator, args):
    program = Path(args.program)
    stem, _, extension = disk_name(program).partition(".")
    if extension != "COM":
        raise BuildFailed("run needs a .com file")
    files = {f"{stem}.COM": program.read_bytes()}
    if args.args is not None:
        files["CCP.COM"] = CCP.read_bytes()
    for path in map(Path, args.file):
        name = disk_name(path)
        if name in files:
            raise BuildFailed(f"{path.name} collides with another file on the disk")
        # data goes in as it is: a text file must already be as the Eureka's
        files[name] = path.read_bytes()
    keys = []
    if args.keys:
        keys = key_script(Path(args.keys).read_text(encoding="utf-8"))
    tokens = run_tokens(stem, keys, args.args)
    if args.save:
        tokens.append("ram")        # written files reach the folder only now

    with emulator.work_folder() as work:
        work = Path(work)
        for name, data in files.items():
            (work / name).write_bytes(data)
        transcript = emulator.sequence(work, args.budget or RUN_BUDGET, tokens)
        if args.save:
            save = Path(args.save)
            save.mkdir(parents=True, exist_ok=True)
            for path in work.iterdir():
                if path.name.upper() not in (f"{stem}.COM", "CCP.COM"):
                    (save / path.name).write_bytes(path.read_bytes())
                    print(f"Saved {save / path.name}")
    print(transcript)
    verdict = run_verdict(transcript, args.expect)
    if verdict:
        raise BuildFailed(verdict)
    said = ", then ".join(repr(words) for words in args.expect)
    print(f"Verified in the emulator: {program.name} said {said}")


def main(argv=None, environ=os.environ):
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("tp", "pasm"):
        command = commands.add_parser(name)
        command.add_argument("source")
        if name == "tp":
            command.add_argument("includes", nargs="*")
        else:
            command.add_argument("--compiler", default=str(PASM),
                                 help="the PASM.COM to use")
        command.add_argument("--out", required=True)
        command.add_argument("--budget", type=int)
    gas = commands.add_parser("gas")
    gas.add_argument("sources", nargs="+")
    gas.add_argument("-I", dest="includes", action="append", default=[],
                     help="another folder with files to .include")
    gas.add_argument("--out", required=True)
    run = commands.add_parser("run")
    run.add_argument("program")
    run.add_argument("--expect", required=True, action="append",
                     help="words the program must speak; repeat for more, "
                          "in order")
    run.add_argument("--keys", help="key script, see devkit/testing.md")
    run.add_argument("--file", action="append", default=[],
                     help="a file to put on the diskette; may be repeated")
    run.add_argument("--args", help="command line; starts the program from CCP")
    run.add_argument("--save", metavar="DIR",
                     help="copy the diskette's files here after the run")
    run.add_argument("--budget", type=int)
    args = parser.parse_args(argv)

    try:
        if args.command == "gas":
            built = build_gas(args.sources, args.out, args.includes)
            print(f"Built {built}, {built.stat().st_size} bytes")
        elif args.command == "run":
            _run(Emulator(environ), args)
        else:
            _build(Emulator(environ), args)
    except NotVerified as error:
        print(f"a4build: NOT VERIFIED: {error}", file=sys.stderr)
        return 2
    except (BuildFailed, OSError) as error:
        # The transcript goes first, so the verdict is the last line heard.
        sys.stdout.flush()
        print(f"a4build: FAILED: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
