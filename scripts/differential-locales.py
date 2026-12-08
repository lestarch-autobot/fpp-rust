#!/usr/bin/env python3
"""The tools against the reference in locales whose character set is not
UTF-8: the Java runtime of the reference decodes the arguments of the
process, encodes and decodes file names, and encodes the standard streams in
the character set of the locale (fpp/src/native_encoding.rs).

usage: scripts/differential-locales.py [--self-test]

The locales are made here with `localedef` of the C library (into
target/locales, used through LOCPATH): ISO-8859-1, EUC-JP, and `C`, which
every system has. Each case of scripts/locale-cases runs in every locale, in
a directory that also has files whose names are not ASCII, in UTF-8 and in
ISO-8859-1. The exit status, the standard output, the standard error (of a
JVM stack trace, the first line) and the files written must be identical.

`--self-test` shows that the comparison fails where it should: our tool in a
UTF-8 locale against the reference in ISO-8859-1 (what a tool that ignores
the locale does) must be reported as different.

Needs the reference tools (scripts/fetch-reference.sh), a release build, and
`localedef` with the character maps of the C library (the package `locales`
of Debian and Ubuntu). Exit status: 0 if every case agrees, 1 otherwise.
"""

import os
import shutil
import subprocess
import sys
from pathlib import Path

import supplemental

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release"))
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin"))
INPUTS = ROOT / "scripts" / "locale-cases"
LOCALES = ROOT / "target" / "locales"
WORK = ROOT / "target" / "differential-locales"

# name of the locale, character map, source of the locale
MADE = [("en_US.ISO-8859-1", "ISO-8859-1", "en_US"), ("en_US.eucJP", "EUC-JP", "en_US")]

E_ACUTE = "\u00e9"
LATIN1_NAME = b"caf\xe9"
UTF8_NAME = "caf\u00e9".encode()

# tool, arguments: bytes are passed as they are, text as UTF-8
CASES = [
    ("fpp-from-xml", ["e.xml"]),
    ("fpp-from-xml", [LATIN1_NAME + b".xml"]),
    ("fpp-from-xml", [UTF8_NAME + b".xml"]),
    ("fpp-from-xml", ["e.xml", LATIN1_NAME + b".xml"]),
    ("fpp-from-xml", ["."]),
    ("fpp-from-xml", ["none" + E_ACUTE + ".xml"]),
    ("fpp-check", [LATIN1_NAME + b".fpp"]),
    ("fpp-check", [UTF8_NAME + b".fpp"]),
    ("fpp-check", ["loc.fpp", "a.fpp"]),
    ("fpp-check", ["m.fpp"]),
    ("fpp-check", ["inc.fpp"]),
    ("fpp-check", ["-u", "u" + E_ACUTE + ".txt", "a.fpp"]),
    ("fpp-depend", ["loc.fpp"]),
    ("fpp-depend", ["inc.fpp"]),
    ("fpp-locate-defs", ["-d", "d" + E_ACUTE, "a.fpp"]),
    ("fpp-locate-defs", ["loc.fpp"]),
    ("fpp-locate-uses", ["loc.fpp", "a.fpp"]),
    ("fpp-syntax", ["m.fpp"]),
    ("fpp-syntax", ["-a", "m.fpp"]),
    ("fpp-to-fpp", ["m.fpp"]),
    ("fpp-filenames", ["a.fpp"]),
    ("fpp-to-cpp", ["-d", "d" + E_ACUTE, "a.fpp"]),
    ("fpp-to-cpp", ["-d", "made", "a.fpp"]),
    ("fpp-to-cpp", ["-p", "p" + E_ACUTE, "a.fpp"]),
    ("fpp-to-cpp", ["-n", "n" + E_ACUTE, "a.fpp"]),
    ("fpp-to-dict", ["-d", "d" + E_ACUTE, "dict.fpp"]),
    ("fpp-to-dict", ["-d", "made", "dict.fpp"]),
    ("fpp-to-layout", ["-d", "d" + E_ACUTE, "layout.fpp"]),
    ("fpp-to-layout", ["-d", "made", "layout.fpp"]),
]


def make_locales():
    LOCALES.mkdir(parents=True, exist_ok=True)
    for name, charmap, source in MADE:
        if (LOCALES / name).is_dir():
            continue
        # localedef exits with 1 for warnings and still writes the locale
        subprocess.run(["localedef", "-f", charmap, "-i", source, str(LOCALES / name)],
                       stderr=subprocess.DEVNULL, check=False)
        if not (LOCALES / name / "LC_CTYPE").is_file():
            sys.exit(f"error: localedef cannot make the locale {name} "
                     "(install the character maps of the C library: the package `locales`)")


