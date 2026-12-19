#!/usr/bin/env python3
"""Hostile input under resource limits: the language server and the Python
bindings answer or give up within a bound, whatever the input costs, and the
soak itself fails when they do not.

usage: scripts/robustness-soak.py [--bin DIR] [--sizes N,N] [--sizes6 N,N] [--only PART]...
                                  [--python EXE] [--case NAME] [--edit-seconds S] [--seed N]
                                  [--plant FAULT | --self-test]

This enforces the contract of docs/lsp-robustness.md. Every process runs with
a limit on its address space (`ulimit -v`), and the server with small limits
on the time and the memory of its worker. While a server runs, the soak reads
the memory (RSS) of the supervisor and of its workers and counts the server
processes, every 50 ms (`ps`); a run fails if the supervisor or a worker is
above its bound, if more server processes run than a supervisor and a worker
(two workers while one is replaced), or if a process the server started is
left when it has stopped.

- lsp:      each shape of `robustness_shapes.py`, at each size, is opened in
            a server. A request on it is answered (a result or an error)
            within the bound; after the text is replaced by one line a
            request has a result within the bound; the server shuts down with
            status 0.
- special:  a FIFO, an endless file and a random device named by a watched
            file event, an opened and closed document, a request, an include,
            a location specifier and a document link. Same conditions.
- faults:   a worker that hangs, grows without bound, panics or exits is
            replaced, and the request that hit it gets an error.
- signals:  a supervisor ended by SIGTERM, SIGHUP, SIGINT or SIGKILL, with a
            worker that is idle, hangs or grows, leaves no process.
- edits:    random incremental edits and requests for `--edit-seconds`: each
            request is answered within the bound, and the supervisor holds no
            more memory at the end than in the middle.
- memory:   what the supervisor holds, attacked in each way it takes
            something in (seventh review, findings 2 and 4): very many
            small requests, a few huge ones, huge documents, and documents
            that are all metadata (a `languageId` or a URI of megabytes,
            thousands of long URIs), each with a client that reads and with
            one that does not. The supervisor stays below its bound, answers
            every request once when the client reads, and ends when asked.
- defaults: a server with the documented default limits (30 s, 5 s, 4 GiB):
            a hanging worker is given up after 30 s and not before, an edit
            ends it within 5 s, a growing one is stopped at 4 GiB.
- python:   each shape through `fpp.parse` and `fpp.analyze` with a timeout,
            in a process of its own, which then reads every attribute of the
            result and takes `repr` and `str` of each: it ends by itself with
            status 0, never on a signal, and leaves no thread behind.

`--plant FAULT` runs the soak on a server with a planted fault: `leak` (keeps
128 MiB per client message), `hang` (stops reading the client), `orphan`
(leaves a process behind), `panic` (dies), `duplicate` (an answer is written
twice), `drop` (an answer is not written), or `none` (the wrapper alone).
Every request is counted: it has one answer, and no answer is to a request
that was not made.
A run that does not end within `--run-minutes` is named, and the soak ends
with everything it started.

`--self-test` runs each and fails unless the soak fails on every fault for
the reason planted, and passes on `none`.
"""

import argparse
import collections
import json
import os
import queue
import random
import re
import resource
import signal
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from scratch import remove_tree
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
PYTHON_TIMEOUT, PYTHON_WALL = 5.0, 60.0
# The documented defaults: time limit, edit limit (seconds), memory (MiB)
DEFAULT_TIME, DEFAULT_EDIT, DEFAULT_MEMORY_MB = 30.0, 5.0, 4096

# The most memory (MiB) of the supervisor: its queues are 64 MiB each way
# and it keeps the open documents, which are small here. Three rules:
# - what its allocator counted at most (exact; the server says it under
#   `--fault-injection`) stays within SUPERVISOR_MB, on every platform;
# - its resident memory, as the soak sees it every 50 ms, stays within
#   SUPERVISOR_RESIDENT_MB: the same figure on Linux, and 460 MiB on macOS,
#   the macOS figure. That is the highest of 14 runs of this soak on the
#   macOS runner of CI (332 to 381 MiB, median 362, at 290 to 337 MiB
#   counted) and about 20% more: two of the 14 were within 4 MiB of 384.
#   On macOS the server turns off the system's cache of freed large
#   blocks; a macOS that no longer honours that is found by this bound and
#   by the next rule, and by nothing in the server
#   (docs/lsp-robustness.md);
# - its resident memory does not grow with the traffic: after ten times the
#   messages (PLATEAU_TIMES) it is within PLATEAU_MB of what it is after
#   one time, at the end and at its highest (the shapes of PLATEAU).
SUPERVISOR_MB = 384
SUPERVISOR_RESIDENT_MB = 460 if sys.platform == "darwin" else SUPERVISOR_MB
PLATEAU = ["few-huge", "huge-documents", "language", "uri"]
PLATEAU_TIMES, PLATEAU_MB = 10, 64
# How far above its limit a worker may be seen. Linux refuses the worker
# address space beyond the limit plus 3 GiB that it reserves and does not
# use; elsewhere the supervisor looks every 50 ms (every 5 ms above half of
# the limit) and the
# worker gets as far as it can allocate meanwhile.
WORKER_OVER_MB = 1024 if sys.platform.startswith("linux") else 3072
# How much the supervisor may grow in the second half of the random edits
EDIT_GROWTH_MB = 24
# How often the processes are looked at, in seconds
WATCH = 0.05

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
    # The server is not started to ignore a signal, though the soak may be
    # (`nohup`, a job in the background): macOS drops an ignored signal
    for inherited in (signal.SIGHUP, signal.SIGINT):
        signal.signal(inherited, signal.SIG_DFL)


