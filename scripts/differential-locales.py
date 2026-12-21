#!/usr/bin/env python3
"""The tools against the reference in locales whose character set is not
UTF-8 or whose language has another upper case: the Java runtime of the
reference decodes the arguments of the process, encodes and decodes file
names, and encodes the standard streams in the character set of the locale
(fpp/src/native_encoding.rs), and converts case by the rules of its
language (fpp_core/src/jvm_case.rs).

usage: scripts/differential-locales.py [--self-test | --system]

The locales are made here with `localedef` of the C library (into
target/locales, used through LOCPATH): ISO-8859-1, EUC-JP, German in UTF-8,
Turkish, Azerbaijani and Lithuanian (the languages of other case), and `C`,
which every system has. Each case of scripts/locale-cases runs in
every environment of ENVIRONMENTS, in a directory that also has files whose
names are not ASCII, in UTF-8 and in ISO-8859-1. The exit status, the
standard output, the standard error (of a JVM stack trace, the first line)
and the files written must be identical. One case, whose output has names
in upper case, also runs in the environments of CASE_ENVIRONMENTS: the
variables, aliases and missing locales that decide which language the
runtime takes.

One deviation is declared (HISTORY.md, "Messages of the XML parser"): the
Java runtime has the messages of its XML parser in ten languages, we have
them in English. The cases of it are known beforehand (`declares`): each
must be that deviation and no other case may be, or the run fails; the run
prints them as `declared` with their number. A case is the deviation
(`deviation`) if the status, the standard output, the files written and the
standard error outside the text of the message are identical, the message
of the reference differs from ours, and ours is, byte for byte, what the
reference itself prints for the same input in the same environment when
its language is English (`-Duser.language=en`): so ours is the English
message of the same error, and that of the reference is not English.

`--self-test` shows that the comparison fails where it should: our tool in a
UTF-8 locale against the reference in ISO-8859-1 (what a tool that ignores
the locale does) must be reported as different, and so must our tool in
German against the reference in Turkish (a tool that ignores the language).

`--system` is the reduced form for a system without `localedef` of the GNU
C library (macOS): the same cases in the environments of SYSTEM, whose
locales the system ships, with no LOCPATH.

Both forms then run the supplemental tests of
conformance/platform-differentials.txt: tests whose expected output, which
the reference generated on Linux, does not hold on another platform. Here
the reference runs on their inputs on this platform, and the result must be
identical (of a JVM stack trace, all but the frames). That is the check of
such a test where the Conformance check does not run it.

Needs the reference tools (scripts/fetch-reference.sh), a release build, and
`localedef` with the character maps of the C library (the package `locales`
of Debian and Ubuntu). Exit status: 0 if every case agrees, 1 otherwise.
"""

import contextlib
import io
import os
import shutil
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree
import ratchet
import supplemental

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release"))
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin"))
INPUTS = ROOT / "scripts" / "locale-cases"
LOCALES = ROOT / "target" / "locales"
WORK = ROOT / "target" / "differential-locales"

# name of the locale, character map, source of the locale
MADE = [("en_US.ISO-8859-1", "ISO-8859-1", "en_US"), ("en_US.eucJP", "EUC-JP", "en_US"),
        ("de_DE.UTF-8", "UTF-8", "de_DE"),
        # the languages whose upper and lower case differ
        ("tr_TR.UTF-8", "UTF-8", "tr_TR"), ("az_AZ.UTF-8", "UTF-8", "az_AZ"),
        ("lt_LT.UTF-8", "UTF-8", "lt_LT"), ("tr_TR.ISO-8859-9", "ISO-8859-9", "tr_TR"),
        # names without a character set (on macOS the C library names none
        # for such a locale, and the runtime has ISO-8859-1)
        ("en_US", "ISO-8859-1", "en_US"), ("de_DE@euro", "ISO-8859-15", "de_DE@euro"),
        # character sets of more than one byte (on macOS the runtime writes
        # UTF-8 in such a locale; on Linux it writes the character set)
        # (of English: the runtime has the messages of its XML parser in
        # Chinese and Japanese, the declared deviation)
        ("en_US.GB2312", "GB2312", "en_US"), ("en_US.GBK", "GBK", "en_US"),
        ("en_US.SJIS", "SHIFT_JIS", "en_US"), ("en_US.Big5", "BIG5", "en_US"),
        ("en_US.GB18030", "GB18030", "en_US")]

