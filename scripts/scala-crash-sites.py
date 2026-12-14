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
    scripts/scala-crash-sites.py --write    rewrite docs/CRASH-REACHABILITY.md

docs/CRASH-REACHABILITY.md is generated: a row per site of the reference
with whether user input reaches it (the tests whose stack trace names it,
or the class that argues it does not), a row per place where a pass of
fpp-rust leaves a lookup out without an error (`a.skip(...)`), and the
`panic!`, `unreachable!` and `expect` of `fpp/src/tools`. The check fails
when the file is not what the script generates.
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
REACHABILITY = os.path.join(ROOT, "docs/CRASH-REACHABILITY.md")

# The classes argued site by site in the fourth column of the table: the
# argument of the class `kind` missed `EnterTemplateExpansionSymbols.scala:43`
# (seventh review)
PER_SITE = {"kind"}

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
    traced = collections.defaultdict(list)
    for path in sorted(glob.glob(os.path.join(ROOT, "tests/supplemental/*/*/expected/stderr"))):
        with open(path, errors="replace") as stderr:
            text = stderr.read()
        if not text.startswith("Exception in thread"):
            continue
        for frame in re.finditer(r"\tat (\S+)\((\w+\.scala):(\d+)\)", text):
            if frame.group(1).startswith("fpp.compiler.") and not frame.group(1).startswith("fpp.compiler.util.InternalError"):
                test = os.path.relpath(os.path.dirname(os.path.dirname(path)), os.path.join(ROOT, "tests/supplemental"))
                traced[by_name.get((frame.group(2), frame.group(3)))].append(test)
                break
    return traced


def class_titles(text):
    """The title of the section of each class of the document"""
    return dict(re.findall(r"^### (\w+): (.*)$", text, re.M))


def rust_skips():
    """(file:line, what) of every lookup that a pass leaves out"""
    rows = []
    for path in sorted(glob.glob(os.path.join(ROOT, "fpp_analysis/src/**/*.rs"), recursive=True)):
        with open(path) as source:
            for number, line in enumerate(source, 1):
                skip = re.search(r"\bskip\(\s*\"([^\"]*)\"", line)
                if skip:
                    rows.append((f"{os.path.relpath(path, ROOT)}:{number}", skip.group(1)))
    return rows


RETURNS = os.path.join(ROOT, "docs/rust-early-returns.tsv")
#: The call that tells the test of the early returns that one is reached
EARLY = "a.early();"
#: {(file, key): model} of docs/rust-early-returns.tsv
MODELS = {}


def rust_early_returns():
    """(file, key, file:line) of every `return ControlFlow::Continue(())` of
    a pass that no `skip` precedes. The key is the condition of the return:
    the nearest line above it that is no comment, with a number when a file
    has the same one twice."""
    rows = []
    for path in sorted(glob.glob(os.path.join(ROOT, "fpp_analysis/src/passes/**/*.rs"), recursive=True)):
        with open(path) as source:
            lines = source.read().split("\n")
        name = os.path.relpath(path, os.path.join(ROOT, "fpp_analysis/src/passes"))
        seen = {}
        for index, line in enumerate(lines):
            if "return ControlFlow::Continue(())" not in line:
                continue
            if any("skip(" in above for above in lines[max(0, index - 3):index + 1]):
                continue
            if lines[index - 1].strip() != EARLY:
                print(f"{os.path.relpath(path, ROOT)}:{index + 1}: an early return without `{EARLY}` on the line above")
                sys.exit(1)
            before = ""
            key = before or next(
                (above.strip() for above in reversed(lines[:index])
                 if above.strip() and not above.strip().startswith("//")
                 and above.strip() != EARLY),
                "",
            )
            seen[key] = seen.get(key, 0) + 1
            if seen[key] > 1:
                key = f"{key} #{seen[key]}"
            rows.append((name, key, f"{os.path.relpath(path, ROOT)}:{index + 1}"))
    return rows


def early_return_reasons():
    """{(file, key): reason} of docs/rust-early-returns.tsv"""
    reasons = {}
    if os.path.exists(RETURNS):
        with open(RETURNS) as table:
            for row in table.read().splitlines():
                if row and not row.startswith("#"):
                    name, key, reason, model = row.split("\t")
                    reasons[(name, key)] = reason
                    MODELS[(name, key)] = model
    return reasons


