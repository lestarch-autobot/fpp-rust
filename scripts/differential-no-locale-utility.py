#!/usr/bin/env python3
"""The tools against the reference on a system without the utility `locale`.

usage: scripts/differential-no-locale-utility.py [--self-test]

Our tools ask `/usr/bin/locale` for the character set of the locale. Where
it cannot be run they look for the locale as the C library does: in the
directories of LOCPATH and in `/usr/lib/locale`, and, without LOCPATH, in
the archive `/usr/lib/locale/locale-archive`. This script compares them
with the reference there (the table of the seventh review, `loc/nolocale*.sh`
of its archive, and more): a locale that is installed in the archive only,
in a directory only, hidden by LOCPATH, not installed and named UTF-8, and
one category that is not installed.

The system is made in a mount namespace of its own (`sudo unshare -m`): an
empty file over `/usr/bin/locale`, and over `/usr/lib/locale` a directory
made here with `localedef`: an archive with `en_US.utf8` and `ja_JP.eucjp`,
and the directory `C.utf8`. Nothing outside the namespace changes. The
tools run as the user that started the script.

`--self-test` shows that the comparison fails where it should: our tools
with LC_ALL=en_US.UTF-8 against the reference in a locale that is not
installed, as tools that trust the name of the locale would be.

Needs the reference tools (scripts/fetch-reference.sh), a release build,
`sudo` without a password, `unshare`, and `localedef` with the character
maps of the C library (the package `locales` of Debian and Ubuntu). Exit
status: 0 if every case agrees, 1 otherwise.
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
]


def make_system():
    """The directory to mount over DIRECTORY."""
    if SYSTEM.is_dir():
        shutil.rmtree(SYSTEM)
    locales = SYSTEM / DIRECTORY.lstrip("/")
    locales.mkdir(parents=True)

    def localedef(*arguments):
        # localedef exits with 1 for warnings and still writes the locale
        subprocess.run(["localedef", *arguments], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                       check=False)

    localedef(f"--prefix={SYSTEM}", "-i", "en_US", "-f", "UTF-8", "en_US.UTF-8")
    localedef(f"--prefix={SYSTEM}", "-i", "ja_JP", "-f", "EUC-JP", "ja_JP.eucJP")
    localedef("--no-archive", "-i", "C", "-f", "UTF-8", str(locales / "C.utf8"))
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
        shutil.rmtree(directory)
    directory.mkdir(parents=True)
    (directory / "in.xml").write_bytes(XML)
    (directory / f"n{E_ACUTE}.xml").write_bytes(XML)
    (directory / "m.fpp").write_text("module M { enum E { a } }\n")
    (directory / f"n{E_ACUTE}.fpp").write_text(f'constant c = "{E_ACUTE}"\nconstant c = 1\n')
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
        print("self-test: a tool that trusts the name of a locale is reported; the reference "
              "finds the locale of the archive and not the one that is not installed")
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