def processes():
    """`{pid: (parent, rss in MiB, command)}` of every process"""
    listed = subprocess.run(["ps", "-axo", "pid=,ppid=,rss=,comm="], capture_output=True, text=True).stdout
    table = {}
    for line in listed.splitlines():
        fields = line.split(None, 3)
        if len(fields) == 4 and fields[0].isdigit():
            table[int(fields[0])] = (int(fields[1]), int(fields[2]) / 1024, fields[3])
    return table


class Watch:
    """Looks at a server and at what it starts, until told to stop.

    `supervisor_mb` and `worker_mb` are the most memory seen, `started` every
    process seen below the server, `broken` the first bound that did not hold.
    """

    def __init__(self, root, memory_mb):
        self.root, self.worker_bound = root, memory_mb + WORKER_OVER_MB
        self.supervisor_bound = SUPERVISOR_RESIDENT_MB
        self.supervisor_mb = self.worker_mb = 0.0
        self.started, self.samples, self.broken = set(), [], None
        self.crowded = 0
        self.dissected = False
        self.done, self.looking = threading.Event(), threading.Lock()
        self.thread = threading.Thread(target=self._run, daemon=True)
        self.thread.start()

    def _below(self, table):
        below, grown = {self.root}, True
        while grown:
            more = {pid for pid, (parent, _, _) in table.items() if parent in below} - below
            below |= more
            grown = bool(more)
        return below - {self.root}

    def _run(self):
        while not self.done.wait(WATCH):
            self.look()

    def look(self):
        """One look at the server. The soak takes one itself before it lets
        a server stop: a run may be over before the thread has looked."""
        with self.looking:
            table = processes()
            if self.root not in table:
                return
            below = self._below(table)
            self.started |= below
            supervisor = table[self.root][1]
            self.supervisor_mb = max(self.supervisor_mb, supervisor)
            self.samples.append(supervisor)
            servers = [pid for pid in below if "fpp_lsp_server" in table[pid][2]]
            for pid in servers:
                self.worker_mb = max(self.worker_mb, table[pid][1])
            # One worker, and for a moment the one that replaces it
            # (below the wrapper of a planted fault, the supervisor as well)
            workers = len(servers) - (1 if PLANT else 0)
            self.crowded = self.crowded + 1 if workers > 1 else 0
            if supervisor > SUPERVISOR_MB and ANATOMIES and not self.dissected:
                # Once per server, while it is that large (macOS only)
                self.dissected = True
                said = anatomy(self.root)
                if said:
                    ANATOMIES.pop()
                    print(f"  supervisor {self.root} at {supervisor:.0f} MiB resident:\n{said}", flush=True)
            if supervisor > self.supervisor_bound:
                self._break(f"the supervisor holds {supervisor:.0f} MiB, above {self.supervisor_bound} MiB")
            elif self.worker_mb > self.worker_bound:
                self._break(f"a worker holds {self.worker_mb:.0f} MiB, above {self.worker_bound} MiB")
            elif workers > 2 or self.crowded > 40:
                self._break(f"{workers} worker processes at once")

    def _break(self, what):
        self.broken = self.broken or what

    def stop(self):
        """Ends the watch; the bounds held, and nothing the server started
        is left one second after it stopped."""
        self.done.set()
        self.thread.join()
        if self.broken:
            raise Failure(self.broken)
        deadline = time.monotonic() + 1.0
        while True:
            left = sorted(self.started & set(processes()))
            if not left:
                return
            if time.monotonic() > deadline:
                for pid in left:
                    try:
                        os.kill(pid, signal.SIGKILL)
                    except OSError:
                        pass
                raise Failure(f"processes {left} are left after the server stopped")
            time.sleep(0.05)