def tool_panics():
    """(file:line, text) of every panic!, unreachable! and expect of the tools"""
    rows = []
    for path in sorted(glob.glob(os.path.join(ROOT, "fpp/src/tools/**/*.rs"), recursive=True)):
        with open(path) as source:
            lines = source.read().split("\n")
        tests = next((i for i, line in enumerate(lines) if "#[cfg(test)]" in line), len(lines))
        for number, line in enumerate(lines, 1):
            if re.search(r"\b(panic|unreachable|unimplemented|todo)!|\.expect\(|\.unwrap\(\)", line) and not line.strip().startswith("//"):
                where = "unit test" if number > tests else "tool"
                rows.append((f"{os.path.relpath(path, ROOT)}:{number}", line.strip(), where))
    return rows


COUNTERPARTS = os.path.join(ROOT, "docs/rust-crash-counterparts.tsv")


def counterparts():
    """{site: file:line or None} of docs/rust-crash-counterparts.tsv: where
    fpp-rust writes the exception line of a site that user input reaches"""
    places = {}
    with open(COUNTERPARTS) as table:
        for row in table.read().splitlines():
            if row and not row.startswith("#"):
                site, path, text = row.split("\t")
                with open(os.path.join(ROOT, path)) as source:
                    numbers = [n for n, line in enumerate(source, 1) if text in line]
                # One line, or the row does not say which code is meant
                places[site] = f"{path}:{numbers[0]}" if len(numbers) == 1 else None
    return places


def reachability(found, classes, traced, titles, arguments):
    out = [
        "# Crash sites and silent paths: can user input reach them?",
        "",
        "Generated by `scripts/scala-crash-sites.py --write`; the check of that",
        "script fails when this file is not what it generates. The arguments of",
        "the classes are in [SCALA-CRASH-SITES.md](SCALA-CRASH-SITES.md).",
        "",
        "## Sites of the reference (`fpp.compiler.analysis`)",
        "",
        "\"yes\" is mechanical: the stack trace in the expected standard error of a",
        "supplemental test, which the reference wrote, names the site first.",
        "\"no\" is an argument from reading the reference and is not mechanical:",
        "that of the class, or of the site itself for the class of patterns on a",
        "kind, where the class argument failed once. What tests it is",
        "`scripts/differential-wrong-kinds.py`, which fails when the reference",
        "throws at a site that is not \"yes\" here.",
        "",
        "",
        "The last column is where fpp-rust writes the exception line of a site",
        "that is reached (`docs/rust-crash-counterparts.tsv`). A site that is",
        "not reached has none: fpp-rust has no code that writes its line, and",
        "where a pass of fpp-rust lacks the entry that the site reads it takes",
        "one of the paths of the next two sections.",
        "",
        "| Site | Operation | User input reaches it | Evidence | fpp-rust |",
        "| --- | --- | --- | --- | --- |",
    ]
    places = counterparts()
    yes = 0
    for site, kinds, _ in found:
        name = classes.get(site, "?")
        short = site.removeprefix("analysis/")
        if name == "reached":
            yes += 1
            tests = traced.get(site, [])
            evidence = f"{len(tests)} tests, first `{tests[0]}`" if tests else "none"
            out.append(f"| `{short}` | {kinds} | yes | {evidence} | `{places.get(site)}` |")
        elif site in arguments:
            out.append(f"| `{short}` | {kinds} | no | {arguments[site]} | |")
        else:
            out.append(f"| `{short}` | {kinds} | no | class `{name}`: {titles.get(name, '')} | |")
    out += ["", f"{len(found)} sites, {yes} reached.", ""]
    out += [
        "## Lookups that a pass of fpp-rust leaves out without an error",
        "",
        "Where the reference has a lookup that cannot fail, a pass of fpp-rust",
        "that does not find the entry records it (`Analysis::skip`) and goes on.",
        "A compiler tool then ends with `internal error: the analysis left out",
        "... and reported no error`, status 1, unless an error was reported",
        "(`fpp/src/tool.rs`), so none of these paths gives a status of 0. User",
        "input reaches each of them after an error (the entry is missing because",
        "an earlier pass reported and, in the language server, went on); without",
        "an error none is reached by the reference suites, the supplemental",
        "tests or the models of `scripts/differential-wrong-kinds.py`, which",
        "would differ from the reference in status.",
        "",
        "| Place | What is left out |",
        "| --- | --- |",
    ]
    out += [f"| `{place}` | {what} |" for place, what in rust_skips()]
    reasons = early_return_reasons()
    returns = rust_early_returns()
    out += [
        "",
        "## Early returns of a pass that record nothing",
        "",
        "Every `return ControlFlow::Continue(())` of `fpp_analysis/src/passes`",
        "that no `Analysis::skip` precedes, with the reason it needs none",
        "(`docs/rust-early-returns.tsv`; the check fails when a return has no",
        "reason there or a reason has no return). \"Done\": the work was done",
        "by an earlier visit or is not this visitor's. \"Reported\": an error",
        "was reported on this path or before it, and the reason says where.",
        "",
        "",
        f"{len(returns)} returns: {sum(1 for r in returns if reasons.get(r[:2], '').startswith('Done'))} \"Done\", "
        f"{sum(1 for r in returns if reasons.get(r[:2], '').startswith('Reported'))} \"Reported\", "
        "the others say what they record instead.",
        "The report of the seventh review",
        "spoke of 18 such returns; that was a count by hand of three kinds",
        "(memoization, topologies that are no deployment, state machines",
        "after a reported error) and it was wrong. No 18 rows are meant: the",
        "scan that writes this table is the count.",
        "",
        "Each return is reached by the model named in the last column, of",
        "`fpp_analysis/tests/early_returns`: the return calls `Analysis::early`,",
        "and `fpp_analysis/tests/early_returns.rs` runs the semantic check",
        "(without a stop, as the language server does) and the dependency",
        "analysis on the model and fails unless the call of that line was",
        "made. A return with no model fails that test.",
        "",
        "| Place | Condition | Why nothing is recorded | Reached by |",
        "| --- | --- | --- | --- |",
    ]
    out += [
        f"| `{place}` | `{key.replace('|', chr(92) + '|')}` | {reasons.get((name, key), 'NO REASON')} "
        f"| `{MODELS.get((name, key), 'NO MODEL')}` |"
        for name, key, place in returns
    ]
    out += [
        "",
        "## `panic!`, `unreachable!`, `expect` and `unwrap` in `fpp/src/tools`",
        "",
        "| Place | Code | In |",
        "| --- | --- | --- |",
    ]
    panics = tool_panics()
    out += [f"| `{place}` | `{code}` | {where} |" for place, code, where in panics]
    out += ["", f"{sum(1 for row in panics if row[2] == 'tool')} outside unit tests.", ""]
    return "\n".join(out)


