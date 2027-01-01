#!/usr/bin/env python3
"""Run the reference FPP test suites, as written, against the Rust tools.

1. The reference suites (`reference/fpp/compiler/tools/<tool>/test/**/run`)
   run unmodified in a scratch copy with `compiler/bin` pointing at our
   binaries (scripts/reference_suites.py).
2. The supplemental tests of this repository (`tests/supplemental`) run after
   them (scripts/supplemental.py); their ids start with `supplemental/`.
3. The result is checked against the files in `conformance/`
   (scripts/ratchet.py):
   - every test of `manifest.txt` must report; one that does not has failed;
   - the failing tests must be exactly those of `known-failures.txt`: a
     regression fails, and so does a pass that is still listed;
   - every test that the base commit requires to pass (its tests without its
     known failures) must still exist and pass, and must not have become
     vacuous. The base is `--base REF`, by default the commit where the
     branch left `origin/main`.
4. The tests that a tool doing nothing passes are measured (scripts/vacuous.py)
   and counted apart in the pass matrix, which is printed and written next to
   the results (`target/conformance/summary.txt`). Neither is checked in.

Usage:
  scripts/conformance.py [--tool TOOL ...] [--base REF]
  scripts/conformance.py --update-known-failures
  scripts/conformance.py --update-manifest     (needs the reference tools)
"""

import argparse
import os
import subprocess
import sys
from pathlib import Path

import ratchet
import reference_suites
import supplemental
import vacuous

ROOT = ratchet.ROOT
REFERENCE_BIN = ROOT / "target" / "reference" / "bin"


NEW_KNOWN_FAILURES = ratchet.ROOT / "target" / "conformance" / "new-known-failures.txt"
CHANGED_EXPECTED = ratchet.ROOT / "target" / "conformance" / "changed-expected.txt"

def parse_args():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--bin-dir", type=Path, default=ROOT / "target" / "release",
                        help="directory holding the tools under test (default: target/release)")
    parser.add_argument("--tool", action="append", default=[],
                        help="run only the tests of this tool, e.g. fpp-check (repeatable)")
    parser.add_argument("--update-known-failures", action="store_true",
                        help="remove the tests that pass now from the known failures, and "
                             "add failing tests that the base (--base, default origin/main) "
                             "does not require to pass")
    parser.add_argument("--update-manifest", action="store_true",
                        help="rewrite the manifest from a run of the reference tools "
                             "(target/reference/bin), which must pass every test")
    parser.add_argument("--no-check", action="store_true",
                        help="only report; do not compare with the known failures (coverage runs)")
    parser.add_argument("--base", metavar="REF",
                        help="the git commit whose passing tests must keep passing and stay "
                             "real passes (default: the merge base with origin/main)")
    parser.add_argument("--jobs", type=int, default=None,
                        help="number of suites to run in parallel (default: one per CPU)")
    parser.add_argument("--results", type=Path, default=ROOT / "target" / "conformance" / "results.txt",
                        help="where to write the status of every test")
    return parser.parse_args()


def update_manifest(jobs):
    """Rewrite the manifest with the tests that the reference tools run."""
    if subprocess.run([str(ROOT / "scripts" / "check-reference-jdk.sh")], check=False).returncode:
        sys.exit(1)
    results = reference_suites.run_all(REFERENCE_BIN, jobs=jobs)
    failed = sorted(test for test, passed in results.items() if not passed)
    if failed:
        sys.exit("error: the reference tools fail reference tests; not a valid manifest:\n  "
                 + "\n  ".join(failed))
    ratchet.write_ids(ratchet.MANIFEST, ratchet.MANIFEST_HEADER, results)
    print(f"Manifest updated: {len(results)} tests in {ratchet.MANIFEST}")


def selected(tests, tools):
    return {test for test in tests if not tools or ratchet.tool_of(test) in tools}


def run_reference(args):
    """Results of the reference suites: one entry per test of the manifest."""
    manifest = selected(ratchet.read_ids(ratchet.MANIFEST), args.tool)
    reported = reference_suites.run_all(args.bin_dir, args.tool, args.jobs)
    unknown = sorted(reported.keys() - manifest)
    if unknown:
        sys.exit("error: tests that are not in the manifest reported a result; if the reference "
                 "pin moved, run --update-manifest:\n  " + "\n  ".join(unknown))
    silent = sorted(manifest - reported.keys())
    if silent:
        print(f"{len(silent)} tests reported no result (their suite died); counted as failed.\n")
    return {test: reported.get(test, False) for test in manifest}


