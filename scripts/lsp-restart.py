#!/usr/bin/env python3
"""The language server on macOS starts itself once more with
`MallocLargeCache=0` (docs/lsp-robustness.md). This checks that nothing else
changes by it, on every platform:

    scripts/lsp-restart.py [--bin target/release]
    scripts/lsp-restart.py --server venv/bin/fpp_lsp_server   # an installed wheel

- however the server is started (absolute path, relative path, symbolic
  link, name looked up in PATH, by Node as the VS Code extension does), it
  keeps its process identifier and its streams, answers, and ends with the
  status it had: 0 after `shutdown` and `exit`, 1 after `exit` alone, 2 for
  an option it does not know; a signal ends it as that signal;
- its arguments arrive (`--version`, `--fault-injection`);
- on macOS the supervisor and its worker have the variable, with the value
  0; elsewhere they do not have it;
- a client that set the variable keeps its value, and the server still
  starts (the variable is the guard: no second restart);
- the compiler tools never get it: the name is in no other source, and a
  running `fpp-check` does not have it.

What it cannot check is that macOS still honours the variable: the soak
does (`robustness-soak.py`, the resident memory of the supervisor).
"""

import argparse
import json
import os
import pathlib
import shutil
import signal
import subprocess
import sys
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent
NAME = "MallocLargeCache"
MACOS = sys.platform == "darwin"
WAIT = 60


class Failure(Exception):
    pass


def environment(pid):
    """The value of the variable in process `pid`, or None"""
    if MACOS:
        said = subprocess.run(["ps", "-E", "-ww", "-o", "command=", "-p", str(pid)], capture_output=True, text=True).stdout
        words = said.split()
    else:
        words = pathlib.Path(f"/proc/{pid}/environ").read_bytes().decode(errors="replace").split("\0")
    values = [word.split("=", 1)[1] for word in words if word.startswith(NAME + "=")]
    return values[-1] if values else None


def children(pid):
    said = subprocess.run(["pgrep", "-P", str(pid)], capture_output=True, text=True).stdout
    return [int(word) for word in said.split()]


def frame(message):
    body = json.dumps(message).encode()
    return b"Content-Length: %d\r\n\r\n" % len(body) + body


def read(stream):
    length = None
    while True:
        line = stream.readline()
        if not line:
            raise Failure("the server closed its output")
        if line in (b"\r\n", b"\n"):
            break
        if line.lower().startswith(b"content-length:"):
            length = int(line.split(b":")[1])
    return json.loads(stream.read(length))


def answer(process, request):
    """Sends `request` and returns the response with its id"""
    process.stdin.write(frame(request))
    process.stdin.flush()
    while True:
        message = read(process.stdout)
        if message.get("id") == request["id"] and "method" not in message:
            return message


