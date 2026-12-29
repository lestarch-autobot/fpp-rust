#!/usr/bin/env python3
"""Runs a command on a machine that is kept busy.

    scripts/under-load.py [--per-core N] [--factor F] -- COMMAND...

Starts N processes per processor that only compute (4 without `--per-core`),
sets `FPP_TEST_TIME_FACTOR` to F (8 without `--factor`; `scripts/limits.py`)
and runs COMMAND. The status is that of COMMAND. The busy processes are in
the process group of this script and end with it, whatever ends it.

A test that passes on an idle machine and fails here reads the clock of the
machine (`docs/test-timing.md`); the `Load` workflow runs the required tests
of the developer tools this way once per pull request.

`--self-test`: the load is there while the command runs (the command sees
the busy processes and the factor) and is gone after it.
"""

import argparse
import os
import signal
import subprocess
import sys

BUSY = "while True: pass"


def run(per_core, factor, command):
    count = per_core * (os.cpu_count() or 1)
    busy = [subprocess.Popen([sys.executable, "-c", BUSY]) for _ in range(count)]
    print(f"under-load: {count} busy processes on {os.cpu_count()} processors, "
          f"FPP_TEST_TIME_FACTOR={factor}", flush=True)

    def end(*_):
        for process in busy:
            process.kill()
        for process in busy:
            process.wait()

    def ended(number, _):
        end()
        sys.exit(128 + number)

    signal.signal(signal.SIGTERM, ended)
    try:
        environment = dict(os.environ, FPP_TEST_TIME_FACTOR=str(factor))
        return subprocess.run(command, env=environment).returncode
    finally:
        end()


def self_test():
    probe = (
        "import os, subprocess, sys\n"
        "table = subprocess.run(['ps', '-axo', 'ppid=,args='], capture_output=True, text=True).stdout\n"
        "busy = [line for line in table.splitlines() if line.split()[0] == str(os.getppid()) and line.endswith('-c while True: pass')]\n"
        "print(len(busy), os.environ['FPP_TEST_TIME_FACTOR'])\n"
        "sys.exit(7)\n"
    )
    done = subprocess.run([sys.executable, __file__, "--per-core", "2", "--factor", "3", "--",
                           sys.executable, "-c", probe], capture_output=True, text=True)
    wrong = []
    last = done.stdout.strip().splitlines()[-1:]
    if last != [f"{2 * (os.cpu_count() or 1)} 3"]:
        wrong.append(f"the command saw {last}")
    if done.returncode != 7:
        wrong.append(f"status {done.returncode}, not that of the command")
    table = subprocess.run(["ps", "-axo", "ppid=,args="], capture_output=True, text=True).stdout
    if any(line.split()[0] == "1" and line.endswith("-c " + BUSY) for line in table.splitlines()):
        wrong.append("a busy process is left")
    for line in wrong:
        print(f"FAILED {line}")
    print(f"3 cases, {len(wrong)} failed")
    return 1 if wrong else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--per-core", type=int, default=4)
    parser.add_argument("--factor", type=int, default=8)
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("command", nargs="*")
    arguments = parser.parse_args()
    if arguments.self_test:
        return self_test()
    if not arguments.command:
        parser.error("a command is needed")
    return run(arguments.per_core, arguments.factor, arguments.command)


if __name__ == "__main__":
    sys.exit(main())
