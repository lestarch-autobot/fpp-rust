#!/usr/bin/env python3
"""The lookup of locales of the tools against the GNU C library.

usage: scripts/differential-locale-lookup.py [--self-test | --archives] [SEED [CASES]]

The tools find the locale of the process in the files of the C library
themselves (fpp/src/locale/glibc.rs), where the Java runtime of the
reference calls the library. This script compares the two on generated
systems: for each case a `LOCPATH` of directories of locales under names
that the C library may or may not find (with and without territory,
character set, modifier), some of them damaged (a category missing, cut
short, of another locale, a directory `LC_X/SYS_LC_X`), and an environment
that names locales in every spelling: other cases of letters, other names
of the character set, aliases of `locale.alias`, names with `/`.

The answer of the C library is that of its utility `locale charmap`: the
character set, or `C` where it warns that it cannot set a category (the
Java runtime sets all categories at once, and none if one fails). Ours is
that of the example `locale-probe` of the crate `fpp`.

The cases run in a mount namespace of their own (`sudo unshare -m`) with a
directory made here over `/usr/lib/locale`: an archive of some locales and
a directory of one, so that the archive, its being hidden by `LOCPATH` and
the order of the two are compared as well. Nothing outside the namespace
changes.

With `--archives` the archive is damaged in turn instead (eighth review): the magic number
zeroed, the file cut to half and elsewhere, ranges of bytes zeroed, each
word of the header and each offset and length of the records of the locales
set to values at and beyond the end of the file; on each damaged archive
the environments that name its locales are compared. The C library does
not look at the magic number, and it has a locale only if the file of
every category of its record lies inside the archive. An archive on which
the utility dies or does not end (a record that points outside the file in a way that the
library does not see) is counted and not compared.

`--self-test` shows that the comparison fails where it should: against a
lookup that trusts the name of the locale, and, on the damaged archives,
against one that wants the magic number and else reads the archive as if
it were whole.

Needs `sudo` without a password, `unshare`, `localedef` with the character
maps of the C library (the package `locales` of Debian and Ubuntu) and a
release build of the example (`cargo build --release -p fpp --example
locale-probe`). Exit status: 0 if every case agrees, 1 otherwise.
"""

import os
import random
import shutil
import struct
import subprocess
import sys
from pathlib import Path

from scratch import remove_tree

ROOT = Path(__file__).resolve().parent.parent
PROBE = ROOT / "target" / "release" / "examples" / "locale-probe"
WORK = ROOT / "target" / "differential-locale-lookup"
DIRECTORY = "/usr/lib/locale"
UTILITY = "/usr/bin/locale"

# name, source and character map of the locales that are made once
POOL = [
    ("tr-utf8", "tr_TR", "UTF-8"),
    ("tr-latin5", "tr_TR", "ISO-8859-9"),
    ("ja-euc", "ja_JP", "EUC-JP"),
    ("lt-utf8", "lt_LT", "UTF-8"),
]
# the locales of the archive of the system, and its one directory
ARCHIVE = [("tr_TR", "UTF-8", "tr_TR.UTF-8"), ("tr_TR", "ISO-8859-9", "tr_TR"),
           ("ja_JP", "EUC-JP", "ja_JP.eucJP"), ("de_DE", "ISO-8859-1", "de_DE.ISO-8859-1")]
SYSTEM_DIRECTORY = ("lt-utf8", "lt_LT.utf8")

CATEGORIES = ["LC_CTYPE", "LC_NUMERIC", "LC_TIME", "LC_COLLATE", "LC_MONETARY", "LC_MESSAGES", "LC_PAPER",
              "LC_NAME", "LC_ADDRESS", "LC_TELEPHONE", "LC_MEASUREMENT", "LC_IDENTIFICATION"]

LANGUAGES = ["tr", "ja", "lt", "de", "TR", "xx", ""]
TERRITORIES = ["TR", "JP", "LT", "DE", "tr", "XX", ""]
CODESETS = ["UTF-8", "utf8", "UTF8", "utf-8", "Utf8", "UTF_8", "u-t-f-8", "utf+8", "ISO-8859-9", "iso88599",
            "ISO8859-9", "ISO_8859-9", "8859_9", "88599", "latin5", "LATIN5", "L5", "EUC-JP", "eucJP", "eucjp",
            "ujis", "EUC_JP", "ISO-8859-1", "iso88591", "FOO", "", "9", "utf8.x",
            # aliases of the converters of the C library, built in and of its files
            "ISO-IR-193", "OSF05010001", "iso-ir-148", "csISOLatin5", "CP367", "OSF00030010"]