def session(command, expected, cwd=None, env=None, end="shutdown"):
    """One session with the server started as `command`; `expected` is the
    value of the variable in the supervisor and in its worker"""
    with tempfile.TemporaryDirectory() as workspace:
        uri = pathlib.Path(workspace).resolve().as_uri()
        process = subprocess.Popen(command, cwd=cwd, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                   stderr=subprocess.DEVNULL)
        try:
            response = answer(process, {"jsonrpc": "2.0", "id": 1, "method": "initialize",
                                        "params": {"processId": os.getpid(), "rootUri": uri, "capabilities": {}}})
            if "capabilities" not in response.get("result", {}):
                raise Failure(f"no answer to initialize: {response}")
            process.stdin.write(frame({"jsonrpc": "2.0", "method": "initialized", "params": {}}))
            document = {"uri": uri + "/a.fpp", "languageId": "fpp", "version": 1, "text": "constant a = 1\n"}
            process.stdin.write(frame({"jsonrpc": "2.0", "method": "textDocument/didOpen",
                                       "params": {"textDocument": document}}))
            hover = answer(process, {"jsonrpc": "2.0", "id": 2, "method": "textDocument/hover",
                                     "params": {"textDocument": {"uri": document["uri"]},
                                                "position": {"line": 0, "character": 9}}})
            if "result" not in hover:
                raise Failure(f"no hover: {hover}")
            # The process that was started is the one that answers
            seen = environment(process.pid)
            if seen != expected:
                raise Failure(f"the supervisor has {NAME}={seen}, expected {expected}")
            workers = children(process.pid)
            if not workers:
                raise Failure("the supervisor has no worker")
            for worker in workers:
                seen = environment(worker)
                if seen != expected:
                    raise Failure(f"the worker has {NAME}={seen}, expected {expected}")
            if end == "shutdown":
                answer(process, {"jsonrpc": "2.0", "id": 3, "method": "shutdown"})
                process.stdin.write(frame({"jsonrpc": "2.0", "method": "exit"}))
                process.stdin.flush()
                status = 0
            elif end == "exit":
                process.stdin.write(frame({"jsonrpc": "2.0", "method": "exit"}))
                process.stdin.flush()
                status = 1
            elif end == "ignored hangup":
                # The server was started to ignore SIGHUP, as `nohup` starts
                # it. Where the system keeps the signal for the thread that
                # waits for it, the server ends with the status 129; where
                # the system drops it, the server goes on. Which, is printed
                process.send_signal(signal.SIGHUP)
                try:
                    process.wait(3)
                    print("    an ignored SIGHUP ends the server", flush=True)
                    status = 129
                except subprocess.TimeoutExpired:
                    print("    an ignored SIGHUP is dropped by the system: the server goes on", flush=True)
                    process.send_signal(signal.SIGTERM)
                    status = -signal.SIGTERM
            else:
                process.send_signal(end)
                status = -end
            if process.wait(WAIT) != status:
                raise Failure(f"status {process.returncode}, expected {status}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()


NODE = """
const { spawn } = require("child_process");
const server = spawn(process.argv[1], [], { stdio: ["pipe", "pipe", "ignore"] });
process.stdin.pipe(server.stdin);
server.stdout.pipe(process.stdout);
server.on("exit", (code, signal) => process.exit(signal ? 99 : code));
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--bin", default=str(ROOT / "target" / "release"), help="directory of the tools")
    parser.add_argument("--server", help="the server to check, when it is not the one of --bin (the entry "
                        "point of an installed wheel); the compiler tools are then not looked at")
    args = parser.parse_args()
    # The path is made absolute, not resolved: the entry point of a wheel
    # may be a link, and it is the entry point that is checked
    server = pathlib.Path(os.path.abspath(args.server or pathlib.Path(args.bin) / "fpp_lsp_server"))
    directory = server.parent
    applied = "0" if MACOS else None
    failures = []

    def check(name, body):
        try:
            body()
            print(f"  {name}: ok", flush=True)
        except (Failure, OSError, subprocess.TimeoutExpired) as failure:
            failures.append(name)
            print(f"FAILED {name}: {failure}", flush=True)

    check("absolute path", lambda: session([str(server)], applied))
    check("relative path", lambda: session(["./fpp_lsp_server"], applied, cwd=directory))
    with tempfile.TemporaryDirectory() as links:
        link = pathlib.Path(links) / "language-server"
        link.symlink_to(server)
        check("symbolic link", lambda: session([str(link)], applied))
    path = dict(os.environ, PATH=f"{directory}{os.pathsep}{os.environ['PATH']}")
    check("name in PATH", lambda: session(["fpp_lsp_server"], applied, env=path))
    check("--stdio --fault-injection", lambda: session([str(server), "--stdio", "--fault-injection"], applied))
    check("exit without shutdown", lambda: session([str(server)], applied, end="exit"))
    ignoring = ["sh", "-c", "trap '' HUP; exec \"$0\"", str(server)]
    check("started to ignore SIGHUP", lambda: session(ignoring, applied, end="ignored hangup"))
    for sent in (signal.SIGTERM, signal.SIGINT, signal.SIGKILL):
        check(f"signal {sent.name}", lambda sent=sent: session([str(server)], applied, end=sent))
    for value in ("0", "1"):
        left = dict(os.environ, **{NAME: value})
        check(f"{NAME}={value} set by the client", lambda value=value, left=left: session([str(server)], value, env=left))

    node = shutil.which("node")
    if node:
        # The worker is then below the server, which is below Node
        def by_node():
            with tempfile.TemporaryDirectory() as workspace:
                uri = pathlib.Path(workspace).resolve().as_uri()
                process = subprocess.Popen([node, "-e", NODE, str(server)], stdin=subprocess.PIPE,
                                           stdout=subprocess.PIPE)
                try:
                    response = answer(process, {"jsonrpc": "2.0", "id": 1, "method": "initialize",
                                                "params": {"processId": None, "rootUri": uri, "capabilities": {}}})
                    if "capabilities" not in response.get("result", {}):
                        raise Failure(f"no answer to initialize: {response}")
                    for pid in children(process.pid):
                        if environment(pid) != applied:
                            raise Failure(f"the server has {NAME}={environment(pid)}, expected {applied}")
                    answer(process, {"jsonrpc": "2.0", "id": 3, "method": "shutdown"})
                    process.stdin.write(frame({"jsonrpc": "2.0", "method": "exit"}))
                    process.stdin.flush()
                    if process.wait(WAIT) != 0:
                        raise Failure(f"status {process.returncode}")
                finally:
                    if process.poll() is None:
                        process.kill()
                        process.wait()
        check("started by Node, as the VS Code extension starts it", by_node)
    else:
        print("  started by Node: skipped, there is no node", flush=True)

    def arguments():
        said = subprocess.run([str(server), "--version"], capture_output=True, text=True, timeout=WAIT)
        if said.returncode != 0 or "(fpp-rust)" not in said.stdout or said.stderr:
            raise Failure(f"--version: status {said.returncode}, {said.stdout!r}, {said.stderr!r}")
        said = subprocess.run([str(server), "--no-such-option"], capture_output=True, text=True, timeout=WAIT)
        if said.returncode != 2 or said.stdout or "--no-such-option" not in said.stderr:
            raise Failure(f"an unknown option: status {said.returncode}, {said.stdout!r}, {said.stderr!r}")
    check("--version and an unknown option", arguments)

    def compiler_tools():
        named = []
        for source in ROOT.glob("fpp*/**/*.rs"):
            if "target" in source.parts:
                continue
            if NAME in source.read_text(errors="replace"):
                named.append(str(source.relative_to(ROOT)))
        if named != ["fpp_lsp_server/src/memory.rs"]:
            raise Failure(f"{NAME} is named in {named}")
        # A tool that waits for its input can be looked at
        tool = subprocess.Popen([str(directory / "fpp-check")], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                stderr=subprocess.PIPE)
        try:
            time.sleep(1.0)
            if tool.poll() is not None:
                raise Failure("fpp-check did not wait for its input")
            seen = environment(tool.pid)
            if seen is not None:
                raise Failure(f"fpp-check has {NAME}={seen}")
            tool.communicate(b"constant a = 1\n", timeout=WAIT)
            if tool.returncode != 0:
                raise Failure(f"fpp-check: status {tool.returncode}")
        finally:
            if tool.poll() is None:
                tool.kill()
                tool.wait()
    if args.server:
        print("  the compiler tools: not looked at, --server names an installed server", flush=True)
    else:
        check("the compiler tools do not get it", compiler_tools)

    if failures:
        sys.exit(f"error: {len(failures)} checks failed")
    print(f"the server is the same process however it is started; {NAME} is "
          + ("0 in the supervisor and its worker" if MACOS else "not set on this platform"))


if __name__ == "__main__":
    main()
