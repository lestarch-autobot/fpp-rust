#!/usr/bin/env python3
"""Compare fpp-from-xml with the reference on documents in multi-byte character sets.

Each generated document declares one of the multi-byte character sets of the
Java runtime and has a comment of characters of that set, escape sequences,
shifts and arbitrary bytes (malformed and unmappable sequences), after padding
that puts them anywhere in the 8,192-byte buffer of the decoder of the runtime
and the 8,192-character buffer of the scanner of Xerces. The tools must agree
on the exit status, standard output and standard error (for a JVM stack trace:
on its message).

    scripts/differential-xml-charsets.py --seed 1 --cases 500
    scripts/differential-xml-charsets.py --write tests/supplemental/fpp-from-xml --cases 4

`--write` adds the documents as supplemental tests (`mb_<set>_<n>`), whose
expected output `scripts/supplemental.py --update` then takes from the
reference. Needs the reference tools (scripts/fetch-reference.sh) and a
release build.
"""

import argparse
import importlib.util
import os
import random
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
SPEC = importlib.util.spec_from_file_location("buffers", HERE / "differential-xml-buffers.py")
buffers = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(buffers)

# The name of a character set in a declaration, and the Python codec that
# makes characters of it (None: pairs of bytes above 0x7F).
CHARSETS = [
    ("Shift_JIS", "shift_jis"), ("windows-31j", "cp932"), ("EUC-JP", "euc_jp"),
    ("ISO-2022-JP", "iso2022_jp"), ("ISO-2022-JP-2", "iso2022_jp_2"), ("GBK", "gbk"),
    ("GB2312", "gb2312"), ("GB18030", "gb18030"), ("Big5", "big5"),
    ("Big5-HKSCS", "big5hkscs"), ("EUC-KR", "euc_kr"), ("ISO-2022-KR", "iso2022_kr"),
    ("x-windows-949", "cp949"), ("x-windows-950", "cp950"), ("x-Johab", "johab"),
    ("x-SJIS_0213", "shift_jisx0213"), ("x-MS932_0213", "shift_jisx0213"),
    ("x-EUC-TW", None), ("x-MS950-HKSCS", "big5hkscs"), ("x-MS950-HKSCS-XP", "big5hkscs"),
    ("x-Big5-HKSCS-2001", "big5hkscs"), ("x-Big5-Solaris", "big5"), ("x-PCK", "shift_jis"),
    ("x-eucJP-Open", "euc_jp"), ("x-euc-jp-linux", "euc_jp"), ("x-mswin-936", "gbk"),
    ("x-IBM942", "shift_jis"), ("x-IBM942C", "shift_jis"), ("x-IBM943", "shift_jis"),
    ("x-IBM943C", "shift_jis"), ("x-IBM948", "big5"), ("x-IBM949", "euc_kr"),
    ("x-IBM949C", "euc_kr"), ("x-IBM950", "big5"), ("x-IBM964", None), ("x-IBM970", "euc_kr"),
    ("x-IBM1381", "gb2312"), ("x-IBM1383", "gb2312"), ("x-IBM29626C", "euc_jp"),
    ("x-IBM33722", "euc_jp"), ("x-IBM834", None), ("x-IBM300", None), ("x-JIS0208", None),
    ("JIS_X0212-1990", None), ("ISO-2022-CN", None), ("x-ISCII91", None),
    # decides between three character sets from the first bytes that it reads
    ("x-JISAutoDetect", "shift_jis"), ("x-JISAutoDetect", "euc_jp"), ("x-JISAutoDetect", "iso2022_jp"),
]

# Code points that the character sets have characters near
RANGES = [(0x3041, 0x30FF), (0x4E00, 0x9FA5), (0xAC00, 0xD7A3), (0xFF01, 0xFF9F),
          (0xA1, 0xFF), (0x391, 0x451), (0x2010, 0x2642), (0x20000, 0x2A6D6)]

ESCAPES = [b"\x1b$B", b"\x1b(B", b"\x1b(J", b"\x1b$@", b"\x1b$)C", b"\x1b$)A", b"\x1b$)G",
           b"\x1b$*H", b"\x1bN", b"\x1b(I", b"\x1b$(D", b"\x1b.A", b"\x0e", b"\x0f", b"\x1b"]


def payload(rng, codec, length):
    """Characters of the set, escape sequences and arbitrary bytes."""
    data = bytearray()
    while len(data) < length:
        kind = rng.random()
        if kind < 0.5:
            first, last = rng.choice(RANGES)
            text = "".join(chr(rng.randint(first, last)) for _ in range(rng.randint(1, 6)))
            if codec:
                data += text.encode(codec, errors="ignore")
            else:
                data += bytes(rng.randint(0xA1, 0xFE) for _ in range(2 * len(text)))
        elif kind < 0.7:
            data += bytes(rng.choice(b"abc xyz019\n\t") for _ in range(rng.randint(1, 4)))
        elif kind < 0.8:
            data += rng.choice(ESCAPES)
        else:
            # not what ends the comment or is no XML character in most sets
            data += bytes(rng.choice([b for b in range(0x20, 0x100) if b not in b"<&-"])
                          for _ in range(rng.randint(1, 3)))
    return bytes(data)


def document(rng, name, codec):
    place = rng.choice([0, 0, rng.randint(8050, 8250), rng.randint(16250, 16450)])
    length = rng.choice([8, 40, 200])
    body = (b"<enum name=\"E\"><comment>" + b"p" * place + payload(rng, codec, length)
            + b"</comment><item name=\"A\" value=\"0\"/></enum>\n")
    declaration = f'<?xml version="1.0" encoding="{name}"?>\n'.encode()
    return f"{name}, {length} bytes after {place}", declaration + body


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--cases", type=int, default=20, help="documents for each character set")
    parser.add_argument("--keep", help="directory to write the documents to (default: temporary)")
    parser.add_argument("--write", help="directory to add the documents to as supplemental tests")
    args = parser.parse_args()
    rng = random.Random(args.seed)
    documents = [(name, document(rng, name, codec))
                 for name, codec in CHARSETS for _ in range(args.cases)]
    if args.write:
        for index, (name, (_, data)) in enumerate(documents):
            test = Path(args.write) / f"mb_{name.replace('-', '_')}_{index % args.cases}"
            test.mkdir()
            (test / "a.xml").write_bytes(data)
            (test / "args").write_text("a.xml\n")
        return
    for tool in (buffers.RUST, buffers.SCALA):
        if not tool.exists():
            sys.exit(f"error: {tool} does not exist")
    with tempfile.TemporaryDirectory() as scratch, ThreadPoolExecutor(os.cpu_count()) as pool:
        keep = args.keep or scratch
        found = list(pool.map(
            buffers.compare, ((index, doc, keep) for index, (_, doc) in enumerate(documents))))
    differences = [difference for difference in found if difference]
    for difference in differences[:20]:
        print(difference)
    differing = sorted({name for (name, _), difference in zip(documents, found) if difference})
    if differing:
        print("character sets with differences:", ", ".join(differing))
    print(f"{len(documents)} documents, {len(differences)} differences (seed {args.seed})")
    sys.exit(1 if differences else 0)


if __name__ == "__main__":
    main()
