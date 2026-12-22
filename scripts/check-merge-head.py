#!/usr/bin/env python3
"""Fails unless every check of a commit ran and passed, on every platform.

usage: scripts/check-merge-head.py [--repo OWNER/REPO] SHA
       scripts/check-merge-head.py --self-test

Run it on the head of a pull request before merging, and on the merged
commit. It reads the check runs of the commit (`gh api`) and takes, for
each name, the run that started last: a job that was run again replaces
its earlier run. That run must have ended as `success`, or as `skipped`
for a name in SKIPPED (the jobs that a condition skips by design: the
self-test, which CI runs, fails unless the list is the jobs of the
workflows that have a condition). A check that was cancelled (GitHub found no runner,
or the run was superseded), that is still running, or that failed, did not
run to a verdict: the commit is not green, whatever a job of another name
or an earlier run of the same name says. Run the job again through the API
(`gh run rerun --failed RUN`), never count it.

Two jobs may not share a name (the wheel jobs of two runners once did, so
a cancelled macOS job stood next to a passing Linux job of the same name):
two runs of one name that belong to one run of a workflow are refused.

Every platform in PLATFORMS must have each of the checks in ON_EVERY; macOS
only when the repository variable MACOS_CI is `true` (docs/macos-ci.md):
without it the macOS jobs do not exist or are skipped, and are no run.
It prints the number of passed checks per platform.

This script is advisory, not a required check of `main`: it reads the
checks of a commit, so it cannot be one of them, and nothing in GitHub
stops a merge that it refuses. Whoever merges runs it by hand and its exit
status is the verdict: never read it through a pipe that hides the status.
What CI does enforce (the required check `Differential`, part `cli`) is
`--self-test`: the verdict on planted commits, and that the lists of jobs
skipped by design are the conditional jobs of the workflows, both ways
(every listed name is such a job, every such job is listed).
"""

import argparse
import collections
import glob
import json
import os
import re
import subprocess
import sys

# Checks that are skipped by design: on a pull request, or in a repository
# that is not the one that publishes. `--self-test` fails unless these two
# sets are the jobs of the workflows that have a condition (`workflow_jobs`)
SKIPPED = {
    "F Prime Ref integration tests with the GDS (linux-x86_64)",
    "Attach the distributions to the release",
    "Attach release tarballs",
    "Publish to crates.io",
}

# The jobs of their own on macOS: skipped unless the repository variable
# MACOS_CI is `true` (docs/macos-ci.md). The macOS jobs of a matrix do not
# exist without it
SKIPPED_WITHOUT_MACOS = {
    "Locales (macos, reference jar vs fpp-rust)",
    "Wheel (macos-x86_64)",
}

# A condition that holds in every repository this script is for: the jobs
# of `release-artifacts.yml` run everywhere but where `release.yml` publishes
ELSEWHERE = "github.repository != 'fprime-community/fpp-tools'"

LINUX = ["linux-x86_64", "linux-aarch64"]
PLATFORMS = LINUX + ["macos"]

# The checks that every platform has, as `NAME (PLATFORM)`
ON_EVERY = ["Build & Test", "Conformance", "End to end"]


def verdict(runs, macos=True):
    """The problems of the check runs of a commit, and the passed names.
    `macos`: whether the macOS jobs of CI are on."""
    skipped = SKIPPED if macos else SKIPPED | SKIPPED_WITHOUT_MACOS
    problems, passed = [], []
    by_name = collections.defaultdict(list)
    for run in runs:
        by_name[run["name"]].append(run)
    for name, of_name in sorted(by_name.items()):
        attempts = collections.Counter(
            ((run.get("check_suite") or {}).get("id"), run.get("started_at")) for run in of_name
        )
        if any(suite is not None and count > 1 for (suite, _), count in attempts.items()):
            problems.append(f"{name}: two jobs of one workflow run have this name")
        last = max(of_name, key=lambda run: (run.get("started_at") or "", run.get("id", 0)))
        status, conclusion = last.get("status"), last.get("conclusion")
        if status != "completed":
            problems.append(f"{name}: not ended ({status})")
        elif conclusion == "success" or (conclusion == "skipped" and name in skipped):
            passed.append(name)
        else:
            problems.append(f"{name}: {conclusion}, which is not a run that passed")
    for platform in PLATFORMS if macos else LINUX:
        for check in ON_EVERY:
            name = f"{check} ({platform})"
            if name not in by_name:
                problems.append(f"{name}: no such check on this commit")
    return problems, passed


