#!/usr/bin/env python3
"""List the partial operations of the Scala analysis: every place where the
reference can end with an uncaught exception instead of an error.

The list is taken from the compiled reference, not from a text search: a
search by name misses a map that is a local value (`members(e.id.data)`).
`javap` disassembles every class of `fpp.compiler.analysis` in fpp.jar; a
site is a source line whose code

  apply    calls `apply` of a Map (NoSuchElementException) or of a List
           (IndexOutOfBoundsException)
  get      calls `Option.get`
  head     calls `head`, `last`, `tail`, `init`, `max`, `min`, `reduce` of a
           collection
  arith    divides BigInts, parses a number, takes a substring
  throw    creates an InternalError or a Java exception
  pattern  calls `Result.expectRight`, or binds a refutable pattern

The refutable patterns are in docs/scala-refutable-patterns.txt. They are
the warnings of the Scala compiler (the version and options of the reference
build) on the sources with every `.runtimeChecked` removed. With the sources
as they are it gives no such warning, so every other `match` and pattern is
exhaustive and its `MatchError` cannot be thrown. To regenerate the file:

    cp -r reference/fpp/compiler/lib/src/main/scala /tmp/src && cd /tmp/src
    grep -rl runtimeChecked . | xargs sed -i 's/\\.runtimeChecked//g'
    cs launch org.scala-lang:scala3-compiler_3:3.9.0 -- -deprecation \\
        -unchecked -Xmax-inlines:100 -d /tmp/out -classpath <dependencies> \\
        $(find . -name '*.scala') 2>&1 | grep 'Warning: ./analysis'

docs/scala-crash-sites.tsv assigns each site to a class of
docs/SCALA-CRASH-SITES.md, which has the attack that reaches the class or the
argument why no input does. This script fails if a site has no class, a row
names a site that is gone, a class has no section, or a site of the class
`reached` is not named by the stack trace of a supplemental test, so the
table cannot fall behind the reference.

    scripts/scala-crash-sites.py            check
    scripts/scala-crash-sites.py --list     print the sites found
"""
import bisect
import collections
import glob
import os
import re
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SCALA = os.path.join(ROOT, "reference/fpp/compiler/lib/src/main/scala")
JAR = os.path.join(ROOT, "target/reference/bin/fpp.jar")
TABLE = os.path.join(ROOT, "docs/scala-crash-sites.tsv")
REFUTABLE = os.path.join(ROOT, "docs/scala-refutable-patterns.txt")
DOCUMENT = os.path.join(ROOT, "docs/SCALA-CRASH-SITES.md")

COLLECTION = r"scala/collection/(immutable/)?"
CALLS = {
    "apply": COLLECTION + r"(Map|TreeMap|ListMap|HashMap|SortedMap|MapOps|Seq|SeqOps|List|LinearSeqOps|Vector)\.apply$",
    "get": r"scala/Option\.get$",
    "head": r"scala/collection/[\w/]*\.(head|last|tail|init|max|min|maxBy|minBy|reduce|reduceLeft|reduceRight)$",
    "arith": r"scala/math/BigInt\.(\$div|\$percent)$|java/lang/String\.(substring|charAt)$"
    r"|scala/collection/StringOps\$\.to(Int|Long|Double)\$extension$",
    "throw": r"fpp/compiler/util/InternalError\S*$",
    "pattern": r"fpp/compiler/util/Result\$\.expectRight$",
}
# `BigInt(String)` and `BigInt(String, radix)` throw NumberFormatException
BIGINT_PARSE = re.compile(r"scala/math/BigInt\$\.apply:\(Ljava/lang/String;")
# Exceptions that the compiler creates for code it generates (the element of
# a case class by index, a null scrutinee) are not sites
GENERATED = ("IndexOutOfBounds", "NullPointer")


def disassemble():
    """(source file name, line, instruction) of the analysis classes"""
    with tempfile.TemporaryDirectory() as directory:
        with zipfile.ZipFile(JAR) as jar:
            names = [n for n in jar.namelist() if re.match(r"fpp/compiler/analysis/[^/]*\.class$", n)]
            jar.extractall(directory, names)
        classes = sorted(glob.glob(os.path.join(directory, "fpp/compiler/analysis/*.class")))
        text = subprocess.run(
            ["javap", "-c", "-l", "-p"] + classes, capture_output=True, text=True, check=True
        ).stdout
    rows, source, code, table, mode = [], None, [], [], None

    def flush():
        offsets = [offset for offset, _ in table]
        for offset, instruction in code:
            index = bisect.bisect_right(offsets, offset) - 1
            if index >= 0:
                rows.append((source, table[index][1], instruction))
        code.clear()
        table.clear()

    for line in text.splitlines():
        stripped = line.strip()
        compiled = re.match(r'Compiled from "(.*)"', line)
        if compiled:
            flush()
            source = compiled.group(1)
        elif stripped == "Code:":
            flush()
            mode = "code"
        elif stripped == "LineNumberTable:":
            mode = "lines"
        elif stripped.startswith(("LocalVariableTable", "Exception table")):
            mode = None
        elif mode == "code":
            instruction = re.match(r"\s+(\d+): (\w+)\s*(.*)", line)
            if instruction:
                target = re.search(r"// \w+ (\S+)", instruction.group(3))
                code.append((int(instruction.group(1)), (instruction.group(2), target.group(1) if target else "")))
        elif mode == "lines":
            entry = re.match(r"\s+line (\d+): (\d+)", line)
            if entry:
                table.append((int(entry.group(2)), int(entry.group(1))))
                table.sort()
    flush()
    return rows


