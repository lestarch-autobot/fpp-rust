#!/usr/bin/env python3
"""Put each known defect back, one at a time, and require that its test fails.

A plant is a file `tests/plants/<group>/<name>.toml`:

  what    = "the defect, in a sentence"
  source  = "where it comes from (review, finding)"
  status  = "required"          # or "pending": no shipped test fails yet
  owner   = "WP-20"             # who makes a pending plant required
  file    = "path/of/the/file"  # from the root of the repository
  old     = '''text that occurs exactly once in the file'''
  new     = '''what replaces it'''
  test    = ["cargo", "test", "-p", "crate", "--test", "name"]
  expect  = ["name_of_a_test"]  # optional: tests that must be among the failed
  cwd     = "editors/nvim"      # optional: where the test runs

For each plant: the text is replaced in the work tree, the test runs, the
file is restored. The run fails when

  - a plant does not apply (`old` occurs zero times or more than once: the
    code moved, and the plant must move with it);
  - the test of a plant fails without it (the baseline: a failure then
    proves nothing);
  - the code does not build with a plant (no test ran);
  - a required plant is not caught: the test passes, or a test of `expect`
    is not among the failed;
  - the selection is empty: a group that `tests/plants` does not have, a
    shard `I/N` outside `1/N` to `N/N`, or a shard that no plant falls in
    (a run of nothing has shown nothing).

`--check-jobs` fails unless the jobs of `.github/workflows/plants.yml` run
every directory of `tests/plants`: each is the `--group` of a job, every
`--group` is a directory, a job that shards runs `1/N` to `N/N` of one
`N`, and each such job is needed by the job `Plants`.

A pending plant that is caught is reported (a warning in CI): give it the
test that catches it and make it required. One that is not caught is
listed with its owner. `--strict-pending` makes the first a failure.

usage: scripts/plants.py [--group G] [--shard I/N] [--list] [--strict-pending] [name ...]
       scripts/plants.py --check-jobs
       scripts/plants.py --self-test
"""

import argparse
import os
import pathlib
import re
import signal
import subprocess
import sys
import tempfile
import tomllib

ROOT = pathlib.Path(__file__).resolve().parent.parent
KEYS = {"what", "source", "status", "owner", "file", "old", "new", "test", "expect", "cwd"}
REQUIRED_KEYS = {"what", "source", "status", "owner", "file", "old", "new", "test"}
NOT_BUILT = re.compile(r"error: could not compile|^error\[E\d+\]", re.MULTILINE)


def load(root):
    """{name: plant} of every file of tests/plants, or the errors of the files."""
    plants, errors = {}, []
    for path in sorted((root / "tests" / "plants").glob("*/*.toml")):
        name = f"{path.parent.name}/{path.stem}"
        try:
            plant = tomllib.loads(path.read_text())
        except tomllib.TOMLDecodeError as error:
            errors.append(f"{name}: {error}")
            continue
        if set(plant) - KEYS or REQUIRED_KEYS - set(plant):
            errors.append(f"{name}: keys {sorted(set(plant) ^ KEYS - {'expect', 'cwd'})}")
        elif plant["status"] not in ("required", "pending"):
            errors.append(f"{name}: status {plant['status']}")
        elif plant["old"] == plant["new"]:
            errors.append(f"{name}: old and new are equal")
        else:
            plant["group"] = path.parent.name
            plants[name] = plant
    return plants, errors


def run_test(root, plant):
    """(status, output) of the test of a plant."""
    process = subprocess.run(
        plant["test"],
        cwd=root / plant.get("cwd", "."),
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        errors="replace",
    )
    return process.returncode, process.stdout


def failed_tests(output):
    return {line.split()[1] for line in output.splitlines() if line.startswith("test ") and line.endswith("FAILED")} | {
        line.strip().split()[0]
        for line in output.split("\nfailures:\n")[-1].splitlines()
        if line.startswith("    ") and "\nfailures:\n" in output
    }


def verdict(root, plant):
    """One of: caught, not caught, does not apply, does not build; and a detail."""
    path = root / plant["file"]
    try:
        original = path.read_bytes()
        text = original.decode()
    except (OSError, UnicodeDecodeError) as error:
        return "does not apply", str(error)
    count = text.count(plant["old"])
    if count != 1:
        return "does not apply", f"the old text occurs {count} times in {plant['file']}"
    try:
        path.write_bytes(text.replace(plant["old"], plant["new"]).encode())
        status, output = run_test(root, plant)
    finally:
        path.write_bytes(original)
    if status == 0:
        return "not caught", "the test passes"
    if NOT_BUILT.search(output):
        return "does not build", output[-600:]
    failed = failed_tests(output)
    missing = [e for e in plant.get("expect", []) if not any(f == e or f.endswith("::" + e) for f in failed)]
    if missing:
        return "not caught", f"not among the failed tests: {', '.join(missing)}"
    return "caught", f"{len(failed)} failed: {' '.join(sorted(failed)[:4])}" if failed else f"status {status}"


