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
   - with `--base REF`, every test that the commit REF requires to pass (its
     tests without its known failures) must still exist and pass.
4. The tests that a tool doing nothing passes are measured (scripts/vacuous.py)
   and counted apart in the pass matrix, which is printed and written next to
   the results (`target/conformance/summary.txt`). Neither is checked in.

Usage:
  scripts/conformance.py [--tool TOOL ...] [--base REF]
  scripts/conformance.py --update-known-failures
  scripts/conformance.py --update-manifest     (needs the reference tools)
"""

import argparse
import sys
from pathlib import Path

import ratchet
import reference_suites
import supplemental
import vacuous

ROOT = ratchet.ROOT
REFERENCE_BIN = ROOT / "target" / "reference" / "bin"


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
                        help="also fail if a test that this git commit requires to pass does not")
    parser.add_argument("--jobs", type=int, default=None,
                        help="number of suites to run in parallel (default: one per CPU)")
    parser.add_argument("--results", type=Path, default=ROOT / "target" / "conformance" / "results.txt",
                        help="where to write the status of every test")
    return parser.parse_args()


def update_manifest(jobs):
    """Rewrite the manifest with the tests that the reference tools run."""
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
    supplemental.check_option_errors()
    results = supplemental.run_all(args.bin_dir.resolve())
    return {ratchet.SUPPLEMENTAL + test: results[test]
            for test in selected(results, args.tool)}


def check(results, stale, args):
    """Compare a run with the checked-in files; return the list of problems.
    `stale` are the tests that no tool can fail: they are not evidence, so
    they may be listed or not."""
    failing = {test for test, passed in results.items() if not passed}
    known = selected(ratchet.read_ids(ratchet.KNOWN_FAILURES), args.tool)
    problems = []

    def report(title, tests):
        if tests:
            problems.append(f"{len(tests)} {title}:\n  " + "\n  ".join(sorted(tests)))

    report("REGRESSIONS: tests fail that are not known failures", failing - known)
    report("known failures pass or do not exist (run --update-known-failures and commit)",
           known - failing - stale)
    if args.base:
        required = ratchet.must_pass_at(args.base)
        if required is None:
            print(f"{args.base} has no list of known failures: nothing to compare with.")
        else:
            report(f"tests that pass at {args.base} were deleted or made known failures",
                   selected(required, args.tool) - (results.keys() - failing) - stale)
    return problems


def update_known_failures(results, base):
    """Rewrite the list: the tests that fail now. Refuses to list a test that
    the commit `base` requires to pass."""
    failing = {test for test, passed in results.items() if not passed}
    regressions = sorted(failing & (ratchet.must_pass_at(base) or set()))
    if regressions:
        sys.exit(f"error: these tests pass at {base} and fail now; fix them instead of "
                 "listing them:\n  " + "\n  ".join(regressions))
    ratchet.write_ids(ratchet.KNOWN_FAILURES, ratchet.KNOWN_FAILURES_HEADER, failing)
    print(f"Known failures updated: {len(failing)} tests in {ratchet.KNOWN_FAILURES}")


def main():
    args = parse_args()
    if args.update_manifest:
        update_manifest(args.jobs)
        return
    if args.update_known_failures and args.tool:
        sys.exit("error: --update-known-failures needs a full run (no --tool)")

    # The stubs first: the scratch copy then holds the output of the real tools.
    known_vacuous = vacuous.measure(args.tool, args.jobs)
    results = run_reference(args)
    summary = ratchet.matrix("reference tests", results, known_vacuous)
    extra = run_supplemental(args)
    summary += "\n" + ratchet.matrix("supplemental tests", extra, known_vacuous)
    results.update(extra)
    print(summary)

    args.results.parent.mkdir(parents=True, exist_ok=True)
    args.results.write_text("".join(
        f"{'PASSED' if passed else 'FAILED'} {test}\n" for test, passed in sorted(results.items())))
    summary_file = args.results.with_name(args.results.name.replace("results", "summary"))
    summary_file.write_text(summary)
    vacuous_file = args.results.with_name(args.results.name.replace("results", "vacuous"))
    vacuous_file.write_text("".join(
        f"{test} {' '.join(sorted(stubs))}\n" for test, stubs in sorted(known_vacuous.items())))
    print(f"Status of every test: {args.results}; the matrix above: {summary_file}; "
          f"the vacuous tests: {vacuous_file}")

    stale = ratchet.uninformative(known_vacuous, vacuous.STUBS)
    if args.update_known_failures:
        update_known_failures(results, args.base or "origin/main")
    elif not args.no_check:
        problems = check(results, stale, args)
        if problems:
            sys.exit("\n" + "\n\n".join(problems))
        print("\nThe failing tests are exactly the known failures.")


if __name__ == "__main__":
    main()
