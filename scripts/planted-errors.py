#!/usr/bin/env python3
"""The cases of the planted-error sweep of the language server, from Scala.

    scripts/planted-errors.py --fprime <nasa/fprime> [--check]

Writes `fpp_lsp_server/tests/models/planted/cases.tsv` (with `--check`:
fails unless the file is what it would write). Every expected diagnostic in
it is what the reference `fpp-check` (`target/reference/native`, or
`--reference DIR`) prints for the model with the one error; the valid twin of
each model is one that the reference accepts. Nothing here runs fpp-rust.

The error classes are those of the `fpp-check` tests that the reference
rejects, of the reference suite and of `tests/supplemental/fpp-check` (a
test of one model file without `include` or `locate`): the class of a
message is the message with every name that is not a lower-case word
replaced by `X`, every number by `N`, cut at 70 characters. The first model
of each class, in the order of the test ids, stands for it (for `used`: the
first of its first 6 models that has a twin and users).

Rows (tab separated; `\\n`, `\\t`, `\\\\` escaped in texts):

    new   class  source  base  file  line  message  more
        The model `source` as the new file `zz-planted.fpp` of the workspace
        `base` (`fprime`, or a model file of the reference suite that the
        reference accepts): nothing uses it.
    used  class  source  first  last  users  file  line  message  more  wrap  filler
        The model `source` with the file `zz-users.fpp` (`users`), which uses
        every definition of the valid twin that the reference lets it use:
        the twin is `source` with `filler` (mostly nothing) as the line
        `first` and the lines to `last` blank.
        With `wrap` (the model has no such twin: the error is in what a
        definition lacks, or the definition is the error), the model is the
        line `wrap`, `source` and the line `}`: the body of a component
        that the users' file has an instance of, and the reference reports
        an error of the same class for it.
        `more` (both kinds) is empty for a model of one error. The reference
        reports the first error only; for a model of several, `more` has
        `line message` of each other one: with the fewest lines around the
        error blank (as for a twin) such that the reference accepts or
        reports an error of other lines that has no name defined in the
        lines removed (it does not follow from the removal), what it reports then, and so on
        until it accepts (at most 40 errors, 30 removals each). `*`: the
        model has another error and the reference does not get to the end
        (it ends with an exception, or no removal is found).
    host  kind   file    line   text   base  file  line  message
        `text` put in place of line `line` of `file` of the workspace `base`
        (`fprime`), inside a definition of kind `kind` that another file
        names.
    none  class  source  reason
        A class without a row: no lines whose removal the reference
        accepts (`twin`), the error is of the command line of the test and
        the reference accepts the model (`command line`), no definition of the twin that the users' file can
        use (`users`), the error is not in the model with the users' file
        (`moved`), or the reference does not report in that workspace what
        it reports for the model alone, because the model and the workspace
        define the same names (`another error with ...`). A class of which
        no model of the tests has a row in a used definition gets it from a
        model of `written/`, where there is one.
"""
import argparse
import hashlib
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CASES = ROOT / "fpp_lsp_server/tests/models/planted/cases.tsv"
WRITTEN = CASES.parent / "written"
FPRIME_MODEL = ["CFDP", "Drv", "Fpp", "Fw", "Os", "Svc", "Utils", "cmake", "default",
                "TestDeploymentsProject/Ref"]
PLANTED = "zz-planted.fpp"
USERS = "zz-users.fpp"
# The most removals tried for one twin
TWIN_TRIES = 200
# The most other errors of a model, and the most removals tried for one
MORE_ERRORS = 40
MORE_TRIES = 30
# Models whose first error cannot be removed line by line without removing
# the other error too (both are in one expansion): the edit that repairs
# the first error, after which the reference names the other
REPAIRS = {
    "x.ip -> x.i": "x.o -> x.i",  # tests/supplemental/fpp-check/r5b_b8_u29
}
# Models that are not planted: each has a second error of its own after
# the first, which the reference does not get to and the editor reports
# (`constant a = b` after the lexer error); another model of the class is
# the one planted
SECOND_ERROR = {
    "tests/supplemental/fpp-check/adv_uni_bmp_fpp/uni_bmp.fpp",
}
# The most reference models tried as the workspace of one new file
BASES_TRIED = 8
# The most models of one class tried for a twin with users
MODELS_TRIED = 6
# The reference models that get new files: every so many of the valid ones
SEED = "r14"


