#!/usr/bin/env python3
"""The tools against the reference on a system without the utility `locale`.

usage: scripts/differential-no-locale-utility.py [--self-test]

Our tools look for the locale as the C library does (fpp/src/locale.rs):
in the directories of LOCPATH and in `/usr/lib/locale`, and, without
LOCPATH, in the archive `/usr/lib/locale/locale-archive`; they have both
the character set and the language of upper case from there, and need no
utility for it. This script compares them with the reference on a system
that has none (the table of the seventh review, `loc/nolocale*.sh` of its
archive, and more): a locale that is installed in the archive only, in a
directory only, hidden by LOCPATH, not installed and named UTF-8, one
category that is not installed, a name with `/`; and for each of these a
Turkish, Azerbaijani or Lithuanian locale, in which the reference has
another upper case if and only if the locale is installed.

The system is made in a mount namespace of its own (`sudo unshare -m`): an
empty file over `/usr/bin/locale`, and over `/usr/lib/locale` a directory
made here with `localedef`: an archive with `en_US.utf8`, `ja_JP.eucjp`,
`tr_TR.utf8`, `tr_TR.iso88599` and `az_AZ.utf8`, and the directories
`C.utf8` and `lt_LT.utf8`. Nothing outside the namespace changes. The
tools run as the user that started the script.

`--self-test` shows that the comparison fails where it should: our tools
with LC_ALL=en_US.UTF-8 against the reference in a locale that is not
installed, as tools that trust the name of the locale would be; and that
the reference has the Turkish upper case in the Turkish locale of the
archive and not in one that is not installed.

Needs the reference tools (scripts/fetch-reference.sh), a release build,
`sudo` without a password, `unshare`, and `localedef` with the character
maps of the C library (the package `locales` of Debian and Ubuntu). Exit
status: 0 if every case agrees, 1 otherwise.
"""

import os
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree
import supplemental

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release"))
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin"))
WORK = ROOT / "target" / "differential-no-locale-utility"
SYSTEM = WORK / "system"
UTILITY = "/usr/bin/locale"
DIRECTORY = "/usr/lib/locale"

# name of the environment, its variables
ENVIRONMENTS = [
    # installed: in the archive, in the directory
    ("archive", {"LC_ALL": "en_US.UTF-8"}),
    ("archive-short-name", {"LC_ALL": "en_US.utf8"}),
    ("archive-lang", {"LANG": "en_US.UTF-8"}),
    ("archive-not-utf8", {"LC_ALL": "ja_JP.eucJP"}),
    ("directory", {"LC_ALL": "C.UTF-8"}),
    ("directory-lang", {"LANG": "C.utf8"}),
    ("c", {"LC_ALL": "C"}),
    ("none", {}),
    # LOCPATH hides the archive, not the directory
    ("locpath-hides-archive", {"LC_ALL": "en_US.UTF-8", "LOCPATH": DIRECTORY}),
    ("locpath-keeps-directory", {"LC_ALL": "C.UTF-8", "LOCPATH": DIRECTORY}),
    ("locpath-elsewhere", {"LC_ALL": "C.UTF-8", "LOCPATH": "/nonexistent"}),
    ("locpath-elsewhere-archive", {"LC_ALL": "en_US.UTF-8", "LOCPATH": "/nonexistent"}),
    ("locpath-empty", {"LC_ALL": "en_US.UTF-8", "LOCPATH": ""}),
    # not installed, whatever the name says
    ("not-installed", {"LC_ALL": "de_DE.UTF-8"}),
    ("not-installed-lang", {"LANG": "xx_YY.utf8"}),
    ("not-installed-en-gb", {"LANG": "en_GB.UTF-8"}),
    ("not-installed-modifier", {"LC_ALL": "en_US.UTF-8@euro"}),
    # one category that is not installed
    ("messages-not-installed", {"LANG": "en_US.UTF-8", "LC_MESSAGES": "xx_YY"}),
    ("time-not-installed", {"LANG": "C.UTF-8", "LC_TIME": "nope.UTF-8"}),
    ("ctype-installed-lang-not", {"LANG": "xx_YY", "LC_CTYPE": "en_US.UTF-8"}),
    # LC_ALL decides for every category
    ("all-over-category", {"LC_ALL": "en_US.UTF-8", "LC_NUMERIC": "bogus"}),
    # categories of two installed locales
    ("archive-and-directory", {"LANG": "C.UTF-8", "LC_TIME": "en_US.UTF-8"}),
    ("ctype-c", {"LANG": "en_US.UTF-8", "LC_CTYPE": "C"}),
    # the language of upper case: a locale of the archive only
    ("case-archive-tr", {"LC_ALL": "tr_TR.UTF-8"}),
    ("case-archive-tr-lang", {"LANG": "tr_TR.utf8"}),
    ("case-archive-tr-latin5", {"LC_ALL": "tr_TR.ISO-8859-9"}),
    ("case-archive-az", {"LC_ALL": "az_AZ.UTF-8"}),
    ("case-archive-alias", {"LANG": "turkish"}),
    ("case-archive-messages", {"LANG": "en_US.UTF-8", "LC_MESSAGES": "tr_TR.UTF-8"}),
    ("case-archive-ctype-only", {"LANG": "en_US.UTF-8", "LC_CTYPE": "tr_TR.UTF-8"}),
    ("case-archive-messages-c", {"LANG": "tr_TR.UTF-8", "LC_MESSAGES": "C"}),
    # ... of a directory only
    ("case-directory-lt", {"LC_ALL": "lt_LT.UTF-8"}),
    ("case-directory-lt-locpath", {"LC_ALL": "lt_LT.UTF-8", "LOCPATH": DIRECTORY}),
    # ... that is not installed
    ("case-hidden-tr", {"LC_ALL": "tr_TR.UTF-8", "LOCPATH": "/nonexistent"}),
    ("case-not-installed-tr", {"LC_ALL": "tr_CY.UTF-8"}),
    ("case-not-installed-az", {"LANG": "az_IR.UTF-8"}),
    ("case-time-not-installed", {"LANG": "tr_TR.UTF-8", "LC_TIME": "xx_YY"}),
    ("case-no-territory", {"LC_ALL": "tr"}),
    # a name with `/` is no locale
    ("slash-after", {"LC_ALL": "tr_TR.UTF-8/"}),
    ("slash-before", {"LC_ALL": "./C.utf8", "LOCPATH": DIRECTORY}),
    ("slash-absolute", {"LC_ALL": f"{DIRECTORY}/C.utf8", "LOCPATH": DIRECTORY}),
    ("slash-category", {"LANG": "C.UTF-8", "LC_PAPER": "/"}),
    ("slash-directory-lt", {"LANG": "lt_LT.utf8/", "LOCPATH": DIRECTORY}),
]