def workflow_jobs(text):
    """The jobs of a workflow as (name, condition, needs): the condition is
    None for a job without `if:`. The file is read by indentation, as the
    workflows of this repository are written (scripts/check-job-timeouts.py);
    a condition or `needs` that is not on its line is refused."""
    jobs, inside, job = [], False, None
    for line in text.splitlines():
        if re.match(r"\S", line):
            inside = line.startswith("jobs:")
        elif inside and (key := re.match(r"  ([\w.-]+):\s*(#.*)?$", line)):
            job = {"key": key.group(1), "name": key.group(1), "if": None, "needs": []}
            jobs.append(job)
        elif inside and job and (field := re.match(r"    (name|if|needs):\s*(.*?)\s*$", line)):
            what, value = field.groups()
            if what != "name" and (not value or value[0] in ">|"):
                sys.exit(f"error: job `{job['key']}`: `{what}:` is not on one line")
            if what == "needs":
                job["needs"] = re.findall(r"[\w.-]+", value)
            else:
                job[what] = value.strip("'\"") if what == "name" else re.sub(r"^\$\{\{\s*|\s*\}\}$", "", value)
    return [(job["name"], job["if"], job["needs"]) for job in jobs], {job["key"]: job["name"] for job in jobs}


def skippable(text):
    """The names of the jobs of a workflow that may end as `skipped`, as
    (by design, without macOS): a job with a condition that is not
    `always()` nor ELSEWHERE, and a job without one that needs such a job."""
    jobs, names = workflow_jobs(text)
    design, macos = set(), set()
    changed = True
    while changed:
        changed = False
        for name, condition, needs in jobs:
            if name in design | macos or (condition is not None and "always()" in condition):
                continue
            if condition == ELSEWHERE:
                condition = None
            needed = {names.get(key) for key in needs}
            if condition is not None and "MACOS_CI" in condition or condition is None and needed & macos:
                macos.add(name)
            elif condition is not None or needed & design:
                design.add(name)
            else:
                continue
            if "${{" in name:
                sys.exit(f"error: job `{name}` may be skipped and is named by its matrix")
            changed = True
    return design, macos


def audit():
    """Fails unless SKIPPED and SKIPPED_WITHOUT_MACOS are the jobs of the
    workflows of this checkout that may end as `skipped`."""
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".github", "workflows")
    design, macos = set(), set()
    files = sorted(glob.glob(os.path.join(root, "*.yml")) + glob.glob(os.path.join(root, "*.yaml")))
    for path in files:
        with open(path) as workflow:
            of_design, of_macos = skippable(workflow.read())
        design |= of_design
        macos |= of_macos
    problems = []
    for listed, found, what in ((SKIPPED, design, "SKIPPED"), (SKIPPED_WITHOUT_MACOS, macos, "SKIPPED_WITHOUT_MACOS")):
        problems += [f"`{name}` may be skipped and is not in {what}" for name in sorted(found - listed)]
        problems += [f"`{name}` is in {what} and no job with a condition has this name" for name in sorted(listed - found)]
    if problems or not files:
        sys.exit("error: scripts/check-merge-head.py and the workflows differ:\n  " + "\n  ".join(problems or ["no workflow"]))
    print(f"{len(files)} workflows: {len(design)} jobs skipped by design, {len(macos)} without macOS, all listed")


def macos_ci(repo):
    """Whether the repository variable MACOS_CI is `true`. A variable that
    is not there is off; any other failure to read it is an error."""
    read = subprocess.run(["gh", "api", f"repos/{repo}/actions/variables/MACOS_CI", "--jq", ".value"],
                          capture_output=True, text=True, check=False)
    if read.returncode != 0:
        if "HTTP 404" in read.stderr:
            return False
        sys.exit(f"error: cannot read the variable MACOS_CI of {repo}: {read.stderr.strip()}")
    return read.stdout.strip() == "true"