def read(path):
    """The text of a model, its line ends as they are"""
    return path.read_bytes().decode()


def write(path, text):
    path.write_bytes(text.encode())


def esc(text):
    return text.replace("\\", "\\\\").replace("\n", "\\n").replace("\t", "\\t")


def message_class(msg):
    msg = re.sub(
        r"\b[A-Za-z_][\w.]*\b",
        lambda m: m.group() if m.group().islower() and "." not in m.group() and "_" not in m.group() else "X",
        msg)
    return re.sub(r"-?\d+", "N", msg)[:70]


class Reference:
    def __init__(self, directory):
        self.dir = Path(directory)
        if not (self.dir / "fpp-check").exists():
            sys.exit(f"no fpp-check in {self.dir}: scripts/fetch-reference.sh")

    def run(self, tool, files, cwd):
        return subprocess.run([str(self.dir / tool), *files], cwd=cwd, capture_output=True,
                              text=True, errors="replace")

    def check(self, files, cwd):
        """None if the reference accepts, else (file, line, message): the
        file relative to `cwd`, the line from 0 (the line before for the
        column 0, which the reference prints for the end of that line); ("", 0, message) without a place"""
        done = self.run("fpp-check", files, cwd)
        if done.returncode == 0:
            return None
        error = re.search(r"(?m)^error: (.*)$", done.stderr)
        if not error:
            return ("", 0, "?" + done.stderr.strip()[:200])
        place = re.search(r"(?m)^(.*):(\d+)\.(\d+)$", done.stderr)
        if not place:
            return ("", 0, error.group(1))
        # (An error of two definitions has no place of its own: "c1 is
        # defined here" and its place follow the message, and that first
        # one is where the editor shows it)
        file = place.group(1)
        try:
            file = str(Path(file).resolve().relative_to(Path(cwd).resolve()))
        except ValueError:
            pass
        # Column 0: the token is the end of the line before
        line = int(place.group(2)) - (2 if place.group(3) == "0" else 1)
        return (file, line, error.group(1))

    def defs(self, files, cwd):
        """(kind, qualified name) of every definition, from fpp-locate-defs"""
        done = self.run("fpp-locate-defs", files, cwd)
        found = []
        for line in done.stdout.splitlines():
            m = re.match(r"locate (.+?) ([\w.]+) at ", line)
            if m:
                found.append((m.group(1), m.group(2).lstrip(".")))
        return found


def class_models():
    """(test id, path relative to the repository, message) of every rejected model"""
    rows = []
    ref = ROOT / "reference/fpp/compiler/tools/fpp-check/test"
    for r in sorted(ref.glob("*/*.ref.txt")):
        m = re.search(r"(?m)^error: (.*)$", r.read_text(errors="replace"))
        f = r.with_name(r.name.replace(".ref.txt", ".fpp"))
        if not m or not f.exists():
            continue
        src = read(f)
        if "include " in src or "locate " in src:
            continue
        rows.append((f"ref/{f.parent.name}/{f.stem}", f, m.group(1)))
    sup = ROOT / "tests/supplemental/fpp-check"
    for d in sorted(sup.iterdir()):
        st = d / "expected/status"
        if not st.exists() or st.read_text().strip() == "0":
            continue
        fpps = sorted(d.glob("*.fpp"))
        if len(fpps) != 1 or (d / "stdin").exists():
            continue
        m = re.search(r"(?m)^error: (.*)$", (d / "expected/stderr").read_text(errors="replace"))
        if not m:
            continue
        try:
            src = read(fpps[0])
        except (UnicodeDecodeError, OSError):
            continue
        if "include " in src or "locate " in src or len(src) > 60000:
            continue
        if str(fpps[0].relative_to(ROOT)) in SECOND_ERROR:
            continue
        rows.append((f"sup/{d.name}", fpps[0], m.group(1)))
    classes = {}
    for name, path, msg in rows:
        classes.setdefault(message_class(msg), []).append((name, path, msg))
    return rows, classes


