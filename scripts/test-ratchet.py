#!/usr/bin/env python3
"""Check that the conformance ratchet fails when it must, and that
`scripts/supplemental.py` runs a test named on its command line.

Each mutation changes one supplemental test of the work tree (or the list of
known failures), runs `scripts/conformance.py --tool TOOL --base HEAD` and
expects it to fail with the message of the rule that the mutation breaks. The
work tree is restored after every mutation. Run it on a clean work tree with
the release build of the tools: `HEAD` is what the mutations are compared
with.

Usage:
  scripts/test-ratchet.py
"""

import shutil
import subprocess
import sys

import ratchet
import supplemental

TOOL = "fpp-check"
TEST = "adv_semantic1_fpp"
TEST_ID = f"{ratchet.SUPPLEMENTAL}{TOOL}/{TEST}"
DIRECTORY = supplemental.TESTS / TOOL / TEST
SCRATCH = ratchet.ROOT / "target" / "conformance" / "ratchet-test"


def conformance():
    """Run the conformance check of TOOL against HEAD; return (status, output)."""
    run = subprocess.run(
        [sys.executable, str(ratchet.ROOT / "scripts" / "conformance.py"), "--tool", TOOL,
         "--base", "HEAD", "--results", str(SCRATCH / "results.txt")],
        capture_output=True, text=True, check=False)
    return run.returncode, run.stdout + run.stderr


def run_one_supplemental_test():
    """Run `scripts/supplemental.py` on TEST alone; return whether it reports
    that test, and only that test, as passed."""
    run = subprocess.run(
        [sys.executable, str(ratchet.ROOT / "scripts" / "supplemental.py"), f"{TOOL}/{TEST}"],
        capture_output=True, text=True, check=False)
    passed = (run.returncode == 0 and f"PASSED {TOOL}/{TEST}\n" in run.stdout
              and "1 of 1 supplemental tests passed" in run.stdout)
    if not passed:
        print(run.stdout + run.stderr)
    return passed


def list_as_known_failure():
    with ratchet.KNOWN_FAILURES.open("a") as known:
        known.write(TEST_ID + "\n")


def break_expected_output():
    with (DIRECTORY / "expected" / "stdout").open("a") as stdout:
        stdout.write("not the output of the tool\n")


def make_vacuous():
    """A model without errors: the tool prints nothing and succeeds, as a tool
    that does nothing would."""
    for path in DIRECTORY.glob("*.fpp"):
        path.write_text("constant a = 1\n")
    expected = DIRECTORY / "expected"
    (expected / "stdout").write_text("")
    (expected / "stderr").write_text("")
    (expected / "status").write_text("0\n")


def break_and_list():
    break_expected_output()
    list_as_known_failure()


MUTATIONS = [
    ("a passing test fails", break_expected_output,
     "REGRESSIONS: tests fail that are not known failures"),
    ("a passing test is listed as a known failure", list_as_known_failure,
     "known failures pass or do not exist"),
    ("a passing test is deleted", lambda: shutil.rmtree(DIRECTORY),
     "were deleted or made known failures"),
    ("a passing test is broken and listed", break_and_list,
     "were deleted or made known failures"),
    ("a real pass is made vacuous", make_vacuous,
     "are vacuous now"),
]


def main():
    SCRATCH.mkdir(parents=True, exist_ok=True)
    status, output = conformance()
    if status != 0:
        sys.exit(f"error: the run without a mutation fails:\n{output}")
    saved_test = SCRATCH / "saved-test"
    saved_known = SCRATCH / "saved-known-failures.txt"
    selected = run_one_supplemental_test()
    print(f"{'PASSED' if selected else 'FAILED'} supplemental.py runs one selected test")
    failures = 0 if selected else 1
    for name, mutate, message in MUTATIONS:
        shutil.rmtree(saved_test, ignore_errors=True)
        shutil.copytree(DIRECTORY, saved_test, symlinks=True)
        shutil.copy(ratchet.KNOWN_FAILURES, saved_known)
        try:
            mutate()
            status, output = conformance()
        finally:
            shutil.rmtree(DIRECTORY, ignore_errors=True)
            shutil.copytree(saved_test, DIRECTORY, symlinks=True)
            shutil.copy(saved_known, ratchet.KNOWN_FAILURES)
        caught = status != 0 and f"{message}" in output and TEST_ID in output
        print(f"{'PASSED' if caught else 'FAILED'} {name}")
        if not caught:
            failures += 1
            print(output)
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
