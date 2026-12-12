#!/usr/bin/env python3
"""The developer tools refuse input that recurses deeper than the bound, and
no input ends them otherwise than by an ordinary exit or error.

usage: depth-bound.py [--jobs N] [--sizes at,over,limit] [--shapes a,b]
                      [--entries a,b] [--python PYTHON] [--deadline SECONDS]

`fpp_core::stack::DEPTH_BOUND` is the greatest depth of recursion that the
tools that are not compiler tools accept (docs/depth-bound.md). For each of
the nestable constructs of `scripts/depth_shapes.py`, nested

- `at`:    a little less deep than the bound (8 levels less: the bound
           counts levels of recursion, and a few are taken around the
           construct),
- `over`:  one level deeper than the bound,
- `limit`: as deep as a file of 16 MiB allows (the largest file that the
           bindings and the server read),

each entry is run in a process of its own:

- `py-parse`, `py-analyze`: `fpp.parse(path)`, `fpp.analyze(path)`;
- `py-parse-timeout`, `py-analyze-timeout`: the same with `timeout=`;
- `fpp-format`, `fpp-diagram`, `fpp-query`: the tools of target/release;
- `lsp`: `fpp_lsp_server` opens the file as a document and is asked for its
  symbols, then is shut down.

The rule, for every run:

1. The process ends by itself with an ordinary status: 0 for Python and the
   server; 0, 1 or 2 for the tools. A death by a signal, a status of a
   panic (101) or of an abort is a failure.
2. Python returns, or raises `RecursionError` or `ValueError`; with
   `timeout=` also `TimeoutError` or `MemoryError`. The server answers
   every request, with a result or an error.
3. For the constructs whose depth of recursion is their nesting
   (`STRICT`), `fpp.parse` accepts `at` and raises `RecursionError` on
   `over` and `limit`, and the server publishes for those a diagnostic
   that says that the document is too deep.

A run that is still going at the deadline is ended and reported as slow,
not as a failure of the rule: some constructs cost time that is quadratic
in their depth, in `fpp-check` and in the reference alike (STATUS.md), and
a call without `timeout=` is not bounded in time. `--strict-time` makes it
a failure.

The peak resident memory of every run is printed.
"""
import argparse
import threading
import concurrent.futures
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.parse

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RELEASE = os.path.join(ROOT, "target", "release")
FILE_LIMIT = 16 << 20
ENTRIES = ["py-parse", "py-analyze", "py-parse-timeout", "py-analyze-timeout",
           "fpp-format", "fpp-diagram", "fpp-query", "lsp"]
# The constructs that the parser recurses into once per level
STRICT = ["struct_value", "array_value", "parens", "subscript_nest", "open_parens", "open_structs",
          "dot_chain", "subscript_chain", "binop_left"]

# The constructs that one level of the test nests more than once: an array
# value in a struct value
LEVELS = {"mixed_value": 2}

PYTHON_CALL = """
import sys, fpp
try:
    getattr(fpp, sys.argv[1])(sys.argv[2], **({"timeout": float(sys.argv[3])} if len(sys.argv) > 3 else {}))
    print("RETURNED")
except Exception as error:
    print("RAISED", type(error).__name__)
"""


def bound():
    text = open(os.path.join(ROOT, "fpp_core", "src", "stack.rs"), encoding="utf-8").read()
    return int(re.search(r"pub const DEPTH_BOUND: usize = ([0-9_]+);", text).group(1).replace("_", ""))


