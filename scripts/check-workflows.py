#!/usr/bin/env python3
"""Every workflow of this repository parses and has a trigger and jobs.

usage: scripts/check-workflows.py

GitHub reports a workflow file that it cannot read as a failed run without
jobs, on every push, which no required check sees.
"""

import sys
from pathlib import Path

import yaml

REPO = Path(__file__).resolve().parent.parent


def problem(path):
    try:
        workflow = yaml.safe_load(path.read_text())
    except yaml.YAMLError as error:
        return " ".join(str(error).split())
    if not isinstance(workflow, dict):
        return "not a mapping"
    # YAML 1.1 reads the key `on` as the boolean true
    if "on" not in workflow and True not in workflow:
        return "no trigger (`on`)"
    if not isinstance(workflow.get("jobs"), dict) or not workflow["jobs"]:
        return "no jobs"
    return None


def main():
    files = sorted((REPO / ".github/workflows").glob("*.y*ml"))
    problems = [(path.name, found) for path in files if (found := problem(path))]
    for name, found in problems:
        print(f"error: {name}: {found}", file=sys.stderr)
    if problems or not files:
        sys.exit(1)
    print(f"{len(files)} workflow files parse and have a trigger and jobs")


if __name__ == "__main__":
    main()
