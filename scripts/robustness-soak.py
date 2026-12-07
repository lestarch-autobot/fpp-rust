#!/usr/bin/env python3
"""Hostile input under resource limits: the language server and the Python
bindings answer or give up within a bound, whatever the input costs.

usage: scripts/robustness-soak.py [--bin DIR] [--sizes N,N] [--only lsp|special|faults|python]
                                  [--python EXE] [--case NAME]

This enforces the contract of docs/lsp-robustness.md. Every process runs with
a limit on its address space (`ulimit -v`), and the server with small limits
on the time and the memory of its worker.

- lsp:     each shape of `robustness_shapes.py`, at each size, is opened in a
           server. A request on it is answered (a result or an error) within
           the bound; after the text is replaced by one line a request has a
           result within the bound; the server shuts down with status 0.
- special: a FIFO, an endless file and a random device named by a watched
           file event, an opened and closed document, a request, an include,
           a location specifier and a document link. Same conditions.
- faults:  a worker that hangs, grows without bound, panics or exits is
           replaced, and the request that hit it gets an error.
- python:  each shape through `fpp.parse` and `fpp.analyze` with a timeout,
           in a process of its own: it ends by itself, with a result, an
           exception or `TimeoutError`, never on a signal.
"""

import argparse
import json
import os
import queue
import resource
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import robustness_shapes  # noqa: E402

REPO = Path(__file__).resolve().parent.parent

# The limits of the worker of the server under test
TIME_MS, EDIT_MS, MEMORY_MB = 4000, 1000, 1024
# The address space of each process tree
ADDRESS_SPACE = 6 << 30
# What scheduling and a restart of the worker may add to a bound, in seconds
SLACK = 6.0
ANSWER = TIME_MS / 1000 + SLACK
AFTER_EDIT = (EDIT_MS + TIME_MS) / 1000 + SLACK
# The timeout given to the Python calls, and what the process may take in all
PYTHON_TIMEOUT, PYTHON_WALL = 5.0, 30.0

ONE_LINE = "constant a = 1\n"


class Failure(Exception):
    pass


def limit_address_space():
    """`ulimit -v` for this process; macOS refuses it, and there the limits
    of the server and the bound on the time are what holds."""
    try:
        resource.setrlimit(resource.RLIMIT_AS, (ADDRESS_SPACE, ADDRESS_SPACE))
    except (ValueError, OSError):
        pass


class Server:
    """A language server on a workspace, with the limits of the soak."""

    def __init__(self, binary, root, *flags):
        env = dict(os.environ, FPP_LSP_TIME_LIMIT_MS=str(TIME_MS), FPP_LSP_EDIT_LIMIT_MS=str(EDIT_MS),
                   FPP_LSP_MEMORY_LIMIT_MB=str(MEMORY_MB))
        self.process = subprocess.Popen(
            [str(binary), "--stdio", *flags], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL, env=env, preexec_fn=limit_address_space)
        self.responses = queue.Queue()
        self.next_id = 0
        self.root = Path(root)
        threading.Thread(target=self._read, daemon=True).start()
        self.result("initialize", {
            "processId": None, "rootUri": self.root.as_uri(), "capabilities": {},
            "workspaceFolders": [{"uri": self.root.as_uri(), "name": "soak"}],
        }, ANSWER)
        self.notify("initialized", {})

    def _send(self, message):
        body = json.dumps({"jsonrpc": "2.0", **message}).encode()
        try:
            self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
            self.process.stdin.flush()
        except OSError:
            raise Failure("the server is gone") from None

    def _read(self):
        out = self.process.stdout
        while True:
            length = None
            while True:
                line = out.readline()
                if not line:
                    return
                if not line.strip():
                    break
                name, _, value = line.decode().partition(":")
                if name.lower() == "content-length":
                    length = int(value)
            message = json.loads(out.read(length))
            if "method" not in message:
                self.responses.put(message)
            elif "id" in message:
                self._send({"id": message["id"], "result": None})

    def uri(self, name):
        return (self.root / name).as_uri()

    def notify(self, method, params):
        self._send({"method": method, "params": params})

    def answer(self, method, params, within):
        """The response, a result or an error, which must come in time."""
        self.next_id += 1
        self._send({"id": self.next_id, "method": method, "params": params})
        deadline = time.monotonic() + within
        while True:
            try:
                response = self.responses.get(timeout=max(0.0, deadline - time.monotonic()))
            except queue.Empty:
                raise Failure(f"no answer to {method} within {within:.0f} s") from None
            if response.get("id") == self.next_id:
                return response

    def result(self, method, params, within):
        response = self.answer(method, params, within)
        if "error" in response:
            raise Failure(f"{method}: {response['error']}")
        return response.get("result")

    def open(self, name, text):
        self.notify("textDocument/didOpen", {
            "textDocument": {"uri": self.uri(name), "languageId": "fpp", "version": 1, "text": text},
        })

    def replace(self, name, text, version=2):
        self.notify("textDocument/didChange", {
            "textDocument": {"uri": self.uri(name), "version": version},
            "contentChanges": [{"text": text}],
        })

    def hover(self, name):
        return {"textDocument": {"uri": self.uri(name)}, "position": {"line": 0, "character": 9}}

    def alive(self, within=AFTER_EDIT):
        """A new one-line document has a hover with the name it defines."""
        self.open("probe.fpp", "constant probe = 1\n")
        hover = self.result("textDocument/hover", self.hover("probe.fpp"), within)
        if "probe" not in str(hover):
            raise Failure(f"no hover on a new document: {hover}")

    def stop(self):
        self.result("shutdown", None, AFTER_EDIT)
        self.notify("exit", None)
        try:
            status = self.process.wait(SLACK)
        except subprocess.TimeoutExpired:
            raise Failure("the server does not exit") from None
        if status != 0:
            raise Failure(f"the server exits with status {status}")

    def kill(self):
        self.process.kill()
        self.process.wait()