# a directory to put first on PATH, with a program `locale` that is not the
# one of the C library: the tools must not ask it
FAKE_PATH = ROOT / "target" / "differential-locales" / "path"

# name, variables of the environment
ENVIRONMENTS = [
    ("en_US.ISO-8859-1", {"LC_ALL": "en_US.ISO-8859-1"}),
    ("en_US.eucJP", {"LC_ALL": "en_US.eucJP"}),
    ("C", {"LC_ALL": "C"}),
    ("de_DE.UTF-8", {"LC_ALL": "de_DE.UTF-8"}),
    ("messages-de", {"LANG": "en_US.ISO-8859-1", "LC_MESSAGES": "de_DE.UTF-8"}),
    # one category names a locale that is not installed: the runtime sets none
    ("one-category-missing", {"LANG": "en_US.ISO-8859-1", "LC_TIME": "xx_YY"}),
    ("not-installed", {"LC_ALL": "xx_YY.UTF-8"}),
    ("other-locale-on-path", {"LC_ALL": "en_US.ISO-8859-1", "PATH": "fake"}),
    ("tr_TR.UTF-8", {"LC_ALL": "tr_TR.UTF-8"}),
    ("az_AZ.UTF-8", {"LC_ALL": "az_AZ.UTF-8"}),
    ("lt_LT.UTF-8", {"LC_ALL": "lt_LT.UTF-8"}),
    ("tr_TR.ISO-8859-9", {"LC_ALL": "tr_TR.ISO-8859-9"}),
    ("en_US", {"LC_ALL": "en_US"}),
    ("lang-en_US", {"LANG": "en_US"}),
    ("de_DE@euro", {"LC_CTYPE": "de_DE@euro"}),
    ("en_US.GB2312", {"LC_ALL": "en_US.GB2312"}),
    ("en_US.GBK", {"LC_ALL": "en_US.GBK"}),
    ("en_US.SJIS", {"LC_ALL": "en_US.SJIS"}),
    ("en_US.Big5", {"LC_ALL": "en_US.Big5"}),
    ("en_US.GB18030", {"LC_ALL": "en_US.GB18030"}),
]

# How the Java runtime finds the language of its default locale: the
# variables that name the locale of messages, aliases of the C library,
# locales that the C library does not have.
CASE_ENVIRONMENTS = [
    {"LANG": "tr_TR.UTF-8"},
    {"LC_MESSAGES": "tr_TR.UTF-8"},
    {"LC_CTYPE": "tr_TR.UTF-8"},
    {"LC_COLLATE": "tr_TR.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_MESSAGES": "de_DE.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_CTYPE": "de_DE.UTF-8"},
    {"LANG": "de_DE.UTF-8", "LC_MESSAGES": "tr_TR.UTF-8"},
    {"LANG": "de_DE.UTF-8", "LC_CTYPE": "tr_TR.UTF-8"},
    {"LANG": "de_DE.UTF-8", "LC_ALL": "az_AZ.UTF-8"},
    {"LANG": "az_AZ.UTF-8", "LC_ALL": "de_DE.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_ALL": ""},
    {"LANG": "tr_TR.UTF-8", "LC_MESSAGES": ""},
    {"LANG": "tr_TR.UTF-8", "LC_ALL": "C"},
    {"LANG": "tr_TR.UTF-8", "LC_MESSAGES": "C"},
    {"LANG": "tr_TR.UTF-8", "LC_MESSAGES": "POSIX"},
    {"LANG": "tr_TR.UTF-8", "LC_CTYPE": "C"},
    {"LANG": "C", "LC_MESSAGES": "tr_TR.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_MESSAGES": "none_NONE.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_CTYPE": "none_NONE.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_TIME": "none_NONE.UTF-8"},
    {"LANG": "tr_TR.UTF-8", "LC_CTYPE": "none_NONE.UTF-8", "LC_TIME": "none_NONE.UTF-8"},
    {"LANG": "de_DE.UTF-8", "LC_MESSAGES": "tr_TR.UTF-8", "LC_CTYPE": "none_NONE"},
    {"LANG": "tr_TR.UTF-8", "LC_PAPER": "none_NONE.UTF-8"},
    {"LANG": "none_NONE.UTF-8", "LC_MESSAGES": "tr_TR.UTF-8", "LC_CTYPE": "tr_TR.UTF-8"},
    {"LANG": "none_NONE.UTF-8", "LC_ALL": "tr_TR.UTF-8"},
    {"LANG": "none_NONE.UTF-8", "LC_MESSAGES": "tr_TR.UTF-8"},
    {"LANG": "tr_TR"},
    {"LANG": "tr_TR.utf8"},
    {"LANG": "tr_TR.UTF-8@euro"},
    {"LANG": "tr"},
    {"LANG": "TR_TR.UTF-8"},
    {"LANG": "tr_CY.UTF-8"},
    {"LANG": "turkish"},
    {"LANG": "lithuanian"},
    {"LANG": "az_AZ.UTF-8"},
    {"LANG": "lt_LT.UTF-8"},
    {"LANG": "de_DE.UTF-8", "LANGUAGE": "tr"},
    {},
]
# the case that runs in them: a component, whose constants are in upper case
CASE_OF_ENVIRONMENT = ("fpp-to-cpp", ["-d", "made", "case.fpp"])