def shapes():
    spec = importlib.util.spec_from_file_location(
        "depth_shapes", os.path.join(ROOT, "scripts", "depth_shapes.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.SHAPES


def text_of(cases, name, depth):
    return cases[name](depth)


def deepest_within(cases, name, limit):
    """The text of `name` at the greatest depth whose file is at most
    `limit` bytes (to within one part in a thousand)"""
    # Bytes per level, measured, so that no text far over the limit is made
    step = max(1, (len(text_of(cases, name, 2000)) - len(text_of(cases, name, 1000))) // 1000)
    low, high = 1, limit // step + 1
    best = text_of(cases, name, 1)
    while high - low > max(1, low // 1000):
        middle = (low + high) // 2
        text = text_of(cases, name, middle)
        if len(text.encode("utf-8")) <= limit:
            low, best = middle, text
        else:
            high = middle
    return low, best


def run(command, deadline, stdin=None):
    """(status or None when ended at the deadline, stdout, peak MiB of the
    process itself, by wait4)"""
    process = subprocess.Popen(command, stdin=stdin, stdout=subprocess.PIPE,
                               stderr=subprocess.DEVNULL, start_new_session=True)
    chunks = []
    reader = threading.Thread(target=lambda: chunks.append(process.stdout.read()), daemon=True)
    reader.start()
    end = time.monotonic() + deadline
    ended = False
    while True:
        pid, status, usage = os.wait4(process.pid, os.WNOHANG)
        if pid:
            break
        if not ended and time.monotonic() >= end:
            ended = True
            try:
                os.killpg(process.pid, 9)
            except (ProcessLookupError, PermissionError):
                pass
        time.sleep(0.02)
    # What the process left behind holds the pipe open otherwise
    try:
        os.killpg(process.pid, 9)
    except (ProcessLookupError, PermissionError):
        pass
    reader.join()
    process.returncode = os.waitstatus_to_exitcode(status)
    peak = usage.ru_maxrss // ((1 << 20) if sys.platform == "darwin" else (1 << 10))
    out = b"".join(chunks).decode("utf-8", "replace")
    return (None if ended else process.returncode), out, peak


def lsp(path, deadline, refused):
    """(verdict, detail) of the server on the document; `refused`: the
    server must publish that the document is too deep"""
    text = open(path, encoding="utf-8", newline="").read()
    uri = "file://" + urllib.parse.quote(path)
    # The server analyzes the files of a project only
    workspace = os.path.dirname(path)
    with open(os.path.join(workspace, ".fpp-lsp"), "w", encoding="utf-8") as project:
        project.write("scanWorkspace: true\n")
    process = subprocess.Popen([os.path.join(RELEASE, "fpp_lsp_server")], stdin=subprocess.PIPE,
                               stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                               start_new_session=True)
    end = time.monotonic() + deadline

    def send(message):
        body = json.dumps(dict(message, jsonrpc="2.0")).encode()
        process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        process.stdin.flush()

    published = []

    def answer(ident):
        while ident is not None or not any("deeper than" in text for text in published):
            length = None
            while True:
                line = process.stdout.readline()
                if not line:
                    raise RuntimeError("the server ended before it answered request %r; published: %s" % (ident, [text[:80] for text in published][:3]))
                line = line.strip()
                if not line:
                    break
                if line.lower().startswith(b"content-length:"):
                    length = int(line.split(b":")[1])
            message = json.loads(process.stdout.read(length))
            if message.get("method") == "textDocument/publishDiagnostics":
                published.extend(d["message"] for d in message["params"]["diagnostics"])
            if message.get("id") == ident and "method" not in message:
                return "error %s" % message["error"]["code"] if "error" in message else "result"

    def stop():
        # macOS answers EPERM for a group that has only ended processes
        try:
            os.killpg(process.pid, 9)
        except (ProcessLookupError, PermissionError):
            pass

    watchdog = threading.Timer(deadline, stop)
    watchdog.start()
    try:
        send({"id": 1, "method": "initialize", "params": {
            "processId": None, "rootUri": "file://" + urllib.parse.quote(workspace),
            "capabilities": {}}})
        answer(1)
        send({"method": "initialized", "params": {}})
        send({"method": "textDocument/didOpen", "params": {"textDocument": {
            "uri": uri, "languageId": "fpp", "version": 1, "text": text}}})
        send({"id": 2, "method": "textDocument/documentSymbol", "params": {
            "textDocument": {"uri": uri}}})
        symbols = answer(2)
        send({"id": 3, "method": "textDocument/hover", "params": {
            "textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}}})
        hover = answer(3)
        if refused:
            answer(None)
        send({"id": 4, "method": "shutdown"})
        answer(4)
        send({"method": "exit"})
        status = process.wait(max(1, end - time.monotonic()))
    except (RuntimeError, BrokenPipeError, subprocess.TimeoutExpired) as error:
        if time.monotonic() >= end:
            return ("fail" if refused else "slow"), "no answer within the deadline"
        return "fail", str(error)
    finally:
        watchdog.cancel()
        try:
            os.killpg(process.pid, 9)
        except (ProcessLookupError, PermissionError):
            pass
        process.wait()
    if status != 0:
        return "fail", "the server ended with status %r" % status
    return "ok", "symbols: %s, hover: %s%s" % (symbols, hover, ", refused by a diagnostic" if refused else "")


def check(job):
    name, size, depth, path, entry, options = job
    peak = None
    if entry == "lsp":
        verdict, detail = lsp(path, options.deadline, name in STRICT and size != "at")
    elif entry.startswith("py-"):
        call = "parse" if "parse" in entry else "analyze"
        command = [options.python, "-c", PYTHON_CALL, call, path]
        allowed = ["RecursionError", "ValueError"]
        if entry.endswith("-timeout"):
            command.append(str(options.timeout))
            allowed += ["TimeoutError", "MemoryError"]
        status, out, peak = run(command, options.deadline)
        out = out.strip()
        if status is None:
            verdict, detail = "slow", "still running at the deadline"
        elif status != 0:
            verdict, detail = "fail", "the interpreter ended with status %r" % status
        elif out != "RETURNED" and not (out.startswith("RAISED ") and out.split()[1] in allowed):
            verdict, detail = "fail", out[-200:]
        elif entry == "py-parse" and name in STRICT and (out == "RETURNED") != (size == "at"):
            verdict, detail = "fail", "%s at %d levels: %s" % (name, depth, out)
        else:
            verdict, detail = "ok", out
    else:
        command = {
            "fpp-format": ["fpp-format", "--check", path],
            "fpp-diagram": ["fpp-diagram", "--name", "S", path],
            "fpp-query": ["fpp-query", "--rules", options.rules, "-d", os.path.dirname(path), "--", path],
        }[entry]
        command[0] = os.path.join(RELEASE, command[0])
        status, _, peak = run(command, options.deadline)
        if status is None:
            verdict, detail = "slow", "still running at the deadline"
        elif status not in (0, 1, 2):
            verdict, detail = "fail", "ended with status %r" % status
        else:
            verdict, detail = "ok", "status %d" % status
    return job, verdict, detail, peak


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 2) // 2))
    parser.add_argument("--sizes", default="at,over,limit")
    parser.add_argument("--shapes")
    parser.add_argument("--entries", default=",".join(ENTRIES))
    parser.add_argument("--python", default=sys.executable)
    parser.add_argument("--deadline", type=float, default=300)
    parser.add_argument("--timeout", type=float, default=20, help="the timeout= of the bindings")
    parser.add_argument("--strict-time", action="store_true")
    options = parser.parse_args()
    cases = shapes()
    names = list(cases)
    if options.shapes:
        names = [name for name in names if name in options.shapes.split(",")]
    limit = bound()
    failed = slow = 0
    with tempfile.TemporaryDirectory(prefix="fpp-depth-") as scratch:
        options.rules = os.path.join(scratch, "rules.toml")
        with open(options.rules, "w", encoding="utf-8") as rules:
            rules.write('[[group]]\nnode = "DefConstant"\ngenerate = ["Ac.hpp"]\n')
        jobs = []
        for size in options.sizes.split(","):
            for name in names:
                if size == "limit":
                    depth, text = deepest_within(cases, name, FILE_LIMIT)
                else:
                    levels = LEVELS.get(name, 1)
                    depth = limit // levels - 8 if size == "at" else limit // levels + 1
                    text = text_of(cases, name, depth)
                    if len(text.encode("utf-8")) > FILE_LIMIT:
                        depth, text = deepest_within(cases, name, FILE_LIMIT)
                directory = os.path.join(scratch, size, name)
                os.makedirs(directory)
                path = os.path.join(directory, "model.fpp")
                with open(path, "w", encoding="utf-8", newline="") as model:
                    model.write(text)
                for entry in options.entries.split(","):
                    jobs.append((name, size, depth, path, entry, options))
        print("bound %d; %d runs" % (limit, len(jobs)), flush=True)
        with concurrent.futures.ThreadPoolExecutor(options.jobs) as pool:
            for job, verdict, detail, peak in pool.map(check, jobs):
                name, size, depth, _, entry, _ = job
                print("%-5s %-5s %-24s %9d levels  %-18s %9s  %s" % (
                    verdict.upper(), size, name, depth, entry,
                    "-" if peak is None else "%d MiB" % peak, detail), flush=True)
                failed += verdict == "fail"
                slow += verdict == "slow"
    print("%d runs: %d failed, %d ended at the deadline of %d s" % (
        len(jobs), failed, slow, options.deadline))
    return 1 if failed or (slow and options.strict_time) else 0


if __name__ == "__main__":
    sys.exit(main())