class Server:
    """A language server on a workspace, with the limits of the soak."""

    def __init__(self, binary, root, *flags, limits=(TIME_MS, EDIT_MS, MEMORY_MB), plant=None):
        env = dict(os.environ) | MORE_ENVIRONMENT
        for name, value in zip(("TIME_LIMIT_MS", "EDIT_LIMIT_MS", "MEMORY_LIMIT_MB"), limits or ()):
            env["FPP_LSP_" + name] = str(value)
        if not limits:
            for name in [name for name in env if name.startswith("FPP_LSP_")]:
                del env[name]
        command = [str(binary), "--stdio", *flags]
        if plant:
            command = [sys.executable, __file__, "--planted", plant, *command]
        # What the server says on its standard error
        self.errors = tempfile.TemporaryFile()
        self.process = subprocess.Popen(
            command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=(None if os.environ.get("SOAK_STDERR") else self.errors), env=env, preexec_fn=limit_address_space)
        self.watch = Watch(self.process.pid, limits[2] if limits else DEFAULT_MEMORY_MB)
        self.responses = queue.Queue()
        self.next_id = 0
        # How often each request was answered, and the first answer that
        # is one too many or to a request that was not made
        self.answers, self.misanswered = collections.Counter(), None
        # Cleared while the client does not read what the server writes
        self.writing = threading.Lock()
        self.reading = threading.Event()
        self.reading.set()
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
            with self.writing:
                self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
                self.process.stdin.flush()
        except (OSError, ValueError):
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
            self.reading.wait()
            message = json.loads(out.read(length))
            if "method" not in message:
                request = message.get("id")
                self.answers[json.dumps(request)] += 1
                if not isinstance(request, int) or isinstance(request, bool) or not 1 <= request <= self.next_id:
                    self.misanswered = self.misanswered or f"an answer to {request!r}, which is no request made"
                elif self.answers[json.dumps(request)] > 1:
                    self.misanswered = self.misanswered or f"the request {request} is answered twice"
                self.responses.put(message)
            elif "id" in message:
                try:
                    self._send({"id": message["id"], "result": None})
                except Failure:
                    return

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
                response = self.responses.get(timeout=min(0.2, max(0.0, deadline - time.monotonic())))
            except queue.Empty:
                if self.process.poll() is not None and self.responses.empty():
                    raise Failure(f"the server is gone, with status {self.process.returncode}") from None
                if time.monotonic() >= deadline:
                    raise Failure(f"no answer to {method} within {within:.0f} s") from None
                continue
            if response.get("id") == self.next_id:
                return response

    def counted(self, every):
        """No request is answered twice and no answer is to a request that
        was not made; with `every`, each request has its answer."""
        if self.misanswered:
            raise Failure(self.misanswered)
        missing = [request for request in range(1, self.next_id + 1) if not self.answers[str(request)]]
        if every and missing:
            raise Failure(f"the requests {missing[:8]} of {self.next_id} have no answer")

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

    def counted_memory(self):
        """What a server with `--fault-injection` says its allocator counted
        at most: resident memory above the bound is then told apart from
        memory that the supervisor holds."""
        self.errors.seek(0)
        said = re.findall(rb"counted at most \d+ MiB", self.errors.read())
        return f" (its allocator {said[-1].decode()})" if said else ""

    def counted_mb(self):
        """The most its allocator counted (MiB), if the server said it"""
        self.errors.seek(0)
        said = re.findall(rb"counted at most (\d+) MiB", self.errors.read())
        return int(said[-1]) if said else None


# The fault planted in every server of this run (`--plant`), and the most
# memory seen over all servers
PLANT = None
SEEN = {"supervisor": 0.0, "worker": 0.0, "counted": 0}


def with_server(binary, flags, body, limits=(TIME_MS, EDIT_MS, MEMORY_MB), stop=True, supervisor_mb=None,
                resident_mb=None):
    """Runs `body(server)` on a server in a scratch workspace, then stops it
    (`stop=False`: the body has ended it) and checks what the watch saw."""
    root = Path(tempfile.mkdtemp(prefix="fpp-soak-")).resolve()
    (root / ".fpp-lsp").write_text("scanWorkspace: true\n")
    server = None
    try:
        prepare, run = body
        prepare(root)
        server = Server(binary, root, *flags, limits=limits, plant=PLANT)
        counted_bound = supervisor_mb or SUPERVISOR_MB
        server.watch.supervisor_bound = resident_mb or max(counted_bound, SUPERVISOR_RESIDENT_MB)
        try:
            run(server)
            server.watch.look()
            if stop:
                server.stop()
            server.counted(every=stop)
        except Failure:
            # A bound that did not hold says more than what followed from it
            if server.watch.broken:
                raise Failure(server.watch.broken) from None
            if server.misanswered:
                raise Failure(server.misanswered) from None
            raise
        try:
            server.watch.stop()
        except Failure as failure:
            server.kill()
            raise Failure(f"{failure}{server.counted_memory()}") from None
        counted = server.counted_mb()
        if counted is not None:
            if counted_bound == SUPERVISOR_MB:
                SEEN["counted"] = max(SEEN["counted"], counted)
            if counted > counted_bound:
                raise Failure(f"the allocator of the supervisor counted {counted} MiB, above {counted_bound} MiB")
    finally:
        if server:
            server.kill()
            server.watch.done.set()
            SEEN["supervisor"] = max(SEEN["supervisor"], server.watch.supervisor_mb)
            SEEN["worker"] = max(SEEN["worker"], server.watch.worker_mb)
        remove_tree(root, ignore_errors=True)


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


# What the supervisor may hold (RSS, MiB) when the client does not read: it
# ends the session at 1 GiB of allocations (`MOST` in `supervisor.rs`)
STALLED_MB = 1024 + 128

