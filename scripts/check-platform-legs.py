#!/usr/bin/env python3
"""Fails unless the weekly legs of Linux aarch64 that STATUS.md states are in the workflow.

usage: scripts/check-platform-legs.py [--self-test]

STATUS.md ("Platforms") says that the editor requests against the
reference and the editor sweeps of the supplemental models run on Linux
aarch64 weekly. That holds while `.github/workflows/devtools.yml` has a
`schedule`, and the jobs `requests` and `supplemental` have the leg
`linux-aarch64` on `ubuntu-24.04-arm` for a run of the schedule (close-out
of unit F, findings 1.F5 and 6.G1: the sweeps ran on x86_64 only and the
table said "build and tests").

`--self-test` removes each of these in turn and requires the refusal.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
JOBS = ("requests", "supplemental")
LEG = '{"name":"linux-aarch64","runner":"ubuntu-24.04-arm"}'
WHEN = "github.event_name == 'schedule'"
STATED = "Weekly (`devtools.yml`, `schedule`): the editor requests against the reference with the planted errors, the three editor sweeps of the supplemental models"


def job(workflow, name):
    """The text of the job `name`"""
    found = re.search(rf"^  {name}:\n(?:(?:    .*)?\n)+", workflow, re.M)
    return found.group() if found else ""


def problems(workflow, status):
    out = []
    if not re.search(r"^  schedule:\n\s+- cron: ", workflow, re.M):
        out.append("devtools.yml has no schedule")
    for name in JOBS:
        text = "\n".join(line for line in job(workflow, name).splitlines() if not line.lstrip().startswith("#"))
        if LEG not in text or WHEN not in text:
            out.append(f"the job `{name}` of devtools.yml has no leg of Linux aarch64 for a run of the schedule")
        elif "runs-on: ${{ matrix." not in text:
            out.append(f"the job `{name}` of devtools.yml does not run on the runner of its leg")
    if STATED not in status:
        out.append("STATUS.md does not state the weekly legs of Linux aarch64")
    return out


def main():
    workflow = (ROOT / ".github/workflows/devtools.yml").read_text()
    status = (ROOT / "STATUS.md").read_text()
    found = problems(workflow, status)
    if found:
        sys.exit("error: " + "\n       ".join(found))
    if sys.argv[1:] == ["--self-test"]:
        planted = {
            "no schedule": (workflow.replace("  schedule:\n", "  scheduled:\n"), status),
            "no statement": (workflow, status.replace(STATED, "")),
        }
        for name in JOBS:
            text = job(workflow, name)
            planted[f"{name}: no leg"] = (workflow.replace(text, text.replace("," + LEG, "")), status)
            planted[f"{name}: leg on every event"] = (workflow.replace(text, text.replace(WHEN, "true")), status)
            planted[f"{name}: one runner"] = (
                workflow.replace(text, re.sub(r"runs-on: \$\{\{ matrix\.[\w.]+ \}\}", "runs-on: ubuntu-latest", text)),
                status,
            )
            planted[f"{name}: leg in a comment"] = (
                workflow.replace(text, text.replace("          && '," + LEG, "          # && '," + LEG)), status)
        for what, (changed, said) in planted.items():
            if (changed, said) == (workflow, status):
                sys.exit(f"error: self-test: nothing planted for `{what}`")
            if not problems(changed, said):
                sys.exit(f"error: self-test: not refused: {what}")
        print(f"self-test passed: {len(planted)} planted workflows and documents refused")
    elif sys.argv[1:]:
        sys.exit(__doc__.split("\n\n")[1])
    print("the weekly legs of Linux aarch64 that STATUS.md states are in devtools.yml")


if __name__ == "__main__":
    main()