def run_supplemental(args):
    """Run the supplemental tests; return {test: passed}, the tests that
    differ only in the frames of a JVM stack trace, and the tests that were
    not run because their expected output is not for this platform."""
    supplemental.check_option_errors()
    deviations, skipped = set(), set()
    results = supplemental.run_all(args.bin_dir.resolve(), tools=args.tool,
                                   deviations=deviations, skipped=skipped)
    return ({ratchet.SUPPLEMENTAL + test: passed for test, passed in results.items()},
            {ratchet.SUPPLEMENTAL + test for test in deviations},
            {ratchet.SUPPLEMENTAL + test for test in skipped})


def became_vacuous(base, required, known_vacuous, args):
    """The tests among `required` (those that the commit `base` requires to
    pass) that a stub passes now and did not pass at `base`."""
    vacuous_now = required & known_vacuous.keys()
    supplemental_tests = {test for test in vacuous_now if test.startswith(ratchet.SUPPLEMENTAL)}
    reference_tests = vacuous_now - supplemental_tests
    base_pin = ratchet.reference_pin(base)
    # With the same pin the reference tests are the same: none became vacuous.
    # After a pin move, the stubs run the suites of the pin of the base.
    if reference_tests and base_pin:
        print(f"The reference pin moved since {base}: measuring the vacuous tests of {base_pin}.")
        reference_tests -= vacuous.measure_reference_at(base_pin, args.tool, args.jobs)
    else:
        reference_tests = set()
    if supplemental_tests:
        supplemental_tests -= vacuous.measure_supplemental_at(base, supplemental_tests)
    return reference_tests | supplemental_tests


def check(results, deviations, stale, known_vacuous, args, skipped=frozenset()):
    """Compare a run with the checked-in files; return the list of problems.
    `deviations` are the tests that differ only in the frames of a JVM stack
    trace. `stale` are the tests that no tool can fail: they are not evidence,
    so they may be listed or not. `known_vacuous` are the tests a stub passes.
    `skipped` are the tests that were not run because their expected output is
    not for this platform: they exist, and say nothing here."""
    failing = {test for test, passed in results.items() if not passed} - deviations
    known = selected(ratchet.read_ids(ratchet.KNOWN_FAILURES), args.tool)
    problems = []

    def report(title, tests):
        if tests:
            problems.append(f"{len(tests)} {title}:\n  " + "\n  ".join(sorted(tests)))

    report("REGRESSIONS: tests fail that are not known failures", failing - known)
    report("known failures pass or do not exist (run --update-known-failures and commit)",
           known - failing - stale - skipped)
    listed = selected(ratchet.read_ids(ratchet.DEVIATIONS), args.tool)
    report("REGRESSIONS: tests listed as differing only in the frames of a JVM stack "
           "trace now differ in more", listed & failing)
    report("tests differ only in the frames of a JVM stack trace and are not listed "
           "(run --update-known-failures and commit)", deviations - listed)
    report("tests listed as JVM stack-trace deviations pass or do not exist (run "
           "--update-known-failures and commit)", listed - deviations - failing - skipped)
    problems.extend(ratchet.check_platforms())
    problems.extend(ratchet.check_java_options())
    base = args.base or ratchet.default_base()
    required = ratchet.must_pass_at(base) if base else None
    if required is None:
        unchecked = (f"No base commit with a list of known failures ({base or 'no origin/main'}): "
                     "deleted tests, changed tests and passes that became vacuous are not detected")
        if os.environ.get("GITHUB_ACTIONS"):
            # In CI the base is known: without it the rules below are off
            problems.append(f"{unchecked}. CI must name a usable base (--base)")
        else:
            print(unchecked + ".")
    else:
        required = selected(required, args.tool)
        base_deviations = selected(ratchet.deviations_at(base), args.tool)
        changed_inputs, changed_expected = ratchet.changed_tests(base)
        report(f"tests that pass or are JVM stack-trace deviations at {base} have other "
               "inputs or arguments now: that is another test, add it under a new id and "
               "keep this one", (required | base_deviations) & changed_inputs)
        changed_expected = sorted(selected(changed_expected, args.tool))
        CHANGED_EXPECTED.parent.mkdir(parents=True, exist_ok=True)
        CHANGED_EXPECTED.write_text("".join(test + "\n" for test in changed_expected))
        if changed_expected:
            # Allowed (the pin moves, a known failure is corrected), but never
            # silent; the Differential check regenerates them from the reference.
            print(f"{len(changed_expected)} tests have another expected output than at {base}:\n  "
                  + "\n  ".join(changed_expected))
        report(f"tests that pass at {base} were deleted or made known failures",
               required - (results.keys() - failing) - stale - skipped)
        report(f"tests that are JVM stack-trace deviations at {base} were deleted or made "
               "known failures",
               base_deviations - (results.keys() - failing) - skipped)
        added = sorted(known - ratchet.known_failures_at(base))
        NEW_KNOWN_FAILURES.parent.mkdir(parents=True, exist_ok=True)
        NEW_KNOWN_FAILURES.write_text("".join(test + "\n" for test in added))
        if added:
            # Allowed (a new test may fail), but never silent: CI shows them.
            print(f"{len(added)} known failures are new since {base}:\n  " + "\n  ".join(added))
        new = {test for test in results.keys() - ratchet.supplemental_tests_at(base)
               if test.startswith(ratchet.SUPPLEMENTAL)}
        # A renamed test is a test of the base under another id
        new -= {renamed for _, renamed in ratchet.renames()}
        report(f"families of supplemental tests that are new since {base} are mostly vacuous "
               f"(a tool that does nothing passes the tests; {ratchet.VACUITY_FLOOR.name})",
               ratchet.hollow_families(new, known_vacuous, ratchet.vacuity_floors()))
        hollow = became_vacuous(base, required, known_vacuous, args)
        real_passes = {test for test, passed in results.items() if passed} - known_vacuous.keys()
        emptied, wrong = ratchet.check_emptied(base, hollow, real_passes, args.tool)
        report(f"new lines of {ratchet.EMPTIED.name} are wrong", wrong)
        if emptied:
            print(f"{len(emptied)} tests are vacuous since the reference pin moved "
                  f"({ratchet.EMPTIED.name}):\n  " + "\n  ".join(sorted(emptied)))
        report(f"tests that are real passes at {base} are vacuous now (a tool that does "
               "nothing passes them)", hollow - emptied)
    return problems


