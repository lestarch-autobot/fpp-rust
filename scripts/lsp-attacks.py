#!/usr/bin/env python3
"""Attacks on the supervisor of the language server that the soak does not make.

usage: scripts/lsp-attacks.py [--bin DIR] [--restarts N] [--only NAME]

The "Not done" list of the seventh external review of unit F
(docs/lsp-robustness.md, "Attacks"). Each prints what it measured and fails
on a server that ends, does not answer, or grows:

  restarts   N workers ended by a fault, one after the other: the open file
             descriptors, threads and resident memory of the supervisor
             after the first 50 and after the last must be the same
  missing    the program of the server is removed while it runs and the
             worker ended: every request is answered (with an error), the
             supervisor stays, and `exit` ends it
  rlimit     the server is started under an address-space limit below what
             a worker reserves: it answers or refuses, and ends on `exit`
  starved    as many busy processes as four times the processors, the
             server at the lowest priority: a hover is answered
"""

import argparse
import lsp_answers
import json
import os
import resource
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import queue

ONE = "constant a = 1\n"


class Server:
    def __init__(self, binary, flags=(), env=None, preexec=None, nice=False):
        variables = dict(os.environ, FPP_LSP_TIME_LIMIT_MS="20000", FPP_LSP_MEMORY_LIMIT_MB="512", **(env or {}))
        command = [binary, "--stdio", *flags]
        if nice:
            command = ["nice", "-n", "19", *command]
        self.process = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=None if os.environ.get("FPP_ATTACKS_STDERR") else subprocess.DEVNULL, env=variables, preexec_fn=preexec)
        self.responses = queue.Queue()
        self.next_id = 0
        threading.Thread(target=self._read, daemon=True).start()

    def _read(self):
        out = self.process.stdout
        while True:
            length = None
            while True:
                line = out.readline()
                if not line:
                    return
                if line.strip() == b"":
                    break
                if line.lower().startswith(b"content-length:"):
                    length = int(line.split(b":")[1])
            message = json.loads(out.read(length))
            if os.environ.get("FPP_ATTACKS_STDERR"):
                print("<-", str(message)[:300], file=sys.stderr)
            if "id" in message and "method" not in message:
                self.responses.put(message)
            elif "id" in message:
                self.send({"id": message["id"], "result": None})

    def send(self, message):
        body = json.dumps(dict(message, jsonrpc="2.0")).encode()
        self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.process.stdin.flush()

    def request(self, method, params, within=60.0, error=False):
        """The answer to a request; `error`: whether it must be an error
        (True), may be one (None), or may not (False)"""
        self.next_id += 1
        self.send({"id": self.next_id, "method": method, "params": params})
        while True:
            try:
                response = self.responses.get(timeout=within)
            except queue.Empty:
                sys.exit(f"error: {method} was not answered within {within} s")
            if response["id"] == self.next_id:
                return response if error is None else lsp_answers.checked(response, method, error)

    def start(self, root):
        self.root = root
        self.request("initialize", {"processId": None, "rootUri": f"file://{root}", "capabilities": {},
                                    "workspaceFolders": [{"uri": f"file://{root}", "name": "attacks"}]})
        self.send({"method": "initialized", "params": {}})
        uri = f"file://{root}/a.fpp"
        self.send({"method": "textDocument/didOpen",
                   "params": {"textDocument": {"uri": uri, "languageId": "fpp", "version": 1, "text": ONE}}})
        return uri

    def hover(self, uri, within=60.0, error=False):
        """The hover on `a`; a new worker answers with nothing until it has analysed the model"""
        until = time.monotonic() + within
        while True:
            answer = self.request("textDocument/hover", {"textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}}, within, None)
            if answer.get("result") is not None or "error" in answer or time.monotonic() > until:
                return answer if error is None else lsp_answers.checked(answer, "a hover", error)
            time.sleep(0.05)

    def leave(self):
        self.request("shutdown", None)
        self.send({"method": "exit"})
        try:
            return self.process.wait(30)
        except subprocess.TimeoutExpired:
            self.process.kill()
            sys.exit("error: the server did not end within 30 s of exit")


def state(pid):
    """Open file descriptors, threads and resident MiB of a process (Linux), else what `ps` tells."""
    if sys.platform == "linux":
        with open(f"/proc/{pid}/status") as status:
            fields = dict(line.split(":", 1) for line in status)
        return (len(os.listdir(f"/proc/{pid}/fd")), int(fields["Threads"]), int(fields["VmRSS"].split()[0]) >> 10)
    descriptors = len(subprocess.run(["lsof", "-p", str(pid)], capture_output=True, text=True).stdout.splitlines())
    rss = subprocess.run(["ps", "-o", "rss=", "-p", str(pid)], capture_output=True, text=True).stdout.strip()
    threads = len(subprocess.run(["ps", "-M", "-p", str(pid)], capture_output=True, text=True).stdout.splitlines()) - 1
    return (descriptors, threads, int(rss or 0) >> 10)


def restarts(binary, root, count):
    server = Server(binary, ["--fault-injection"])
    uri = server.start(root)
    early = None
    start = time.monotonic()
    for round_ in range(count):
        response = server.request("$/fpp/fault", {"kind": "exit"}, error=True)
        if "ended unexpectedly" not in response["error"]["message"]:
            # No worker ran the fault: the supervisor had given up, which
            # an answer of a worker undoes
            sys.exit(f"error: restarts: round {round_}: {response}")
        # The next worker serves before it is ended in turn
        if "(Constant) a" not in json.dumps(server.hover(uri)):
            sys.exit(f"error: restarts: no hover after {round_ + 1} restarts")
        if round_ == 49:
            early = state(server.process.pid)
    late = state(server.process.pid)
    took = time.monotonic() - start
    print(f"restarts: {count} workers ended in {took:.1f} s; supervisor after 50: {early[0]} fds, {early[1]} threads, "
          f"{early[2]} MiB; after {count}: {late[0]} fds, {late[1]} threads, {late[2]} MiB", flush=True)
    if server.leave() != 0:
        sys.exit("error: restarts: the server did not end with 0")
    if early and (late[0] > early[0] or late[1] > early[1] or late[2] > early[2] + 8):
        sys.exit("error: restarts: the supervisor grows with the restarts")


def missing(binary, root):
    copy = os.path.join(root, "fpp_lsp_server")
    shutil.copy2(binary, copy)
    server = Server(copy, ["--fault-injection"])
    uri = server.start(root)
    server.hover(uri)
    os.unlink(copy)
    server.request("$/fpp/fault", {"kind": "exit"}, error=True)
    start = time.monotonic()
    answers = [server.hover(uri, 30.0, None) for _ in range(5)]
    took = time.monotonic() - start
    kinds = sorted({"result" if "result" in answer else answer["error"]["message"][:90] for answer in answers})
    if server.process.poll() is not None:
        sys.exit(f"error: missing: the supervisor ended ({server.process.returncode})")
    status = server.leave()
    print(f"missing: 5 hovers answered in {took:.1f} s after the program was removed: {kinds}; exit status {status}", flush=True)


def rlimit(binary, root):
    if sys.platform != "linux":
        print("rlimit: skipped, the system does not enforce an address-space limit", flush=True)
        return
    for megabytes in [64, 512, 2048]:
        def limit(megabytes=megabytes):
            resource.setrlimit(resource.RLIMIT_AS, (megabytes << 20, megabytes << 20))
        server = Server(binary, [], preexec=limit)
        try:
            uri = server.start(root)
            answer = server.hover(uri, 90.0, None)
            said = "a hover" if "(Constant) a" in json.dumps(answer) else str(answer.get("error", answer))[:120]
            status = server.leave()
        except (BrokenPipeError, OSError) as error:
            said, status = f"the server ended: {error}", server.process.wait(10)
        print(f"rlimit: address space of {megabytes} MiB for server and worker: {said}; exit status {status}", flush=True)
        if said != "a hover" and megabytes >= 2048:
            sys.exit("error: rlimit: no hover under 2 GiB of address space")


def starved(binary, root):
    hogs = [subprocess.Popen([sys.executable, "-c", "while True: pass"]) for _ in range(4 * (os.cpu_count() or 2))]
    try:
        time.sleep(2)
        server = Server(binary, ["--fault-injection"], nice=True)
        start = time.monotonic()
        uri = server.start(root)
        answer = server.hover(uri, 120.0)
        first = time.monotonic() - start
        if "(Constant) a" not in json.dumps(answer):
            sys.exit(f"error: starved: no hover: {answer}")
        # A worker that grows is still stopped: at its memory limit, or, when
        # it gets too little of a processor to reach it, at its time limit
        start = time.monotonic()
        answer = server.request("$/fpp/fault", {"kind": "grow"}, 120.0, None)
        grew = time.monotonic() - start
        if not any(limit in json.dumps(answer) for limit in ["memory limit", "time limit"]):
            sys.exit(f"error: starved: {answer}")
        server.hover(uri, 120.0)
        status = server.leave()
        print(f"starved: {len(hogs)} busy processes, server at nice 19: first hover after {first:.1f} s; a growing "
              f"worker ended after {grew:.1f} s: {answer['error']['message']}; exit status {status}", flush=True)
    finally:
        for hog in hogs:
            hog.kill()


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--bin", default="target/release")
    parser.add_argument("--restarts", type=int, default=2000)
    parser.add_argument("--only", choices=["restarts", "missing", "rlimit", "starved"])
    args = parser.parse_args()
    binary = os.path.abspath(os.path.join(args.bin, "fpp_lsp_server"))
    # Before anything else: a server that answers a known model wrongly
    # is not one whose survival means anything
    lsp_answers.known_model([binary, "--stdio"])
    attacks = {"restarts": lambda root: restarts(binary, root, args.restarts), "missing": lambda root: missing(binary, root),
               "rlimit": lambda root: rlimit(binary, root), "starved": lambda root: starved(binary, root)}
    for name, attack in attacks.items():
        if args.only in (None, name):
            with tempfile.TemporaryDirectory() as root:
                root = os.path.realpath(root)
                with open(os.path.join(root, "a.fpp"), "w") as file:
                    file.write(ONE)
                with open(os.path.join(root, ".fpp-lsp"), "w") as file:
                    file.write("scanWorkspace: true\n")
                attack(root)
    print("the server survives every attack")


if __name__ == "__main__":
    main()