def sources():
    """The path below SCALA of each source file of the analysis, by name"""
    paths = collections.defaultdict(list)
    for directory, _, files in os.walk(os.path.join(SCALA, "analysis")):
        for name in files:
            if name.endswith(".scala"):
                paths[name].append(os.path.relpath(os.path.join(directory, name), SCALA))
    ambiguous = [name for name, found in paths.items() if len(found) != 1]
    assert not ambiguous, f"source file names are not unique: {ambiguous}"
    return {name: found[0] for name, found in paths.items()}


def sites():
    """(site, kinds, source text), sorted"""
    kinds = collections.defaultdict(set)
    paths = sources()
    for source, line, (opcode, target) in disassemble():
        if source not in paths:
            continue
        site = (paths[source], line)
        name = target.split(":")[0]
        if opcode.startswith("invoke"):
            for kind, pattern in CALLS.items():
                if re.search(pattern, name):
                    kinds[site].add(kind)
            if BIGINT_PARSE.search(target):
                kinds[site].add("arith")
        elif opcode == "new" and re.match(r"java/.*(Exception|Error)$", name):
            if not any(generated in name for generated in GENERATED):
                kinds[site].add("throw")
    with open(REFUTABLE) as refutable:
        for entry in refutable.read().split():
            path, line = entry.rsplit(":", 1)
            kinds[(path, int(line))].add("pattern")
    texts = {}
    found = []
    for (path, line), site_kinds in sorted(kinds.items()):
        if path not in texts:
            with open(os.path.join(SCALA, path)) as source:
                texts[path] = source.read().split("\n")
        found.append((f"{path}:{line}", ",".join(sorted(site_kinds)), texts[path][line - 1].strip()))
    return found


def reached():
    """The sites named by the first frame of the analysis in the stack trace
    of the expected standard error of a supplemental test"""
    by_name = {(os.path.basename(path), line): f"{path}:{line}" for path, line in
               (site[0].rsplit(":", 1) for site in sites())}
    traced = set()
    for path in glob.glob(os.path.join(ROOT, "tests/supplemental/*/*/expected/stderr")):
        with open(path, errors="replace") as stderr:
            text = stderr.read()
        if not text.startswith("Exception in thread"):
            continue
        for frame in re.finditer(r"\tat (\S+)\((\w+\.scala):(\d+)\)", text):
            if frame.group(1).startswith("fpp.compiler.") and not frame.group(1).startswith("fpp.compiler.util.InternalError"):
                traced.add(by_name.get((frame.group(2), frame.group(3))))
                break
    return traced


def main():
    found = sites()
    if "--list" in sys.argv:
        for site in found:
            print("\t".join(site))
        return 0
    with open(TABLE) as table:
        rows = [line.rstrip("\n").split("\t") for line in table if line.strip() and not line.startswith("#")]
    classes = {row[0]: row[2] for row in rows}
    missing = [site for site in found if site[0] not in classes]
    stale = set(classes) - {site[0] for site in found}
    for site, kinds, text in missing:
        print(f"no class for {site} ({kinds}): {text}")
    for site in sorted(stale):
        print(f"{site} is not a site any more")
    with open(DOCUMENT) as document:
        text = document.read()
    undocumented = sorted({name for name in classes.values() if f"### {name}:" not in text})
    for name in undocumented:
        print(f"docs/SCALA-CRASH-SITES.md has no section for class {name}")
    traced = reached()
    unproven = sorted(site for site, name in classes.items() if name == "reached" and site not in traced)
    for site in unproven:
        print(f"{site} is in the class reached, but no supplemental test has a stack trace that names it")
    print(f"{len(found)} sites, {len(set(classes.values()))} classes")
    return 1 if missing or stale or undocumented or unproven else 0


if __name__ == "__main__":
    sys.exit(main())