MODIFIERS = ["x", "euro", "latin", ""]
# names that are not built of parts
WHOLE = ["C", "POSIX", "C.UTF-8", "turkish", "Turkish", "TURKISH", "japanese", "japanese.euc", "lithuanian",
         "deutsch", "german", ".", "..", "/", "tr_TR.UTF-8/", "./tr_TR.UTF-8", "tr_TR/../tr_TR", "a..b",
         "tr_TR.UTF-8 ", " tr_TR", "tr-TR", "tr_TR:en", "LC_MESSAGES=tr_TR.UTF-8", "@x", "_TR", ".utf8",
         "tr__TR", "tr_TR_X", "tr@x.UTF-8", "tr.UTF-8_TR"]


def name_of(rng):
    """A name of a locale, more often than not one that is somewhere."""
    if rng.random() < 0.15:
        return rng.choice(WHOLE)
    often = lambda values, count: rng.choice(values[:count] if rng.random() < 0.7 else values)
    name = often(LANGUAGES, 3)
    if rng.random() < 0.7:
        name += "_" + often(TERRITORIES, 3)
    if rng.random() < 0.7:
        name += "." + often(CODESETS, 10)
    if rng.random() < 0.2:
        name += "@" + rng.choice(MODIFIERS)
    return name


def directory_name_of(rng, name):
    """The name of a directory that the C library may find for `name`."""
    if rng.random() < 0.3:
        return name_of(rng)
    head, _, modifier = name.partition("@")
    head, _, codeset = head.partition(".")
    language, _, territory = head.partition("_")
    short = "".join(c for c in codeset.lower() if c.isalnum())
    codeset = rng.choice([codeset, short, short, ""])
    result = language
    if territory and rng.random() < 0.7:
        result += "_" + territory
    if codeset:
        result += "." + codeset
    if modifier and rng.random() < 0.5:
        result += "@" + modifier
    return result


def damage(rng, locale):
    """Change the directory `locale` in one way."""
    category = rng.choice(CATEGORIES)
    file = locale / category
    if file.is_dir():
        file = file / f"SYS_{category}"
    kind = rng.randrange(8)
    if kind == 0:
        file.unlink()
    elif kind == 1:
        file.write_bytes(b"")
    elif kind == 2:
        data = file.read_bytes()
        file.write_bytes(data[:rng.randrange(len(data))])
    elif kind == 3:
        data = bytearray(file.read_bytes())
        data[rng.randrange(4)] ^= 1 << rng.randrange(8)
        file.write_bytes(data)
    elif kind == 4:
        # the file of another locale, which may be of another character set
        other = WORK / "pool" / rng.choice(POOL)[0] / file.relative_to(locale)
        file.write_bytes(other.read_bytes())
    elif kind == 5:
        # the file of another category
        other = rng.choice([c for c in CATEGORIES if c not in (category, "LC_MESSAGES")])
        file.write_bytes((locale / other).read_bytes() if (locale / other).is_file() else b"x")
    elif kind == 6 and file.parent == locale:
        data = file.read_bytes()
        file.unlink()
        file.mkdir()
        (file / f"SYS_{category}").write_bytes(data)
    elif kind == 7 and category == "LC_MESSAGES":
        data = file.read_bytes()
        remove_tree(locale / category)
        (locale / category).write_bytes(data)


def localedef(*arguments):
    # localedef exits with 1 for warnings and still writes the locale
    subprocess.run(["localedef", *arguments], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)


def make_pool():
    """The locales that the cases copy, and the system to mount."""
    if WORK.is_dir():
        remove_tree(WORK)
    (WORK / "pool").mkdir(parents=True)
    for name, source, charmap in POOL:
        localedef("--no-archive", "-i", source, "-f", charmap, str(WORK / "pool" / name))
        if not (WORK / "pool" / name / "LC_CTYPE").is_file():
            sys.exit("error: localedef cannot make the locales "
                     "(install the character maps of the C library: the package `locales`)")
    system = WORK / "system"
    locales = system / DIRECTORY.lstrip("/")
    locales.mkdir(parents=True)
    for source, charmap, name in ARCHIVE:
        localedef(f"--prefix={system}", "-i", source, "-f", charmap, name)
    shutil.copytree(WORK / "pool" / SYSTEM_DIRECTORY[0], locales / SYSTEM_DIRECTORY[1])
    if not (locales / "locale-archive").is_file():
        sys.exit("error: localedef cannot make the archive")
    return locales