# the environments of `--system`: locales that macOS ships, and none
SYSTEM = [
    ("C", {"LC_ALL": "C"}),
    ("unset", {}),
    ("en_US.UTF-8", {"LC_ALL": "en_US.UTF-8"}),
    ("en_US.ISO8859-1", {"LC_ALL": "en_US.ISO8859-1"}),
    # the languages of other case: the runtime on macOS takes the language
    # from the settings of the user, not from these
    ("tr_TR.UTF-8", {"LC_ALL": "tr_TR.UTF-8"}),
    ("lang-tr", {"LANG": "tr_TR.UTF-8"}),
    ("lt_LT.UTF-8", {"LC_ALL": "lt_LT.UTF-8"}),
    # locales for which the C library of macOS names no character set
    ("en_US", {"LC_ALL": "en_US"}),
    ("lang-de_DE", {"LANG": "de_DE"}),
    ("ctype-ja_JP", {"LC_CTYPE": "ja_JP"}),
    # character sets of more than one byte, and one of one byte that has
    # no U+00E9: the runtime of macOS writes UTF-8 in the first two
    ("zh_CN.GBK", {"LC_ALL": "zh_CN.GBK"}),
    ("ja_JP.SJIS", {"LC_ALL": "ja_JP.SJIS"}),
    ("ru_RU.KOI8-R", {"LC_ALL": "ru_RU.KOI8-R"}),
    # character sets that the runtime of macOS does write
    ("zh_CN.GB18030", {"LC_ALL": "zh_CN.GB18030"}),
    ("ru_RU.CP866", {"LC_ALL": "ru_RU.CP866"}),
    ("en_US.ISO8859-15", {"LC_ALL": "en_US.ISO8859-15"}),
]

# environment, tool, arguments of the cases of the declared deviation: a
# document that is not well-formed, and a directory, which is read as one
MALFORMED = ("fpp-from-xml", ["bad.xml"])
DIRECTORY = ("fpp-from-xml", ["."])
DECLARED = [(name, *case) for name in ("de_DE.UTF-8", "messages-de") for case in (MALFORMED, DIRECTORY)]
# The languages in which the runtime has the messages of its XML parser,
# besides English (Portuguese of Brazil only). Measured on macOS: de, fr,
# ja by the settings, de, zh, ja by the environment.
MESSAGE_LANGUAGES = {"de", "es", "fr", "it", "ja", "ko", "pt-BR", "sv", "zh"}
# the reference with its language set to English
ENGLISH = {"FPP_REF_JAVA_OPTIONS": "-Duser.language=en"}