# How each attack on the memory of the supervisor is made: the messages of
# one round, and how many rounds
def memory_attacks(server):
    hover = server.hover("a.fpp")
    huge = "x" * (24 << 20)

    def opened(k, uri=None, language="fpp", text=""):
        document = {"uri": uri or server.uri(f"d{k}.fpp"), "languageId": language, "version": 1, "text": text}
        return {"method": "textDocument/didOpen", "params": {"textDocument": document}}

    return {
        "many-small": (200000, lambda k: {"id": True, "method": "textDocument/hover", "params": hover}),
        "few-huge": (24, lambda k: {"id": True, "method": "textDocument/hover", "params": {**hover, "pad": huge}}),
        "huge-documents": (24, lambda k: opened(k, text="constant a = 1 #" + huge + "\n")),
        "language": (40, lambda k: opened(k, language=huge)),
        "uri": (40, lambda k: opened(k, uri="file:///" + huge + str(k))),
        "long-uris": (30000, lambda k: opened(k, uri=server.uri("d" * 4000 + f"/{k}.fpp"))),
    }


# What the next servers get in their environment, and the resident memory
# that ends a measurement whatever it is for
MORE_ENVIRONMENT = {}
MOST_MB = 8192

# How many servers the soak still dissects (each takes some seconds)
ANATOMIES = [None] * 8


def anatomy(process):
    """What the system says the memory of `process` is made of (macOS; the
    tools ship with it), to be read beside what its allocator counted"""
    if sys.platform != "darwin":
        return ""
    said = []
    for tool in (["vmmap", "-summary"], ["footprint"], ["heap", "-s"]):
        try:
            done = subprocess.run([*tool, str(process)], capture_output=True, text=True, timeout=120)
            lines = (done.stdout + done.stderr).splitlines()
        except (OSError, subprocess.TimeoutExpired) as error:
            lines = [str(error)]
        said += [f"    {tool[0]}| {line}" for line in lines[:120]]
    return "\n".join(said)


def lsp_memory(binary, attack, reads, times=1, seen=None, resident_mb=None):
    """One attack on what the supervisor holds; `reads` is whether the
    client takes what the server writes meanwhile. `times` multiplies the
    messages; `seen` is given the resident memory at the end and at most,
    and `resident_mb` is another bound on it than that of the soak."""
    def run(server):
        server.open("a.fpp", ONE_LINE)
        server.result("textDocument/hover", server.hover("a.fpp"), AFTER_EDIT)
        rounds, message = memory_attacks(server)[attack]
        rounds *= times
        first = server.next_id + 1
        if not reads:
            server.reading.clear()
        for k in range(rounds):
            made = message(k)
            if made.get("id"):
                server.next_id += 1
                made["id"] = server.next_id
            try:
                server._send(made)
            except Failure:
                if reads:
                    raise
                # It ended the session of a client that does not read
                break
        if not reads:
            # It ends by itself, or when it is asked to: never later
            time.sleep(2.0)
            server.watch.look()
            server.reading.set()
            server.process.stdin.close()
            try:
                server.process.wait(AFTER_EDIT + EDIT_MS / 1000)
            except subprocess.TimeoutExpired:
                raise Failure("the server does not end with the input of a client that did not read") from None
            return
        deadline = time.monotonic() + ANSWER + rounds / 2000
        while any(not server.answers[str(request)] for request in range(first, server.next_id + 1)):
            if time.monotonic() > deadline:
                break
            if server.process.poll() is not None:
                raise Failure(f"the server is gone, with status {server.process.returncode}")
            time.sleep(0.05)
        # It answers within its bound: with the hover, or, for a worker
        # that is given up over thousands of documents, with that
        server.open("probe.fpp", "constant probe = 1\n")
        response = server.answer("textDocument/hover", server.hover("probe.fpp"), AFTER_EDIT)
        if "probe" not in str(response.get("result")) and "time limit" not in str(response.get("error")):
            raise Failure(f"no hover on a new document: {response}")

    def check(server):
        run(server)
        server.watch.look()
        if seen is not None and server.watch.samples:
            seen["end"], seen["most"] = server.watch.samples[-1], server.watch.supervisor_mb

    bound = SUPERVISOR_MB if reads else STALLED_MB
    with_server(binary, ("--fault-injection",), (lambda root: None, check), stop=reads, supervisor_mb=bound,
                resident_mb=resident_mb)


def lsp_plateau(binary, attack):
    """The resident memory of the supervisor does not grow with the traffic,
    and stays below its ceiling"""
    once, often = {}, {}
    # The same messages in as many sessions as the long one has times: the
    # highest figure is one of readings every 50 ms, and a session of ten
    # times the messages is read ten times as often. Against one short
    # session it was seen 67 MiB higher once in six runs on macOS (34 MiB
    # where the other runs read 58 to 90), with nothing that grew. Both
    # figures of the short sessions are their highest.
    for _ in range(PLATEAU_TIMES):
        session = {}
        lsp_memory(binary, attack, True, 1, session, resident_mb=MOST_MB)
        for when in ("end", "most"):
            once[when] = max(once.get(when, 0), session[when])
    # Measured to the end, so that a failure says both figures
    lsp_memory(binary, attack, True, PLATEAU_TIMES, often, resident_mb=MOST_MB)
    print(f"  plateau {attack}: resident {once['end']:.0f} MiB at the end and {once['most']:.0f} at most after "
          f"{PLATEAU_TIMES} sessions of 1x, {often['end']:.0f} and {often['most']:.0f} after {PLATEAU_TIMES}x",
          flush=True)
    for when in ("end", "most"):
        if often[when] > once[when] + PLATEAU_MB:
            raise Failure(f"the resident memory of the supervisor grows with the traffic: {once[when]:.0f} MiB "
                          f"after 1x, {often[when]:.0f} MiB after {PLATEAU_TIMES}x ({when})")
    if often["most"] > SUPERVISOR_RESIDENT_MB:
        raise Failure(f"the supervisor holds {often['most']:.0f} MiB after {PLATEAU_TIMES}x, above "
                      f"{SUPERVISOR_RESIDENT_MB} MiB")