def self_test():
    def run(name, conclusion, started="2026-01-01T00:00:00Z", suite=1, status="completed"):
        return {"name": name, "status": status, "conclusion": conclusion,
                "started_at": started, "check_suite": {"id": suite}}

    green = [run(f"{check} ({platform})", "success")
             for platform in PLATFORMS for check in ON_EVERY]
    assert verdict(green) == ([], sorted(r["name"] for r in green))
    wheel = "Wheel fprime-fpp-lsp (macos-latest, aarch64)"
    planted = {
        "a cancelled job": green + [run(wheel, "cancelled")],
        "a cancelled job beside an earlier pass of its name":
            green + [run(wheel, "success"), run(wheel, "cancelled", "2026-01-02T00:00:00Z")],
        "two jobs of one name in one workflow run":
            green + [run(wheel, "success"), run(wheel, "cancelled")],
        "a job that is still running": green + [run(wheel, None, status="in_progress")],
        "a failed job": green + [run(wheel, "failure")],
        "a skipped job that is not skipped by design": green + [run(wheel, "skipped")],
        "a platform without a check": green[:-1],
    }
    for what, runs in planted.items():
        assert verdict(runs)[0], f"not refused: {what}"
    # A job that was run again and passed replaces its cancelled run
    again = green + [run(wheel, "cancelled"), run(wheel, "success", "2026-01-02T00:00:00Z")]
    assert verdict(again)[0] == [], verdict(again)[0]
    for name in sorted(SKIPPED):
        assert verdict(green + [run(name, "skipped")])[0] == [], name
        assert verdict(green + [run(name, "cancelled")])[0], name
    # The jobs of a workflow that may be skipped
    workflow = """on: push
jobs:
  build:
    name: Build
    steps: []
  release:
    name: Attach release tarballs
    if: github.event_name == 'release'
    needs: [ build ]
  after:
    needs: release
  mac:
    name: "Mac"
    if: ${{ vars.MACOS_CI == 'true' }}
  gate:
    if: always()
    needs: [mac, release]
  here:
    name: Here (${{ matrix.name }})
    if: github.repository != 'fprime-community/fpp-tools'
  there:
    name: There
    if: github.repository == 'fprime-community/fpp-tools'
env:
  if: x
"""
    assert skippable(workflow) == ({"Attach release tarballs", "after", "There"}, {"Mac"}), skippable(workflow)
    # Without the variable macOS has no check, and its own jobs are skipped
    linux = [r for r in green if "(macos)" not in r["name"]]
    off = linux + [run(name, "skipped") for name in sorted(SKIPPED_WITHOUT_MACOS)]
    assert verdict(off, macos=False)[0] == [], verdict(off, macos=False)[0]
    planted_off = {
        "macOS off and a macOS job cancelled": (off + [run(wheel, "cancelled")], False),
        "macOS off and a Linux platform without a check": (off[1:], False),
        "macOS on and no macOS check": (linux, True),
        "macOS on and its own job skipped": (green + off[-1:], True),
    }
    for what, (runs, macos) in planted_off.items():
        assert verdict(runs, macos)[0], f"not refused: {what}"
    planted = {**planted, **planted_off}
    print(f"self-test passed: {len(planted)} planted commits refused")
    audit()


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", default="lestarch-autobot/fpp-rust")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("sha", nargs="?")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    if not args.sha:
        parser.error("SHA is required")
    pages = subprocess.run(
        ["gh", "api", "--paginate", "--slurp",
         f"repos/{args.repo}/commits/{args.sha}/check-runs?per_page=100"],
        capture_output=True, text=True, check=True,
    ).stdout
    runs = [run for page in json.loads(pages) for run in page["check_runs"]]
    macos = macos_ci(args.repo)
    print(f"macOS jobs of CI: {'on' if macos else 'off'} (repository variable MACOS_CI)")
    problems, passed = verdict(runs, macos)
    ran = {run["name"] for run in runs if run.get("conclusion") == "success"}
    not_run = sorted(set(passed) - ran)
    passed = sorted(set(passed) & ran)
    counts = collections.Counter(
        next((platform for platform in PLATFORMS if f"({platform}" in name), "no platform in the name")
        for name in passed
    )
    for platform, count in sorted(counts.items()):
        print(f"{count:4} passed: {platform}")
    for problem in problems:
        print(f"NOT GREEN {problem}")
    if problems:
        sys.exit(f"{args.sha}: {len(problems)} checks did not run to a pass")
    for name in not_run:
        print(f"     skipped by design: {name}")
    print(f"{args.sha}: {len(passed)} checks passed, {len(not_run)} skipped by design, "
          "none cancelled, running or failed")


if __name__ == "__main__":
    main()