XML = ('<enum name="E"><comment>caf\u00e9 \u20ac \u65e5</comment>'
       '<item name="x" value="1" comment="\u00fc"/></enum>\n').encode()
E_ACUTE = "\u00e9"

# tool, arguments
CASES = [
    ("fpp-from-xml", ["in.xml"]),
    ("fpp-from-xml", [f"n{E_ACUTE}.xml"]),
    ("fpp-from-xml", [f"missing{E_ACUTE}.xml"]),
    ("fpp-to-cpp", ["-d", f"d{E_ACUTE}", "m.fpp"]),
    ("fpp-to-cpp", ["-d", f"made{E_ACUTE}", "m.fpp"]),
    ("fpp-check", [f"n{E_ACUTE}.fpp"]),
    # the command PIN_PRM_SET is that of the parameter, unless the upper
    # case of `pin` has a dotted I
    ("fpp-check", ["case.fpp"]),
    ("fpp-to-cpp", ["-d", "case", "case.fpp"]),
]

CASE_MODEL = """module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port PrmGet
  port PrmSet
}
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param get port prmGetOut
  param set port prmSetOut
  param pin: U32
  sync command PIN_PRM_SET
}
"""


def make_system():
    """The directory to mount over DIRECTORY."""
    if SYSTEM.is_dir():
        remove_tree(SYSTEM)
    locales = SYSTEM / DIRECTORY.lstrip("/")
    locales.mkdir(parents=True)

    def localedef(*arguments):
        # localedef exits with 1 for warnings and still writes the locale
        subprocess.run(["localedef", *arguments], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                       check=False)

    localedef(f"--prefix={SYSTEM}", "-i", "en_US", "-f", "UTF-8", "en_US.UTF-8")
    localedef(f"--prefix={SYSTEM}", "-i", "ja_JP", "-f", "EUC-JP", "ja_JP.eucJP")
    localedef(f"--prefix={SYSTEM}", "-i", "tr_TR", "-f", "UTF-8", "tr_TR.UTF-8")
    localedef(f"--prefix={SYSTEM}", "-i", "tr_TR", "-f", "ISO-8859-9", "tr_TR.ISO-8859-9")
    localedef(f"--prefix={SYSTEM}", "-i", "az_AZ", "-f", "UTF-8", "az_AZ.UTF-8")
    localedef("--no-archive", "-i", "C", "-f", "UTF-8", str(locales / "C.utf8"))
    localedef("--no-archive", "-i", "lt_LT", "-f", "UTF-8", str(locales / "lt_LT.utf8"))
    if not (locales / "locale-archive").is_file() or not (locales / "C.utf8" / "LC_CTYPE").is_file():
        sys.exit("error: localedef cannot make the locales "
                 "(install the character maps of the C library: the package `locales`)")
    return locales


def environment_of(variables):
    """The environment of a run: no locale variable but those of `variables`."""
    environment = {name: value for name, value in os.environ.items()
                   if name not in ("LANG", "LANGUAGE", "LOCPATH") and not name.startswith("LC_")}
    environment.pop("JDK_JAVA_OPTIONS", None)
    environment.update(variables)
    return environment


