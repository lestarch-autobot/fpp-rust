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
- on macOS a server that runs without the value 0 says so in one line on
  standard error: when the client set another value, and when the server
  could not start itself again. The second is checked end to end with a
  server whose program is removed between its start and its first
  instruction (it is started suspended): it stays the process it was,
  says the line, answers `initialize` (with an error: it cannot start a
  worker either) and ends with the status of `exit` without `shutdown`;
- the compiler tools never get it: the name is in no other source, and a
  running `fpp-check` does not have it.

What it cannot check is that macOS still honours the variable: the soak
does (`robustness-soak.py`, the resident memory of the supervisor).
"""

import argparse
import lsp_answers
import ctypes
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
BACKTRACE = "RUST_BACKTRACE"
MACOS = sys.platform == "darwin"
WAIT = 60


# What the servers and tools are started with: not the value of the variable
# that whoever runs this script may have, which every case sets for itself
CALLER = {name: value for name, value in os.environ.items() if name != NAME}


def default_signals():
    """In the started process: SIGHUP and SIGINT end it, though this script
    may be started to ignore them (`nohup`, a job in the background)"""
    for inherited in (signal.SIGHUP, signal.SIGINT):
        signal.signal(inherited, signal.SIG_DFL)


class Failure(Exception):
    pass


def environment(pid, name=None):
    """The value of the variable (or of `name`) in process `pid`, or None"""
    name = name or NAME
    if MACOS:
        said = subprocess.run(["ps", "-E", "-ww", "-o", "command=", "-p", str(pid)], capture_output=True, text=True).stdout
        words = said.split()
    else:
        words = pathlib.Path(f"/proc/{pid}/environ").read_bytes().decode(errors="replace").split("\0")
    values = [word.split("=", 1)[1] for word in words if word.startswith(name + "=")]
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


def answer(process, request, error=False):
    """Sends `request` and returns the response with its id; `error`:
    whether it must be an error (True), may be one (None), or may not"""
    process.stdin.write(frame(request))
    process.stdin.flush()
    while True:
        message = read(process.stdout)
        if message.get("id") == request["id"] and "method" not in message:
            return message if error is None else lsp_answers.checked(message, request["method"], error)


WITHOUT = "fpp_lsp_server: running without MallocLargeCache=0: "


def said_without(stderr):
    """The lines of `stderr` (a file) that say the server runs without the switch"""
    stderr.seek(0)
    return [line for line in stderr.read().decode(errors="replace").splitlines() if line.startswith(WITHOUT)]


def session(command, expected, cwd=None, env=None, end="shutdown"):
    """One session with the server started as `command`; `expected` is the
    value of the variable in the supervisor and in its worker"""
    with tempfile.TemporaryDirectory() as workspace, tempfile.TemporaryFile() as stderr:
        uri = pathlib.Path(workspace).resolve().as_uri()
        process = subprocess.Popen(command, cwd=cwd, env=env or CALLER, stdin=subprocess.PIPE,
                                   stdout=subprocess.PIPE, stderr=stderr, preexec_fn=default_signals)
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
            # The server runs without the variable of the stack trace
            for pid in [process.pid, *workers]:
                if environment(pid, BACKTRACE) is not None:
                    raise Failure(f"process {pid} of the server has {BACKTRACE}")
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
            # One line when the switch is not in effect (macOS, another
            # value than 0), none otherwise
            lines = said_without(stderr)
            if len(lines) != (1 if MACOS and expected != "0" else 0):
                raise Failure(f"with {NAME}={expected} the server said {lines}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()


class Suspended:
    """A program started suspended (macOS): it has not run an instruction
    until `go`. `stdin` and `stdout` are pipes, `stderr` a file."""

    def __init__(self, program, stderr):
        libc = ctypes.CDLL(None, use_errno=True)
        to_child, self.stdin = os.pipe()
        from_child, child_out = os.pipe()
        self.stdout = os.fdopen(from_child, "rb")
        self.stdin = os.fdopen(self.stdin, "wb")
        # On macOS both are pointers that the library allocates
        attributes, actions = ctypes.c_void_p(), ctypes.c_void_p()
        start_suspended, close_others = 0x0080, 0x4000
        steps = [
            libc.posix_spawnattr_init(ctypes.byref(attributes)),
            libc.posix_spawnattr_setflags(ctypes.byref(attributes), ctypes.c_short(start_suspended | close_others)),
            libc.posix_spawn_file_actions_init(ctypes.byref(actions)),
            libc.posix_spawn_file_actions_adddup2(ctypes.byref(actions), to_child, 0),
            libc.posix_spawn_file_actions_adddup2(ctypes.byref(actions), child_out, 1),
            libc.posix_spawn_file_actions_adddup2(ctypes.byref(actions), stderr.fileno(), 2),
        ]
        if any(steps):
            raise Failure(f"cannot prepare the suspended start: {steps}")
        arguments = (ctypes.c_char_p * 2)(os.fsencode(program), None)
        variables = [os.fsencode(f"{name}={value}") for name, value in CALLER.items()]
        environment = (ctypes.c_char_p * (len(variables) + 1))(*variables, None)
        pid = ctypes.c_int()
        status = libc.posix_spawn(ctypes.byref(pid), os.fsencode(program), ctypes.byref(actions),
                                  ctypes.byref(attributes), arguments, environment)
        os.close(to_child)
        os.close(child_out)
        if status != 0:
            raise Failure(f"posix_spawn: {os.strerror(status)}")
        self.pid = pid.value

    def go(self):
        os.kill(self.pid, signal.SIGCONT)

    def wait(self, seconds):
        """The exit status, negative for a signal; the process is killed if it is late"""
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            pid, status = os.waitpid(self.pid, os.WNOHANG)
            if pid:
                return os.waitstatus_to_exitcode(status)
            time.sleep(0.05)
        os.kill(self.pid, signal.SIGKILL)
        os.waitpid(self.pid, 0)
        raise Failure("the server did not end")


def unlinked(server):
    """The server cannot start itself again: its program is gone when it
    looks (macOS). It runs on as the process it is, and says so."""
    with tempfile.TemporaryDirectory() as directory, tempfile.TemporaryFile() as stderr:
        copy = pathlib.Path(directory) / "fpp_lsp_server"
        shutil.copy2(server, copy)
        process = Suspended(copy, stderr)
        ended = False
        try:
            copy.unlink()
            process.go()
            uri = pathlib.Path(directory).resolve().as_uri()
            response = answer(process, {"jsonrpc": "2.0", "id": 1, "method": "initialize",
                                        "params": {"processId": os.getpid(), "rootUri": uri, "capabilities": {}}}, None)
            # Without its program it starts no worker either: an error
            # answer, from the process that was started
            if "error" not in response and "result" not in response:
                raise Failure(f"no answer to initialize: {response}")
            print(f"    initialize is answered with {'an error' if 'error' in response else 'a result'}", flush=True)
            if environment(process.pid) is not None:
                raise Failure(f"the server has {NAME}={environment(process.pid)}")
            process.stdin.write(frame({"jsonrpc": "2.0", "method": "exit"}))
            process.stdin.flush()
            status = process.wait(WAIT)
            ended = True
            if status != 1:
                raise Failure(f"status {status}, expected 1")
            lines = said_without(stderr)
            if len(lines) != 1 or "could not start itself again" not in lines[0]:
                stderr.seek(0)
                raise Failure(f"the server said {lines}: {stderr.read()[-2000:]!r}")
        finally:
            if not ended:
                try:
                    os.kill(process.pid, signal.SIGKILL)
                    os.waitpid(process.pid, 0)
                except OSError:
                    pass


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
    # Before anything else: a server that answers a known model wrongly
    # is not one whose survival means anything
    lsp_answers.known_model([str(server), "--stdio"])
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
    path = dict(CALLER, PATH=f"{directory}{os.pathsep}{os.environ['PATH']}")
    check("name in PATH", lambda: session(["fpp_lsp_server"], applied, env=path))
    check("--stdio --fault-injection", lambda: session([str(server), "--stdio", "--fault-injection"], applied))
    check("exit without shutdown", lambda: session([str(server)], applied, end="exit"))
    ignoring = ["sh", "-c", "trap '' HUP; exec \"$0\"", str(server)]
    check("started to ignore SIGHUP", lambda: session(ignoring, applied, end="ignored hangup"))
    for sent in (signal.SIGTERM, signal.SIGINT, signal.SIGKILL):
        check(f"signal {sent.name}", lambda sent=sent: session([str(server)], applied, end=sent))
    for value in ("0", "1"):
        left = dict(CALLER, **{NAME: value})
        check(f"{NAME}={value} set by the client", lambda value=value, left=left: session([str(server)], value, env=left))
    # The server also starts itself again without RUST_BACKTRACE (every
    # system): it is still one process, and says one line at most
    traced = dict(CALLER, **{BACKTRACE: "1"})
    check(f"{BACKTRACE}=1", lambda: session([str(server)], applied, env=traced))
    for value in ("0", "1"):
        left = dict(traced, **{NAME: value})
        check(f"{BACKTRACE}=1 and {NAME}={value} set by the client",
              lambda value=value, left=left: session([str(server)], value, env=left))

    if MACOS:
        check("the program is removed before the server looks for it", lambda: unlinked(server))
    else:
        print("  the program is removed before the server looks for it: skipped, "
              "the server starts itself again on macOS only", flush=True)

    node = shutil.which("node")
    if node:
        # The worker is then below the server, which is below Node
        def by_node():
            with tempfile.TemporaryDirectory() as workspace:
                uri = pathlib.Path(workspace).resolve().as_uri()
                process = subprocess.Popen([node, "-e", NODE, str(server)], env=CALLER, stdin=subprocess.PIPE,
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
        said = subprocess.run([str(server), "--version"], capture_output=True, text=True, timeout=WAIT,
                              env=CALLER)
        if said.returncode != 0 or "(fpp-rust)" not in said.stdout or said.stderr:
            raise Failure(f"--version: status {said.returncode}, {said.stdout!r}, {said.stderr!r}")
        said = subprocess.run([str(server), "--no-such-option"], capture_output=True, text=True, timeout=WAIT,
                              env=CALLER)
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
        tool = subprocess.Popen([str(directory / "fpp-check")], env=CALLER, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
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
