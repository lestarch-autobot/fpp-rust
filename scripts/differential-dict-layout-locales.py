#!/usr/bin/env python3
"""fpp-to-dict and fpp-to-layout against the reference on names and text
outside the character set of the locale, in a matrix of locales.

usage: scripts/differential-dict-layout-locales.py [--self-test]

The Java runtime of the reference keeps file names as strings in the
character set of the locale: it refuses a `-d` directory that the set cannot
encode (`InvalidPathException`), does not see a stale layout file whose name
it cannot decode, and writes the dictionary in that set. The cases are those
of the sixth review of unit D (`m*`) and of the fifth; each runs in every
locale of ENVIRONMENTS: UTF-8, C, POSIX, none, locales that are not
installed, the single-byte ISO-8859-1 and ISO-8859-15 and the multi-byte
EUC-JP and GB18030 (made here with `localedef` into target/locales and used
through LOCPATH), and two with a PATH that has no `locale` utility.

Compared: the exit status, the standard output, the standard error (of a
JVM stack trace, the first line), and every file and directory that is there
afterwards, with its content. In particular a file that only one side
deletes and a directory that only one side creates are differences.

`--self-test` shows that the comparison fails where it should: our tools in
a UTF-8 locale against the reference in EUC-JP must be reported.

The Java runtime must be started directly (FPP_REF_JAVA or JAVA_HOME): a
launcher written in Python, like the `java` of the fprime-jre package,
replaces the locale C by C.UTF-8 before the runtime sees it.

Needs the reference tools (scripts/fetch-reference.sh), a release build and
`localedef` with the character maps of the C library (the package `locales`
of Debian and Ubuntu). Linux only. Exit status: 0 if every case agrees.
"""

import os
import shutil
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree
import supplemental

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release"))
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin"))
INPUTS = ROOT / "tests" / "generators" / "unit-d"
LOCALES = ROOT / "target" / "locales"
WORK = ROOT / "target" / "differential-dict-layout-locales"

# name of the locale, character map, source of the locale
MADE = [
    ("en_US.ISO-8859-1", "ISO-8859-1", "en_US"),
    ("en_US.ISO-8859-15", "ISO-8859-15", "en_US"),
    ("ja_JP.EUC-JP", "EUC-JP", "ja_JP"),
    ("zh_CN.GB18030", "GB18030", "zh_CN"),
]

LOCALE_VARIABLES = ("LC_ALL", "LC_CTYPE", "LANG", "LOCPATH")
NO_PATH = {"PATH": "/nonexistent"}
MADE_HERE = {"LOCPATH": str(LOCALES)}

# The variables of the locale of each environment; the others are unset
ENVIRONMENTS = [
    {"LC_ALL": "C.UTF-8"},
    {"LC_ALL": "C"},
    {"LC_ALL": "POSIX"},
    {},
    {"LANG": "C"},
    {"LC_CTYPE": "C", "LANG": "C.UTF-8"},
    {"LC_ALL": "xx_YY.UTF-8"},
    {"LC_ALL": "xx_YY"},
    {"LC_ALL": ""},
    {"LC_CTYPE": "en_US.UTF-8"},
    {"LANG": "en_US.utf8"},
    {"LC_ALL": "en_US.UTF-8@euro"},
    # not installed: no LOCPATH
    {"LC_ALL": "en_US.ISO-8859-1"},
    {"LC_ALL": "C.UTF-8", **NO_PATH},
    {"LC_ALL": "en_US.ISO-8859-1", **MADE_HERE, **NO_PATH},
] + [{"LC_ALL": name, **MADE_HERE} for name, _, _ in MADE]

E = "\u00e9".encode()
U = "\u00fc".encode()
NIHON = "\u65e5\u672c".encode()
EMOJI = "\U0001f600".encode()
FFFD = "\ufffd".encode()
STRINGS = E + "\u65e5".encode() + EMOJI
LAYOUT = b"TLayout"
STALE = [LAYOUT + b"/" + name + b".txt" for name in
         (b"ok", E, NIHON, b"\xe9", b"\x8e", b"\xc6\xfc\xcb\xdc", b"\xff")]