def report_locales(locales):
    """What the C library says of each locale: explains a difference that is
    one of the machine, not of the tools."""
    for locale in locales:
        environment = dict(os.environ, LC_ALL=locale, LOCPATH=str(LOCALES))
        result = subprocess.run(["locale", "charmap"], env=environment, capture_output=True, check=False)
        print(f"locale {locale}: {shutil.which('locale')} charmap {result.stdout.strip()!r}, warnings {result.stderr!r}")


def fill(directory):
    """The input files, and files whose names are not ASCII."""
    shutil.copytree(INPUTS, directory)
    made = os.fsencode(directory / "made")
    os.mkdir(made)
    xml = b'<enum name="E"><item name="a" value="1"/></enum>\n'
    for stem in (LATIN1_NAME, UTF8_NAME):
        base = os.path.join(os.fsencode(directory), stem)
        Path(os.fsdecode(base + b".xml")).write_bytes(xml)
        Path(os.fsdecode(base + b".fpp")).write_bytes(b"constant c = 2\n")
        Path(os.fsdecode(base + b".fppi")).write_bytes(b"constant q = 1\n")


def tree(directory):
    """The files below `directory`: name -> content (None for a directory)."""
    found = {}
    for path, directories, files in os.walk(os.fsencode(directory)):
        for name in directories:
            found[os.path.relpath(os.path.join(path, name), os.fsencode(directory))] = None
        for name in files:
            full = os.path.join(path, name)
            found[os.path.relpath(full, os.fsencode(directory))] = Path(os.fsdecode(full)).read_bytes()
    return found


def run(tools, tool, arguments, locale):
    """Status, output, error (a JVM trace as its first line) and files written."""
    directory = WORK / "run"
    if directory.exists():
        shutil.rmtree(directory)
    fill(directory)
    environment = dict(os.environ, LC_ALL=locale, LOCPATH=str(LOCALES))
    environment.pop("JDK_JAVA_OPTIONS", None)
    command = [os.fsencode(tools / tool)] + [os.fsencode(a) if isinstance(a, str) else a for a in arguments]
    result = subprocess.run(command, cwd=directory, env=environment, capture_output=True, check=False)
    error = result.stderr
    message = supplemental.jvm_trace_message(error)
    if message is not None:
        error = supplemental.JVM_TRACE + message + b"\n"
    return result.returncode, result.stdout, error, tree(directory)


def differences(locales):
    count = 0
    for locale in locales:
        for tool, arguments in CASES:
            scala = run(SCALA, tool, arguments, locale)
            rust = run(RUST, tool, arguments, locale)
            if scala != rust:
                count += 1
                shown = b" ".join(os.fsencode(a) if isinstance(a, str) else a for a in arguments)
                print(f"DIFFERENT {locale} {tool} {shown!r}")
                for what, first, second in zip(("status", "stdout", "stderr", "files"), scala, rust):
                    if first != second:
                        print(f"  {what}: reference {str(first)[:300]}\n  {what}: ours      {str(second)[:300]}")
    return count


def main():
    make_locales()
    names = [name for name, _, _ in MADE] + ["C"]
    if sys.argv[1:] == ["--self-test"]:
        # the planted defect: our tools run in a UTF-8 locale where the
        # reference runs in ISO-8859-1, as tools that ignore the locale would
        planted = LOCALES / "planted.ISO-8859-1"
        if not planted.is_dir():
            subprocess.run(["localedef", "-f", "UTF-8", "-i", "en_US", str(planted)],
                           stderr=subprocess.DEVNULL, check=False)
        # the reference in ISO-8859-1 against ours in UTF-8 must differ
        scala = run(SCALA, "fpp-from-xml", ["e.xml"], names[0])
        rust = run(RUST, "fpp-from-xml", ["e.xml"], "planted.ISO-8859-1")
        if scala == rust:
            sys.exit("error: the comparison does not see a tool that writes UTF-8 in an ISO-8859-1 locale")
        print("self-test: a tool that ignores the locale is reported")
        return
    report_locales(names)
    count = differences(names)
    print(f"{len(names) * len(CASES)} cases in {len(names)} locales, {count} differences")
    sys.exit(1 if count else 0)


main()