def make_case(rng, index):
    """The variables of case `index`, after making its directories."""
    variables = {}
    names = [name_of(rng)]
    if rng.random() < 0.5:
        variables["LC_ALL"] = names[0]
    else:
        variables["LANG"] = names[0]
    for _ in range(rng.choice([0, 0, 0, 1, 2])):
        names.append(name_of(rng) if rng.random() < 0.5 else names[0])
        variables[rng.choice(CATEGORIES)] = names[-1]
    kind = rng.randrange(10)
    if kind == 0:
        variables["LOCPATH"] = ""
    elif kind >= 4:
        path = []
        for d in range(rng.choice([1, 1, 2])):
            directory = WORK / "cases" / str(index) / str(d)
            directory.mkdir(parents=True)
            path.append(str(directory))
            for _ in range(rng.choice([1, 1, 2, 3])):
                name = directory_name_of(rng, rng.choice(names))
                if "/" in name or name in ("", ".", "..") or (directory / name).exists():
                    continue
                shutil.copytree(WORK / "pool" / rng.choice(POOL)[0], directory / name)
                if rng.random() < 0.35:
                    damage(rng, directory / name)
        variables["LOCPATH"] = rng.choice(["", ":", "/nonexistent:"]) + ":".join(path) + rng.choice(["", ":"])
    return variables


def environment_of(variables):
    environment = {name: value for name, value in os.environ.items()
                   if name not in ("LANG", "LANGUAGE", "LOCPATH") and not name.startswith("LC_")}
    environment.update(variables)
    return environment


def c_library(utility, variables):
    """The character set of the locale that the C library sets, or `C`."""
    result = subprocess.run([utility, "charmap"], env=environment_of(variables), capture_output=True, check=False)
    codeset = result.stdout.decode().strip()
    return "C" if b"Cannot set LC_" in result.stderr or codeset == "ANSI_X3.4-1968" else codeset


def c_library_or_death(utility, variables):
    """As `c_library`, or None if the utility dies of a signal or does not end."""
    try:
        result = subprocess.run([utility, "charmap"], env=environment_of(variables), capture_output=True,
                                check=False, timeout=5)
    except subprocess.TimeoutExpired:
        return None
    if result.returncode < 0:
        return None
    codeset = result.stdout.decode().strip()
    return "C" if b"Cannot set LC_" in result.stderr or codeset == "ANSI_X3.4-1968" else codeset


def records_of(archive):
    """The offsets of the records of the locales of the bytes `archive`."""
    word = lambda offset: struct.unpack_from("=I", archive, offset)[0]
    names, entries = word(8), word(16)
    return sorted({word(names + 12 * entry + 8) for entry in range(entries) if word(names + 12 * entry)})


