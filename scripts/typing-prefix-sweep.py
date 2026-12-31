#!/usr/bin/env python3
"""The diagnostics of the language server while a text is being typed.

usage: typing-prefix-sweep.py --update            expected errors of the shapes, from the reference
       typing-prefix-sweep.py --shapes [--scala]  the unfinished definitions of tests/typing-prefix/shapes.json
       typing-prefix-sweep.py --fprime DIR [--units N | --full] [--shard I/N]
       typing-prefix-sweep.py --files DIR ... [--sample N | --full] [--shard I/N]

A text that is being typed has a syntax error most of the time, and
`fpp-check` of the reference reports that error and nothing else. The
language server goes on: the parser closes an enclosure that the text
leaves open where it can go on (`fpp_parser::parse_with_missing_name`),
and what it reads after that bracket may be in another definition than in
the finished text, be missing, or be there twice. The analysis leaves that
out (`fpp_analysis::Analysis::text_not_read`). The rule checked here, in
three sets of texts:

`--shapes`  Each case is a small model with one unfinished definition and
            a use of what is around or after it in another file. The
            errors that the server publishes are exactly the one error
            of the reference (file, line, message), which
            `--update` writes into the file from the reference tools and
            `--scala` compares with them again.
`--fprime`  Typing in the middle of a file of F Prime: a definition or a
            member (a unit) is taken out and typed again token by token,
            the rest of the file after it. In each state the reference
            reads the file (`fpp-syntax`; `fpp-syntax -e` on the file
            that includes an `.fppi`). With a syntax error, the server
            publishes that error and no other. Without one, the errors it
            publishes are those of the model without the unit, which
            `fpp-check` of the reference names the first of. With the
            unit typed to its end, nothing is published. Hover and
            definition at places outside the unit answer as in the valid
            workspace or not at all. The hover of a definition that the
            text not read does not touch (one of another file, or before
            the definition that the unit is a member of) is the whole
            hover of the valid workspace; only one that the text touches
            may be without what the analysis knows (its type and value).
`--files`   A text that ends at each of its tokens, alone in a workspace:
            the server publishes the syntax error that the reference
            reports and no other error but the one that `fpp-check` of
            the reference reports of the finished text; where the reference reports an
            error of the analysis or none, the server publishes that
            error first in its file, or none.

`--units N` takes N units of each kind (the leading keywords of the unit),
`--sample N` takes N files; `--full` takes all of them. The choice is by a
fixed seed. Nothing here measures time: a request that is not answered
within the bound of the client is a failure of the state.
"""

import argparse
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fprime_model import copy_model  # noqa: E402
import lsp_answers  # noqa: E402
from scratch import remove_tree  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
RELEASE = ROOT / "target/release"
SHAPES = ROOT / "tests/typing-prefix/shapes.json"
TOKEN = re.compile(
    r'"""(?:.|\n)*?"""|"(?:\\.|[^"\\\n])*"|[A-Za-z_$][\w]*|0[xX][0-9a-fA-F]+'
    r"|\d+\.?\d*(?:[eE][-+]?\d+)?|->|[^\s\w]")
NAME = re.compile(r"[A-Za-z_][A-Za-z_0-9]*")
KEYWORDS = set(
    "action active activity always array assert async at base block bool change choice command "
    "component connections constant container cpu default diagnostic do drop else enter entry enum "
    "event exit fatal format get group guard guarded health high hook id if import include initial "
    "input instance interface internal locate low machine match module omit on opcode orange output "
    "param passive phase port priority private product queue queued raw record recv red ref reg "
    "request resp save send serial set severity signal size stack state string struct sync "
    "telemetry text throttle time topology type unmatched update warning with yellow dictionary "
    "every seconds packet packets".split())
ANSWER_BOUND = 120