# The uses that the users' file tries for a definition of each kind
# (`{n}` its qualified name, `{i}` a number): those that the reference
# accepts stay
USES = {
    "constant": ["constant zzU{i} = {n}"],
    "type": ["array ZzU{i} = [2] {n}", "port ZzU{i}(a: {n})"],
    "port": ["passive component ZzU{i} {{ output port zzP: {n} }}",
             "passive component ZzU{i} {{ sync input port zzP: {n} }}"],
    "component": ["instance zzU{i}: {n} base id 0x7{i:03X}0000",
                  "instance zzU{i}: {n} base id 0x7{i:03X}0000 queue size 10",
                  "instance zzU{i}: {n} base id 0x7{i:03X}0000 queue size 10 stack size 4096 priority 10"],
    "instance": ["topology ZzU{i} {{ instance {n} }}"],
    "topology": ["topology ZzU{i} {{ import {n} }}"],
    "interface": ["passive component ZzU{i} {{ import {n} }}"],
    "template": ["module ZzU{i} {{ expand {n}() }}"],
    "state machine": ["active component ZzU{i} {{ state machine instance zzS: {n} }}",
                      "queued component ZzU{i} {{ state machine instance zzS: {n} }}"],
}


# The lines that open a component around a model that has no twin: the
# model is then `wrap`, the model, `}`
WRAPS = ["passive component ZzHost {", "active component ZzHost {"]


def users_file(reference, twin_text):
    """The users' file of a valid twin: one use of every definition that
    the reference accepts a use of"""
    with tempfile.TemporaryDirectory() as tmp:
        write(Path(tmp) / PLANTED, twin_text)
        lines = []
        for i, (kind, name) in enumerate(reference.defs([PLANTED], tmp)):
            for use in USES.get(kind, []):
                line = use.format(n=name, i=i)
                (Path(tmp) / USERS).write_text("".join(l + "\n" for l in lines + [line]))
                if reference.check([PLANTED, USERS], tmp) is None:
                    lines.append(line)
                    break
        return "".join(l + "\n" for l in lines)


def balanced(lines):
    text = "\n".join(lines)
    return all(text.count(a) == text.count(b) for a, b in ("{}", "()", "[]"))


# What is tried in place of the lines removed for a twin, in this order:
# nothing, then what a definition may need once the lines are gone (an
# active component its asynchronous input)
FILLERS = ["", "async input port zzIn: serial"]
# The most lines of a twin's removal that does not hold the line of the error
ELSEWHERE = 3


def base_ids(text):
    """The base identifiers that the instances of a model give as a literal"""
    return {int(i, 0) for i in re.findall(r"\bbase id (0[xX][0-9a-fA-F]+|[1-9]\d*)\b", text)}


def twin(reference, text, error_line, open_too=False):
    """(first, last, filler) of the fewest lines whose replacement by
    `filler` (in the first, the others blank) the reference accepts; None
    if none of the first TWIN_TRIES. Lines with the line of the error are
    tried first; then up to ELSEWHERE lines anywhere (the error is in what
    a definition lacks for those lines, and is reported at its head).
    The lines close what they open, but with `open_too` (a written model
    of an unclosed definition)"""
    lines = text.split("\n")
    n = len(lines)
    tries = 0

    def ranges():
        for size in range(1, n + 1):
            for first in range(max(0, error_line - size + 1), min(error_line, n - size) + 1):
                yield first, size
        # From the end: of two that conflict, the reference reports the
        # later, and that one is the failed item
        for size in range(1, ELSEWHERE + 1):
            for first in reversed(range(0, n - size + 1)):
                if not first <= error_line < first + size:
                    yield first, size

    with tempfile.TemporaryDirectory() as tmp:
        for first, size in ranges():
            last = first + size - 1
            if not any(l.strip() for l in lines[first:last + 1]):
                continue
            if not open_too and not balanced(lines[first:last + 1]):
                continue
            for filler in FILLERS:
                tries += 1
                if tries > TWIN_TRIES:
                    return None
                kept = lines[:first] + [filler] + [""] * (size - 1) + lines[last + 1:]
                if not any(l.strip() for l in kept):
                    break
                write(Path(tmp) / PLANTED, "\n".join(kept))
                if reference.check([PLANTED], tmp) is None:
                    return (first, last, filler)
    return None


KEYWORDS = set("""action active activity always array assert async at base block bool
change command component connections constant container cpu default diagnostic do drop
else enter entry enum event exit expand external fatal format get group guarded health
high hook id if import in include initial input instance interface internal locate low
machine match module omit on opcode orange output packet packets param passive phase
port priority private product queue queued raw recv record red ref reg request resp
save send serial set severity signal size stack state string struct sync telemetry
template text throttle time topology true type unmatched update warning with yellow
choice dictionary every false guard interval product public
U8 U16 U32 U64 I8 I16 I32 I64 F32 F64""".split())