def damaged_archives(rng, archive):
    """Damaged copies of the bytes `archive`, each with what was done."""
    size = len(archive)

    def with_words(*words):
        data = bytearray(archive)
        for offset, value in words:
            struct.pack_into("=I", data, offset, value & 0xffffffff)
        return bytes(data)

    yield "the magic number zeroed", with_words((0, 0))
    yield "cut to half", archive[:size // 2]
    yield "empty", b""
    yield "one byte short", archive[:-1]
    records = records_of(archive)
    for record in records:
        # the end of the record, and of the last file of a category
        yield f"cut in the record at {record}", archive[:record + 4 + 8 * 13 - 1]
        yield f"cut after the record at {record}", archive[:record + 4 + 8 * 13]
    for _ in range(40):
        length = rng.randrange(size)
        yield f"cut to {length} bytes", archive[:length]
    for _ in range(60):
        data = bytearray(archive)
        count = rng.choice([1, 8, 200, 200, 4096])
        start = rng.randrange(size - count)
        data[start:start + count] = bytes(count)
        yield f"{count} bytes zeroed at {start}", bytes(data)
    values = [0, 1, size - 1, size, size + 1, 0x7fffffff, 0x80000000, 0xffffffff]
    for index in range(14):
        old = struct.unpack_from("=I", archive, 4 * index)[0]
        for value in values + [old - 1, old + 1, size - old, size - old + 1, rng.randrange(size)]:
            yield f"word {index} of the header {value & 0xffffffff:#x}", with_words((4 * index, value))
    for record in records:
        for category in range(13):
            offset, length = record + 4 + 8 * category, record + 8 + 8 * category
            old = struct.unpack_from("=II", archive, offset)
            for start, count in [(size + 16, old[1]), (old[0], size), (0, 0), (size, 0), (size + 1, 0),
                                 (size - 1, 1), (size - 1, 2), (0, size), (0, size + 1),
                                 (old[0], size - old[0]), (old[0], size - old[0] + 1)]:
                yield (f"category {category} of the record at {record}: {start}, {count}",
                       with_words((offset, start), (length, count)))


def damaged_cases():
    """The environments that ask for the locales of the archive."""
    names = [name for _, _, name in ARCHIVE] + ["tr_TR.utf8", "ja_JP.eucjp", "de_DE", "lt_LT.UTF-8", "turkish"]
    return [{variable: name} for name in names for variable in ("LC_ALL", "LANG", "LC_CTYPE", "LC_MESSAGES")] + [
        {"LANG": "tr_TR.UTF-8", "LC_TIME": "ja_JP.eucJP"}, {"LC_CTYPE": "tr_TR.UTF-8", "LC_ALL": ""}]


def damaged(rng, utility, self_test=False):
    """Compare on damaged archives; the number of cases and of differences."""
    file = Path(DIRECTORY) / "locale-archive"
    archive = file.read_bytes()
    cases = damaged_cases()
    whole = [c_library(utility, variables) for variables in cases]
    count = differences = deaths = 0
    try:
        for what, data in damaged_archives(rng, archive):
            file.write_bytes(data)
            expected = [c_library_or_death(utility, variables) for variables in cases]
            if None in expected:
                deaths += 1
                print(f"not compared, the archive {what}: the utility dies or does not end", flush=True)
                continue
            if self_test:
                # wants the magic number, and else takes the archive for whole
                found = whole if data[:4] == archive[:4] else ["C"] * len(cases)
            else:
                found = ours(cases, "--files")
            count += len(cases)
            for variables, one, other in zip(cases, expected, found, strict=True):
                if one != other:
                    differences += 1
                    if differences <= 20 and not self_test:
                        print(f"DIFFERENT, the archive {what}, {variables}: the C library {one}, ours {other}")
    finally:
        file.write_bytes(archive)
    return count, differences, deaths


def ours(cases, *options, probe=PROBE):
    lines = "".join("\t".join(f"{name}={value}" for name, value in variables.items()) + "\n" for variables in cases)
    result = subprocess.run([str(probe), *options], input=lines.encode(), capture_output=True, check=True,
                            env=environment_of({}))
    return result.stdout.decode().splitlines()


def inside(seed, count, mode):
    """In the namespace, as the user: compare."""
    self_test = mode == ["--self-test"]
    rng = random.Random(seed)
    # a copy of the utility: where AppArmor confines the utility by its path,
    # the copy reads the directories of LOCPATH as the Java runtime does
    utility = WORK / "locale"
    shutil.copy(UTILITY, utility)
    if mode == ["--archives"]:
        count, differences, deaths = damaged(rng, utility)
        print(f"seed {seed}: {count} cases on damaged archives, {differences} differences "
              f"({deaths} archives not compared: the utility dies or does not end on them)")
        sys.exit(1 if differences else 0)
    cases = [make_case(rng, index) for index in range(count)]
    expected = [c_library(utility, variables) for variables in cases]
    if self_test:
        # a lookup that takes the name of the locale for its character set
        trusting = ["UTF-8" if "utf" in (v.get("LC_ALL") or v.get("LC_CTYPE") or v.get("LANG") or "").lower()
                    else "C" for v in cases]
        differences = sum(1 for one, other in zip(expected, trusting) if one != other)
        if not differences:
            sys.exit("error: the comparison does not see a lookup that trusts the name of the locale")
        print(f"self-test: a lookup that trusts the name of the locale differs in {differences} of {count} cases")
        count, differences, _ = damaged(rng, utility, self_test=True)
        if differences < 100:
            sys.exit("error: the comparison does not see a lookup that takes a damaged archive for whole")
        print(f"self-test: a lookup that wants the magic number and takes the archive for whole "
              f"differs in {differences} of {count} cases on damaged archives")
        return
    differences = 0
    # with the utility where the files do not decide, and with the files
    # alone, as where the utility cannot be run or may not read LOCPATH
    for options in [], ["--files"]:
        for variables, one, other in zip(cases, expected, ours(cases, *options), strict=True):
            if one != other:
                differences += 1
                if differences <= 20:
                    print(f"DIFFERENT {' '.join(options)} {variables}: the C library {one}, ours {other}")
    set_ = sum(1 for one in expected if one != "C")
    print(f"seed {seed}: {count} cases, the C library sets a locale in {set_}, {differences} differences")
    sys.exit(1 if differences else 0)


def main():
    arguments = sys.argv[1:]
    if arguments[:1] == ["--inside"]:
        inside(int(arguments[1]), int(arguments[2]), arguments[3:])
        return
    mode = arguments[:1] if arguments[:1] in (["--self-test"], ["--archives"]) else []
    numbers = arguments[len(mode):]
    if len(numbers) > 2 or not all(number.isdigit() for number in numbers):
        sys.exit(__doc__.split("\n\n")[1])
    seed, count = (numbers + ["1", "2000"][len(numbers):])
    locales = make_pool()
    script = ('set -e; mount --bind "$1" "$2"; shift 2; '
              'exec setpriv --reuid "$1" --regid "$2" --init-groups "${@:3}"')
    command = ["sudo", "-E", "unshare", "-m", "bash", "-c", script, "bash", str(locales), DIRECTORY,
               str(os.getuid()), str(os.getgid()), "env", f"PATH={os.environ['PATH']}",
               sys.executable, str(Path(__file__).resolve()), "--inside", seed, count,
               *mode]
    sys.exit(subprocess.run(command, check=False).returncode)


if __name__ == "__main__":
    main()
