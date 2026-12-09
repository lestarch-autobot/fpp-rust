#!/usr/bin/env python3
"""Time and memory of `fpp-from-xml` on large documents, against the
reference on the JVM.

usage: scripts/bench-from-xml.py [--items N] [--runs N] [--gate]
           [--native DIR] [--max-native-ratio R]

Writes three documents to target/bench, translates each with both tools,
checks that standard output, standard error and exit status are identical,
and prints the best wall-clock time and the peak resident memory of each:

  enum      a valid enumeration of N constants (default 700,000, about 50 MB)
  comments  one constant after N comments, processing instructions and
            CDATA sections: the reader works, the translation does not
  late      N constants and an end tag that does not match: the document is
            read to its end and then rejected

With --gate it fails unless fpp-rust is within the limits of `LIMITS` for
each document: a share of the time and of the peak memory of the reference
on the JVM. The limits are not one number: fpp-rust reads the whole file
before it parses, so on a document that fails at its end it holds more than
the JVM, which has not built its tree yet (STATUS.md, "Performance"). The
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


# document: (largest share of the time, of the peak memory) of the JVM
LIMITS = {"enum": (0.75, 0.75), "comments": (0.75, 0.75), "late": (0.9, 1.6)}


def write_documents(items):
    """Write the documents; their paths by name."""
    paths = {name: SCRATCH / name / "BigEnumAi.xml" for name in LIMITS}
    for path in paths.values():
        path.parent.mkdir(parents=True, exist_ok=True)
    with paths["enum"].open("w") as out:
        out.write('<?xml version="1.0" encoding="UTF-8"?>\n<enum name="Big" namespace="Bench">\n')
        for index in range(items):
            out.write(f'  <item name="CONSTANT_{index}" value="{index}" comment="The constant {index}"/>\n')
        out.write("</enum>\n")
    with paths["comments"].open("w") as out:
        out.write('<enum name="Big">')
        for index in range(items):
            out.write(f"<!-- comment {index} --><?pi data {index}?>\n<![CDATA[ ]]>")
        out.write('<item name="a" value="1"/></enum>\n')
    with paths["late"].open("w") as out:
        out.write('<enum name="Big">\n')
        for index in range(items):
            out.write(f'  <item name="CONSTANT_{index}" value="{index}"/>\n')
        out.write("</enun>\n")
    return paths


def measure(tool, document, output, runs):
    """(best seconds, peak megabytes) of `runs` translations, and the exit
    status and standard error of the tool."""
    env = {key: value for key, value in os.environ.items() if key != "JDK_JAVA_OPTIONS"}
    best = []
    for _ in range(runs):
        with output.open("wb") as out:
            done = subprocess.run(["/usr/bin/time", "-f", "%e %M", str(tool), document.name],
                                  cwd=document.parent, stdout=out, stderr=subprocess.PIPE,
                                  env=env, check=False, text=True)
        error, _, measured = done.stderr.rstrip("\n").rpartition("\n")
        if "Command exited with non-zero status" in error.rpartition("\n")[2]:
            error = error.rpartition("\n")[0]
        seconds, kilobytes = measured.split()
        best.append((float(seconds), int(kilobytes) / 1024))
    return min(best), (done.returncode, error)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--items", type=int, default=700_000)
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--gate", action="store_true",
                        help="fail if fpp-rust needs more than the shares in LIMITS of the "
                             "time or of the memory of the reference on the JVM")
    parser.add_argument("--native", type=Path,
                        help="directory of the native image of the reference, to measure as well")
    parser.add_argument("--max-native-ratio", type=float,
                        help="fail if fpp-rust needs more than this share of the time or of "
                             "the memory of the native image")
    args = parser.parse_args()
    tools = [("fpp-rust", RUST), ("reference (JVM)", SCALA)]
    if args.native:
        tools.append(("reference (native)", args.native / "fpp-from-xml"))
    failed = False
    for document_name, document in write_documents(args.items).items():
        megabytes = document.stat().st_size / 1e6
        print(f"{document_name}: {args.items} items, {megabytes:.1f} MB, best of {args.runs} runs")
        results, measured = [], {}
        for name, tool in tools:
            output = document.parent / f"{name.replace(' ', '-')}.fpp"
            (seconds, peak), result = measure(tool, document, output, args.runs)
            measured[name] = (seconds, peak)
            results.append((output.read_bytes(), result))
            print(f"{name:<20}{seconds:>7.2f} s{peak:>8.0f} MB")
        if any(result != results[0] for result in results):
            sys.exit("error: the outputs differ")
        print(f"outputs identical (status {results[0][1][0]})")
        ours = measured["fpp-rust"]
        limits = {"reference (JVM)": LIMITS[document_name] if args.gate else None,
                  "reference (native)": (args.max_native_ratio,) * 2 if args.max_native_ratio else None}
        for name, limit in limits.items():
            if name not in measured:
                continue
            ratios = [mine / theirs for mine, theirs in zip(ours, measured[name])]
            print("fpp-rust needs {:.2f} of the time and {:.2f} of the peak memory of the {}".format(*ratios, name))
            if limit is not None and any(ratio > most for ratio, most in zip(ratios, limit)):
                print(f"error: {document_name}: more than {limit[0]} of the time or {limit[1]} of the "
                      f"memory of the {name}", file=sys.stderr)
                failed = True
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    main()