def without(reference, lines, error_line, tmp):
    """(first, last) of the fewest lines with the line of the error
    without which the reference accepts or reports an error of other
    lines; None if none of the first MORE_TRIES"""
    n = len(lines)
    tries = 0
    for size in range(1, n + 1):
        for first in range(max(0, error_line - size + 1), min(error_line, n - size) + 1):
            last = first + size - 1
            if not balanced(lines[first:last + 1]):
                continue
            tries += 1
            if tries > MORE_TRIES:
                return None
            kept = lines[:first] + [""] * size + lines[last + 1:]
            write(Path(tmp) / PLANTED, "\n".join(kept))
            error = reference.check([PLANTED], tmp)
            if error is None:
                return (first, last)
            if error[2].startswith("?"):
                return "*"
            # An error of other lines, which does not follow from the
            # removal: its line has no name that
            # the lines removed define (a word before `:`, `=`, `{`, `(`,
            # the end of the line or a lower-case word)
            names = set(re.findall(r"\b(?:[a-z]+|[A-Z]\w*)\s+([A-Za-z_]\w*)\s*(?:[:={(]|$|\s[a-z])|"
                                   r"([A-Za-z_]\w*)\s*[:=]",
                                   "\n".join(lines[first:last + 1]), re.M))
            names = {name for pair in names for name in pair if name}
            # (`instance c` in a topology uses c)
            names -= set(re.findall(r"\binstance\s+([A-Za-z_]\w*)\s*(?:$|[^:\s])",
                                    "\n".join(lines[first:last + 1]), re.M))
            there = set(re.findall(r"[A-Za-z_]\w*", kept[error[1]]))
            if (error[0] == PLANTED and not first <= error[1] <= last
                    and not error[2].startswith("?") and not (names - KEYWORDS) & there):
                return (first, last)
    return None


def blanked(text, first, last, filler=""):
    lines = text.split("\n")
    return "\n".join(lines[:first] + [filler] + [""] * (last - first) + lines[last + 1:])


def fprime_files(fprime):
    files = []
    for model in FPRIME_MODEL:
        for path in sorted((fprime / model).rglob("*.fpp")):
            if "test" not in path.relative_to(fprime).parts:
                files.append(str(path.relative_to(fprime)))
    return sorted(files)


def workspace_of(fprime, files, tmp):
    """A copy of the F Prime model in `tmp` (links: the files are not written)"""
    for model in FPRIME_MODEL:
        target = Path(tmp) / model
        target.parent.mkdir(parents=True, exist_ok=True)
        os.symlink(fprime / model, target)


def chosen(key, every):
    return int.from_bytes(hashlib.sha256(f"{SEED}:{key}".encode()).digest()[:4], "big") % every == 0


# What is planted in a definition of each kind that other files name:
# (the line that opens the host, what replaces that line). `\1` is the line
HOSTS = {
    "component": (r"^\s*(active|passive|queued) component (\w+) \{\s*$", [
        "\\g<0> telemetry ZzT: NoSuchT",
        "\\g<0> param ZzP: U32 default \"x\"",
        "\\g<0> event ZzE(a: NoSuchT) severity activity high format \"{}\"",
        "\\g<0> match zzNoSuchA with zzNoSuchB",
        "\\g<0> output port zzO: NoSuchPort",
        "\\g<0> constant zzC = nosuch",
    ]),
    "port": (r"^(\s*)port (\w+)\($", ["\\g<0> zz: NoSuchT,"]),
    "port ": (r"^(\s*)port (\w+)\((\w+: .*)$", ["\\1port \\2(zz: NoSuchT, \\3"]),
    "type": (r"^(\s*)type (\w+) = (.*)$", ["\\1type \\2 = NoSuchT"]),
    "enum": (r"^\s*enum (\w+)( *: *\w+)? \{\s*$", ["\\g<0> ZZ_E = nosuch", "\\g<0> ZZ_E = 1.5"]),
    "struct": (r"^\s*struct (\w+) \{\s*$", ["\\g<0> zz: NoSuchT,", "\\g<0> zz: U32 format \"{s}\","]),
    "array": (r"^(\s*)array (\w+) = \[(.*?)\] (.*)$",
              ["\\1array \\2 = [\\3] NoSuchT", "\\1array \\2 = [nosuch] \\4"]),
    "constant": (r"^(\s*)constant (\w+) = (.*)$",
                 ["\\1constant \\2 = nosuch", "\\1constant \\2 = \\2"]),
    "state machine": (r"^\s*state machine (\w+) \{\s*$", [
        "\\g<0> state ZzS { on zzNoSuch enter ZzS }",
        "\\g<0> initial enter ZzNoSuch",
    ]),
    "instance": (r"^(\s*)instance (\w+): ([\w.]+) (.*)$",
                 ["\\1instance \\2: NoSuchC \\4", "\\1instance \\2: \\3 base id nosuch"]),
    "topology": (r"^\s*topology (\w+) \{\s*$",
                 ["\\g<0> instance zzNoSuch", "\\g<0> import ZzNoSuch"]),
    "connections": (r"^\s*connections (\w+) \{\s*$",
                    ["\\g<0> zzNoSuch.out -> zzNoSuch.inp"]),
    "packets": (r"^\s*telemetry packets (\w+) \{\s*$",
                ["\\g<0> packet ZzP id 0xFFFF group 0 { zzNoSuch.chan }"]),
    "included": (None, ["telemetry ZzT: NoSuchT\n\\g<0>", "constant zzC = nosuch\n\\g<0>",
                        "instance zzNoSuch\n\\g<0>", "zzNoSuch.out -> zzNoSuch.inp\n\\g<0>"]),
    "template": (r"^\s*template (\w+)\(.*\{\s*$", ["\\g<0> constant zzC = nosuch"]),
}
# The most hosts of one kind
HOSTS_OF_A_KIND = 3