class Client:
    """A client of `fpp_lsp_server` in the workspace `root`"""

    def __init__(self, root):
        self.root = Path(root)
        self.process = subprocess.Popen(
            [str(RELEASE / "fpp_lsp_server"), "--stdio"], cwd=root,
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.changed = threading.Condition()
        self.answers, self.published, self.said, self.ended = {}, {}, 0, False
        self.ident, self.versions = 0, {}
        threading.Thread(target=self.read, daemon=True).start()
        self.request("initialize", {"processId": None, "rootUri": self.root.as_uri(),
                                    "capabilities": {"textDocument": {"definition": {"linkSupport": True}}}})
        self.send({"method": "initialized", "params": {}})

    def read(self):
        out = self.process.stdout
        while True:
            length = None
            while True:
                line = out.readline().strip()
                if line.lower().startswith(b"content-length:"):
                    length = int(line.split(b":")[1])
                if not line:
                    break
            if length is None:
                with self.changed:
                    self.ended = True
                    self.changed.notify_all()
                return
            message = json.loads(out.read(length))
            if "method" in message and "id" in message:
                self.send({"id": message["id"], "result": None})
            with self.changed:
                self.said += 1
                if message.get("method") == "textDocument/publishDiagnostics":
                    self.published[message["params"]["uri"]] = message["params"]["diagnostics"]
                elif "method" not in message:
                    self.answers[message.get("id")] = message
                self.changed.notify_all()

    def send(self, message):
        body = json.dumps(dict(message, jsonrpc="2.0")).encode()
        self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.process.stdin.flush()

    def request(self, method, params):
        self.ident += 1
        self.send({"id": self.ident, "method": method, "params": params})
        end = time.monotonic() + ANSWER_BOUND
        with self.changed:
            while self.ident not in self.answers:
                if self.ended or time.monotonic() >= end:
                    raise RuntimeError("no answer to " + method)
                self.changed.wait(0.1)
            return lsp_answers.checked(self.answers.pop(self.ident), method)["result"]

    def uri(self, file):
        return (self.root / file).as_uri()

    def write(self, file, text):
        """Open `file` with `text`, or change it to `text`"""
        uri = self.uri(file)
        version = self.versions[uri] = self.versions.get(uri, 0) + 1
        document = {"uri": uri, "version": version}
        if version == 1:
            self.send({"method": "textDocument/didOpen", "params": {
                "textDocument": dict(document, languageId="fpp", text=text)}})
        else:
            self.send({"method": "textDocument/didChange", "params": {
                "textDocument": document, "contentChanges": [{"text": text}]}})

    def errors(self):
        """The errors published once the server has analyzed what it was
        sent: sorted (file, line from 0, first line of the message). A
        request is answered after the analysis of the edits before it; the
        diagnostics follow until the server says nothing more."""
        for _ in range(2):
            self.request("textDocument/hover", {
                "textDocument": {"uri": "file:///not-there.fpp"},
                "position": {"line": 0, "character": 0}})
            with self.changed:
                while True:
                    said = self.said
                    self.changed.wait(0.25)
                    if self.said == said:
                        break
        base = self.root.as_uri() + "/"
        with self.changed:
            return sorted(
                (uri.replace(base, ""), d["range"]["start"]["line"], d["message"].split("\n")[0])
                for uri, diagnostics in self.published.items() for d in diagnostics
                if d.get("severity", 1) == 1)

    def stop(self):
        try:
            self.request("shutdown", None)
            self.send({"method": "exit", "params": None})
            self.process.wait(20)
        except (RuntimeError, OSError, subprocess.TimeoutExpired):
            self.process.kill()
            self.process.wait()


class ReferenceDied(RuntimeError):
    """The reference tool ended with an exception of the JVM (a multiline
    string that is not closed: `NegativeArraySizeException`): it reports no
    error of the model"""


def reference(tool, arguments, cwd):
    """The error of the reference tool as (file, line from 0, message), or
    None when it accepts. The file is relative to `cwd` (None without a
    place); a place in column 0 is the end of the line before."""
    done = subprocess.run([str(reference.dir / tool), *arguments], cwd=cwd,
                          capture_output=True, text=True, errors="replace")
    if done.returncode == 0:
        return None
    error = re.search(r"(?m)^error: (.*)$", done.stderr)
    # (The reference names itself on the first line of an error of a model:
    # anything else is the launcher or a crash, and no expected result)
    if done.returncode == 1 and done.stderr.startswith("Exception in thread"):
        raise ReferenceDied(f"{tool} {arguments}: {done.stderr.strip()[:300]}")
    if (done.returncode != 1 or not error or "Exception in thread" in done.stderr
            or done.stderr.split("\n")[0].strip() != tool):
        raise RuntimeError(f"{tool} {arguments}: {done.stderr.strip()[:300]}")
    place = None
    for line in done.stderr.split("\n"):
        place = None if line.strip().startswith("included at") else \
            re.fullmatch(r"(.*):(\d+)\.(\d+)", line.strip())
        if place:
            break
    if not place:
        return (None, None, error.group(1))
    file = Path(place.group(1))
    if file.is_absolute():
        file = file.resolve().relative_to(Path(cwd).resolve())
    line = int(place.group(2)) - (2 if place.group(3) == "0" else 1)
    return (str(file), line, error.group(1))


reference.dir = ROOT / "target/reference/bin"


def is_that(error, wanted):
    return error == wanted or (wanted[0] is None and error[2] == wanted[2])


def workspace(files, scan=True):
    """A new workspace with `files` (name to text)"""
    root = Path(os.path.realpath(tempfile.mkdtemp(prefix="fpp-typing-")))
    for name, text in files.items():
        (root / name).parent.mkdir(parents=True, exist_ok=True)
        (root / name).write_text(text, encoding="utf-8", newline="")
    if scan:
        (root / ".fpp-lsp").write_text("scanWorkspace: true\n")
    return root


def shapes(args):
    cases = json.loads(SHAPES.read_text())
    failures = []
    for name, case in cases.items():
        root = workspace(case["files"])
        try:
            if args.update or args.scala:
                expected = reference("fpp-check", case["check"], root)
                if expected is None:
                    sys.exit(f"{name}: the reference accepts the model")
                if args.update:
                    case["expected"] = list(expected)
                elif list(expected) != case.get("expected"):
                    failures.append(f"{name}: the reference reports {expected}, the file says {case.get('expected')}")
                continue
            if "expected" not in case:
                sys.exit(f"{name}: no expected error: --update")
            wanted = tuple(case["expected"])
            client = Client(root)
            try:
                client.errors()
                client.write(case["open"], case["files"][case["open"]])
                errors = client.errors()
            finally:
                client.stop()
            if len(errors) != 1 or not is_that(errors[0], wanted):
                failures.append(f"{name}: the server publishes {errors}, the reference reports {wanted}")
        finally:
            remove_tree(root, ignore_errors=True)
    if args.update:
        SHAPES.write_text(json.dumps(cases, indent=1, ensure_ascii=False) + "\n")
    return len(cases), failures


def units(text):
    """The statements that start a line: (kind, start, end)"""
    found, offset = [], 0
    # (a line of a multiline string starts no statement)
    strings = [(m.start(), m.end()) for m in re.finditer(r'(?s)""".*?(?:"""|\Z)', text)]
    for line in text.split("\n"):
        stripped = line.strip()
        first = offset + len(line) - len(line.lstrip())
        if any(a < first < b for a, b in strings):
            stripped = ""
        if stripped and not stripped.startswith(("#", "@", "}", "]", ")")):
            start = at = offset + len(line) - len(line.lstrip())
            depth = 0
            while at < len(text):
                c = text[at]
                if text.startswith('"""', at):
                    at = text.find('"""', at + 3)
                    at = len(text) if at < 0 else at + 2
                elif c == '"':
                    at = text.find('"', at + 1)
                    at = len(text) if at < 0 else at
                elif c in "#@":
                    at = text.find("\n", at)
                    at = len(text) if at < 0 else at
                    continue
                elif c in "{[(":
                    depth += 1
                elif c in "}])":
                    depth -= 1
                    if depth < 0:
                        break
                elif c == "\n" and depth <= 0:
                    break
                at += 1
            words = NAME.findall(text[start:at])[:3]
            # (with the annotation before it, which is of it)
            while text[:start].rstrip(" \t").endswith("\n"):
                before = text.rfind("\n", 0, text[:start].rstrip(" \t").__len__() - 1) + 1
                if not text[before:start].lstrip().startswith("@"):
                    break
                start = before + len(text[before:start]) - len(text[before:start].lstrip())
            if depth >= 0 and text[start:at].strip():
                kind = [word for word in words if word in KEYWORDS][:2] or ["(other)"]
                found.append((" ".join(kind), start, at))
        offset += len(line) + 1
    return found


def chosen_units(base, files, per_kind):
    """(kind, file, start, end): `per_kind` units of each kind (all with
    None), of different files, by a fixed seed"""
    order = random.Random(190102)
    files = sorted(files)
    order.shuffle(files)
    kinds = {}
    for file in files:
        text = (base / file).read_text()
        for kind, start, end in units(text):
            before = [line for line in text[:start].split("\n")[:-1] if line.strip()]
            # (the annotation of the unit would go to the definition after it)
            if before and before[-1].strip().startswith("@"):
                continue
            if 3 <= len(TOKEN.findall(text[start:end])) <= 90:
                kinds.setdefault(kind, []).append((kind, file, start, end))
    chosen = []
    for kind in sorted(kinds):
        seen = set()
        for unit in kinds[kind]:
            if unit[1] not in seen and (per_kind is None or len(seen) < per_kind):
                seen.add(unit[1])
                chosen.append(unit)
    return chosen


def position(text, offset):
    line_start = text.rfind("\n", 0, offset) + 1
    return {"line": text.count("\n", 0, offset),
            "character": len(text[line_start:offset].encode("utf-16-le")) // 2 + 1}


def answers(client, samples, texts, moved=None, defined=None):
    """Hover and definition at `samples` (file, offset); `moved` is
    (file, start, by): the places after `start` of the file moved.
    `defined` gets, per sample, where its definitions are: (URI, line)"""
    found = {}
    for file, offset in samples:
        at = offset + moved[2] if moved and file == moved[0] and offset >= moved[1] else offset
        params = {"textDocument": {"uri": client.uri(file)}, "position": position(texts[file], at)}
        for request in ("hover", "definition"):
            result = client.request("textDocument/" + request, params)
            if result in (None, [], {}):
                result = None
            elif request == "definition":
                if defined is not None:
                    defined[(file, offset)] = [
                        (one.get("targetUri", one.get("uri")),
                         one.get("targetSelectionRange", one.get("range"))["start"]["line"])
                        for one in (result if isinstance(result, list) else [result])]
                result = [one.get("targetUri", one.get("uri"))
                          for one in (result if isinstance(result, list) else [result])]
            else:
                result = result.get("contents")
            found[(file, offset, request)] = None if result is None else json.dumps(result, sort_keys=True)
    return found


HOVER_NAME = re.compile(r'\((?P<kind>[A-Za-z][A-Za-z ]*)\) (?P<name>[\w.]+)(?P<value>[^\\"]*)')


def touched_from(text, start):
    """The line from which the text that is not read as written may touch
    a definition, while the unit at `start` is typed: the first line of
    the definition that the unit is a member of (the outermost one that is
    not a module), or of the unit itself"""
    open_at = []
    for token in re.finditer(r'#[^\n]*|@[^\n]*|"""(?:.|\n)*?"""|"[^"\n]*"|[{}]', text[:start]):
        if token[0] == "{":
            open_at.append(token.start())
        elif token[0] == "}" and open_at:
            open_at.pop()
    for brace in open_at:
        line = text.rfind("\n", 0, brace) + 1
        if not re.match(r"\s*module\b", text[line:brace]):
            return text.count("\n", 0, line)
    return text.count("\n", 0, start)


def is_of(answer, valid, request, touched=True):
    """`answer` is the answer of the valid workspace, or (a hover of a
    definition that the text not read touches: `touched`) that answer
    without what only the analysis knows: a definition that is left out is
    named as it is written, without its type and value"""
    if answer == valid or request != "hover" or valid is None or not touched:
        return answer == valid
    # (an annotation that is typed is of the definition after it, until its
    # own definition is typed: that one then has more lines)
    text = valid.find('"value": "') + len('"value": "')
    if answer[:text] == valid[:text] and answer.endswith("\\n" + valid[text:]):
        return True
    here, there = HOVER_NAME.search(answer), HOVER_NAME.search(valid)
    if not here or not there:
        return False
    # (the annotation before a definition that follows text in error may be
    # read as part of that text, and the modules around it may be closed
    # before it: the answer is then without the annotation, and names the
    # modules that the text as it is read has)
    return ((answer[:here.start()] == valid[:there.start()]
             or answer[:here.start()].endswith('"value": "'))
            and answer[here.end():] == valid[there.end():]
            and here["kind"] == there["kind"]
            and here["name"].split(".")[-1] == there["name"].split(".")[-1]
            and here["value"] in ("", there["value"]))


def samples_of(file, text, start, end, count, order):
    places = []
    for name in NAME.finditer(text):
        line = text[text.rfind("\n", 0, name.start()) + 1:name.start()]
        if (start <= name.start() < end or name[0] in KEYWORDS
                or "#" in line or "@" in line or line.count('"') % 2):
            continue
        places.append(name.start())
    order.shuffle(places)
    return [(file, place) for place in sorted(places[:count])]


def fprime(args):
    base = Path(os.path.realpath(tempfile.mkdtemp(prefix="fpp-typing-base-")))
    models = copy_model(Path(args.fprime).resolve(), base, RELEASE)
    (base / ".fpp-lsp").write_text("locs: locs.fpp\n")
    every = sorted(str(p.relative_to(base)) for p in base.rglob("*.fpp*")
                   if p.suffix in (".fpp", ".fppi") and p.name != "locs.fpp")
    chosen = chosen_units(base, every, None if args.full else args.units)
    typed, other = base.parent / (base.name + "-typed"), base.parent / (base.name + "-scala")
    shutil.copytree(base, typed)
    shutil.copytree(base, other)
    failures, states, done, died = [], 0, 0, 0
    try:
        for index, (kind, file, start, end) in enumerate(chosen):
            if index % args.shard[1] != args.shard[0]:
                continue
            text = (base / file).read_text()
            unit = text[start:end]
            tokens = list(TOKEN.finditer(unit))
            name = "%s at %s:%d" % (kind, file, text.count("\n", 0, start) + 1)
            if args.only and args.only not in name:
                continue
            includer = None
            if file.endswith(".fppi"):
                includer = next((model for model in models
                                 if (base / model).parent == (base / file).parent
                                 and Path(file).name in (base / model).read_text()), None)
                if includer is None:
                    continue
            order = random.Random(index)
            samples = samples_of(file, text, start, end, 6, order)
            for user in every:
                if len(samples) >= 14:
                    break
                there = (base / user).read_text()
                if user != file and any(w in there for w in NAME.findall(unit)[:6] if w not in KEYWORDS):
                    samples += samples_of(user, there, 0, 0, 4, order)
            texts = {user: (base / user).read_text() for user in {user for user, _ in samples} | {file}}
            failed = []
            client = Client(typed)
            try:
                client.errors()
                client.write(file, text)
                if client.errors():
                    failed.append("the valid workspace has errors: %s" % client.errors()[:2])
                defined = {}
                valid = answers(client, samples, texts, defined=defined)
                # The definitions that the text not read may touch: those
                # of this file from the definition around the unit on
                from_line = touched_from(text, start)
                touched = {place: not places or any(uri == client.uri(file) and line >= from_line
                                                    for uri, line in places)
                           for place, places in defined.items()}
                # What the reference says of the model without the unit
                (other / file).write_text(text[:start] + text[end:])
                without = reference("fpp-check", models, other)
                for count in range(len(tokens) + 1):
                    cut = tokens[count - 1].end() if count else 0
                    state = text[:start] + unit[:cut] + text[end:]
                    (other / file).write_text(state)
                    client.write(file, state)
                    errors = client.errors()
                    states += 1
                    try:
                        wanted = (reference("fpp-syntax", ["-e", includer], other) if includer
                                  else reference("fpp-syntax", [file], other))
                    except ReferenceDied:
                        # (no error to compare with: the text is in error)
                        died += 1
                        if not errors:
                            failed.append("%d tokens: nothing published, the reference dies" % count)
                        continue
                    now = wanted
                    if wanted is not None:
                        if len(errors) != 1 or not is_that(errors[0], wanted):
                            failed.append("%d tokens: published %s, the reference reports %s"
                                          % (count, errors[:3], wanted))
                    elif count == len(tokens):
                        if errors:
                            failed.append("typed to its end: published %s" % errors[:3])
                    else:
                        now = reference("fpp-check", models, other)
                        if (now is None) != (not errors) or (now and not any(is_that(e, now) for e in errors)):
                            failed.append("%d tokens: published %s, fpp-check of the reference reports %s"
                                          % (count, errors[:3], now))
                    if count % 3 == 0 or count == len(tokens):
                        texts[file] = state
                        got = answers(client, samples, texts, (file, start, len(unit[:cut]) - len(unit)))
                        # (a text that the reference reads before the unit
                        # is typed to its end is another model: an enumerated
                        # constant less, another value)
                        other_model = count < len(tokens) and wanted is None
                        wrong = [key for key, answer in got.items()
                                 if (answer is not None and not other_model
                                     and not is_of(answer, valid[key], key[2],
                                                   touched.get(key[:2], True)))
                                 or (count == len(tokens) and answer != valid[key])]
                        for key in wrong[:3]:
                            failed.append("%d tokens: %s answers %s, in the valid workspace %s"
                                          % (count, key, str(got[key])[:150], str(valid[key])[:150]))
                del without
            except RuntimeError as error:
                failed.append(str(error))
            finally:
                client.stop()
                (other / file).write_text(text)
            done += 1
            print("%s %s (%d tokens)" % ("FAIL" if failed else "ok  ", name, len(tokens)), flush=True)
            failures += ["%s: %s" % (name, one) for one in failed]
    finally:
        for directory in (base, typed, other):
            remove_tree(directory, ignore_errors=True)
    print(f"{done} units, {states} states, the reference died in {died}")
    return states, failures


def truncated(args):
    files = sorted(str(path) for directory in args.files for path in Path(directory).rglob("*.fpp"))
    if not args.full:
        random.Random(190102).shuffle(files)
        files = sorted(files[:args.sample])
    failures, states = [], 0
    for index, path in enumerate(files):
        if index % args.shard[1] != args.shard[0]:
            continue
        try:
            text = Path(path).read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        cuts = sorted({token.end() for token in TOKEN.finditer(text)})
        # What the file includes comes with it; the other models do not
        root = workspace({})
        shutil.copytree(Path(path).parent, root, dirs_exist_ok=True,
                        ignore=lambda _, names: [n for n in names if n.endswith(".fpp") or n == "expected"])
        failed = []
        client = Client(root)
        try:
            client.errors()
            # The error of the finished text, which is of what is typed
            # already once the text has gone past it
            (root / "m.fpp").write_text(text, encoding="utf-8", newline="")
            try:
                finished = reference("fpp-check", ["m.fpp"], root)
            except RuntimeError:
                finished = None
            for cut in cuts:
                state = text[:cut] + "\n"
                (root / "m.fpp").write_text(state, encoding="utf-8", newline="")
                try:
                    syntax = reference("fpp-syntax", ["-e", "m.fpp"], root)
                    wanted = syntax or reference("fpp-check", ["m.fpp"], root)
                except RuntimeError:
                    continue  # (the reference crashes: nothing to compare)
                client.write("m.fpp", state)
                errors = client.errors()
                states += 1
                if syntax is not None:
                    others = [e for e in errors if not is_that(e, wanted)]
                    right = (len(errors) - len(others) == 1
                             and all(finished is not None and e == finished for e in others))
                elif wanted is None:
                    right = not errors
                else:
                    there = [e for e in errors if wanted[0] in (None, e[0])]
                    right = bool(there) and is_that(there[0], wanted)
                if not right:
                    failed.append("%d characters: published %s, the reference reports %s"
                                  % (cut, errors[:3], wanted))
        except RuntimeError as error:
            failed.append(str(error))
        finally:
            client.stop()
            remove_tree(root, ignore_errors=True)
        print("%s %s (%d prefixes)" % ("FAIL" if failed else "ok  ", path, len(cuts)), flush=True)
        failures += ["%s: %s" % (path, one) for one in failed]
    print(f"{states} states")
    return states, failures


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--update", action="store_true")
    parser.add_argument("--scala", action="store_true")
    parser.add_argument("--shapes", action="store_true")
    parser.add_argument("--fprime")
    parser.add_argument("--files", nargs="+")
    parser.add_argument("--units", type=int, default=1)
    parser.add_argument("--sample", type=int, default=20)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--shard", default="0/1")
    parser.add_argument("--only", help="the units of --fprime whose name holds this text")
    parser.add_argument("--reference", default=str(reference.dir))
    args = parser.parse_args()
    reference.dir = Path(args.reference)
    args.shard = tuple(int(part) for part in args.shard.split("/"))
    count, failures = 0, []
    for wanted, sweep in ((args.shapes or args.update, shapes), (args.fprime, fprime), (args.files, truncated)):
        if wanted:
            done, failed = sweep(args)
            count += done
            failures += failed
    for failure in failures:
        print("FAIL " + failure)
    print(f"{count} cases or states, {len(failures)} failures")
    if failures or not count:
        sys.exit(1)


if __name__ == "__main__":
    main()
