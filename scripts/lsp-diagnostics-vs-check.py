#!/usr/bin/env python3
"""The diagnostics of the language server against `fpp-check`, file by file.

usage: lsp-diagnostics-vs-check.py [--jobs N] [--known FILE] [--unexpanded FILE] [DIR ...]
       (default: tests/supplemental/fpp-check and the fpp-check tests of the
       reference)

One implementation must give one answer. For every `.fpp` file below the
directories, the file is put alone into an empty workspace, `fpp-check` of
target/release checks it, and `fpp_lsp_server` of target/release opens it.
The rule:

1. `fpp-check` accepts the file (status 0): the server publishes no error
   for it.
2. `fpp-check` reports an error (status 1, an `error:` line): the server
   publishes that error, and it is the first error that the server
   publishes for the file that `fpp-check` locates it in (the model, or a
   file that the model includes): same message, same line, same column.
   (`fpp-check`
   stops at its first error; the server goes on, so it may publish more
   after it. The server publishes file by file, so the order of the errors
   of two files cannot be compared.) An error without a location is looked
   for in the model.

The lines of `fpp-check` are those of the reference, which end at a newline
and at a form feed; those of the server are the lines of the editor, which
end at a newline. The line of `fpp-check` is converted before the two are
compared. A location of `fpp-check` in column 0 is the line break that ends the line
before (the reference gives the position after the break): the server
marks the end of that line.

What the rule cannot check, counted apart and never as agreement:

- files on which `fpp-check` reproduces a crash of the reference (a JVM
  stack trace or `internal error`): there is no diagnostic to compare, and
  the server reports an ordinary error or none;
- files that `fpp-check` cannot open (not UTF-8): no editor opens them;
- models of several files, and what depends on the command line (options,
  the order of the arguments): each file is checked alone, with the files
  of its directory that are not models (what it includes);
- the notes below an error, and warnings.

No file may break the rule. One case is not a breach and is counted apart:
an analysis that takes longer than the time limit of the server (30 s). The
supervisor then ends the worker and tells the user in a message, and no
diagnostic is published. That is a model whose analysis `fpp-check` needs
as long for: where `fpp-check` stops at an early error, the server stops
there too once it has done a fixed amount of work since that error (counted
in members of topologies resolved, not in seconds), and publishes it. With
`--known FILE`, the files on which the limit is reached must be exactly
those listed there (one path per line, relative to the repository).

The server alone reports the errors of a module template that is never
expanded (docs/V4.md): `fpp-check` accepts such a model, as the reference
does. With `--unexpanded FILE`, the files that `fpp-check` accepts and the
server does not must be exactly those listed there.
"""
import argparse
import lsp_answers
import concurrent.futures
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse

from scratch import remove_tree

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RELEASE = os.path.join(ROOT, "target", "release")


