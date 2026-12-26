#!/usr/bin/env python3
"""Convert Eureka A4 text files to editable UTF-8 and back, byte for byte.

    kam.py cat SOURCE                     print the text of a Eureka file
    kam.py unpack SOURCE TEXT             write an editable UTF-8 copy
    kam.py pack TEXT DEST [--like ORIG]   write the Eureka file back

Use --like with the original file whenever you pack an edited copy: its line
ends and whatever follows its first Ctrl-Z are taken from there.  Without
--like the result has CRLF line ends and Ctrl-Z padding, for new files.

Standard library only.  Tested with Python 3.12.
"""

import argparse
import os
import sys
import unicodedata

# KEYBCS2 (Kamenicky), codes 80h-FFh, as the Czech Eureka ROM uses it.  Python
# has no codec for it.
_HIGH = (
    "ČüéďäĎŤčěĚĹÍľĺÄÁ"
    "ÉžŽôöÓůÚýÖÜŠĽÝŘť"
    "áíóúňŇŮÔšřŕŔ¼§«»"
    "░▒▓│┤╡╢╖╕╣║╗╝╜╛┐"
    "└┴┬├─┼╞╟╚╔╩╦╠═╬╧"
    "╨╤╥╙╘╒╓╫╪┘┌█▄▌▐▀"
    "αßΓπΣσµτΦΘΩδ∞φε∩"
    "≡±≥≤⌠⌡÷≈°∙·√ⁿ²■\u00a0"
)
assert len(_HIGH) == 128 and len(set(_HIGH)) == 128

_CTRL_Z = 0x1A
_RECORD = 128  # CP/M stores files in records of this size


def _control_picture(byte):
    """Visible stand-in for a control byte, so that an editor cannot lose it."""
    return "\u2421" if byte == 0x7F else chr(0x2400 + byte)


# Byte -> character for everything that is not a line end.  TAB stays a TAB.
_DECODE = {b: chr(b) for b in range(0x20, 0x7F)}
_DECODE[0x09] = "\t"
_DECODE.update({b: _control_picture(b) for b in range(0x20) if b != 0x09})
_DECODE[0x7F] = _control_picture(0x7F)
_DECODE.update({0x80 + i: ch for i, ch in enumerate(_HIGH)})
_ENCODE = {ch: b for b, ch in _DECODE.items()}


class KamError(Exception):
    """A problem the user has to fix; the message says where."""


def split_tail(data):
    """Split at the first Ctrl-Z.  What follows is padding or old record junk."""
    at = data.find(_CTRL_Z)
    return (data, b"") if at < 0 else (data[:at], data[at:])


def line_end(body):
    """The line end a file uses: CRLF if present, else CR, else LF."""
    for candidate in (b"\r\n", b"\r", b"\n"):
        if candidate in body:
            return candidate
    return b"\r\n"


def decode(data):
    """Text of a Eureka file, lines separated by LF, without the tail."""
    body, _ = split_tail(data)
    return "\n".join(
        "".join(_DECODE[b] for b in part) for part in body.split(line_end(body))
    )


def encode(text, like=None):
    """Bytes of a Eureka file holding this text.

    ``like`` is the original file.  If the text is unchanged the result equals
    it exactly.
    """
    # Editors on Windows may add a BOM and CRLF; real CR bytes of the original
    # are control pictures, so nothing is lost here.
    text = text.removeprefix("\ufeff").replace("\r\n", "\n")
    text = unicodedata.normalize("NFC", text)
    old_body, old_tail = split_tail(like) if like is not None else (b"", b"")
    newline = line_end(old_body)
    lines = []
    for number, line in enumerate(text.split("\n"), 1):
        try:
            lines.append(bytes(_ENCODE[ch] for ch in line))
        except KeyError as error:
            ch = error.args[0]
            raise KamError(
                f"line {number}, column {line.index(ch) + 1}: character "
                f"U+{ord(ch):04X} {unicodedata.name(ch, 'unnamed')} does not "
                f"exist in the Kamenicky code page"
            ) from None
    body = newline.join(lines)
    if like is None:
        return body + bytes([_CTRL_Z]) * (-len(body) % _RECORD)
    if body == old_body:
        return body + old_tail
    if old_tail:
        return body + bytes([_CTRL_Z]) * (-len(body) % _RECORD)
    return body


def _read(path):
    with open(path, "rb") as handle:
        return handle.read()


def _write(path, data):
    with open(path, "wb") as handle:
        handle.write(data)


def _read_eureka(path):
    """Read a file that is supposed to be in the Kamenicky code page.

    Converting a UTF-8 file would silently mix two encodings in it.  Czech
    Kamenicky letters are 80h-AFh, which cannot start a UTF-8 sequence, so
    non-ASCII text that decodes as UTF-8 is not a Eureka file.
    """
    data = _read(path)
    body = split_tail(data)[0]
    if not body.isascii():
        try:
            body.decode("utf-8")
        except UnicodeDecodeError:
            return data
        raise KamError(f"{path} is a UTF-8 file; edit it directly")
    return data


def _text_of(path):
    data = _read_eureka(path)
    # A zero byte means a program, tokenised BASIC or other binary data.
    if 0 in split_tail(data)[0]:
        raise KamError(f"{path} is a binary file, not a text file")
    return decode(data)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("cat").add_argument("source")
    unpack = commands.add_parser("unpack")
    unpack.add_argument("source")
    unpack.add_argument("text")
    pack = commands.add_parser("pack")
    pack.add_argument("text")
    pack.add_argument("dest")
    pack.add_argument("--like", metavar="ORIG")
    args = parser.parse_args(argv)

    try:
        if args.command == "cat":
            text = _text_of(args.source)
            sys.stdout.buffer.write(text.encode("utf-8"))
        elif args.command == "unpack":
            if os.path.exists(args.text) and os.path.samefile(args.source, args.text):
                raise KamError("the text copy must not overwrite the source")
            _write(args.text, _text_of(args.source).encode("utf-8"))
            print(f"Unpacked {args.source} to {args.text}")
        else:
            # Read the original first: it may be the destination itself.
            like = _read_eureka(args.like) if args.like else None
            if like is None and os.path.exists(args.dest):
                raise KamError(
                    f"{args.dest} exists; pass --like {args.dest} to keep its "
                    f"line ends and tail"
                )
            data = encode(_read(args.text).decode("utf-8"), like)
            _write(args.dest, data)
            print(f"Packed {args.text} to {args.dest}, {len(data)} bytes")
    except (KamError, OSError, UnicodeDecodeError) as error:
        print(f"kam: error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
