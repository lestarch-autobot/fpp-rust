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
   - the passing tests must be exactly those of `baseline.txt`: a regression
     and an unrecorded pass both fail;
   - with `--base REF`, the baseline must contain the baseline at that commit;
   - `summary.txt` must be the matrix printed here.

Usage:
  scripts/conformance.py [--tool TOOL ...] [--base REF]
  scripts/conformance.py --update-baseline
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
    parser.add_argument("--update-baseline", action="store_true",
                        help="record the tests that pass now; refuses to drop a test")
    parser.add_argument("--update-manifest", action="store_true",
                        help="rewrite the manifest from a run of the reference tools "
                             "(target/reference/bin), which must pass every test")
    parser.add_argument("--no-baseline", action="store_true",
                        help="only report; do not compare with the baseline (coverage runs)")
    parser.add_argument("--base", metavar="REF",
                        help="also fail if a test of the baseline at this git commit is missing")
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


def check(results, summary, args):
    """Compare a run with the checked-in files; return the list of problems."""
    stale = ratchet.uninformative(ratchet.read_vacuous(), vacuous.STUBS)
    passing = {test for test, passed in results.items() if passed} - stale
    baseline = selected(ratchet.read_ids(ratchet.BASELINE), args.tool)
    problems = []

    def report(title, tests):
        if tests:
            problems.append(f"{len(tests)} {title}:\n  " + "\n  ".join(sorted(tests)))

    report("REGRESSIONS against the baseline", baseline - passing)
    report("tests pass that are not in the baseline (run --update-baseline and commit)",
           passing - baseline)
    if args.base:
        report(f"tests of the baseline at {args.base} were removed",
               selected(ratchet.baseline_at(args.base), args.tool) - baseline - stale)
    if not args.tool and (not ratchet.SUMMARY.exists() or ratchet.SUMMARY.read_text() != summary):
        problems.append(f"{ratchet.SUMMARY} is out of date (run --update-baseline and commit)")
    return problems


def update_baseline(results, summary):
    stale = ratchet.uninformative(ratchet.read_vacuous(), vacuous.STUBS)
    passing = {test for test, passed in results.items() if passed} - stale
    dropped = sorted(ratchet.read_ids(ratchet.BASELINE) - passing - stale)
    if dropped:
        sys.exit("error: these tests of the baseline no longer pass; fix them instead of "
                 "dropping them:\n  " + "\n  ".join(dropped))
    ratchet.write_ids(ratchet.BASELINE, ratchet.BASELINE_HEADER, passing)
    ratchet.SUMMARY.write_text(summary)
    print(f"Baseline updated: {ratchet.BASELINE}, {ratchet.SUMMARY}")


def main():
    args = parse_args()
    if args.update_manifest:
        update_manifest(args.jobs)
        return
    if args.update_baseline and args.tool:
        sys.exit("error: --update-baseline needs a full run (no --tool)")

    results = run_reference(args)
    known_vacuous = ratchet.read_vacuous()
    summary = ratchet.matrix("reference tests", results, known_vacuous)
    extra = run_supplemental(args)
    summary += "\n" + ratchet.matrix("supplemental tests", extra, known_vacuous)
    results.update(extra)
    print(summary)

    args.results.parent.mkdir(parents=True, exist_ok=True)
    args.results.write_text("".join(
        f"{'PASSED' if passed else 'FAILED'} {test}\n" for test, passed in sorted(results.items())))
    print(f"Status of every test: {args.results}")

    if args.update_baseline:
        update_baseline(results, summary)
    elif not args.no_baseline:
        problems = check(results, summary, args)
        if problems:
            sys.exit("\n" + "\n\n".join(problems))
        print("\nThe passing tests are exactly the baseline.")


if __name__ == "__main__":
    main()
