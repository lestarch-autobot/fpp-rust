#!/usr/bin/env python3
"""Check that `fpp-from-xml` reads a document under every name that the Java
runtime of the reference has for a character set, as the reference does.

usage: scripts/differential-xml-charset-names.py [--keep DIR]

The names are not copied from our tables: the Java runtime lists them
(`Charset.availableCharsets()`, each with its aliases), so a name that our
reader lacks is found. Each name is declared, in upper and in lower case, by
documents in ASCII, in UTF-16 with a byte order mark of either order, and
with bytes above 0x7F; both tools run on each, and the exit status, the
standard output and the standard error must be identical (of a JVM stack
trace, the message). The documents that differ must be exactly those of the
character sets in KNOWN, which HISTORY.md lists.

Needs the reference tools (scripts/fetch-reference.sh), their Java runtime
(FPP_REF_JAVA, JAVA_HOME or PATH) and a release build.
Exit status: 0 if the differences are the known ones, 1 otherwise.
"""

import argparse
import importlib
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

buffers = importlib.import_module("differential-xml-buffers")

# The character sets that we do not decode (HISTORY.md lists them): none
KNOWN = set()
# Prints `canonical name<TAB>name` for the name and every alias of every set
LIST_NAMES = """
for (var set : java.nio.charset.Charset.availableCharsets().values()) {
  System.out.println(set.name() + "\\t" + set.name());
  for (var alias : set.aliases()) System.out.println(set.name() + "\\t" + alias);
}
/exit
"""
# A comment of bytes above 0x7F: characters of some sets, malformed in others
HIGH = b'"\xa4\xa2\x81\x40\xff"'
BODY = '<enum name="E"><item name="A" comment="%s"/></enum>'


def java_tool(name):
    """A tool of the Java runtime that runs the reference."""
    if os.environ.get("FPP_REF_JAVA"):
        return str(Path(os.environ["FPP_REF_JAVA"]).with_name(name))
    if os.environ.get("JAVA_HOME"):
        return str(Path(os.environ["JAVA_HOME"]) / "bin" / name)
    return name


def runtime_names():
    """[(canonical name, name)] of the character sets of the Java runtime."""
    env = {key: value for key, value in os.environ.items() if key != "JDK_JAVA_OPTIONS"}
    subprocess.run([str(buffers.ROOT / "scripts/check-reference-jdk.sh")], check=True)
    listed = subprocess.run([java_tool("jshell"), "-J-XX:-UsePerfData", "-R-XX:-UsePerfData", "-s", "-"], input=LIST_NAMES, env=env,
                            capture_output=True, text=True, check=True).stdout
    names = [tuple(line.split("\t")) for line in listed.splitlines() if "\t" in line]
    if len(names) < 500:
        sys.exit(f"error: the Java runtime listed {len(names)} names only:\n{listed}")
    return names


def documents(name):
    """The documents that declare the character set `name`: (description, bytes)."""
    def text(spelling, comment):
        return f'<?xml version="1.0" encoding="{spelling}"?>' + BODY % comment

    for spelling in dict.fromkeys((name, name.upper(), name.lower())):
        yield f"{spelling}, ASCII", text(spelling, "c").encode()
        yield f"{spelling}, high bytes", text(spelling, "c").encode().replace(b'"c"', HIGH)
    yield f"{name}, UTF-16 big endian", b"\xfe\xff" + text(name, "\u00e9").encode("utf-16-be")
    yield f"{name}, UTF-16 little endian", b"\xff\xfe" + text(name, "\u00e9").encode("utf-16-le")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--keep", help="directory to write the documents to (default: temporary)")
    args = parser.parse_args()
    for tool in (buffers.RUST, buffers.SCALA):
        if not tool.exists():
            sys.exit(f"error: {tool} does not exist")
    names = runtime_names()
    cases = [(charset, document) for charset, name in names for document in documents(name)]
    with tempfile.TemporaryDirectory() as scratch, ThreadPoolExecutor(os.cpu_count()) as pool:
        keep = args.keep or scratch
        found = list(pool.map(
            buffers.compare, ((index, doc, keep) for index, (_, doc) in enumerate(cases))))
    differing = {charset for (charset, _), difference in zip(cases, found) if difference}
    unexpected = [difference for (charset, _), difference in zip(cases, found)
                  if difference and charset not in KNOWN]
    for difference in unexpected[:20]:
        print(difference)
    print(f"{len(names)} names of {len({charset for charset, _ in names})} character sets, "
          f"{len(cases)} documents, {len(unexpected)} unexpected differences; "
          f"character sets that differ: {', '.join(sorted(differing)) or 'none'}")
    if KNOWN - differing:
        print("error: no longer differ, remove from KNOWN:", ", ".join(sorted(KNOWN - differing)))
    sys.exit(1 if unexpected or KNOWN - differing else 0)


if __name__ == "__main__":
    main()