class Client:
    def __init__(self):
        self.process = subprocess.Popen(
            [os.path.join(RELEASE, "fpp_lsp_server")],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=None if os.environ.get("FPP_DIAGNOSTICS_SHOW") else subprocess.DEVNULL)
        self.messages = []
        self.changed = threading.Condition()
        self.ended = False
        threading.Thread(target=self.read, daemon=True).start()

    def read(self):
        out = self.process.stdout
        while True:
            length = None
            while True:
                line = out.readline()
                if not line:
                    with self.changed:
                        self.ended = True
                        self.changed.notify_all()
                    return
                line = line.strip()
                if not line:
                    break
                if line.lower().startswith(b"content-length:"):
                    length = int(line.split(b":")[1])
            message = json.loads(out.read(length))
            with self.changed:
                self.messages.append((time.monotonic(), message))
                self.changed.notify_all()

    def send(self, message):
        body = json.dumps(dict(message, jsonrpc="2.0")).encode()
        self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.process.stdin.flush()

    def answer(self, ident, timeout=60, error=False):
        end = time.monotonic() + timeout
        with self.changed:
            while True:
                for _, message in self.messages:
                    if message.get("id") == ident and "method" not in message:
                        return lsp_answers.checked(message, "request %r" % ident, error)
                if self.ended or time.monotonic() >= end:
                    raise RuntimeError("no answer to request %r" % ident)
                self.changed.wait(0.1)

    def told_of_the_time_limit(self):
        """The message with which the supervisor told the user that it ended
        an analysis at the time limit, if it did"""
        with self.changed:
            for _, m in self.messages:
                if m.get("method") == "window/showMessage" and "time limit" in m["params"]["message"]:
                    return m["params"]["message"][:200]
        return None

    def published(self, quiet=0.5, timeout=120):
        """The last diagnostics published for each file once the server has
        analyzed: after every analysis it publishes and then asks the
        client to pull the semantic tokens again, so this waits for that
        request and until the server has said nothing for `quiet` seconds
        (it analyzes once for the files of the workspace and once more
        when the document opens)."""
        end = time.monotonic() + timeout
        with self.changed:
            while True:
                analyzed = any(m.get("method") == "workspace/semanticTokens/refresh"
                               for _, m in self.messages)
                now = time.monotonic()
                if analyzed and now - self.messages[-1][0] >= quiet:
                    found = {}
                    for _, m in self.messages:
                        if m.get("method") == "textDocument/publishDiagnostics":
                            found[m["params"]["uri"]] = m["params"]["diagnostics"]
                    return found
                if self.ended:
                    raise RuntimeError("the server ended")
                if now >= end:
                    raise RuntimeError("the server did not analyze")
                self.changed.wait(0.1)


def editor_position(text, line, column):
    """The position of an editor (line and character from 0; a line ends
    at a newline, a character is a UTF-16 code unit) for line `line` and
    column `column` (from 1) of the reference, whose lines end at a newline
    and at a form feed. Column 0 is the end of the line before."""
    starts = [0] + [at + 1 for at, c in enumerate(text) if c in "\n\f"]
    if column == 0:
        line -= 1
    start = starts[min(max(line, 1), len(starts)) - 1]
    units = lambda part: len(part.encode("utf-16-le")) // 2
    line_start = text.rfind("\n", 0, start) + 1
    if column == 0:
        end = text.find("\n", start)
        character = units(text[line_start:len(text) if end < 0 else end])
    else:
        # The columns of the reference are UTF-16 code units too
        character = units(text[line_start:start]) + column - 1
    return text.count("\n", 0, start), character


def is_the_error(found, position, message):
    """Whether the error `found` of the server ((line, character), message)
    is the one of `fpp-check`, which has no position when it names none"""
    return found[1] == message and position in (None, found[0])


def self_test():
    """The positions of the reference as those of an editor, and an error
    that differs in its column only"""
    cases = [
        ("constant a = b\n", 1, 14, (0, 13)),
        # Column 0: the end of the line before
        ("a\nbc\n\nd", 3, 0, (1, 2)),
        # A form feed ends a line of the reference and no line of an editor
        ("a\n b\fcd\n", 3, 2, (1, 4)),
        # A column is a UTF-16 code unit: two for what is outside the BMP
        ('constant q = "\U0001F600" + nope\n', 1, 21, (0, 20)),
        ("\U0001F600\f\u00e9 x\n", 2, 3, (0, 5)),
    ]
    failed = 0
    for text, line, column, expected in cases:
        found = editor_position(text, line, column)
        if found != expected:
            failed += 1
            print("FAIL %r %d.%d: %r, expected %r" % (text, line, column, found, expected))
    for found, position, same in [
        (((0, 13), "m"), (0, 13), True),
        (((0, 12), "m"), (0, 13), False),
        (((1, 13), "m"), (0, 13), False),
        (((0, 13), "n"), (0, 13), False),
        (((4, 2), "m"), None, True),
    ]:
        if is_the_error(found, position, "m") != same:
            failed += 1
            print("FAIL %r is %sthe error at %r" % (found, "" if same else "not ", position))
    print("%d cases, %d failed" % (len(cases) + 5, failed))
    return 1 if failed else 0