def host_rows(reference, fprime, files, args):
    texts = {f: (fprime / f).read_text() for f in files}
    included = sorted(str(p.relative_to(fprime)) for m in FPRIME_MODEL
                      for p in (fprime / m).rglob("*.fppi")
                      if "test" not in p.relative_to(fprime).parts)
    with_packets = [t for t in (p.read_text() for m in FPRIME_MODEL
                                for p in sorted((fprime / m).rglob("*.fpp*"))
                                if "test" not in p.relative_to(fprime).parts)
                    if "telemetry packets" in t]
    rows = []
    for kind, (opens, fragments) in HOSTS.items():
        hosts = []
        if opens is None:
            for f in included:
                name = Path(f).name
                if any(name in t for t in texts.values()):
                    hosts.append((f, 0))
        else:
            for f in files:
                for number, line in enumerate(texts[f].split("\n")):
                    m = re.match(opens, line)
                    if not m:
                        continue
                    name = [g for g in m.groups() if g and re.fullmatch(r"\w+", g)
                            and g not in ("active", "passive", "queued")][0]
                    word = re.compile(rf"\b{re.escape(name)}\b")
                    if any(word.search(t) for g, t in texts.items() if g != f):
                        hosts.append((f, number))
        if not hosts and opens is not None:
            # No definition of the kind is named in another file: those
            # that are named in their own file only (the row says `own`)
            own = " own"
            hosts = [(f, number) for f in files
                     for number, line in enumerate(texts[f].split("\n")) if re.match(opens, line)]
        else:
            own = ""
        hosts.sort(key=lambda h: hashlib.sha256(f"{SEED}:{kind}:{h[0]}:{h[1]}".encode()).digest())
        # One more host, where there is one: a definition that a file with
        # telemetry packets names (a dictionary is of all of its topology)
        def in_packets(host):
            m = re.match(opens, texts[host[0]].split("\n")[host[1]])
            name = [g for g in m.groups() if g and re.fullmatch(r"\w+", g)
                    and g not in ("active", "passive", "queued")][0]
            return any(re.search(rf"\b{re.escape(name)}\.", t) for t in with_packets)
        in_packets = [h for h in hosts if opens is not None and in_packets(h)]
        packets = in_packets[:1]
        done = 0
        for f, number in packets + [h for h in hosts if h not in packets]:
            if done >= HOSTS_OF_A_KIND + len(packets):
                break
            original = (fprime / f).read_text()
            lines = original.split("\n")
            any_row = False
            for fragment in fragments:
                text = re.sub(opens or r"^.*$", fragment, lines[number], count=1)
                if text == lines[number]:
                    continue
                with tempfile.TemporaryDirectory() as tmp:
                    for model in FPRIME_MODEL:
                        target = Path(tmp) / model
                        target.parent.mkdir(parents=True, exist_ok=True)
                        subprocess.run(["cp", "-r", str(fprime / model), str(target)], check=True)
                    (Path(tmp) / f).write_text("\n".join(lines[:number] + [text] + lines[number + 1:]))
                    expected = reference.check(files, tmp)
                    # Whether the reference reads the text at all: after a
                    # syntax error no definition of the file is analyzed
                    syntax = reference.run("fpp-syntax", ["-e", *files], tmp).returncode != 0
                if expected is None or expected[2].startswith("?"):
                    continue
                rows.append(["host", kind.strip() + own, f, str(number), esc(text), "fprime",
                             expected[0], str(expected[1]), esc(expected[2]),
                             "syntax" if syntax else ""])
                any_row = True
            done += any_row
    return rows