def system_languages():
    """`AppleLanguages` of the user of macOS as `defaults` prints it: None
    without the setting (a text where the system wants a list is none), or
    the list."""
    try:
        result = subprocess.run(["defaults", "read", "-g", "AppleLanguages"],
                                capture_output=True, text=True, check=False)
    except FileNotFoundError:
        return None
    return printed_languages(result.stdout) if result.returncode == 0 else None


def printed_languages(printed):
    """The list that `defaults read` printed, or None if it is no list."""
    printed = printed.strip()
    if not printed.startswith("("):
        return None
    return [item.strip().strip('",') for item in printed.strip("()").splitlines() if item.strip()]


def has_messages(language):
    """Whether the runtime has messages for `language`, a name like `de-DE`,
    `de_DE.UTF-8` or `pt-BR`."""
    parts = language.replace("_", "-").split(".")[0].split("-")
    return parts[0] in MESSAGE_LANGUAGES or "-".join(parts[:2]) in MESSAGE_LANGUAGES


def declares(environments, name, variables, case, languages):
    """Whether `case` in the environment `name` is one of the declared
    deviation. On Linux: the cases of DECLARED. With `--system` (measured
    on macOS 26, HISTORY.md): the two documents that are not well-formed,
    in every environment if the first language of the settings of the user
    is one of the runtime's; in none if it is another or there is no
    setting; and with an empty list where the locale of messages of the
    environment (`LC_ALL`, `LC_MESSAGES`, `LANG`) names such a language."""
    if environments is not SYSTEM:
        return (name, *case) in DECLARED
    if case not in (MALFORMED, DIRECTORY) or languages is None:
        return False
    if languages:
        return has_messages(languages[0])
    locale = variables.get("LC_ALL") or variables.get("LC_MESSAGES") or variables.get("LANG") or ""
    return has_messages(locale)

E_ACUTE = "\u00e9"
LATIN1_NAME = b"caf\xe9"
UTF8_NAME = "caf\u00e9".encode()