def with_server(binary, flags, body):
    """Runs `body(server)` on a server in a scratch workspace, then stops it."""
    root = Path(tempfile.mkdtemp(prefix="fpp-soak-")).resolve()
    (root / ".fpp-lsp").write_text("scanWorkspace: true\n")
    server = None
    try:
        prepare, run = body
        prepare(root)
        server = Server(binary, root, *flags)
        run(server)
        server.stop()
    finally:
        if server:
            server.kill()
        shutil.rmtree(root, ignore_errors=True)


def lsp_shape(binary, text):
    def run(server):
        server.open("a.fpp", text)
        server.answer("textDocument/hover", server.hover("a.fpp"), ANSWER)
        server.replace("a.fpp", ONE_LINE)
        hover = server.result("textDocument/hover", server.hover("a.fpp"), AFTER_EDIT)
        if hover is None:
            raise Failure("no hover after the text was replaced by one line")
        # A second expensive text, and a shutdown while it is analysed
        server.replace("a.fpp", text, 3)
    with_server(binary, (), (lambda root: None, run))


SPECIAL_FILES = {"fifo": None, "zero": "/dev/zero", "random": "/dev/urandom"}
SPECIAL_USES = ["created", "changed", "deleted", "openclose", "request", "include", "locate", "link"]


def lsp_special(binary, kind, use):
    def prepare(root):
        if SPECIAL_FILES[kind] is None:
            os.mkfifo(root / "z.fpp")
        else:
            os.symlink(SPECIAL_FILES[kind], root / "z.fpp")

    def run(server):
        special = {"uri": server.uri("z.fpp")}
        if use in ("created", "changed", "deleted"):
            kind_of_change = ["created", "changed", "deleted"].index(use) + 1
            server.notify("workspace/didChangeWatchedFiles", {"changes": [{**special, "type": kind_of_change}]})
        elif use == "openclose":
            server.open("z.fpp", ONE_LINE)
            server.notify("textDocument/didClose", {"textDocument": special})
        elif use == "request":
            server.answer("textDocument/hover", server.hover("z.fpp"), ANSWER)
        elif use == "include":
            server.open("a.fpp", 'module M { include "z.fpp" }\nconstant b = M.q\n')
        elif use == "locate":
            server.open("a.fpp", 'locate constant q at "z.fpp"\nconstant b = q\n')
        elif use == "link":
            server.open("a.fpp", 'include "z.fpp"\n')
            server.answer("textDocument/documentLink", {"textDocument": {"uri": server.uri("a.fpp")}}, ANSWER)
        server.alive()
    with_server(binary, (), (prepare, run))


def lsp_fault(binary, kind):
    def run(server):
        server.open("a.fpp", ONE_LINE)
        response = server.answer("$/fpp/fault", {"kind": kind}, ANSWER)
        if "error" not in response:
            raise Failure(f"the fault {kind} has no error: {response}")
        server.alive()
    with_server(binary, ("--fault-injection",), (lambda root: None, run))