# name, tool, arguments, model, files to make first (a name that ends with
# a slash is a directory)
CASES = [
    ("m01_stale_uni", "fpp-to-layout", [b"model.fpp"], "layout", STALE),
    ("m02_d_uni", "fpp-to-layout", [b"-d", E + b"/" + U, b"model.fpp"], "layout", []),
    ("m03_d_uni_exists", "fpp-to-layout", [b"-d", E + b"/" + NIHON, b"model.fpp"], "layout",
     [E + b"/" + NIHON + b"/TLayout/a.txt"]),
    ("m04_d_latin1_bytes", "fpp-to-layout", [b"-d", b"\xe9", b"model.fpp"], "layout",
     [b"\xe9/TLayout/a.txt"]),
    ("m05_d_eucjp_bytes", "fpp-to-layout", [b"-d", b"\xc6\xfc\xcb\xdc", b"model.fpp"], "layout", []),
    ("m06_d_qmarks", "fpp-to-layout", [b"-d", E, b"model.fpp"], "layout", [b"??/TLayout/a.txt"]),
    ("m07_file_uni", "fpp-to-layout", [E + b".fpp"], "layout", []),
    ("m08_d_emoji", "fpp-to-layout", [b"-d", EMOJI, b"model.fpp"], "layout", []),
    ("m09_dict_d_uni", "fpp-to-dict", [b"-i", b"prelude.fpp", b"-d", E, b"model.fpp"], "dict",
     [E + b"/", b"??/"]),
    ("m10_dict_d_uni_missing", "fpp-to-dict", [b"-i", b"prelude.fpp", b"-d", E, b"model.fpp"], "dict", []),
    ("m11_dict_file_uni", "fpp-to-dict", [b"-i", b"prelude.fpp", E + b".fpp"], "dict", []),
    ("m12_dict_strings", "fpp-to-dict", [b"-i", b"prelude.fpp", b"-p", STRINGS, b"model.fpp"],
     "dict_strings", []),
    ("m13_dict_d_not_utf8", "fpp-to-dict", [b"-i", b"prelude.fpp", b"-d", b"a\xff", b"model.fpp"], "dict", []),
    ("m14_dict_d_not_utf8_exists", "fpp-to-dict", [b"-i", b"prelude.fpp", b"-d", b"a\xff", b"model.fpp"],
     "dict", [b"a\xff/", b"a" + FFFD + b"/"]),
    ("m15_dict_d_fffd_exists", "fpp-to-dict", [b"-i", b"prelude.fpp", b"-d", E, b"model.fpp"], "dict",
     [FFFD + FFFD + b"/"]),
    # of the fifth review
    ("r5_d_slashes", "fpp-to-layout", [b"-d", E + b"//" + U + b"/", b"model.fpp"], "layout", []),
    ("r5_d_qmarks_nested", "fpp-to-layout", [b"-d", E + b"/" + U, b"model.fpp"], "layout",
     [b"??/??/TLayout/a.txt"]),
    ("r5_d_three_bytes", "fpp-to-layout", [b"-d", "\u2603".encode(), b"model.fpp"], "layout", []),
    ("r5_d_ascii_stale", "fpp-to-layout", [b"-d", b"out", b"model.fpp"], "layout",
     [b"out/" + name for name in STALE]),
]


def make_locales():
    LOCALES.mkdir(parents=True, exist_ok=True)
    for name, charmap, source in MADE:
        if (LOCALES / name / "LC_CTYPE").is_file():
            continue
        # localedef exits with 1 for warnings and still writes the locale
        subprocess.run(["localedef", "-f", charmap, "-i", source, str(LOCALES / name)],
                       stderr=subprocess.DEVNULL, check=False)
        if not (LOCALES / name / "LC_CTYPE").is_file():
            sys.exit(f"error: localedef cannot make the locale {name} "
                     "(install the character maps of the C library: the package `locales`)")