def lsp_signal(binary, name, state):
    """The supervisor is ended by a signal; the watch finds what is left."""
    def run(server):
        server.open("a.fpp", ONE_LINE)
        server.result("textDocument/hover", server.hover("a.fpp"), ANSWER)
        if state != "idle":
            server.next_id += 1
            server._send({"id": server.next_id, "method": "$/fpp/fault", "params": {"kind": state}})
        time.sleep(0.3)
        # The watch must know the worker before the supervisor is gone, or
        # it could not tell that one is left. Its looks are as slow as `ps`
        # (hundreds of milliseconds on a loaded runner), so the first may
        # not be over by now, and one may fall between a worker that grew
        # to its limit and the next: look until one is seen
        deadline = time.monotonic() + ANSWER
        while not server.watch.started:
            if time.monotonic() > deadline:
                raise Failure("no worker was seen")
            server.watch.look()
        server.process.send_signal(getattr(signal, name))
        try:
            server.process.wait(SLACK)
        except subprocess.TimeoutExpired:
            raise Failure(f"the server does not end on {name}") from None
    with_server(binary, ("--fault-injection",), (lambda root: None, run), stop=False)


EDIT_WORDS = ["constant x = 1\n", "module M {\n", "}\n", "\u00e9", "\U0001F600", " ", "\n", "struct S { a: U32 }\n",
              "state machine M { initial enter S\n state S }\n", "[", "]", "{", "(", "\"", "@ note\n", "1 + ", "\r\n"]


