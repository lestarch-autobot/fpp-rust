#!/usr/bin/env python3
"""Time and memory of `fpp-from-xml` on a large document, against the
reference on the JVM.

usage: scripts/bench-from-xml.py [--items N] [--runs N] [--max-ratio R]
           [--native DIR] [--max-native-ratio R]

Writes an XML enumeration of N constants (default 700,000, about 50 MB) to
target/bench, translates it with both tools, checks that the outputs are
identical, and prints the best wall-clock time and the peak resident memory
of each. With --max-ratio R it fails unless the time and the memory of
fpp-rust are both at most R times those of the reference on the JVM. The
memory is the peak resident set size of the process (`%M` of GNU time): the
most memory that it held at any moment, not an average.

With --native DIR the native image of the reference in DIR
(scripts/build-reference-native.sh) is measured too, and --max-native-ratio R
fails unless fpp-rust needs at most R times its time and its memory.

Needs the reference tools (scripts/fetch-reference.sh), a release build, and
GNU time.
"""

import argparse
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RUST = Path(os.environ.get("FPP_RUST_BIN", ROOT / "target" / "release")) / "fpp-from-xml"
SCALA = Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target" / "reference" / "bin")) / "fpp-from-xml"
SCRATCH = ROOT / "target" / "bench"


def write_enum(path, items):
    with path.open("w") as out:
        out.write('<?xml version="1.0" encoding="UTF-8"?>\n<enum name="Big" namespace="Bench">\n')
        for index in range(items):
            out.write(f'  <item name="CONSTANT_{index}" value="{index}" comment="The constant {index}"/>\n')
        out.write("</enum>\n")


def measure(tool, document, output, runs):
    """(best seconds, peak megabytes) of `runs` translations."""
    env = {key: value for key, value in os.environ.items() if key != "JDK_JAVA_OPTIONS"}
    best = []
    for _ in range(runs):
        with output.open("wb") as out:
            done = subprocess.run(["/usr/bin/time", "-f", "%e %M", str(tool), document.name],
                                  cwd=document.parent, stdout=out, stderr=subprocess.PIPE,
                                  env=env, check=False, text=True)
        if done.returncode != 0:
            sys.exit(f"error: {tool} failed:\n{done.stderr[-2000:]}")
        seconds, kilobytes = done.stderr.split()[-2:]
        best.append((float(seconds), int(kilobytes) / 1024))
    return min(best)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--items", type=int, default=700_000)
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--max-ratio", type=float,
                        help="fail if fpp-rust needs more than this share of the time or "
                             "of the memory of the reference")
    parser.add_argument("--native", type=Path,
                        help="directory of the native image of the reference, to measure as well")
    parser.add_argument("--max-native-ratio", type=float,
                        help="fail if fpp-rust needs more than this share of the time or of "
                             "the memory of the native image")
    args = parser.parse_args()
    SCRATCH.mkdir(parents=True, exist_ok=True)
    document = SCRATCH / "BigEnumAi.xml"
    write_enum(document, args.items)
    megabytes = document.stat().st_size / 1e6
    print(f"{args.items} constants, {megabytes:.1f} MB, best of {args.runs} runs")
    results, measured = {}, {}
    tools = [("fpp-rust", RUST), ("reference (JVM)", SCALA)]
    if args.native:
        tools.append(("reference (native)", args.native / "fpp-from-xml"))
    for name, tool in tools:
        output = SCRATCH / f"{name.replace(' ', '-')}.fpp"
        seconds, peak = measured[name] = measure(tool, document, output, args.runs)
        results[name] = output
        print(f"{name:<16}{seconds:>7.2f} s{peak:>8.0f} MB")
    outputs = [path.read_bytes() for path in results.values()]
    if any(output != outputs[0] for output in outputs):
        sys.exit("error: the outputs differ")
    print("outputs identical")
    ours = measured["fpp-rust"]
    limits = {"reference (JVM)": args.max_ratio, "reference (native)": args.max_native_ratio}
    failed = False
    for name, limit in limits.items():
        if name not in measured:
            continue
        ratios = [mine / theirs for mine, theirs in zip(ours, measured[name])]
        print("fpp-rust needs {:.2f} of the time and {:.2f} of the peak memory of the {}".format(*ratios, name))
        if limit is not None and max(ratios) > limit:
            print(f"error: more than {limit} of the time or memory of the {name}", file=sys.stderr)
            failed = True
    if failed:
        sys.exit(1)

if __name__ == "__main__":
    main()