def check(path):
    """(verdict, detail) for one file"""
    try:
        text = open(path, encoding="utf-8", newline="").read()
    except (UnicodeDecodeError, OSError):
        return "unreadable", ""
    # Resolved: on macOS the directory is below a symbolic link, and
    # fpp-check, run in it, names the files by the resolved path
    workspace = os.path.realpath(tempfile.mkdtemp(prefix="fpp-diag-"))
    try:
        name = os.path.basename(path)
        # What the file may include comes with it; the other models do not
        shutil.copytree(os.path.dirname(path), workspace, dirs_exist_ok=True, symlinks=True,
                        ignore=lambda _, names: [n for n in names if n.endswith(".fpp") or n == "expected"])
        with open(os.path.join(workspace, name), "w", encoding="utf-8", newline="") as copy:
            copy.write(text)
        # The server analyzes the files of a project only
        with open(os.path.join(workspace, ".fpp-lsp"), "w", encoding="utf-8") as project:
            project.write("scanWorkspace: true\n")
        run = subprocess.run([os.path.join(RELEASE, "fpp-check"), "./" + name], cwd=workspace,
                             capture_output=True)
        stderr = run.stderr.decode("utf-8", "replace")
        expected = None
        if run.returncode != 0:
            error = re.search(r"^error: (.*)$", stderr, re.M)
            if (run.returncode != 1 or not error or "Exception in thread" in stderr
                    or "internal error" in stderr):
                return "crash", stderr.strip().split("\n")[0][:100]
            if error.group(1).startswith("cannot open file") and not re.search(r":\d+\.\d+$", stderr, re.M):
                return "unreadable", ""
            where = re.search(r"^(.*):(\d+)\.(\d+)$", stderr, re.M)
            line, located = None, name
            if where:
                # The error may be in a file that the model includes
                located = os.path.relpath(os.path.realpath(where.group(1)), os.path.realpath(workspace))
                try:
                    there = open(os.path.join(workspace, located), encoding="utf-8", newline="").read()
                except (UnicodeDecodeError, OSError):
                    return "unreadable", ""
                line = editor_position(there, int(where.group(2)), int(where.group(3)))
            expected = (located, line, error.group(1).strip())
        uri = "file://" + urllib.parse.quote(os.path.join(workspace, name))
        client = Client()
        try:
            client.send({"id": 1, "method": "initialize", "params": {
                "processId": None, "rootUri": "file://" + urllib.parse.quote(workspace),
                "capabilities": {}}})
            client.answer(1)
            client.send({"method": "initialized", "params": {}})
            client.send({"method": "textDocument/didOpen", "params": {"textDocument": {
                "uri": uri, "languageId": "fpp", "version": 1, "text": text}}})
            client.send({"id": 2, "method": "textDocument/documentSymbol", "params": {
                "textDocument": {"uri": uri}}})
            # A request that the server does not have: its answer, an
            # error, comes after everything before it
            client.answer(2, error=True)
            published = client.published()
            client.send({"id": 3, "method": "shutdown"})
            client.answer(3)
            client.send({"method": "exit"})
            client.process.wait(30)
        except RuntimeError as error:
            # An analysis that takes longer than the time limit of the
            # server ends its worker; the supervisor tells the user so
            if client.told_of_the_time_limit():
                return "limit", "fpp-check: %r; server: %s" % (expected, client.told_of_the_time_limit())
            return "differ", "fpp-check: %r; %s" % (expected, error)
        finally:
            client.process.kill()
        if client.told_of_the_time_limit():
            return "limit", "fpp-check: %r; server: %s" % (expected, client.told_of_the_time_limit())
        if os.environ.get("FPP_DIAGNOSTICS_SHOW"):
            print(json.dumps(published)[:2000], file=sys.stderr)
        # The errors of each file of the workspace, in the order published
        root = "file://" + urllib.parse.quote(os.path.realpath(workspace)) + "/"
        errors = {}
        for file_uri, diagnostics in published.items():
            real = "file://" + urllib.parse.quote(os.path.realpath(urllib.parse.unquote(file_uri[7:])))
            key = urllib.parse.unquote(real[len(root):]) if real.startswith(root) else file_uri
            found = [((d["range"]["start"]["line"], d["range"]["start"]["character"]),
                      d["message"].strip().split("\n")[0])
                     for d in diagnostics if d.get("severity", 1) == 1]
            if found:
                errors[key] = found
        if expected is None:
            if errors:
                return "more", "fpp-check accepts; server: %r" % (sorted(errors.items())[0],)
            return "same", ""
        located, line, message = expected
        there = errors.get(located, [])
        if not there:
            return "differ", "fpp-check: %r; server: no error in that file (%r)" % (
                expected, sorted(errors.items())[:1])
        if is_the_error(there[0], line, message):
            return "same", ""
        among = any(is_the_error(found, line, message) for found in there)
        return "differ", "fpp-check: %r; server first: %r (%s)" % (
            expected, there[0], "among the others" if among else "not published")
    finally:
        remove_tree(workspace, ignore_errors=True)