def run(root, plants, strict_pending, out=sys.stdout):
    """Run the plants; the number of failures of the run itself."""
    failures = 0
    annotate = os.environ.get("GITHUB_ACTIONS") == "true"
    baselines = {}
    for name, plant in plants.items():
        key = (tuple(plant["test"]), plant.get("cwd", "."))
        if key not in baselines:
            status, output = run_test(root, plant)
            baselines[key] = status
            if status != 0:
                print(f"BASELINE FAILS {' '.join(plant['test'])} (status {status})\n{output[-2000:]}", file=out, flush=True)
        if baselines[key] != 0:
            print(f"FAILED {name}: its test fails without the plant", file=out, flush=True)
            failures += 1
            continue
        result, detail = verdict(root, plant)
        required = plant["status"] == "required"
        if result in ("does not apply", "does not build"):
            bad = True
        elif required:
            bad = result != "caught"
        else:
            bad = strict_pending and result == "caught"
            if result == "caught" and annotate:
                print(f"::warning::plant {name} is pending and is caught: make it required ({detail})", file=out)
        label = "FAILED" if bad else "ok"
        note = "" if required else f" [pending, {plant['owner']}]"
        print(f"{label} {name}: {result}{note} ({detail.strip().splitlines()[-1][:200] if detail.strip() else ''})", file=out, flush=True)
        failures += bad
    return failures


def select(plants, group, shard, names):
    """(the plants chosen, None) or (None, why nothing can be chosen)."""
    unknown = [n for n in names if n not in plants]
    if unknown:
        return None, f"no such plant: {', '.join(unknown)}"
    groups = sorted({p["group"] for p in plants.values()})
    if group is not None and group not in groups:
        return None, f"no such group: {group} (tests/plants has {', '.join(groups) or 'none'})"
    chosen = {n: p for n, p in plants.items() if (group is None or p["group"] == group) and (not names or n in names)}
    if shard is not None:
        match = re.fullmatch(r"([0-9]+)/([0-9]+)", shard)
        index, count = (int(x) for x in match.groups()) if match else (0, 0)
        if not 1 <= index <= count:
            return None, f"no such shard: {shard} (I/N with 1 <= I <= N)"
        chosen = {n: p for i, (n, p) in enumerate(chosen.items()) if i % count == index - 1}
    if not chosen:
        return None, f"no plant is selected (group {group}, shard {shard}, names {' '.join(names) or 'none'})"
    return chosen, None


JOB = re.compile(r"^  ([A-Za-z0-9_-]+):[ \t]*$", re.MULTILINE)
COMMAND = re.compile(r"scripts/plants\.py\b([^\n]*)")


def matrix_list(body, key):
    found = re.search(rf"^\s+{key}:\s*\[([^\]\n]*)\]", body, re.MULTILINE)
    return [v.strip().strip("\"'") for v in found.group(1).split(",") if v.strip()] if found else None


def check_jobs(root):
    """What the jobs of plants.yml do not run of tests/plants, as sentences."""
    workflow = root / ".github" / "workflows" / "plants.yml"
    directories = sorted(p.name for p in (root / "tests" / "plants").iterdir() if p.is_dir())
    text = workflow.read_text() if workflow.is_file() else ""
    jobs_at = text.find("\njobs:")
    starts = [m for m in JOB.finditer(text) if m.start() > jobs_at >= 0]
    bodies = {m.group(1): text[m.end():(starts[i + 1].start() if i + 1 < len(starts) else len(text))] for i, m in enumerate(starts)}
    errors, run, running = [], set(), []
    for job, body in bodies.items():
        # A comment names the script without running it
        body = re.sub(r"(^|\s)#[^\n]*", "", body)
        for command in COMMAND.findall(body):
            if "--self-test" in command or "--check-jobs" in command:
                continue
            running.append(job)
            if re.search(r"^\s+(if|continue-on-error):", body, re.MULTILINE):
                errors.append(f"job {job}: runs plants under a condition or with continue-on-error")
            group = re.search(r"--group[ =]+(\$\{\{[^}\n]*\}\}|\S+)", command)
            if not group:
                errors.append(f"job {job}: `plants.py{command}` names no --group")
                continue
            groups = [group.group(1)]
            if groups[0].startswith("${{"):
                groups = matrix_list(body, "group") if "matrix.group" in groups[0] else None
                if not groups:
                    errors.append(f"job {job}: the groups of `{group.group(1)}` are not a list `group: [ ... ]` of the job")
                    continue
            for name in groups:
                if name not in directories:
                    errors.append(f"job {job}: --group {name} is no directory of tests/plants")
            run.update(groups)
            shard = re.search(r"--shard[ =]+(\$\{\{[^}\n]*\}\}|\S+)", command)
            if shard:
                shards = [shard.group(1)]
                if shards[0].startswith("${{"):
                    shards = (matrix_list(body, "shard") if "matrix.shard" in shards[0] else None) or []
                counts = {s.partition("/")[2] for s in shards}
                count = int(counts.pop()) if len(counts) == 1 and next(iter(counts)).isdigit() else 0
                if not count or sorted(shards) != sorted(f"{i}/{count}" for i in range(1, count + 1)):
                    errors.append(f"job {job}: the shards {shards} are not 1/N to N/N of one N")
    for name in directories:
        if name not in run:
            errors.append(f"tests/plants/{name}: no job of plants.yml runs --group {name}")
    needs = re.search(r"^\s+needs:\s*\[([^\]\n]*)\]", bodies.get("plants", ""), re.MULTILINE)
    needed = {n.strip() for n in needs.group(1).split(",")} if needs else set()
    for job in sorted(set(running) - needed):
        errors.append(f"job {job}: the job `plants` (the check `Plants`) does not need it")
    return errors