def generate(args):
    reference = Reference(args.reference)
    fprime = Path(args.fprime).resolve()
    files = fprime_files(fprime)
    with tempfile.TemporaryDirectory() as tmp:
        workspace_of(fprime, files, tmp)
        if reference.check(files, tmp) is not None:
            sys.exit("the reference rejects the F Prime model")
    models, classes = class_models()
    print(f"{len(models)} rejected models, {len(classes)} classes", file=sys.stderr)
    valid = sorted(
        str(r.with_name(r.name.replace(".ref.txt", ".fpp")).relative_to(ROOT))
        for r in (ROOT / "reference/fpp/compiler/tools/fpp-check/test").glob("*/*.ref.txt")
        if not r.read_text().strip() and r.with_name(r.name.replace(".ref.txt", ".fpp")).exists()
        and "include " not in r.with_name(r.name.replace(".ref.txt", ".fpp")).read_text()
        and "locate " not in r.with_name(r.name.replace(".ref.txt", ".fpp")).read_text())

    def accepted(base):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / "model.fpp").write_text((ROOT / base).read_text())
            return reference.check(["model.fpp"], tmp) is None

    valid = [base for base in valid if accepted(base)]

    def used(cls, path):
        """The row of the model in a definition that another file uses, or
        why there is none"""
        text = read(path)
        source = str(path.relative_to(ROOT))
        with tempfile.TemporaryDirectory() as tmp:
            write(Path(tmp) / PLANTED, text)
            alone = reference.check([PLANTED], tmp)
        found = twin(reference, text, alone[1], path.parent == WRITTEN) if alone else None
        wrap = ""
        if found is None:
            # No twin of the model: the model as the body of a component
            for wrap in WRAPS:
                inside = wrap + "\n" + text.rstrip("\n") + "\n}\n"
                with tempfile.TemporaryDirectory() as tmp:
                    write(Path(tmp) / PLANTED, inside)
                    alone = reference.check([PLANTED], tmp)
                if alone is None or alone[0] != PLANTED or message_class(alone[2]) != cls:
                    continue
                found = twin(reference, inside, alone[1])
                body = (1, inside.count("\n") - 2, "")
                if found is None:
                    with tempfile.TemporaryDirectory() as tmp:
                        write(Path(tmp) / PLANTED, blanked(inside, *body))
                        if reference.check([PLANTED], tmp) is None:
                            found = body
                if found is not None:
                    text = inside
                    break
        if found is None:
            return ["none", cls, source, "twin"]
        users = users_file(reference, blanked(text, *found))
        with tempfile.TemporaryDirectory() as tmp:
            write(Path(tmp) / PLANTED, text)
            (Path(tmp) / USERS).write_text(users)
            expected = reference.check([PLANTED, USERS], tmp)
        # (An error at the end of the input has no place in either)
        if not users or expected is None or (expected[0], expected[2]) != (alone[0], alone[2]):
            return ["none", cls, source, "moved" if users else "users"]
        return ["used", cls, source, str(found[0]), str(found[1]), esc(users),
                expected[0], str(expected[1]), esc(expected[2]), more(text), wrap, found[2]]

    def more(text):
        """The other errors of a model, escaped: see `more` above"""
        errors, lines = [], text.split("\n")
        for _ in range(MORE_ERRORS + 1):
            with tempfile.TemporaryDirectory() as tmp:
                write(Path(tmp) / PLANTED, "\n".join(lines))
                error = reference.check([PLANTED], tmp)
                if error is None:
                    return esc("\n".join(f"{line} {msg}" for line, msg in errors[1:]))
                if error[2].startswith("?") and errors:
                    return "*"
                if error[0] != PLANTED or error[2].startswith("?"):
                    break
                errors.append(error[1:])
                repaired = [(old, new) for old, new in REPAIRS.items()
                            if old in lines[error[1]]]
                if repaired:
                    lines[error[1]] = lines[error[1]].replace(*repaired[0])
                    continue
                found = without(reference, lines, error[1], tmp)
            if found == "*":
                return "*"
            if found is None:
                break
            lines[found[0]:found[1] + 1] = [""] * (found[1] - found[0] + 1)
        # Not known: the reference names no more than its first error here
        return "*" if errors else ""

    # The models written for the classes of which no model of the tests
    # has a twin with definitions to use: tried first
    written = {}
    for path in sorted(WRITTEN.glob("*.fpp")):
        with tempfile.TemporaryDirectory() as tmp:
            write(Path(tmp) / PLANTED, read(path))
            alone = reference.check([PLANTED], tmp)
        if alone is None or message_class(alone[2]) not in classes:
            sys.exit(f"{path}: not a model of a class of the tests")
        if written.setdefault(message_class(alone[2]), path) != path:
            sys.exit(f"{path}: the class has another written model")

    def of_class(item):
        number, (cls, models) = item
        rows = []
        name, path, msg = models[0]
        text = read(path)
        source = str(path.relative_to(ROOT))
        with tempfile.TemporaryDirectory() as tmp:
            write(Path(tmp) / PLANTED, text)
            alone = reference.check([PLANTED], tmp)
        if alone is None:
            if cls in written and (row := used(cls, written[cls]))[0] == "used":
                return [row]
            return [["none", cls, source, "command line"]]
        # A new file of F Prime
        with tempfile.TemporaryDirectory() as tmp:
            workspace_of(fprime, files, tmp)
            write(Path(tmp) / PLANTED, text)
            expected = reference.check(files + [PLANTED], tmp)
        others = more(text)
        tried = [used(cls, written[cls])] if cls in written else []
        if not tried or tried[-1][0] != "used":
            tried.append(used(cls, path))
        if expected != alone:
            rows.append(["none", cls, source, "another error with fprime"])
        else:
            rows.append(["new", cls, source, "fprime",
                         expected[0], str(expected[1]), esc(expected[2]), others])
        # A new file of a reference model: the first of BASES_TRIED with
        # which the reference reports what it reports for the model alone
        for tries in range(BASES_TRIED):
            base = valid[(number + tries) % len(valid)]
            # Instances with one identifier are another error, of both models,
            # that the reference reports only without the first
            if base_ids(text) & base_ids(read(ROOT / base)):
                continue
            with tempfile.TemporaryDirectory() as tmp:
                (Path(tmp) / "model.fpp").write_text((ROOT / base).read_text())
                write(Path(tmp) / PLANTED, text)
                expected = reference.check(["model.fpp", PLANTED], tmp)
            if expected == alone:
                rows.append(["new", cls, source, base,
                             expected[0], str(expected[1]), esc(expected[2]), others])
                break
        else:
            rows.append(["none", cls, source, "another error with the bases"])
        # In a definition that another file uses: the first model of the
        # class that has a twin and users, of its first MODELS_TRIED
        for _, path, _ in models[1:MODELS_TRIED]:
            if tried[-1][0] == "used":
                break
            tried.append(used(cls, path))
        if cls in written and tried[0][0] != "used":
            sys.exit(f"{written[cls]}: no row in a used definition ({tried[0][3]})")
        rows.append(tried[-1] if tried[-1][0] == "used" else tried[0])
        return rows

    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        rows = [row for rows in pool.map(of_class, enumerate(sorted(classes.items()))) for row in rows]
    rows += host_rows(reference, fprime, files, args)
    return "".join("\t".join(row) + "\n" for row in rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--fprime", required=True, help="a checkout of nasa/fprime at the pinned commit")
    parser.add_argument("--reference", default=str(ROOT / "target/reference/native"))
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 4)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    text = generate(args)
    counts = {}
    for line in text.splitlines():
        counts[line.split("\t")[0]] = counts.get(line.split("\t")[0], 0) + 1
    print(" ".join(f"{k}={v}" for k, v in sorted(counts.items())), file=sys.stderr)
    if args.check:
        if not CASES.exists() or CASES.read_text() != text:
            sys.exit(f"{CASES.relative_to(ROOT)} is not what the reference gives: run without --check")
        print("the cases are those of the reference")
    else:
        CASES.parent.mkdir(parents=True, exist_ok=True)
        CASES.write_text(text)


if __name__ == "__main__":
    main()