def utf16_position(text, offset):
    """The LSP position (line, UTF-16 units) of `offset` in `text`"""
    line = text.count("\n", 0, offset)
    start = text.rfind("\n", 0, offset) + 1
    return {"line": line, "character": len(text[start:offset].encode("utf-16-le")) // 2}


def lsp_edits(binary, seconds, seed):
    """Random incremental edits below a first line that stays, with requests
    in between, for `seconds`."""
    rng = random.Random(seed)
    first = "constant probe = 1\n"
    text = first + "".join(text for _, text in robustness_shapes.cases(40))

    def run(server):
        nonlocal text
        server.open("a.fpp", text)
        version, requests, end = 1, 0, time.monotonic() + seconds
        while time.monotonic() < end:
            changes = []
            for _ in range(rng.choice([1, 1, 1, 5, 50])):
                start = rng.randint(len(first), len(text))
                stop = min(len(text), start + rng.choice([0, 0, 1, 5, 200]))
                # A range never splits "\r\n": positions are by line
                if text[start - 1:start + 1] == "\r\n" or text[stop - 1:stop + 1] == "\r\n":
                    continue
                new = "".join(rng.choice(EDIT_WORDS) for _ in range(rng.randint(0, 4)))
                if len(text) > 400_000:
                    new = ""
                changes.append({"range": {"start": utf16_position(text, start), "end": utf16_position(text, stop)},
                                "text": new})
                text = text[:start] + new + text[stop:]
            version += 1
            server.notify("textDocument/didChange", {"textDocument": {"uri": server.uri("a.fpp"), "version": version},
                                                     "contentChanges": changes})
            if rng.random() < 0.3:
                method = rng.choice(["textDocument/hover", "textDocument/documentSymbol",
                                     "textDocument/semanticTokens/full", "textDocument/foldingRange"])
                params = server.hover("a.fpp") if method.endswith("hover") else {"textDocument": {"uri": server.uri("a.fpp")}}
                server.answer(method, params, AFTER_EDIT)
                requests += 1
        # The server has the text the soak has: the first line is as written
        server.replace("a.fpp", first + "constant last = probe\n", version + 1)
        hover = server.result("textDocument/hover", server.hover("a.fpp"), AFTER_EDIT)
        if "probe" not in str(hover):
            raise Failure(f"no hover after {version} edits: {hover}")
        samples = server.watch.samples
        middle, last = max(samples[len(samples) // 3:len(samples) // 2], default=0), max(samples[-20:], default=0)
        print(f"  edits: {version} changes, {requests} requests, supervisor {middle:.0f} MiB in the middle, "
              f"{last:.0f} MiB at the end", flush=True)
        if last > middle + EDIT_GROWTH_MB:
            raise Failure(f"the supervisor grows: {middle:.0f} MiB in the middle, {last:.0f} MiB at the end")
    with_server(binary, (), (lambda root: None, run))


def lsp_defaults(binary):
    """The documented default limits, on a server that is given none."""
    def fault(server, kind):
        server.next_id += 1
        server._send({"id": server.next_id, "method": "$/fpp/fault", "params": {"kind": kind}})
        return server.next_id, time.monotonic()

    # What the supervisor read when it stopped a worker for its memory
    stopped_at = []
    # The allocator of the worker refused an allocation at the limit: the
    # resident memory the supervisor last read, if the system tells it
    refused_at = []

    def error_of(server, request, within):
        deadline = time.monotonic() + within
        while True:
            try:
                response = server.responses.get(timeout=max(0.0, deadline - time.monotonic()))
            except queue.Empty:
                raise Failure(f"no answer within {within:.0f} s") from None
            if response.get("id") == request:
                if "error" not in response:
                    raise Failure(f"the fault has no error: {response}")
                held = re.search(r"it held (\d+) MiB", response["error"].get("message", ""))
                if held:
                    stopped_at.append(int(held.group(1)))
                refused = re.search(r"it reached the memory limit of \d+ MiB(?: \(resident memory last read: (\d+) MiB\))?",
                                    response["error"].get("message", ""))
                if refused:
                    refused_at.append(refused.group(1))
                return time.monotonic()

    def run(server):
        server.open("a.fpp", ONE_LINE)
        request, start = fault(server, "hang")
        took = error_of(server, request, DEFAULT_TIME + SLACK) - start
        if took < DEFAULT_TIME - 1:
            raise Failure(f"a hanging worker is given up after {took:.1f} s, before the default {DEFAULT_TIME:.0f} s")
        server.alive(DEFAULT_TIME)
        request, _ = fault(server, "hang")
        time.sleep(1.0)
        start = time.monotonic()
        server.replace("a.fpp", ONE_LINE + ONE_LINE.replace("a", "b"))
        took = error_of(server, request, DEFAULT_EDIT + SLACK) - start
        if took < DEFAULT_EDIT - 1:
            raise Failure(f"an edit ends the worker after {took:.1f} s, before the default {DEFAULT_EDIT:.0f} s")
        server.alive(DEFAULT_TIME)
        request, _ = fault(server, "grow")
        error_of(server, request, DEFAULT_TIME + SLACK)
        seen = server.watch.worker_mb
        # Where the system holds the worker (Linux) it may end before the
        # supervisor reads it over the limit: then there is no reading
        for read in stopped_at:
            print(f"  defaults: the supervisor stopped the growing worker at {read} MiB, "
                  f"{read - DEFAULT_MEMORY_MB} MiB over the limit of {DEFAULT_MEMORY_MB} MiB", flush=True)
            if read > DEFAULT_MEMORY_MB + WORKER_OVER_MB:
                raise Failure(f"a growing worker is stopped at {read} MiB, limit {DEFAULT_MEMORY_MB} MiB")
        for resident in refused_at:
            print(f"  defaults: the allocator of the growing worker refused an allocation at the limit of "
                  f"{DEFAULT_MEMORY_MB} MiB; resident memory last read by the supervisor: {resident} MiB", flush=True)
        print(f"  defaults: the growing worker was seen at {seen:.0f} MiB, limit {DEFAULT_MEMORY_MB} MiB", flush=True)
        # macOS: the memory limit is what stops the worker, though what it
        # fills compresses well and its resident memory stays low
        if not stopped_at and not refused_at:
            raise Failure(f"a growing worker is not stopped by the memory limit (resident memory seen: {seen:.0f} MiB)")
        if seen < DEFAULT_MEMORY_MB / 2 and not stopped_at and not refused_at:
            raise Failure(f"a growing worker is stopped at {seen:.0f} MiB, far below the default {DEFAULT_MEMORY_MB} MiB")
        server.alive(DEFAULT_TIME)
    with_server(binary, ("--fault-injection",), (lambda root: None, run), limits=None)


PYTHON_CHILD = """
import os, resource, sys, threading, time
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

BOUND = 4096 + 256
# The time for the calls of `pairs`: they are bounded in memory, their time
# is what the analysis takes on up to 65,536 parts
PAIRS = 10


def walk(value, depth, room, seen):
    # Every attribute of the result, six levels down, and its texts
    if room[0] <= 0 or depth > 6:
        return
    room[0] -= 1
    if isinstance(value, (str, int, float, bool, bytes, type(None))):
        return
    for text in (repr(value), str(value)):
        if isinstance(value, (list, tuple, dict, set, frozenset)):
            break
        if len(text) > BOUND and not type(value).__name__.startswith("Diagnostic"):
            sys.exit("%s: a text of %d characters" % (type(value).__name__, len(text)))
    try:
        hash(value)
    except TypeError:
        pass
    if id(value) in seen:
        return
    seen.add(id(value))
    if isinstance(value, dict):
        for key, item in list(value.items())[:20]:
            walk(key, depth + 1, room, seen)
            walk(item, depth + 1, room, seen)
        return
    if isinstance(value, (list, tuple, set, frozenset)):
        for item in list(value)[:20]:
            walk(item, depth + 1, room, seen)
        return
    for name in dir(value):
        if name.startswith("__"):
            continue
        try:
            item = getattr(value, name)
            if callable(item):
                item = item()
        except (AttributeError, ValueError, TypeError, RuntimeError, fpp.DiagnosticError):
            continue
        walk(item, depth + 1, room, seen)


def pairs(tree):
    # The methods of a type or value that take another one, on some of the
    # types and values of the model in every combination
    analysis = getattr(tree, "analysis", None)
    if analysis is None:
        return
    some = []
    for found in (analysis.type_map, analysis.value_map):
        found = list(found.values())
        some += found[:6] + found[-6:]
    for item in [item for item in some if isinstance(item, fpp.Value)]:
        try:
            some.append(item.type)
        except ValueError:
            pass
    end = time.monotonic() + PAIRS
    for this in some:
        for name in dir(this):
            method = None if name.startswith("__") else getattr(type(this), name, None)
            if not callable(method):
                continue
            for other in some:
                if time.monotonic() > end:
                    return
                try:
                    item = method(this, other)
                    repr(item), str(item)
                except (AttributeError, ValueError, TypeError, RuntimeError, fpp.DiagnosticError):
                    pass


text = sys.stdin.read()
try:
    tree = getattr(fpp, sys.argv[1])(source=text, timeout={timeout})
    count = len(tree.diagnostics)
    walk(tree, 0, [20000], set())
    pairs(tree)
    print("ok", count)
except TimeoutError:
    print("timeout")
except (RecursionError, MemoryError, fpp.DiagnosticError) as error:
    print(type(error).__name__)

def threads():
    if os.path.isdir("/proc/self/task"):
        return len(os.listdir("/proc/self/task"))
    return threading.active_count()


# The compiler thread was joined; the system may list it a moment longer
for _ in range(100):
    if threads() == 1:
        break
    time.sleep(0.01)
else:
    sys.exit("a thread is left behind")
"""


def python_shape(python, api, text):
    child = PYTHON_CHILD.format(limit=ADDRESS_SPACE, timeout=PYTHON_TIMEOUT)
    try:
        done = subprocess.run([python, "-c", child, api], input=text.encode(), capture_output=True,
                              timeout=PYTHON_WALL)
    except subprocess.TimeoutExpired:
        raise Failure(f"fpp.{api} and the walk of its result do not end within {PYTHON_WALL:.0f} s") from None
    errors = done.stderr.decode(errors="replace")
    if done.returncode != 0:
        last = errors.strip().splitlines()[-1:]
        raise Failure(f"fpp.{api} ends with status {done.returncode}: {last}")
    return done.stdout.decode().split()[0]


def planted(fault, command):
    """A server with a fault: stands between the client and `command`."""
    server = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    kept, messages = [], [0]
    if fault == "orphan":
        subprocess.Popen(["sleep", "600"], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL)

    def forward(source, sink, count):
        while True:
            data = source.read1(1 << 16)
            if not data:
                break
            if count:
                messages[0] += data.count(b"Content-Length")
                if fault == "leak":
                    kept.extend(bytearray(os.urandom(1 << 20) * 128) for _ in range(data.count(b"Content-Length")))
                if fault == "hang" and messages[0] > 3:
                    time.sleep(3600)
                if fault == "panic" and messages[0] > 3:
                    server.kill()
                    os._exit(101)
            sink.write(data)
            sink.flush()
        sink.close()

    def answers(source, sink):
        """Forwards frame by frame: the third answer is written twice
        (`duplicate`) or not at all (`drop`)."""
        seen = 0
        while True:
            head = b""
            while not head.endswith(b"\r\n\r\n"):
                byte = source.read(1)
                if not byte:
                    sink.close()
                    return
                head += byte
            length = next(int(line.split(b":")[1]) for line in head.split(b"\r\n")
                          if line.lower().startswith(b"content-length"))
            body = source.read(length)
            message = json.loads(body)
            seen += "method" not in message
            times = 1
            if "method" not in message and seen == 3:
                times = {"duplicate": 2, "drop": 0}[fault]
            sink.write((head + body) * times)
            sink.flush()

    threading.Thread(target=forward, args=(sys.stdin.buffer, server.stdin, True), daemon=True).start()
    if fault in ("duplicate", "drop"):
        answers(server.stdout, sys.stdout.buffer)
    else:
        forward(server.stdout, sys.stdout.buffer, False)
    # Not `sys.exit`: the thread that reads the client holds its lock
    os._exit(server.wait())


# What the soak says when it finds each planted fault
PLANTED = {
    "leak": "the supervisor holds",
    "hang": "no answer",
    "orphan": "are left after the server stopped",
    "panic": "the server is gone",
    "duplicate": "is answered twice",
    "drop": "no answer",
}


def self_test(arguments):
    """The soak fails on each planted fault, for the reason planted, and
    passes on a server that is only wrapped."""
    base = [sys.executable, __file__, *arguments, "--only", "lsp", "--sizes", "24", "--sizes6", "", "--case", "add_chain"]
    wrong = []
    for fault in ["none", *PLANTED]:
        done = subprocess.run([*base, "--plant", fault], capture_output=True, text=True)
        found = done.returncode != 0 and PLANTED.get(fault, "") in done.stdout
        if (fault == "none") != (done.returncode == 0) or (fault != "none" and not found):
            wrong.append(fault)
        print(f"planted {fault}: the soak {'fails' if done.returncode else 'passes'}"
              f"{'' if fault == 'none' or found else ', not for the reason planted'}", flush=True)
        if fault in wrong:
            print(done.stdout + done.stderr)
    if wrong:
        sys.exit(f"error: the soak does not tell these planted faults: {wrong}")
    print("the soak fails on every planted fault and passes without one")


PARTS = ["lsp", "special", "faults", "signals", "edits", "memory", "defaults", "python"]
MEMORY_ATTACKS = ["many-small", "few-huge", "huge-documents", "language", "uri", "long-uris"]


def main():
    if sys.argv[1:2] == ["--planted"]:
        planted(sys.argv[2], sys.argv[3:])
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--bin", type=Path, default=REPO / "target/release", help="directory of fpp_lsp_server")
    parser.add_argument("--sizes", default="24,500,5000", help="sizes of each shape of the fifth review")
    parser.add_argument("--sizes6", default="30,400", help="sizes of each shape of the sixth review")
    parser.add_argument("--only", action="append", choices=PARTS)
    parser.add_argument("--python", default=sys.executable, help="interpreter that has the fpp package")
    parser.add_argument("--case", help="one shape only")
    parser.add_argument("--edit-seconds", type=float, default=60.0, help="how long the random edits go on")
    parser.add_argument("--seed", type=int, default=int(time.time()), help="seed of the random edits")
    parser.add_argument("--run-minutes", type=float, default=10.0, help="the most one run may take")
    parser.add_argument("--plant", choices=["none", *PLANTED], help="run on a server with this fault")
    parser.add_argument("--self-test", action="store_true", help="the soak fails on every planted fault")
    args = parser.parse_args()
    if args.self_test:
        return self_test(["--bin", str(args.bin)])
    global PLANT
    PLANT = args.plant
    parts = args.only or PARTS
    binary = args.bin.resolve() / "fpp_lsp_server"

    def sizes(text):
        return [int(size) for size in text.split(",") if size]

    runs = []
    shapes = [(name, size, text) for size in sizes(args.sizes) for name, text in robustness_shapes.cases(size)]
    shapes += [(name, size, text) for size in sizes(args.sizes6) for name, text in robustness_shapes.cases6(size)]
    shapes = [shape for shape in shapes if args.case in (None, shape[0])]
    if "lsp" in parts:
        runs += [(f"lsp {name} n={size}", lambda text=text: lsp_shape(binary, text)) for name, size, text in shapes]
    if "special" in parts:
        runs += [(f"special {kind} {use}", lambda kind=kind, use=use: lsp_special(binary, kind, use))
                 for kind in SPECIAL_FILES for use in SPECIAL_USES]
    if "faults" in parts:
        runs += [(f"fault {kind}", lambda kind=kind: lsp_fault(binary, kind))
                 for kind in ["hang", "grow", "panic", "exit"]]
    if "signals" in parts:
        runs += [(f"signal {name} {state}", lambda name=name, state=state: lsp_signal(binary, name, state))
                 for name in ["SIGTERM", "SIGHUP", "SIGINT", "SIGKILL"] for state in ["idle", "hang", "grow"]]
    if "edits" in parts:
        runs += [(f"edits seed={args.seed}", lambda: lsp_edits(binary, args.edit_seconds, args.seed))]
    if "memory" in parts:
        runs += [(f"memory {attack} {'read' if reads else 'not read'}",
                  lambda attack=attack, reads=reads: lsp_memory(binary, attack, reads))
                 for attack in MEMORY_ATTACKS for reads in [True, False]]
        runs += [(f"plateau {attack}", lambda attack=attack: lsp_plateau(binary, attack)) for attack in PLATEAU]
    if "defaults" in parts:
        runs += [("default limits", lambda: lsp_defaults(binary))]
    if "python" in parts:
        runs += [(f"python {api} {name} n={size}", lambda api=api, text=text: python_shape(args.python, api, text))
                 for name, size, text in shapes for api in ["parse", "analyze"]]

    failures, given_up = [], []
    # The soak and all it started are one process group, ended together
    os.setpgid(0, 0)

    def give_up(label):
        print(f"error: the run {label!r} did not end within {args.run_minutes} minutes", flush=True)
        os.killpg(0, signal.SIGKILL)

    for label, run in runs:
        start = time.monotonic()
        watchdog = threading.Timer(args.run_minutes * 60, give_up, [label])
        watchdog.daemon = True
        watchdog.start()
        try:
            if run() == "timeout":
                given_up.append(label)
        except Failure as failure:
            failures.append(f"{label}: {failure}")
            print(f"FAILED {label}: {failure}", flush=True)
        finally:
            watchdog.cancel()
        if time.monotonic() - start > 2:
            print(f"  {label}: {time.monotonic() - start:.1f} s", flush=True)
    if given_up:
        print("given up at the timeout (allowed):\n  " + "\n  ".join(given_up))
    print(f"most memory seen: supervisor {SEEN['supervisor']:.0f} MiB resident (bound {SUPERVISOR_RESIDENT_MB}) and "
          f"{SEEN['counted']} MiB counted by its allocator where it reads its client (bound {SUPERVISOR_MB}), "
          f"worker {SEEN['worker']:.0f} MiB (limit {MEMORY_MB}, or {DEFAULT_MEMORY_MB} with the defaults)")
    if failures:
        sys.exit(f"error: {len(failures)} of {len(runs)} runs break the robustness contract")
    print(f"{len(runs)} runs under resource limits: every one answers or gives up within its bound")


if __name__ == "__main__":
    main()