def main():
    found = sites()
    if "--list" in sys.argv:
        for site in found:
            print("\t".join(site))
        return 0
    with open(TABLE) as table:
        rows = [line.rstrip("\n").split("\t") for line in table if line.strip() and not line.startswith("#")]
    classes = {row[0]: row[2] for row in rows}
    arguments = {row[0]: row[3] for row in rows if len(row) > 3 and row[3]}
    # A class whose argument failed once is argued site by site
    unargued = sorted(site for site, name in classes.items() if name in PER_SITE and site not in arguments)
    for site in unargued:
        print(f"{site} is in the class {classes[site]}, which needs an argument for each site (fourth column)")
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
    returns = {(name, key): place for name, key, place in rust_early_returns()}
    reasons = early_return_reasons()
    unreasoned = sorted(set(returns) - set(reasons))
    for name, key in unreasoned:
        print(f"{returns[(name, key)]} returns early and docs/rust-early-returns.tsv has no reason for: {name}\t{key}")
    places = counterparts()
    uncountered = sorted(site for site, name in classes.items() if name == "reached" and not places.get(site))
    for site in uncountered:
        print(f"{site} is reached, and docs/rust-crash-counterparts.tsv names no line of fpp-rust that is there")
    unused = sorted(set(reasons) - set(returns))
    for name, key in unused:
        print(f"docs/rust-early-returns.tsv has a reason for a return that is gone: {name}\t{key}")
    generated = reachability(found, classes, traced, class_titles(text), arguments)
    if "--write" in sys.argv:
        with open(REACHABILITY, "w") as out:
            out.write(generated)
    current = os.path.exists(REACHABILITY) and open(REACHABILITY).read() == generated
    if not current:
        print("docs/CRASH-REACHABILITY.md is not what this script generates: run it with --write")
    print(f"{len(found)} sites, {len(set(classes.values()))} classes")
    return 1 if missing or stale or undocumented or unproven or unargued or unreasoned or unused or uncountered or not current else 0


if __name__ == "__main__":
    sys.exit(main())
