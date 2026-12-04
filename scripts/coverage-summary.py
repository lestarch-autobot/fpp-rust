#!/usr/bin/env python3
"""Print coverage per crate from the JSON summary of `cargo llvm-cov report`.

Usage: scripts/coverage-summary.py target/coverage/summary.json [--floor FILE]

A crate is the first directory of a source file below the repository root.
With --floor, fail if the line coverage of a crate is below the percentage
that FILE gives for it (lines of `<crate> <percent>`; `#` starts a comment).
"""

import collections
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
METRICS = ["lines", "functions", "regions", "branches"]


def main():
    data = json.loads(Path(sys.argv[1]).read_text())["data"][0]
    # crate -> metric -> [covered, count]
    totals = collections.defaultdict(lambda: {metric: [0, 0] for metric in METRICS})
    for file in data["files"]:
        path = Path(file["filename"])
        if not path.is_relative_to(ROOT):
            continue
        crate = path.relative_to(ROOT).parts[0]
        for metric in METRICS:
            summary = file["summary"].get(metric, {})
            totals[crate][metric][0] += summary.get("covered", 0)
            totals[crate][metric][1] += summary.get("count", 0)

    metrics = [m for m in METRICS if any(crate[m][1] for crate in totals.values())]
    print(f"{'crate':<22}" + "".join(f"{metric:>20}" for metric in metrics))
    overall = {metric: [0, 0] for metric in metrics}
    for crate in sorted(totals):
        print(f"{crate:<22}" + "".join(cell(totals[crate][metric]) for metric in metrics))
        for metric in metrics:
            overall[metric][0] += totals[crate][metric][0]
            overall[metric][1] += totals[crate][metric][1]
    print(f"{'all':<22}" + "".join(cell(overall[metric]) for metric in metrics))

    if len(sys.argv) == 4 and sys.argv[2] == "--floor":
        check_floor(Path(sys.argv[3]), {crate: totals[crate]["lines"] for crate in totals})


def percent(covered_and_count):
    covered, count = covered_and_count
    return 100.0 * covered / count if count else 100.0


def check_floor(path, lines):
    """Exit with an error if a crate has less line coverage than its floor."""
    failures = []
    for line in path.read_text().splitlines():
        line = line.split("#")[0].split()
        if not line:
            continue
        crate, floor = line[0], float(line[1])
        actual = percent(lines.get(crate, [0, 1]))
        if actual < floor:
            failures.append(f"  {crate}: {actual:.1f}% of lines covered, floor {floor:.1f}%")
    if failures:
        sys.exit(f"\nCoverage is below the floor of {path.name}:\n" + "\n".join(failures))
    print(f"\nEvery crate is at or above its floor ({path.name}).")


def cell(covered_and_count):
    covered, count = covered_and_count
    return f"{f'{covered}/{count}':>12} {percent(covered_and_count):6.1f}%"


if __name__ == "__main__":
    main()