def fill(directory, model, files):
    """The inputs of a case: the model (also under a name outside ASCII),
    the prelude, and the files and directories that are there before"""
    directory = os.fsencode(directory)
    os.makedirs(directory)
    text = (INPUTS / "locale" / f"{model}.fpp").read_bytes()
    for name in (b"model.fpp", E + b".fpp"):
        Path(os.fsdecode(os.path.join(directory, name))).write_bytes(text)
    shutil.copy(INPUTS / "prelude.fpp", os.path.join(directory, b"prelude.fpp"))
    for name in files:
        path = os.path.join(directory, name)
        os.makedirs(path if name.endswith(b"/") else os.path.dirname(path), exist_ok=True)
        if not name.endswith(b"/"):
            Path(os.fsdecode(path)).write_bytes(b"")


def tree(directory):
    """What is below `directory`: name -> content (None for a directory)"""
    found = {}
    top = os.fsencode(directory)
    for path, directories, files in os.walk(top):
        for name in directories:
            found[os.path.relpath(os.path.join(path, name), top)] = None
        for name in files:
            full = os.path.join(path, name)
            found[os.path.relpath(full, top)] = Path(os.fsdecode(full)).read_bytes()
    return found


def run(tools, case, locale):
    """Status, output, error (a JVM trace as its first line), files after"""
    _, tool, arguments, model, files = case
    directory = WORK / "run"
    if directory.exists():
        remove_tree(directory)
    fill(directory, model, files)
    environment = {name: value for name, value in os.environ.items()
                   if name not in LOCALE_VARIABLES + ("JDK_JAVA_OPTIONS",)}
    environment.update(locale)
    result = subprocess.run([os.fsencode(tools / tool), *arguments], cwd=directory, env=environment,
                            stdin=subprocess.DEVNULL, capture_output=True, check=False)
    error = result.stderr
    message = supplemental.jvm_trace_message(error)
    if message is not None:
        error = supplemental.JVM_TRACE + message + b"\n"
    return result.returncode, result.stdout, error, tree(directory)


def show(locale):
    return " ".join(f"{name}={value}" for name, value in locale.items()) or "(no locale)"


def differences():
    count = 0
    for case in CASES:
        for locale in ENVIRONMENTS:
            scala = run(SCALA, case, locale)
            rust = run(RUST, case, locale)
            if scala == rust:
                continue
            count += 1
            print(f"DIFFERENT {case[0]} in {show(locale)}")
            for what, first, second in zip(("status", "stdout", "stderr"), scala, rust):
                if first != second:
                    print(f"  {what}: reference {str(first)[:300]}\n  {what}: ours      {str(second)[:300]}")
            for name in sorted(set(scala[3]) | set(rust[3])):
                sides = [("there" if name in side[3] else "not there") for side in (scala, rust)]
                if scala[3].get(name, 0) != rust[3].get(name, 0):
                    print(f"  {name!r}: reference {sides[0]}, ours {sides[1]}"
                          + (", contents differ" if sides[0] == sides[1] else ""))
    return count


def main():
    if subprocess.run([str(ROOT / "scripts" / "check-reference-jdk.sh")], check=False).returncode:
        sys.exit(1)
    make_locales()
    if sys.argv[1:] == ["--self-test"]:
        # the planted defect: tools that take every locale for UTF-8
        eucjp = {"LC_ALL": "ja_JP.EUC-JP", **MADE_HERE}
        for name in ("m01_stale_uni", "m05_d_eucjp_bytes", "m12_dict_strings"):
            case = next(case for case in CASES if case[0] == name)
            if run(SCALA, case, eucjp) == run(RUST, case, {"LC_ALL": "C.UTF-8"}):
                sys.exit(f"error: {name}: the comparison does not see a tool that ignores the locale")
        print("self-test: a tool that ignores the locale is reported")
        return
    count = differences()
    total = len(CASES) * len(ENVIRONMENTS)
    print(f"{total - count} identical, {count} different ({len(CASES)} cases in {len(ENVIRONMENTS)} locales)")
    sys.exit(1 if count else 0)


main()
