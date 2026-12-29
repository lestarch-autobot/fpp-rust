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
    is not among the failed.

A pending plant that is caught is reported (a warning in CI): give it the
test that catches it and make it required. One that is not caught is
listed with its owner. `--strict-pending` makes the first a failure.

usage: scripts/plants.py [--group G] [--shard I/N] [--list] [--strict-pending] [name ...]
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
    print(f"{len(cases) + 2} cases, {wrong} failed")
    return 1 if wrong else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--group")
    parser.add_argument("--shard", metavar="I/N")
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--strict-pending", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("names", nargs="*")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    plants, errors = load(ROOT)
    for error in errors:
        print(f"error: {error}", file=sys.stderr)
    unknown = [n for n in args.names if n not in plants]
    if unknown:
        parser.error(f"no such plant: {', '.join(unknown)}")
    chosen = {
        n: p for n, p in plants.items()
        if (not args.group or p["group"] == args.group) and (not args.names or n in args.names)
    }
    if args.shard:
        index, count = (int(x) for x in args.shard.split("/"))
        chosen = {n: p for i, (n, p) in enumerate(chosen.items()) if i % count == index - 1}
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
