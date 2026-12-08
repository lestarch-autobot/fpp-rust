#!/usr/bin/env python3
"""The character sets of fpp-from-xml against public mapping tables.

    scripts/charset-provenance.py            # check
    scripts/charset-provenance.py --update   # rewrite the recorded deltas

fpp-from-xml decodes a document as the Java runtime of the reference does.
This script shows where that behaviour comes from, for every character set
of the runtime (FPP_REF_JAVA, JAVA_HOME or PATH):

1. It decodes byte strings with the runtime, through its public API
   (`scripts/jdk-probe/DecodeProbe.java`), and with fpp-from-xml
   (`examples/jdk_probe.rs`), and fails unless both agree on every one.
2. It decodes the same byte strings with the codec of the Python standard
   library for the character set, where there is one. Those codecs are
   generated from the mapping tables of the Unicode Consortium and of the
   vendors (Python Software Foundation License). Every byte string on which
   the runtime does something else is a delta; the deltas are recorded in
   `fpp_xml_fpp_writer/tests/charset-deltas.txt`, and the script fails if
   they are not the recorded ones.

The byte strings of a character set are every byte, every two bytes (not for
a single-byte set or one with escape sequences), and what the Python codec
encodes each code point to, if that is longer.
"""

import _multibytecodec
import codecs
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "target/jdk-probe"
RECORD = ROOT / "fpp_xml_fpp_writer/tests/charset-deltas.txt"
# codecs of Unicode itself, which fpp-from-xml does not take from tables
UNICODE = re.compile(r"utf|cesu|unicode")
STATEFUL = re.compile(r"iso2022|hz")
# a codec whose table is another one than that of the runtime, for all its
# names in common: more than this share of its byte strings are deltas
UNRELATED = 0.05


def codec(name, aliases):
    """The Python codec of a character set of the runtime, or None."""
    guesses = [name, *aliases]
    for guess in list(guesses):
        bare = re.sub(r"^x-", "", guess, flags=re.I)
        guesses.append(bare)
        guesses.append(re.sub(r"^(ibm|windows-|mswin-|ms)0*(\d+)$", r"cp\2", bare, flags=re.I))
        guesses.append(re.sub(r"^mac(.+)$", r"mac_\1", bare, flags=re.I))
    for guess in guesses:
        try:
            found = codecs.lookup(guess)
        except LookupError:
            continue
        if found._is_text_encoding and not UNICODE.search(found.name):
            return found.name
    return None


def byte_strings(source, single):
    """The byte strings to decode, in order."""
    cases = {bytes([byte]) for byte in range(256)}
    if source is None or not (single or STATEFUL.search(source)):
        cases.update(bytes([first, second]) for first in range(256) for second in range(256))
    if source is not None and not single:
        encode = codecs.getencoder(source)
        points = list(range(0xD800)) + list(range(0xE000, 0x10000))
        if any(encodes(encode, point) for point in (0x10000, 0x20021, 0x2000B)):
            points += range(0x10000, 0x110000)
        for point in points:
            encoded = encodes(encode, point)
            if encoded and (len(encoded) > 2 or STATEFUL.search(source)):
                cases.add(encoded)
    return sorted(cases)


def encodes(encode, point):
    try:
        return encode(chr(point))[0]
    except UnicodeError:
        return None


def python_units(source, data):
    """The UTF-16 code units of what the codec decodes, None if it does not."""
    try:
        return data.decode(source).encode("utf-16-be").hex().upper()
    except UnicodeError:
        return None


def run(command, cases):
    return subprocess.run(command, input=cases, capture_output=True, text=True, check=True).stdout.splitlines()


def main():
    java = os.environ.get("FPP_REF_JAVA") or (
        os.path.join(os.environ["JAVA_HOME"], "bin/java") if os.environ.get("JAVA_HOME") else "java"
    )
    os.environ.pop("JDK_JAVA_OPTIONS", None)
    subprocess.run([str(ROOT / "scripts/check-reference-jdk.sh")], check=True)
    OUT.mkdir(parents=True, exist_ok=True)
    probes = sorted(str(path) for path in (ROOT / "scripts/jdk-probe").glob("*.java"))
    subprocess.run([os.environ.get("FPP_JAVAC", "javac"), "-d", str(OUT), *probes], check=True)
    subprocess.run(
        ["cargo", "build", "--quiet", "--release", "-p", "fpp_xml_fpp_writer",
         "--features", "probe", "--example", "jdk_probe"],
        cwd=ROOT,
        check=True,
    )
    probe = [java, "-XX:-UsePerfData", "-Xmx2g", "-cp", str(OUT), "DecodeProbe"]
    rust = [str(ROOT / "target/release/examples/jdk_probe"), "decode"]
    record, failed = [], False
    for line in run(probe + ["list"], ""):
        name, *aliases = line.split()
        source = codec(name, aliases)
        multibyte = _multibytecodec.MultibyteIncrementalDecoder
        single = source is not None and not isinstance(codecs.getincrementaldecoder(source)(), multibyte)
        data = byte_strings(source, single)
        cases = "".join(f"{name} {case.hex()}\n" for case in data)
        ours = run(rust, cases)
        observed = run(probe, cases) if not ours[0].endswith((" ?", " !")) else []
        if ours[0].endswith((" ?", " !")):
            reason = "not in fpp-from-xml" if ours[0].endswith("?") else "read by a reader of Xerces"
            record.append(f"{name}: {reason}")
            continue
        differ = [f"  {first} | {second}" for first, second in zip(observed, ours) if first != second]
        if differ:
            failed = True
            print(f"{name}: fpp-from-xml differs from the runtime on {len(differ)} byte strings", file=sys.stderr)
            print("\n".join(differ[:5]), file=sys.stderr)
        if source is None:
            record.append(f"{name}: no public table; {len(data)} byte strings as the runtime")
            continue
        deltas = []
        for case, answer in zip(data, observed):
            units = answer.split(" ")[2]
            public = python_units(source, case)
            if public != units and (public is not None or "FFFD" not in units):
                deltas.append(f"  {case.hex()} {public or '-'} {units or '-'}")
        if len(deltas) > UNRELATED * len(data):
            record.append(f"{name}: no public table (Python {source} is another); {len(data)} byte strings as the runtime")
        else:
            record.append(f"{name}: Python {source}; {len(data)} byte strings, {len(deltas)} deltas")
            record.extend(deltas)
    text = "\n".join(record) + "\n"
    if "--update" in sys.argv:
        RECORD.write_text(text)
    elif not RECORD.exists() or RECORD.read_text() != text:
        (OUT / "charset-deltas.txt").write_text(text)
        print(f"{RECORD} differs from {OUT}/charset-deltas.txt", file=sys.stderr)
        failed = True
    print("\n".join(line for line in record if not line.startswith(" ")))
    sys.exit(failed)


if __name__ == "__main__":
    main()
