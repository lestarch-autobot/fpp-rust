#!/usr/bin/env python3
"""Print coverage per crate from the JSON summary of `cargo llvm-cov report`.

Usage: scripts/coverage-summary.py target/coverage/summary.json

A crate is the first directory of a source file below the repository root.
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


def cell(covered_and_count):
    covered, count = covered_and_count
    percent = 100.0 * covered / count if count else 100.0
    return f"{f'{covered}/{count}':>12} {percent:6.1f}%"


if __name__ == "__main__":
    main()
