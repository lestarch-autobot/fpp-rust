#!/usr/bin/env python3
"""Print coverage per crate from the JSON summary of `cargo llvm-cov report`.

Usage: scripts/coverage-summary.py target/coverage/summary.json [--floor FILE]
       scripts/coverage-summary.py --self-test

A crate is the first directory of a source file below the repository root.
With --floor, fail if the line coverage of a crate is below the percentage
that FILE gives for it (lines of `<crate> <percent>`; `#` starts a comment).
A name with a `/` is a directory or file below the repository root instead,
e.g. `fpp_cpp_writer/src/topology 90`, so that a well-covered crate cannot
hide a module that no test reaches.

A floor is the measured coverage minus 2, rounded down (close-out of unit
F, finding 6.F1: `fpp_lsp_server 65` at 93 % measured let 2,280 lines lose
their tests). So the run also fails when a crate has no floor, and when
the floor of a crate is more than SLACK points below what is measured: the
message gives the floor to write. `--self-test` (CI, lint) plants each.
"""

import collections
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
METRICS = ["lines", "functions", "regions", "branches"]
#: How far below the measured coverage the floor of a crate may be, in points
SLACK = 5.0


def main():
    if sys.argv[1:] == ["--self-test"]:
        return self_test()
    data = json.loads(Path(sys.argv[1]).read_text())["data"][0]
    # crate -> metric -> [covered, count]
    totals = collections.defaultdict(lambda: {metric: [0, 0] for metric in METRICS})
    # source file, relative to the repository root -> [covered lines, lines]
    file_lines = {}
    for file in data["files"]:
        path = Path(file["filename"])
        if not path.is_relative_to(ROOT):
            continue
        crate = path.relative_to(ROOT).parts[0]
        lines = file["summary"].get("lines", {})
        file_lines[path.relative_to(ROOT)] = [lines.get("covered", 0), lines.get("count", 0)]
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
        crate_lines = {crate: totals[crate]["lines"] for crate in totals}
        check_floor(Path(sys.argv[3]), crate_lines, file_lines)


def percent(covered_and_count):
    covered, count = covered_and_count
    return 100.0 * covered / count if count else 100.0


def lines_below(directory, file_lines):
    """The [covered lines, lines] of the source files at or below a path."""
    below = [
        lines for file, lines in file_lines.items() if file.is_relative_to(directory)
    ]
    # No file: the floor names something that is gone, which must not pass
    return [sum(l[0] for l in below), sum(l[1] for l in below)] if below else [0, 1]


def check_floor(path, crate_lines, file_lines):
    """Exit with an error if a crate or a path has less line coverage than its floor."""
    failures = floor_failures(path.read_text(), crate_lines, file_lines)
    if failures:
        sys.exit(f"\nCoverage does not agree with the floors of {path.name}:\n" + "\n".join(failures))
    print(f"\nEvery crate and path is at or above its floor ({path.name}), no floor is "
          f"more than {SLACK:.0f} points below, and every crate has one.")


def floor_failures(text, crate_lines, file_lines):
    failures, floors = [], set()
    for line in text.splitlines():
        line = line.split("#")[0].split()
        if not line:
            continue
        name, floor = line[0], float(line[1])
        floors.add(name)
        if "/" in name:
            actual = percent(lines_below(Path(name), file_lines))
        else:
            actual = percent(crate_lines.get(name, [0, 1]))
        if actual < floor:
            failures.append(f"  {name}: {actual:.1f}% of lines covered, floor {floor:.1f}%")
        elif "/" not in name and actual - floor > SLACK:
            failures.append(f"  {name}: {actual:.1f}% of lines covered, floor {floor:.1f}%: "
                            f"more than {SLACK:.0f} points below, write {int(actual - 2)}")
    for name in sorted(set(crate_lines) - floors):
        actual = percent(crate_lines[name])
        failures.append(f"  {name}: {actual:.1f}% of lines covered and no floor, write {max(0, int(actual - 2))}")
    return failures


def self_test():
    crates = {"a": [931, 1000], "b": [0, 500]}
    files = {Path("a/src/x.rs"): [90, 100]}
    good = "a 91\nb 0\na/src/x.rs 60\n"
    assert floor_failures(good, crates, files) == [], floor_failures(good, crates, files)
    planted = {
        "a floor far below the measurement": good.replace("a 91", "a 65"),
        "a floor above the measurement": good.replace("a 91", "a 94"),
        "a crate without a floor": good.replace("b 0\n", ""),
        "a floor in a comment": good.replace("b 0", "# b 0"),
        "a path below its floor": good.replace("x.rs 60", "x.rs 95"),
        "a path that is gone": good + "a/src/gone 1\n",
    }
    for what, text in planted.items():
        if len(floor_failures(text, crates, files)) != 1:
            sys.exit(f"error: self-test: not refused, or not once: {what}")
    print(f"self-test passed: {len(planted)} planted floors refused")


def cell(covered_and_count):
    covered, count = covered_and_count
    return f"{f'{covered}/{count}':>12} {percent(covered_and_count):6.1f}%"


if __name__ == "__main__":
    main()
