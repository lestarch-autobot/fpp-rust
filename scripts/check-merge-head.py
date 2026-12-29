#!/usr/bin/env python3
"""Fails unless every check of a commit ran and passed, on every platform.

usage: scripts/check-merge-head.py [--repo OWNER/REPO] [--post] --event EVENT SHA
       scripts/check-merge-head.py --self-test

EVENT is what made CI run on the commit: `pull_request` for the head of a
pull request, `push` for the merged commit on `main`.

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

Every job that the workflows of this checkout define for the event must
be there (fourteenth review, finding 6: a workflow that never started was
not missed, and a job skipped on an event on which its condition holds
passed). A workflow starts when it names the event and, where it names
paths, one of the files that the commit changes is below one (`gh api`:
the files of the pull request, or of the commit on `main`). Of a workflow
that starts, every job must have a check, and a job whose condition holds
for the event must have run: `skipped` passes only for a job whose
condition does not hold. A condition that the script cannot decide
(`decide`) is refused, by the self-test too. Run it from a checkout of
the commit: the workflows are read from the checkout.

With `--post` the verdict is written to the commit as the status
`Merge head` (CONTEXT): `success` when every check
passed, `failure` when one did not, `pending` while one is running and
none has failed. The workflow `Merge head` does that each time a workflow
ends on the commit (`workflow_run`, so it runs as `main` has it, also for
a pull request that does not have it yet, and a workflow that a path
filter does not start is not waited for). So one status is the verdict on
every job of every workflow, with no list of required jobs to keep (review
of area 6, finding C2: 13 jobs were required, the others were read by
hand). The branch protection of `main` does not require the status
(STATUS.md, open items): it is read before a merge, and this script run by
hand is the gate before a release. A commit on which no workflow ended has
no status.

`--self-test` (the required check `Differential`, part `cli`): the verdict
and the status on planted commits; that the lists of jobs skipped by
design are the conditional jobs of the workflows, both ways (every listed
name is such a job, every such job is listed); and that the workflow
`Merge head` names every workflow that a pull request or a push starts.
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


def verdict(runs, macos=True, expected=None):
    """The problems of the check runs of a commit, and the passed names.
    `macos`: whether the macOS jobs of CI are on. `expected`: the jobs of
    the workflows that start for the event of the commit (`expected_jobs`),
    or None to leave them out."""
    must_run = [job for job in expected or [] if job["runs"]]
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
        elif conclusion == "skipped" and (job := next((j for j in must_run if j["name"].fullmatch(name)), None)):
            problems.append(f"{name}: skipped, and the condition of the job holds for this event ({job['workflow']})")
        elif conclusion == "success" or (conclusion == "skipped" and name in skipped):
            passed.append(name)
        elif (conclusion == "skipped" and name.split(" / ", 1)[-1] in skipped
              and any(not job["runs"] and job["name"].fullmatch(name) for job in expected or [])):
            # A listed job of a called workflow, whose condition does not
            # hold for the event of the caller
            passed.append(name)
        else:
            problems.append(f"{name}: {conclusion}, which is not a run that passed")
    for platform in PLATFORMS if macos else LINUX:
        for check in ON_EVERY:
            name = f"{check} ({platform})"
            if name not in by_name:
                problems.append(f"{name}: no such check on this commit")
    for job in expected or []:
        if not any(job["name"].fullmatch(name) for name in by_name):
            what = "runs" if job["runs"] else "is skipped"
            problems.append(f"{job['label']}: no such check on this commit, and {job['workflow']} "
                            f"starts for this event, where the job {what}")
    return problems, passed


CONTEXT = "Merge head"
WORKFLOW = "merge-head.yml"


def state(problems):
    """The status of a commit with these problems: `pending` while a check
    is running (a job that waits for it has no check yet) and none has
    failed; a check that is missing when nothing runs is a failure."""
    waits = [problem for problem in problems if ": not ended (" in problem]
    absent = [problem for problem in problems if ": no such check on this commit" in problem]
    if len(problems) > len(waits) + len(absent):
        return "failure"
    if waits:
        return "pending"
    return "failure" if problems else "success"


def workflow_name(text, file):
    name = re.search(r"^name:\s*(.*?)\s*$", text, re.M)
    return name.group(1).strip("'\"") if name else file


def audit_listed(workflows):
    """Fails unless the workflow that posts the status is started by the
    end of every workflow that a pull request or a push starts."""
    if WORKFLOW not in workflows:
        sys.exit(f"error: no workflow {WORKFLOW}")
    listed = set(workflow_events(workflows[WORKFLOW]).get("workflow_run", {}).get("workflows", []))
    needed = {workflow_name(text, file) for file, text in workflows.items()
              if file != WORKFLOW and {"pull_request", "push"} & set(workflow_events(text))}
    problems = [f"`{name}` is started by a pull request or a push and {WORKFLOW} does not name it"
                for name in sorted(needed - listed)]
    problems += [f"{WORKFLOW} names `{name}`, which is no such workflow" for name in sorted(listed - needed)]
    if problems:
        sys.exit("error: " + "\n  ".join(problems))
    print(f"{WORKFLOW}: started by the end of each of the {len(needed)} workflows of a pull request or a push")


def workflow_events(text):
    """What starts a workflow: {event: fields}, the fields as lists
    (`paths`, `branches`, `tags`). Read by indentation, like the jobs."""
    events, inside, event, field = {}, False, None, None
    for line in text.splitlines():
        if re.match(r"\S", line):
            inside = bool(re.match(r"[\"']?on[\"']?:", line))
            if inside and line.split(":", 1)[1].strip():
                sys.exit("error: `on:` is not a block")
        elif not inside or not line.strip() or line.lstrip().startswith("#"):
            continue
        elif key := re.match(r"  ([\w-]+):", line):
            event, field = events.setdefault(key.group(1), {}), None
        elif event is not None and (key := re.match(r"    ([\w-]+):\s*(.*)$", line)):
            field = event.setdefault(key.group(1), [])
            field += re.findall(r"[^\s,\[\]\"']+", key.group(2).split(" #")[0])
        elif field is not None and (item := re.match(r"      - (.*?)\s*$", line)):
            field.append(item.group(1).strip("'\""))
    return events


def path_matches(pattern, path):
    """Whether a `paths:` pattern of a workflow matches a file: `*` is
    anything but `/`, `**` anything. Other pattern characters are refused."""
    if re.search(r"[!?\[\]]", pattern):
        sys.exit(f"error: the path pattern `{pattern}` is not one this script reads")
    parts = re.split(r"(\*\*|\*)", pattern)
    regex = "".join(".*" if part == "**" else "[^/]*" if part == "*" else re.escape(part) for part in parts)
    return re.fullmatch(regex, path) is not None


def starts(events, event, files):
    """Whether a workflow with `events` starts for `event` (`pull_request`,
    or `push` to `main`) of a commit that changes `files`."""
    if event not in events:
        return False
    fields = events[event]
    if event == "push" and "main" not in fields.get("branches", ["main"] if "tags" not in fields else []):
        return False
    if unread := set(fields) - {"paths", "branches", "tags", "types"}:
        sys.exit(f"error: `{event}:` has {sorted(unread)}, which this script does not read")
    return "paths" not in fields or any(path_matches(pattern, path) for pattern in fields["paths"] for path in files)


def decide(condition, event, repo, macos):
    """Whether the condition of a job holds: terms joined by `&&`, each
    `always()` or a comparison of `github.event_name`, `github.repository`
    or `vars.MACOS_CI` with a text. Anything else is refused."""
    values = {"github.event_name": event, "github.repository": repo, "vars.MACOS_CI": "true" if macos else ""}
    holds = True
    for term in condition.split("&&"):
        term = term.strip()
        if term == "always()":
            continue
        compared = re.fullmatch(r"([\w.]+)\s*(==|!=)\s*'([^']*)'", term)
        if not compared or compared.group(1) not in values:
            sys.exit(f"error: the condition `{condition}` is not one this script decides")
        holds &= (values[compared.group(1)] == compared.group(3)) == (compared.group(2) == "==")
    return holds


def expected_jobs(workflows, event, files, repo, macos):
    """The jobs that a commit must have a check for: those of every
    workflow in `workflows` ({file: text}) that starts for `event` and
    `files`. Each as its workflow, a label, the pattern of its check names
    (a matrix value is any text; a job that calls a workflow is the prefix
    of the checks of that workflow) and whether it runs: its condition
    holds, and so does that of every job it needs, unless it has `always()`."""
    expected = []
    for file, text in sorted(workflows.items()):
        if not starts(workflow_events(text), event, files):
            continue
        jobs, names = workflow_jobs(text)
        calls = dict(re.findall(r"^  ([\w.-]+):\s*(?:#.*)?\n(?:    .*\n|\s*\n)*?    uses:\s*(\S+)", text, re.M))
        runs = job_runs(jobs, names, event, repo, macos)
        for key, name in names.items():
            pattern = pattern_of(name)
            called = workflows.get(os.path.basename(calls[key])) if key in calls else None
            if called is not None and calls[key].startswith("./"):
                # The jobs of the called workflow have conditions of their
                # own, decided for the event of the caller
                inner, inner_names = workflow_jobs(called)
                inner_runs = job_runs(inner, inner_names, event, repo, macos)
                for inner_name in inner_names.values():
                    expected.append({"workflow": file, "label": f"{name} / {inner_name}",
                                     "name": re.compile(pattern + " / " + pattern_of(inner_name) + r"( \(.+\))?"),
                                     "runs": runs[name] and inner_runs[inner_name]})
                continue
            if key in calls:
                pattern += " / .+"
            elif "${{" not in name:
                # GitHub adds the values of a matrix that the name leaves out
                pattern += r"( \(.+\))?"
            expected.append({"workflow": file, "label": name, "name": re.compile(pattern), "runs": runs[name]})
    return expected


def pattern_of(name):
    """The name of a job as a pattern: a matrix value is any text"""
    return re.sub(r"\\\$\\\{\\\{.*?\\\}\\\}", ".+", re.escape(name))


def job_runs(jobs, names, event, repo, macos):
    """Whether each job of a workflow runs: {name: bool}"""
    runs = {}
    for _ in jobs:
        for name, condition, needs in jobs:
            own = condition is None or decide(condition, event, repo, macos)
            needed = all(runs.get(names.get(key), True) for key in needs)
            runs[name] = own and (needed or (condition is not None and "always()" in condition))
    return runs


def read_workflows():
    """The workflows of this checkout: {file name: text}"""
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".github", "workflows")
    workflows = {}
    for path in sorted(glob.glob(os.path.join(root, "*.yml")) + glob.glob(os.path.join(root, "*.yaml"))):
        with open(path) as workflow:
            workflows[os.path.basename(path)] = workflow.read()
    return workflows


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
        if os.path.basename(path) == WORKFLOW:
            # Its job is no check of the commit that it gives the status of
            continue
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


def changed_files(repo, sha, event):
    """The files that decide which workflows start: those of the pull
    request with this head, or those of the commit pushed to `main`."""
    def api(path, jq):
        return subprocess.run(["gh", "api", "--paginate", f"repos/{repo}/{path}", "--jq", jq],
                              capture_output=True, text=True, check=True).stdout.split("\n")
    if event == "push":
        return [name for name in api(f"commits/{sha}?per_page=100", ".files[].filename") if name]
    pulls = [number for number in api(f"commits/{sha}/pulls", f'.[] | select(.head.sha == "{sha}") | .number') if number]
    if len(pulls) != 1:
        sys.exit(f"error: {sha} is the head of {len(pulls)} pull requests, not of one")
    return [name for name in api(f"pulls/{pulls[0]}/files?per_page=100", ".[].filename") if name]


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
    # The jobs of the workflows that start for the event (finding 6 of the
    # fourteenth review)
    workflows = {
        "ci.yml": "on:\n  push:\n    branches: [ main ]\n  pull_request:\njobs:\n"
                  "  test:\n    name: Unit (${{ matrix.name }})\n"
                  "  gds:\n    name: GDS\n    if: github.event_name != 'pull_request'\n"
                  "  after:\n    name: After\n    needs: gds\n",
        "editors.yml": "on:\n  push:\n    branches: [ main ]\n    paths:\n      - \"fpp*/**\"\n"
                       "      - Cargo.lock\n  pull_request:\n    paths: [ 'fpp*/**' ]\n  release:\n"
                       "    types: [ published ]\njobs:\n  nvim:\n    name: Neovim\n"
                       "  attach:\n    name: Attach\n    if: github.event_name == 'release' && "
                       "github.repository == 'fprime-community/fpp-tools'\n"
                       "  wheels:\n    name: Wheels\n    uses: ./.github/workflows/pip.yml\n",
        "release.yml": "on:\n  push:\n    tags:\n      - v*\njobs:\n  publish:\n    name: Publish\n",
    }

    def jobs(event, files):
        return expected_jobs(workflows, event, files, "lestarch-autobot/fpp-rust", False)

    def labels(event, files):
        return [(job["label"], job["runs"]) for job in jobs(event, files)]

    core, analysis = ["docs/x.md"], ["fpp_analysis/src/lib.rs"]
    assert labels("pull_request", core) == [("Unit (${{ matrix.name }})", True), ("GDS", False), ("After", False)]
    assert labels("push", core) == [("Unit (${{ matrix.name }})", True), ("GDS", True), ("After", True)]
    editors = [("Neovim", True), ("Attach", False), ("Wheels", True)]
    assert labels("pull_request", analysis)[3:] == editors, labels("pull_request", analysis)
    assert labels("push", ["Cargo.lock"])[3:] == editors and labels("pull_request", ["Cargo.lock"])[3:] == []
    assert not path_matches("fpp*/**", "scripts/fpp/x") and path_matches("editors/**", "editors/a/b.c")
    base = [run("Unit (linux)", "success")]
    on_pull = base + [run("GDS", "skipped"), run("After", "skipped")]
    on_push = base + [run("GDS", "success"), run("After", "success")]
    with_editors = [run("Neovim", "success"), run("Attach", "skipped"), run("Wheels / Wheel (linux)", "success")]

    def refused(runs, event, files):
        problems = verdict(green + runs, expected=jobs(event, files))[0]
        return [problem for problem in problems if not problem.startswith(tuple(SKIPPED_NAMES))]

    SKIPPED_NAMES = ["GDS:", "After:", "Attach:"]
    # (the names of this test are not in SKIPPED: their own skips are left
    # out above, so what is counted is what the event adds)
    assert refused(on_pull, "pull_request", core) == [], refused(on_pull, "pull_request", core)
    assert refused(on_push, "push", core) == []
    assert refused(on_pull + with_editors, "pull_request", analysis) == []
    planted_event = {
        "a job skipped on the event on which its condition holds": (on_pull, "push", core),
        "a workflow that never started": (on_pull, "pull_request", analysis),
        "a workflow without one of its jobs": (on_pull + with_editors[:1], "pull_request", analysis),
        "a workflow without the checks of the workflow it calls": (on_pull + with_editors[:2], "pull_request", analysis),
        "a matrix job without a check": (on_pull[1:], "pull_request", core),
    }
    for what, (runs, event, files) in planted_event.items():
        problems = verdict(green + runs, expected=jobs(event, files))[0]
        assert any("holds for this event" in problem or "no such check" in problem for problem in problems), \
            f"not refused: {what}"
    planted = {**planted, **planted_event}
    # A job of a called workflow has a condition of its own: skipped where
    # it does not hold and the job is listed, refused where it holds
    caller = "on:\n  pull_request:\njobs:\n  wheels:\n    name: tools\n    uses: ./.github/workflows/called.yml\n"
    called = ("on:\n  workflow_call:\njobs:\n  build:\n    name: Build\n"
              "  publish:\n    name: Attach the distributions to the release\n    if: github.event_name == 'release'\n")
    assert "Attach the distributions to the release" in SKIPPED
    of_call = expected_jobs({"caller.yml": caller, "called.yml": called}, "pull_request", core,
                            "lestarch-autobot/fpp-rust", False)
    attach = run("tools / Attach the distributions to the release", "skipped")
    assert verdict(green + [run("tools / Build", "success"), attach], expected=of_call)[0] == []
    problems = verdict(green + [run("tools / Build", "skipped"), attach], expected=of_call)[0]
    assert any("holds for this event" in problem for problem in problems), "not refused: a skipped job of a called workflow"
    assert verdict(green + [run("tools / Build", "success"), attach])[0] != [], "not refused: without the workflows"
    planted["a skipped job of a called workflow, whose condition holds"] = None
    # Every condition and trigger of the workflows of this checkout is read
    for event in ("pull_request", "push"):
        for macos in (True, False):
            expected_jobs(read_workflows(), event, ["Cargo.lock", "fpp_analysis/src/lib.rs"], "lestarch-autobot/fpp-rust", macos)
    # The status: a running check is waited for unless another has failed
    running = run(wheel, None, status="in_progress")
    assert state(verdict(green)[0]) == "success"
    assert state(verdict(green + [running])[0]) == "pending"
    assert state(verdict(green[:-1] + [running])[0]) == "pending", "a job that waits for a running job"
    states = {
        "a failed job beside a running one": green + [running, run("Pytest", "failure")],
        "a cancelled job beside a running one": green + [running, run("Pytest", "cancelled")],
        "a missing check when nothing runs": green[:-1],
        "a failed job": green + [run(wheel, "failure")],
    }
    for what, runs in states.items():
        assert state(verdict(runs)[0]) == "failure", f"no failure: {what}"
    missing = verdict(green + on_pull, expected=jobs("pull_request", analysis))[0]
    assert state(missing) == "failure", "no failure: a workflow that never started"
    # The workflow of the status is started by every other one
    listed = {"merge-head.yml": "name: Merge head\non:\n  workflow_run:\n    workflows: [ A ]\n",
              "a.yml": "name: A\non:\n  push:\n", "c.yml": "name: C\non:\n  schedule:\n"}
    audit_listed(listed)
    for what, change in {"a workflow that is not named": {"b.yml": "name: B\non:\n  pull_request:\n"},
                         "a name of no workflow": {"a.yml": "name: Z\non:\n  schedule:\n"},
                         "no such workflow": {"merge-head.yml": None}}.items():
        changed = {file: text for file, text in {**listed, **change}.items() if text is not None}
        try:
            audit_listed(changed)
        except SystemExit:
            continue
        sys.exit(f"error: not refused: {what}")
    planted = {**planted, **states, "a workflow that never started, as a status": None}
    print(f"self-test passed: {len(planted)} planted commits refused")
    audit()
    audit_listed(read_workflows())


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", default="lestarch-autobot/fpp-rust")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--event", choices=["pull_request", "push"],
                        help="what made CI run on the commit: the head of a pull request, or a push to main")
    parser.add_argument("--post", action="store_true",
                        help=f"write the verdict to the commit as the status `{CONTEXT}`; the exit status is then "
                             "that of writing it")
    parser.add_argument("--macos", choices=["true", "false"],
                        help="the repository variable MACOS_CI, for a caller that cannot read it")
    parser.add_argument("sha", nargs="?")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    if not args.sha or not args.event:
        parser.error("SHA and --event are required")
    pages = subprocess.run(
        ["gh", "api", "--paginate", "--slurp",
         f"repos/{args.repo}/commits/{args.sha}/check-runs?per_page=100"],
        capture_output=True, text=True, check=True,
    ).stdout
    runs = [run for page in json.loads(pages) for run in page["check_runs"]]
    macos = macos_ci(args.repo) if args.macos is None else args.macos == "true"
    print(f"macOS jobs of CI: {'on' if macos else 'off'} (repository variable MACOS_CI)")
    files = changed_files(args.repo, args.sha, args.event)
    expected = expected_jobs(read_workflows(), args.event, files, args.repo, macos)
    print(f"{args.event}, {len(files)} files changed: {len(expected)} jobs of "
          f"{len({job['workflow'] for job in expected})} workflows must have a check")
    problems, passed = verdict(runs, macos, expected)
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
    if args.post:
        result = state(problems)
        text = (f"{len(passed)} checks passed, {len(not_run)} skipped by design" if not problems
                else f"{len(problems)} checks did not run to a pass: {problems[0]}")[:140]
        subprocess.run(["gh", "api", "-X", "POST", f"repos/{args.repo}/statuses/{args.sha}",
                        "-f", f"state={result}", "-f", f"context={CONTEXT}", "-f", f"description={text}"],
                       stdout=subprocess.DEVNULL, check=True)
        print(f"{args.sha}: status `{CONTEXT}` is {result}")
        return
    if problems:
        sys.exit(f"{args.sha}: {len(problems)} checks did not run to a pass")
    for name in not_run:
        print(f"     skipped by design: {name}")
    print(f"{args.sha}: {len(passed)} checks passed, {len(not_run)} skipped by design, "
          "none cancelled, running or failed")


if __name__ == "__main__":
    main()