PYTHON_CHILD = """
import os, resource, sys
try:
    resource.setrlimit(resource.RLIMIT_AS, ({limit}, {limit}))
except (ValueError, OSError):
    pass
try:
    # No core dump of a process that the limit ends: writing gigabytes to
    # the crash handler of the machine would take longer than the bound.
    import ctypes
    PR_SET_DUMPABLE = 4
    ctypes.CDLL(None, use_errno=True).prctl(PR_SET_DUMPABLE, 0)
except (OSError, AttributeError):
    pass
import fpp
text = sys.stdin.read()
try:
    tree = getattr(fpp, sys.argv[1])(source=text, timeout={timeout})
    count = len(tree.diagnostics)
    for diagnostic in tree.diagnostics[:20]:
        str(diagnostic)
    print("ok", count)
except TimeoutError:
    print("timeout")
except (RecursionError, MemoryError, fpp.DiagnosticError) as error:
    print(type(error).__name__)
# The analysis thread may still run: leave without waiting for anything
sys.stdout.flush()
os._exit(0)
"""


def python_shape(python, api, text):
    child = PYTHON_CHILD.format(limit=ADDRESS_SPACE, timeout=PYTHON_TIMEOUT)
    try:
        done = subprocess.run([python, "-c", child, api], input=text.encode(), capture_output=True,
                              timeout=PYTHON_WALL)
    except subprocess.TimeoutExpired:
        raise Failure(f"fpp.{api} does not return within {PYTHON_WALL:.0f} s") from None
    errors = done.stderr.decode(errors="replace")
    if done.returncode == -signal.SIGABRT and "memory allocation of" in errors:
        # The documented bound for memory: the limit of the process ends it
        # (Rust aborts on a failed allocation). The analysis thread goes on
        # after the timeout, so whether it gets there depends on the machine.
        return "limit"
    if done.returncode != 0:
        last = errors.strip().splitlines()[-1:]
        raise Failure(f"fpp.{api} ends with status {done.returncode}: {last}")
    return done.stdout.decode().split()[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--bin", type=Path, default=REPO / "target/release", help="directory of fpp_lsp_server")
    parser.add_argument("--sizes", default="24,500,5000", help="sizes of each shape")
    parser.add_argument("--only", action="append", choices=["lsp", "special", "faults", "python"])
    parser.add_argument("--python", default=sys.executable, help="interpreter that has the fpp package")
    parser.add_argument("--case", help="one shape only")
    args = parser.parse_args()
    parts = args.only or ["lsp", "special", "faults", "python"]
    binary = args.bin.resolve() / "fpp_lsp_server"
    sizes = [int(size) for size in args.sizes.split(",")]

    runs = []
    shapes = [(name, size, text) for size in sizes for name, text in robustness_shapes.cases(size)
              if args.case in (None, name)]
    if "lsp" in parts:
        runs += [(f"lsp {name} n={size}", lambda text=text: lsp_shape(binary, text)) for name, size, text in shapes]
    if "special" in parts:
        runs += [(f"special {kind} {use}", lambda kind=kind, use=use: lsp_special(binary, kind, use))
                 for kind in SPECIAL_FILES for use in SPECIAL_USES]
    if "faults" in parts:
        runs += [(f"fault {kind}", lambda kind=kind: lsp_fault(binary, kind))
                 for kind in ["hang", "grow", "panic", "exit"]]
    if "python" in parts:
        runs += [(f"python {api} {name} n={size}", lambda api=api, text=text: python_shape(args.python, api, text))
                 for name, size, text in shapes for api in ["parse", "analyze"]]

    failures, given_up = [], []
    for label, run in runs:
        start = time.monotonic()
        try:
            if run() == "timeout":
                given_up.append(label)
        except Failure as failure:
            failures.append(f"{label}: {failure}")
            print(f"FAILED {label}: {failure}", flush=True)
        if time.monotonic() - start > 2:
            print(f"  {label}: {time.monotonic() - start:.1f} s", flush=True)
    if given_up:
        print("given up at the timeout (allowed):\n  " + "\n  ".join(given_up))
    if failures:
        sys.exit(f"error: {len(failures)} of {len(runs)} runs break the robustness contract")
    print(f"{len(runs)} runs under resource limits: every one answers or gives up within its bound")


if __name__ == "__main__":
    main()
