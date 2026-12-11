#!/usr/bin/env python3
"""Fails unless every job of every workflow has `timeout-minutes`.

usage: scripts/check-job-timeouts.py [WORKFLOW.yml ...]

A job without one runs for up to six hours when a test hangs. The files are
read by indentation, as the workflows of this repository are written (jobs
at two spaces below `jobs:`, their keys at four), so that no YAML package is
needed. A job that calls a reusable workflow (`uses:`) cannot have one.
"""

import glob
import re
import sys


def jobs_without(text):
    missing, job, bounded, inside = [], None, True, False
    for line in text.splitlines() + ["end:"]:
        if re.match(r"\S", line):
            if job and not bounded:
                missing.append(job)
            job, bounded, inside = None, True, line.startswith("jobs:")
        elif inside and (name := re.match(r"  ([\w.-]+):\s*(#.*)?$", line)):
            if job and not bounded:
                missing.append(job)
            job, bounded = name.group(1), False
        elif job and re.match(r"    (timeout-minutes|uses):", line):
            bounded = True
    return missing


def main():
    files = sys.argv[1:] or sorted(glob.glob(".github/workflows/*.yml"))
    assert jobs_without("jobs:\n  a:\n    timeout-minutes: 5\n  b:\n    steps: []\n") == ["b"]
    assert jobs_without("jobs:\n  a:\n    steps:\n      - timeout-minutes: 5\non: push\n") == ["a"]
    for path in files:
        with open(path) as workflow:
            text = workflow.read()
        for job in jobs_without(text):
            sys.exit(f"{path}: job `{job}` has no timeout-minutes")
    print(f"{len(files)} workflows: every job has timeout-minutes")


if __name__ == "__main__":
    main()