# tool, arguments: bytes are passed as they are, text as UTF-8
CASES = [
    ("fpp-from-xml", ["e.xml"]),
    MALFORMED,
    ("fpp-from-xml", [LATIN1_NAME + b".xml"]),
    ("fpp-from-xml", [UTF8_NAME + b".xml"]),
    ("fpp-from-xml", ["e.xml", LATIN1_NAME + b".xml"]),
    DIRECTORY,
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
    # a model whose name is not ASCII, and one that does not exist
    ("fpp-to-cpp", [UTF8_NAME + b".fpp"]),
    ("fpp-to-cpp", ["none" + E_ACUTE + ".fpp"]),
    ("fpp-to-dict", [UTF8_NAME + b".fpp"]),
    ("fpp-to-dict", ["none" + E_ACUTE + ".fpp"]),
    ("fpp-to-layout", [UTF8_NAME + b".fpp"]),
    ("fpp-to-layout", ["none" + E_ACUTE + ".fpp"]),
    # names in upper case: of a component, of the commands of a parameter,
    # of the severity of an event in a dictionary
    CASE_OF_ENVIRONMENT,
    ("fpp-to-cpp", ["-d", "made", "-u", "case.fpp"]),
    ("fpp-to-cpp", ["-d", "made", "-t", "case.fpp"]),
    ("fpp-check", ["case-param.fpp"]),
    ("fpp-to-dict", ["-d", "made", "-i", "case-dict/builtin.fpp,case-dict/config.fpp",
                     "-f", "v1", "case-dict/model.fpp"]),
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


def environment_of(variables):
    """The environment of a run: no locale variable but those of `variables`."""
    environment = {name: value for name, value in os.environ.items()
                   if name != "LANG" and name != "LANGUAGE" and not name.startswith("LC_")}
    environment.pop("JDK_JAVA_OPTIONS", None)
    environment.update(variables)
    if LOCALES.is_dir():
        environment["LOCPATH"] = str(LOCALES)
    if variables.get("PATH") == "fake":
        FAKE_PATH.mkdir(parents=True, exist_ok=True)
        fake = FAKE_PATH / "locale"
        fake.write_text("#!/bin/sh\necho UTF-8\n")
        fake.chmod(0o755)
        environment["PATH"] = f"{FAKE_PATH}{os.pathsep}{os.environ['PATH']}"
    return environment


def report_locales(environments):
    """What the C library says in each environment: explains a difference
    that is one of the machine, not of the tools."""
    for name, variables in environments:
        result = subprocess.run(["/usr/bin/locale", "charmap"], env=environment_of(variables),
                                capture_output=True, check=False)
        print(f"{name}: locale charmap {result.stdout.strip()!r}, warnings {result.stderr!r}")


def fill(directory):
    """The input files, and files whose names are not ASCII."""
    shutil.copytree(INPUTS, directory)
    made = os.fsencode(directory / "made")
    os.mkdir(made)
    xml = b'<enum name="E"><item name="a" value="1"/></enum>\n'
    for stem in (LATIN1_NAME, UTF8_NAME):
        base = os.path.join(os.fsencode(directory), stem)
        try:
            Path(os.fsdecode(base + b".xml")).write_bytes(xml)
            Path(os.fsdecode(base + b".fpp")).write_bytes(b"constant c = 2\n")
            Path(os.fsdecode(base + b".fppi")).write_bytes(b"constant q = 1\n")
        except OSError:
            # a file system that has only names of UTF-8 (macOS): the
            # cases then name a file that does not exist
            pass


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


def run(tools, tool, arguments, variables):
    """Status, output, error (a JVM trace as its first line) and files written."""
    directory = WORK / "run"
    if directory.exists():
        remove_tree(directory)
    fill(directory)
    environment = environment_of(variables)
    command = [os.fsencode(tools / tool)] + [os.fsencode(a) if isinstance(a, str) else a for a in arguments]
    result = subprocess.run(command, cwd=directory, env=environment, capture_output=True, check=False)
    error = result.stderr
    message = supplemental.jvm_trace_message(error)
    if message is not None:
        error = supplemental.JVM_TRACE + message + b"\n"
    return result.returncode, result.stdout, error, tree(directory)


def only_message_differs(scala, rust):
    """Whether the results differ in the message of the XML parser, in
    another language, and in nothing else: the text after the position in
    `error: org.xml.sax.SAXParseException; ...; columnNumber: N; MESSAGE`."""
    if scala[:2] != rust[:2] or scala[3] != rust[3]:
        return False

    def position(error):
        head, marker, rest = error.partition(b"; columnNumber: ")
        column, separator, message = rest.partition(b"; ")
        return (head, column) if marker and separator and b"\n" not in message[:-1] else None

    return scala[2] != rust[2] and position(scala[2]) is not None and position(scala[2]) == position(rust[2])


def deviation(scala, rust, english):
    """Whether `rust` against `scala` is the declared deviation: they
    differ in the text of the message only, and `rust` is in everything
    what the reference gives with its language set to English (`english`)."""
    return only_message_differs(scala, rust) and rust == english


def differences(environments, cases, ours=RUST):
    """The number of `cases` (tool, arguments) on which the tools of `ours`
    differ from the reference in one of `environments` (name, variables),
    and the number of cases of the declared deviation."""
    count = 0
    deviations = 0
    languages = system_languages() if environments is SYSTEM else None
    for name, variables in environments:
        for tool, arguments in cases:
            scala = run(SCALA, tool, arguments, variables)
            rust = run(ours, tool, arguments, variables)
            declared = declares(environments, name, variables, (tool, arguments), languages)
            if not declared and scala == rust:
                continue
            if declared and deviation(scala, rust, run(SCALA, tool, arguments, {**variables, **ENGLISH})):
                deviations += 1
                print(f"declared {name} {tool}: the message of the XML parser is in the language of the runtime "
                      f"({scala[2].rpartition(b'; ')[2][:60]!r}), ours is that of the reference in English, "
                      "nothing else differs")
                continue
            count += 1
            shown = b" ".join(os.fsencode(a) if isinstance(a, str) else a for a in arguments)
            print(f"DIFFERENT {name} {tool} {shown!r}"
                  + (" (declared: the message of the XML parser must differ, ours must be that of the "
                     "reference in English, and nothing else may differ)" if declared else ""))
            for what, first, second in zip(("status", "stdout", "stderr", "files"), scala, rust):
                if first != second:
                    print(f"  {what}: reference {str(first)[:300]}\n  {what}: ours      {str(second)[:300]}")
    if environments is SYSTEM:
        print(f"AppleLanguages: {'no setting' if languages is None else languages}")
    return count, deviations


def listed_tests():
    """The supplemental tests that a line of
    conformance/platform-differentials.txt names with this script."""
    script = Path(__file__).resolve().relative_to(ROOT).as_posix()
    return sorted({test.removeprefix(ratchet.SUPPLEMENTAL)
                   for test, _, named in ratchet.platform_differentials() if named == script})


def listed_differences(tests, ours=RUST):
    """The number of `tests` on which the tools of `ours` and the reference
    differ on this platform, by the rules of the supplemental tests."""
    count = 0
    for test in tests:
        scala = supplemental.run_tool(SCALA, test, "locales-reference")
        rust = supplemental.run_tool(ours, test, "locales-ours")
        if scala and rust and (supplemental.same_tree(scala, rust)
                               or supplemental.matches_jvm_trace(supplemental.TESTS / test, scala, rust)):
            continue
        count += 1
        print(f"DIFFERENT supplemental test {test}: compare {scala} and {rust}")
        for directory in filter(None, (scala, rust)):
            for name in ("status", "stdout", "stderr"):
                print(f"  {directory.parent.parent.name} {name}: {(directory / name).read_bytes()[:300]!r}")
    return count


def main():
    supplemental.pin_locale()
    if sys.argv[1:] == ["--system"]:
        if LOCALES.is_dir():
            sys.exit(f"error: {LOCALES} exists: --system uses the locales of the system only")
        environments = SYSTEM
    else:
        make_locales()
        environments = ENVIRONMENTS
    latin1 = ENVIRONMENTS[0][1]
    if sys.argv[1:] == ["--self-test"]:
        # the planted defect: our tools run in a UTF-8 locale where the
        # reference runs in ISO-8859-1, as tools that ignore the locale would
        planted = LOCALES / "planted.ISO-8859-1"
        if not planted.is_dir():
            subprocess.run(["localedef", "-f", "UTF-8", "-i", "en_US", str(planted)],
                           stderr=subprocess.DEVNULL, check=False)
        # the reference in ISO-8859-1 against ours in UTF-8 must differ
        scala = run(SCALA, "fpp-from-xml", ["e.xml"], latin1)
        rust = run(RUST, "fpp-from-xml", ["e.xml"], {"LC_ALL": "planted.ISO-8859-1"})
        if scala == rust:
            sys.exit("error: the comparison does not see a tool that writes UTF-8 in an ISO-8859-1 locale")
        print("self-test: a tool that ignores the locale is reported")
        # the reference in Turkish against ours in German must differ, in a
        # case where nothing but the language does
        turkish = run(SCALA, *CASE_OF_ENVIRONMENT, {"LC_ALL": "tr_TR.UTF-8"})
        german = run(RUST, *CASE_OF_ENVIRONMENT, {"LC_ALL": "de_DE.UTF-8"})
        if turkish == german or run(SCALA, *CASE_OF_ENVIRONMENT, {"LC_ALL": "de_DE.UTF-8"}) != german:
            sys.exit("error: the comparison does not see a tool that ignores the language of the locale")
        print("self-test: a tool that ignores the language of the locale is reported")
        # the declared deviation: the same message is not one, nor is another status
        german = run(SCALA, *MALFORMED, {"LC_ALL": "de_DE.UTF-8"})
        english = run(SCALA, *MALFORMED, latin1)
        if not only_message_differs(german, english):
            sys.exit("error: the message of the XML parser in German and in English is not the declared deviation")
        if only_message_differs(german, german) or only_message_differs(german, (0, *english[1:])) \
                or only_message_differs(german, (*english[:2], english[2].replace(b"47", b"48"), english[3])):
            sys.exit("error: the declared deviation admits more than the text of the message")
        # ours must be the message of the reference in English: not another
        # English message, not the German one, not the French one
        forced = run(SCALA, *MALFORMED, {"LC_ALL": "de_DE.UTF-8", **ENGLISH})
        other = (*english[:2], english[2].replace(b"must be terminated", b"must be ended"), english[3])
        french = run(SCALA, *MALFORMED, {"LC_ALL": "de_DE.UTF-8", "FPP_REF_JAVA_OPTIONS": "-Duser.language=fr"})
        if forced != english or not deviation(german, english, forced) or other == english \
                or deviation(german, other, forced) or deviation(german, german, forced) \
                or french in (german, english) or deviation(german, french, forced):
            sys.exit("error: the declared deviation admits a message that is not that of the reference in English")
        print("self-test: the declared deviation is the text of the message and nothing else, "
              "and ours the message of the reference in English")
        # the cases that `--system` expects of it, as measured on macOS
        expected = {None: 0, "(\n)": 8, '(\n    "de-DE"\n)': 32, '(\n    "ja-JP",\n    "en-US"\n)': 32,
                    '(\n    "en-US",\n    "de-DE"\n)': 0, "en": 0, '(\n    "pt-PT"\n)': 0, '(\n    "pt-BR"\n)': 32}
        for printed, number in expected.items():
            languages = None if printed is None else printed_languages(printed)
            found = sum(declares(SYSTEM, name, variables, case, languages)
                        for name, variables in SYSTEM for case in CASES)
            if found != number:
                sys.exit(f"error: {found} cases of the declared deviation with AppleLanguages {printed!r}, not {number}")
        print("self-test: the cases of the declared deviation with --system are those measured on macOS")
        # tools that print one word and succeed: the comparison itself, as
        # `main` runs it, must report every case and every listed test
        tests = listed_tests()
        stub = WORK / "stub"
        stub.mkdir(parents=True, exist_ok=True)
        for tool in {tool for tool, _ in CASES} | {test.split("/")[0] for test in tests}:
            (stub / tool).write_text("#!/bin/sh\necho stub\n")
            (stub / tool).chmod(0o755)
        with contextlib.redirect_stdout(io.StringIO()):
            status, cases, count, listed = compare(ENVIRONMENTS[:1], stub)
        if status != 1 or not cases or count != cases:
            sys.exit(f"error: the comparison does not see a tool that prints one word: {count} of {cases} cases")
        if not tests or listed != len(tests):
            sys.exit("error: the listed supplemental tests do not see a tool that prints one word: "
                     f"{listed} of {len(tests)} tests")
        print(f"self-test: a tool that prints one word is reported on every case ({cases}) and on every "
              f"listed supplemental test ({len(tests)})")
        return
    sys.exit(compare(environments, RUST)[0])


def compare(environments, ours):
    """Compare the tools of `ours` with the reference in `environments` and
    on the listed supplemental tests; return the exit status, the number of
    cases, of cases that differ and of listed tests that differ."""
    report_locales(environments)
    count, deviations = differences(environments, CASES, ours)
    cases = len(environments) * len(CASES)
    if environments is ENVIRONMENTS:
        named = [(str(variables), variables) for variables in CASE_ENVIRONMENTS]
        count += differences(named, [CASE_OF_ENVIRONMENT], ours)[0]
        cases += len(named)
        environments = environments + named
    print(f"{cases} cases in {len(environments)} environments, {count} differences, "
          f"{deviations} of the declared deviation (each expected: a case that is expected and is not "
          "the deviation, or is not expected and differs, is a difference)")
    tests = listed_tests()
    listed = listed_differences(tests, ours)
    print(f"{len(tests)} supplemental tests of {ratchet.PLATFORM_DIFFERENTIALS.relative_to(ROOT)} "
          f"on {supplemental.this_platform()}, {listed} differences")
    return (1 if count or listed else 0), cases, count, listed


if __name__ == "__main__":
    main()