def listed_in(file):
    """The paths of a list, without its comments"""
    if not file:
        return set()
    with open(file, encoding="utf-8") as lines:
        return {line.strip() for line in lines if line.strip() and not line.startswith("#")}


def main():
    global RELEASE
    parser = argparse.ArgumentParser()
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    parser.add_argument("--known")
    parser.add_argument("--unexpanded")
    parser.add_argument("--bin", default=RELEASE, help="directory of fpp_lsp_server and fpp-check")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("directories", nargs="*")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    RELEASE = os.path.abspath(args.bin)
    # Before anything else: a server that answers a known model wrongly
    # is not one whose diagnostics are compared
    lsp_answers.known_model([os.path.join(RELEASE, "fpp_lsp_server"), "--stdio"])
    directories = args.directories or [
        os.path.join(ROOT, "tests", "supplemental", "fpp-check"),
        os.path.join(ROOT, "reference", "fpp", "compiler", "tools", "fpp-check", "test"),
    ]
    files = []
    for directory in directories:
        for parent, _, names in os.walk(directory):
            files.extend(os.path.join(parent, name) for name in names if name.endswith(".fpp"))
    files.sort()
    if not files:
        print("error: no .fpp file to check", file=sys.stderr)
        return 1
    counts = {}
    differ = []
    limited = []
    unexpanded = listed_in(args.unexpanded)
    more = set()
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for path, (verdict, detail) in zip(files, pool.map(check, files)):
            if verdict == "more":
                more.add(os.path.relpath(path, ROOT))
                if os.path.relpath(path, ROOT) not in unexpanded:
                    verdict = "differ"
            counts[verdict] = counts.get(verdict, 0) + 1
            if verdict in ("differ", "limit"):
                relative = os.path.relpath(path, ROOT)
                (differ if verdict == "differ" else limited).append(relative)
                print("%s %s\n    %s" % (verdict.upper(), relative, detail), flush=True)
    print("%d files: %d agree, %d have the errors of a template that is never expanded, %d differ, %d over the time limit of the server; not checkable: %d on which fpp-check reproduces "
          "a crash of the reference, %d that cannot be opened" % (
              len(files), counts.get("same", 0), counts.get("more", 0), counts.get("differ", 0), counts.get("limit", 0),
              counts.get("crash", 0), counts.get("unreadable", 0)))
    # No file may break the rule. The files whose analysis the server ends at
    # its time limit, telling the user, are exactly those of `--known`.
    for path in differ:
        print("error: %s: the server and fpp-check differ" % path, file=sys.stderr)
    known = listed_in(args.known)
    for path in sorted(unexpanded - more):
        print("error: %s is listed and the server reports no error that fpp-check does not: remove it" % path,
              file=sys.stderr)
    for path in sorted(set(limited) - known):
        print("error: %s: the server reached its time limit and is not listed" % path, file=sys.stderr)
    for path in sorted(known - set(limited)):
        print("error: %s is listed and the server did not reach its time limit: remove it" % path,
              file=sys.stderr)
    return 1 if differ or set(limited) != known or not unexpanded <= more else 0

if __name__ == "__main__":
    sys.exit(main())
