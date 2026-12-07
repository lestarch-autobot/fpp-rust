#!/usr/bin/env python3
"""Property test of the XML reader of `fpp-from-xml` against the reference:
documents whose interesting byte falls around the bounds of the read buffers
of Xerces (8,192 characters each).

usage: scripts/differential-xml-buffers.py [--seed N] [--cases N] [--keep DIR]

Each generated document puts a malformed UTF-8 sequence, a bare carriage
return run, an over-long name or a well-formedness error after padding of a
random kind (ASCII, two-, three- and four-byte characters, line ends) whose
length is within 12 characters of a multiple of the buffer size, in every
construct that the scanner of Xerces reads differently (comment, text,
attribute value, name, processing instruction, CDATA section, white space in
a tag, after the root), with and without a byte order mark and an XML
declaration. Both tools run on it; the exit status, the standard output and
the standard error must be identical (of a JVM stack trace, the first line).

Needs the reference tools (scripts/fetch-reference.sh) and a release build.
Exit status: 0 if every document agrees, 1 otherwise.
"""

import argparse
import os
import random
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import supplemental

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release")) / "fpp-from-xml"
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin")) / "fpp-from-xml"
BUFFER = 8192

MALFORMED = [b"\xf5\x80\x80\x80", b"\xf4\x90\x80\x80", b"\xc0\x80", b"\xff", b"\xe2\x82",
             b"\xed\xa0\x80", b"\x80", b"\xf0\x9f\x98", b"\xe2\x28\xa1", b"\x01"]
ERRORS = MALFORMED + [b"<<", b"&#0;", b"&x;", b"\r\r\r<<", b"\r&#0;", b""]
UNITS = ["a", "\u00e9", "\u20ac", "\U0001F600", "a\n", "\r\n", "\r"]
DECLARATIONS = [b"", b"\xef\xbb\xbf", b'<?xml version="1.0"?>', b'<?xml version="1.1"?>',
                b'<?xml version="1.0" encoding="UTF-8"?>\n',
                b'<?xml version="1.0" encoding="ISO-8859-1"?>',
                b'\xef\xbb\xbf<?xml version="1.0" encoding="UTF-8"?>']
PLACES = ["comment", "text", "attribute", "name", "long name", "pi", "cdata", "space", "trailing"]


def padding(rng, length):
    """`length` characters of one kind, or of every kind mixed."""
    if rng.random() < 0.2:
        return "".join(rng.choice(UNITS + [" ", "\t", "]", ">"]) for _ in range(length))
    unit = rng.choice(UNITS)
    return unit * (length // len(unit))


def document(rng):
    """A name for the case and the bytes of the document."""
    place = rng.choice(PLACES)
    length = rng.choice([1, 1, 1, 2, 3]) * BUFFER + rng.randint(-12, 12)
    if rng.random() < 0.15:
        length = rng.randint(1, 40)
    declaration = rng.choice(DECLARATIONS)
    error = rng.choice(ERRORS)
    fill = padding(rng, length)
    name_fill = "".join(c if c in UNITS[:4] else "a" for c in fill)
    if b"ISO-8859-1" in declaration:
        encode = lambda text: text.encode("utf-8").decode("latin-1").encode("latin-1")
    else:
        encode = lambda text: text.encode("utf-8")
    body = {
        "comment": lambda: b"<!--" + encode(fill) + error + b'--><enum name="E"><item name="A"/></enum>',
        "text": lambda: b'<enum name="E">' + encode(fill) + error + b'<item name="A"/></enum>',
        "attribute": lambda: b'<enum name="E"><item name="A" comment="' + encode(fill) + error + b'"/></enum>',
        "name": lambda: b'<enum name="E"><item name="A" ' + encode(name_fill) + error + b'="1"/></enum>',
        "long name": lambda: b'<enum name="E">' + encode(fill) + b"<" + b"a" * 20000 + b"/></enum>",
        "pi": lambda: b'<enum name="E"><?p ' + encode(fill) + error + b'?><item name="A"/></enum>',
        "cdata": lambda: b'<enum name="E"><![CDATA[' + encode(fill) + error + b']]><item name="A"/></enum>',
        "space": lambda: b'<enum name="E"   ' + b" " * length + error + b'><item name="A"/></enum>',
        "trailing": lambda: b'<enum name="E"><item name="A"/></enum>' + b"\n" * length + error,
    }[place]()
    return f"{place}, {length} characters, error {error!r}, prefix {declaration!r}", declaration + body


def run(tool, directory):
    env = {key: value for key, value in os.environ.items() if key != "JDK_JAVA_OPTIONS"}
    done = subprocess.run([tool, "a.xml"], cwd=directory, capture_output=True, env=env, check=False)
    return done.returncode, done.stdout, done.stderr


def compare(case):
    """None if the tools agree on the case, else a description."""
    index, (name, data), keep = case
    directory = Path(keep) / str(index)
    directory.mkdir(parents=True)
    (directory / "a.xml").write_bytes(data)
    rust, scala = run(RUST, directory), run(SCALA, directory)
    message = supplemental.jvm_trace_message(scala[2])
    if message is not None:
        # The decision on JVM stack traces: the message is reported as an error
        file = os.fsencode(directory.resolve() / "a.xml")
        reported = supplemental.reported_exception(b"fpp-from-xml", [file], message)
        if rust[:2] == scala[:2] and rust[2] in reported:
            return None
    if rust == scala:
        return None
    return (f"{directory / 'a.xml'}: {name}\n  rust  {rust[0]} {rust[2][-200:]!r}\n"
            f"  scala {scala[0]} {scala[2][-200:]!r}")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--cases", type=int, default=300)
    parser.add_argument("--keep", help="directory to write the documents to (default: temporary)")
    args = parser.parse_args()
    for tool in (RUST, SCALA):
        if not tool.exists():
            sys.exit(f"error: {tool} does not exist")
    rng = random.Random(args.seed)
    documents = [document(rng) for _ in range(args.cases)]
    with tempfile.TemporaryDirectory() as scratch, ThreadPoolExecutor(os.cpu_count()) as pool:
        keep = args.keep or scratch
        differences = [found for found in pool.map(
            compare, ((index, doc, keep) for index, doc in enumerate(documents))) if found]
    for difference in differences[:20]:
        print(difference)
    print(f"{len(documents)} documents, {len(differences)} differences (seed {args.seed})")
    sys.exit(1 if differences else 0)


if __name__ == "__main__":
    main()