# ----------------------------------------------------------- the self-test

def self_test():
    cases = [
        # (name, status, old, new, expect, test, failures expected)
        ("caught", "required", "one", "two", None, None, 0),
        ("not-caught", "required", "kept", "KEPT", None, None, 1),
        ("pending-not-caught", "pending", "kept", "KEPT", None, None, 0),
        ("pending-caught", "pending", "one", "two", None, None, 0),
        ("absent", "required", "nowhere", "x", None, None, 1),
        ("twice", "required", "e", "x", None, None, 1),
        ("pending-absent", "pending", "nowhere", "x", None, None, 1),
        ("no-build", "required", "one", "error: could not compile", None, None, 1),
        ("the-named-test", "required", "one", "test a::b ... FAILED", ["b"], None, 0),
        ("another-test", "required", "one", "test a::c ... FAILED", ["b"], None, 1),
        ("baseline", "required", "one", "two", None, ["false"], 1),
    ]
    wrong = 0
    with tempfile.TemporaryDirectory() as scratch:
        root = pathlib.Path(scratch)
        (root / "tests" / "plants" / "g").mkdir(parents=True)
        (root / "code.txt").write_text("one\nkept\n")
        # The test: the first line is `one`; it prints the file, as a build
        # or libtest would
        test = ["sh", "-c", 'cat code.txt; test "$(head -1 code.txt)" = one']
        for name, status, old, new, expect, command, expected in cases:
            for stale in (root / "tests" / "plants" / "g").glob("*.toml"):
                stale.unlink()
            lines = [
                'what = "w"', 'source = "s"', f'status = "{status}"', 'owner = "o"', 'file = "code.txt"',
                f"old = '''{old}'''", f"new = '''{new}'''", f"test = {command or test!r}".replace("'", '"') if command else
                'test = ["sh", "-c", \'cat code.txt; test "$(head -1 code.txt)" = one\']',
            ]
            if expect:
                lines.append(f"expect = {expect!r}".replace("'", '"'))
            (root / "tests" / "plants" / "g" / f"{name}.toml").write_text("\n".join(lines) + "\n")
            plants, errors = load(root)
            with open(os.devnull, "w") as quiet:
                got = len(errors) + run(root, plants, False, quiet)
            if got != expected or (root / "code.txt").read_text() != "one\nkept\n":
                print(f"FAILED {name}: {got} failures, {expected} expected")
                wrong += 1
        with open(os.devnull, "w") as quiet:
            if run(root, load(root)[0] | {"g/x": dict(load(root)[0]["g/baseline"], status="pending", test=test)}, True, quiet) != 2:
                print("FAILED --strict-pending: a pending plant that is caught is accepted")
                wrong += 1
        (root / "tests" / "plants" / "g" / "bad.toml").write_text('what = "w"\n')
        if not load(root)[1]:
            print("FAILED a plant without its keys is accepted")
            wrong += 1
        # An empty selection is an error, not a run of nothing
        (root / "tests" / "plants" / "g" / "bad.toml").unlink()
        (root / "tests" / "plants" / "h").mkdir()
        for stem in ("g/a", "g/b", "g/c", "h/d"):
            (root / "tests" / "plants" / f"{stem}.toml").write_text(
                (root / "tests" / "plants" / "g" / "baseline.toml").read_text())
        plants = load(root)[0]
        selections = [
            # (group, shard, names, plants selected or why it is refused)
            (None, None, [], 5),
            ("g", None, [], 4),
            ("g", "2/2", [], 2),
            ("g", "4/4", [], 1),
            ("h", "1/1", [], 1),
            (None, None, ["g/a"], 1),
            ("nosuch", None, [], "no such group"),
            ("", None, [], "no such group"),
            ("g", "3/2", [], "no such shard"),
            ("g", "0/2", [], "no such shard"),
            ("g", "1/0", [], "no such shard"),
            ("g", "2", [], "no such shard"),
            ("g", "-1/2", [], "no such shard"),
            ("h", "2/2", [], "no plant is selected"),
            ("g", "40/40", [], "no plant is selected"),
            ("h", None, ["g/a"], "no plant is selected"),
            (None, None, ["g/nosuch"], "no such plant"),
        ]
        for group, shard, names, expected in selections:
            try:
                chosen, error = select(plants, group, shard, names)
            except (ArithmeticError, ValueError, AttributeError) as raised:
                chosen, error = None, f"raised {raised!r}"
            if (len(chosen) if chosen is not None else error and error[:len(str(expected))]) != expected:
                print(f"FAILED selection group {group!r} shard {shard!r} names {names}: {chosen and sorted(chosen)}, {error}")
                wrong += 1
        # The jobs of the workflow run every directory of tests/plants
        def workflow(rust="group: [ g ]", shards='shard: [ "1/2", "2/2" ]', other="--group h", needs="[ rust, other ]", extra=""):
            return f"""name: Plants
jobs:
  rust:
    strategy:
      matrix:
        {rust}
        {shards}
    steps:
      # scripts/plants.py --group comment
      - run: python3 scripts/plants.py --group ${{{{ matrix.group }}}} --shard ${{{{ matrix.shard }}}}
  other:
    steps:
      - run: python3 scripts/plants.py {other}
{extra}
  plants:
    needs: {needs}
    steps:
      - run: test
"""
        workflows = [
            ("as it must be", workflow(), 0),
            ("a directory that no job runs", workflow(other="--group g"), 1),
            ("a group that is no directory", workflow(rust="group: [ g, typo ]"), 1),
            ("a directory renamed", workflow(other="--group H"), 2),
            ("a shard above its count", workflow(shards='shard: [ "1/2", "3/2" ]'), 1),
            ("a shard left out", workflow(shards='shard: [ "1/3", "2/3" ]'), 1),
            ("shards of two counts", workflow(shards='shard: [ "1/2", "2/3" ]'), 1),
            ("no list of groups", workflow(rust="other: [ g ]"), 2),
            ("no group at all", workflow(other="--strict-pending"), 2),
            ("a job the check does not need", workflow(needs="[ rust ]"), 1),
            ("a job under a condition", workflow(extra="    if: github.event_name == 'schedule'"), 1),
            ("a step that may fail", workflow(extra="    continue-on-error: true"), 1),
            ("no job", "name: Plants\njobs:\n  plants:\n    steps:\n      - run: test\n", 2),
        ]
        (root / ".github" / "workflows").mkdir(parents=True)
        for name, text, expected in workflows:
            (root / ".github" / "workflows" / "plants.yml").write_text(text)
            got = check_jobs(root)
            if len(got) != expected:
                print(f"FAILED jobs, {name}: {len(got)} errors, {expected} expected: {got}")
                wrong += 1
        (root / ".github" / "workflows" / "plants.yml").unlink()
        if len(check_jobs(root)) != 2:
            print("FAILED jobs: a tree without the workflow is accepted")
            wrong += 1
    print(f"{len(cases) + 2 + len(selections) + len(workflows) + 1} cases, {wrong} failed")
    return 1 if wrong else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--group")
    parser.add_argument("--shard", metavar="I/N")
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--strict-pending", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--check-jobs", action="store_true")
    parser.add_argument("names", nargs="*")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    plants, errors = load(ROOT)
    for error in errors:
        print(f"error: {error}", file=sys.stderr)
    if args.check_jobs:
        problems = check_jobs(ROOT)
        for problem in problems:
            print(f"error: {problem}", file=sys.stderr)
        return 1 if errors or problems else 0
    chosen, refused = select(plants, args.group, args.shard, args.names)
    if refused:
        parser.error(refused)
    if args.list:
        for name, plant in chosen.items():
            print(f"{name}\t{plant['status']}\t{plant['owner']}\t{plant['what']}")
        return 1 if errors else 0
    dirty = subprocess.run(
        ["git", "status", "--porcelain", "--", *sorted({p["file"] for p in chosen.values()})],
        cwd=ROOT, capture_output=True, text=True,
    ).stdout
    if dirty:
        print(f"error: files of the plants have changes that are not committed:\n{dirty}", file=sys.stderr)
        return 1
    failures = len(errors) + run(ROOT, chosen, args.strict_pending)
    pending = sum(p["status"] == "pending" for p in chosen.values())
    print(f"# {len(chosen)} plants, {pending} pending, {failures} failures")
    return 1 if failures else 0


if __name__ == "__main__":
    # A run that is ended (a cancelled job) still takes its plant out
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(143))
    sys.exit(main())