def run(tools, tool, arguments, variables):
    """Status, output, error (a JVM trace as its first line) and files written."""
    directory = WORK / "run"
    if directory.exists():
        remove_tree(directory)
    directory.mkdir(parents=True)
    (directory / "in.xml").write_bytes(XML)
    (directory / f"n{E_ACUTE}.xml").write_bytes(XML)
    (directory / "m.fpp").write_text("module M { enum E { a } }\n")
    (directory / f"n{E_ACUTE}.fpp").write_text(f'constant c = "{E_ACUTE}"\nconstant c = 1\n')
    (directory / "case.fpp").write_text(CASE_MODEL)
    (directory / "case").mkdir()
    (directory / f"d{E_ACUTE}").mkdir()
    result = subprocess.run([str(tools / tool), *arguments], cwd=directory, env=environment_of(variables),
                            capture_output=True, check=False)
    error = result.stderr
    message = supplemental.jvm_trace_message(error)
    if message is not None:
        error = supplemental.JVM_TRACE + message + b"\n"
    files = {path.relative_to(directory).as_posix(): path.read_bytes() if path.is_file() else None
             for path in sorted(directory.rglob("*"))}
    return result.returncode, result.stdout, error, files


def inside(self_test):
    """In the namespace, as the user: compare."""
    try:
        subprocess.run([UTILITY, "charmap"], capture_output=True, check=False)
        sys.exit(f"error: {UTILITY} can be run: this is not the system without it")
    except OSError:
        pass
    if self_test:
        missing = dict(ENVIRONMENTS)["not-installed"]
        scala = run(SCALA, "fpp-from-xml", ["in.xml"], missing)
        if scala == run(RUST, "fpp-from-xml", ["in.xml"], dict(ENVIRONMENTS)["archive"]):
            sys.exit("error: the comparison does not see a tool that takes a locale that is not "
                     "installed for UTF-8")
        if b"?" not in scala[1]:
            sys.exit("error: the reference writes UTF-8 in a locale that is not installed: "
                     "the system is not the one that this script makes")
        installed = run(SCALA, "fpp-from-xml", ["in.xml"], dict(ENVIRONMENTS)["archive"])
        if b"?" in installed[1] or "\u00fc".encode() not in installed[1]:
            sys.exit("error: the reference does not find the locale of the archive")
        turkish = run(SCALA, "fpp-check", ["case.fpp"], dict(ENVIRONMENTS)["case-archive-tr"])
        absent = run(SCALA, "fpp-check", ["case.fpp"], dict(ENVIRONMENTS)["case-not-installed-tr"])
        if turkish[0] != 0 or absent[0] != 1 or b"PIN_PRM_SET" not in absent[2]:
            sys.exit("error: the reference does not have the Turkish upper case in the Turkish "
                     "locale of the archive only")
        if absent == run(RUST, "fpp-check", ["case.fpp"], dict(ENVIRONMENTS)["case-archive-tr"]):
            sys.exit("error: the comparison does not see a tool that has the upper case of the "
                     "root locale in a Turkish locale")
        print("self-test: a tool that trusts the name of a locale is reported, and so is one "
              "without the Turkish upper case; the reference finds the locale of the archive and "
              "not the one that is not installed")
        return
    count = 0
    ascii_environments = set()
    for name, variables in ENVIRONMENTS:
        for tool, arguments in CASES:
            scala = run(SCALA, tool, arguments, variables)
            rust = run(RUST, tool, arguments, variables)
            if (tool, arguments) == CASES[0] and b"?" in scala[1]:
                ascii_environments.add(name)
            if scala == rust:
                continue
            count += 1
            print(f"DIFFERENT {name} {tool} {' '.join(arguments)}")
            for what, first, second in zip(("status", "stdout", "stderr", "files"), scala, rust):
                if first != second:
                    print(f"  {what}: reference {str(first)[:300]}\n  {what}: ours      {str(second)[:300]}")
    print("the reference does not write UTF-8 in: " + ", ".join(sorted(ascii_environments)))
    print(f"{len(ENVIRONMENTS) * len(CASES)} cases in {len(ENVIRONMENTS)} environments "
          f"without {UTILITY}, {count} differences")
    sys.exit(1 if count else 0)


def main():
    arguments = sys.argv[1:]
    if arguments[:1] == ["--inside"]:
        inside(arguments[1:] == ["--self-test"])
        return
    if arguments not in ([], ["--self-test"]):
        sys.exit(__doc__.split("\n\n")[1])
    supplemental.pin_locale()
    locales = make_system()
    # in a mount namespace, as root: hide the utility and the locales of the
    # system; then the comparison, as this user, with this environment
    script = ('set -e; mount --bind /dev/null "$1"; mount --bind "$2" "$3"; shift 3; '
              'exec setpriv --reuid "$1" --regid "$2" --init-groups '
              '"${@:3}"')
    command = ["sudo", "-E", "unshare", "-m", "bash", "-c", script, "bash", UTILITY, str(locales), DIRECTORY,
               str(os.getuid()), str(os.getgid()), "env", f"PATH={os.environ['PATH']}",
               sys.executable, str(Path(__file__).resolve()), "--inside", *arguments]
    sys.exit(subprocess.run(command, check=False).returncode)


if __name__ == "__main__":
    main()