def update_known_failures(results, deviations, base):
    """Rewrite the lists: the tests that fail now, and those that differ only
    in the frames of a JVM stack trace. Refuses to list a test that the commit
    `base` requires to pass, and to list as failing one that was a deviation."""
    failing = {test for test, passed in results.items() if not passed} - deviations
    regressions = sorted(failing & (ratchet.must_pass_at(base) or set()))
    if regressions:
        sys.exit(f"error: these tests pass at {base} and fail now; fix them instead of "
                 "listing them:\n  " + "\n  ".join(regressions))
    worse = sorted(ratchet.read_ids(ratchet.DEVIATIONS) & failing)
    if worse:
        sys.exit("error: these tests differed only in the frames of a JVM stack trace "
                 "and now differ in more; fix them:\n  " + "\n  ".join(worse))
    ratchet.write_ids(ratchet.KNOWN_FAILURES, ratchet.KNOWN_FAILURES_HEADER, failing)
    ratchet.write_ids(ratchet.DEVIATIONS, ratchet.DEVIATIONS_HEADER, deviations)
    print(f"Known failures updated: {len(failing)} tests in {ratchet.KNOWN_FAILURES}")


def main():
    args = parse_args()
    supplemental.pin_locale()
    if args.update_manifest:
        update_manifest(args.jobs)
        return
    if args.update_known_failures and args.tool:
        sys.exit("error: --update-known-failures needs a full run (no --tool)")

    # The stubs first: the scratch copy then holds the output of the real tools.
    known_vacuous = vacuous.measure(args.tool, args.jobs)
    results = run_reference(args)
    summary = ratchet.matrix("reference tests", results, known_vacuous)
    extra, deviations, skipped = run_supplemental(args)
    summary += "\n" + ratchet.matrix("supplemental tests", extra, known_vacuous)
    failures = sum(not passed for passed in extra.values()) - len(deviations)
    summary += (f"\nsupplemental tests that do not pass: {len(deviations)} differ only in the "
                f"frames of a JVM stack trace, {failures} fail\n"
                f"supplemental tests not run, not for this platform "
                f"({supplemental.this_platform()}): {len(skipped)}\n")
    results.update(extra)
    print(summary)

    args.results.parent.mkdir(parents=True, exist_ok=True)
    args.results.write_text("".join(
        f"{'PASSED' if passed else 'DEVIATION' if test in deviations else 'FAILED'} {test}\n"
        for test, passed in sorted(results.items())))
    summary_file = args.results.with_name(args.results.name.replace("results", "summary"))
    summary_file.write_text(summary)
    vacuous_file = args.results.with_name(args.results.name.replace("results", "vacuous"))
    vacuous_file.write_text("".join(
        f"{test} {' '.join(sorted(stubs))}\n" for test, stubs in sorted(known_vacuous.items())))
    print(f"Status of every test: {args.results}; the matrix above: {summary_file}; "
          f"the vacuous tests: {vacuous_file}")

    stale = ratchet.uninformative(known_vacuous, vacuous.STUBS)
    if args.update_known_failures:
        if skipped:
            sys.exit("error: --update-known-failures needs every test: "
                     f"{len(skipped)} are not for this platform")
        update_known_failures(results, deviations,
                              args.base or ratchet.default_base() or "origin/main")
    elif not args.no_check:
        problems = check(results, deviations, stale, known_vacuous, args, skipped)
        if problems:
            sys.exit("\n" + "\n\n".join(problems))
        print("\nThe failing tests are exactly the known failures.")


if __name__ == "__main__":
    main()
