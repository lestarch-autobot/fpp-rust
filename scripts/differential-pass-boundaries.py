#!/usr/bin/env python3
"""Differential test of the boundaries between the passes of the semantic
check (`CheckSemantics.scala` of the reference, `check_semantics.rs`).

usage: scripts/differential-pass-boundaries.py [--jobs N] [--list]

The reference runs 26 passes in a fixed order and ends at the first one
that reports an error. For each pass that can report one (every pass but
`ConstructImpliedUseMap`, which only collects) there is a model part below
whose only error is reported by that pass. The script runs `fpp-check` of
the reference and of fpp-rust on

- each part alone, and
- each pair of parts, the part of the later pass first in the file,

and compares standard output, standard error and the exit status byte for
byte. A pair is at the boundary after the earlier pass: a tool that runs
the passes in another order, or that reports by position in the file,
reports the other error. A tool that goes on past the earlier pass and
prints only its first error (as fpp-rust would without a stop) is not
detected: that costs time, not output (STATUS.md;
`fpp_analysis/tests/stop_boundaries.rs` has the same parts and fails on
it). The script also checks itself against the reference: the parts
report different messages, and each pair reports the message of its earlier
pass, so that the table below is in the order of the reference.

Environment: FPP_REFERENCE_BIN (default target/reference/bin) and
FPP_RUST_BIN (default target/release). The exit status is 1 if a command
differs or a check of the table fails.
"""

import argparse
import concurrent.futures
import os
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin"))
RUST_BIN = pathlib.Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release"))
PRELUDE = ROOT / "tests/generators/unit-b/prelude.fpp"

# The passes in the order of the reference, each with a model part whose
# error it reports, or None. A part of the form (old, new) replaces a line
# of the prelude instead of adding definitions.
PASSES = [
    ("ExpandSyntaxAndEnterSymbols", "constant p00 = 0\nconstant p00 = 1\n"),
    ("ConstructImpliedUseMap", None),
    ("CheckUses", "constant p02 = p02undefined\n"),
    ("CheckUseDefCycles", "constant p03 = p03\n"),
    ("CheckTypeUses", "enum P04: F32 { A }\n"),
    ("CheckExprTypes", 'constant p05 = 1 + "a"\n'),
    ("CheckFrameworkDefs", "type FwAssertArgType = string\n"),
    ("EvalImpliedEnumConsts", "enum P07 { A = 1, B }\n"),
    ("EvalConstantExprs", "constant p08 = 1 / 0\n"),
    ("FinalizeTypeDefs", "array P09 = [0] U32\n"),
    (
        "FinalizeConstantExprs",
        "array P10A = [3] U32\n"
        "module template P10M(constant b: P10A) {\n  constant c = [ 1, b ]\n  constant e = c[0][3]\n}\n"
        "expand P10M(constant [2, 3, 5])\n",
    ),
    (
        "CheckFrameworkConstantValues",
        (
            "constant FW_FIXED_LENGTH_STRING_SIZE = STRING_SIZE\n",
            "constant FW_FIXED_LENGTH_STRING_SIZE = -1\n",
        ),
    ),
    ("CheckPortDefs", "port P12(a: U32, a: U32)\n"),
    (
        "CheckInterfaceDefs",
        "port P13P\ninterface P13 {\n  sync input port p: P13P\n  sync input port p: P13P\n}\n",
    ),
    ("CheckComponentDefs", "port P14P\npassive component P14 {\n  async input port p: P14P\n}\n"),
    (
        "CheckComponentInstanceDefs",
        "passive component P15C {}\ninstance p15: P15C base id 0x15000 queue size 10\n",
    ),
    (
        "CheckComponentInstanceDefs.checkIdRanges",
        "passive component P16C {\n  telemetry port tlmOut\n  time get port timeGetOut\n"
        "  telemetry T: U32\n}\n"
        "instance p16a: P16C base id 0x16000\ninstance p16b: P16C base id 0x16000\n",
    ),
    ("CheckStateMachineDefs", "state machine P17 {\n  state S\n  state S\n  initial enter S\n}\n"),
    (
        "CheckTopologyInstances",
        "passive component P18C {}\ninstance p18: P18C base id 0x18000\n"
        "topology P18T {\n  instance p18\n  instance p18\n}\n",
    ),
    (
        "CheckTopologyDefs",
        "port P19P\nport P19Q\n"
        "passive component P19C {\n  output port o: P19P\n  sync input port i: P19Q\n}\n"
        "instance p19: P19C base id 0x19000\n"
        "topology P19T {\n  instance p19\n  connections C { p19.o -> p19.i }\n}\n",
    ),
    (
        "CheckTemplateInterfaceArgs",
        "port P20P\ninterface P20I {\n  sync input port pIn: P20P\n  output port pOut: P20P\n}\n"
        "passive component P20C {\n  sync input port pIn: P20P\n}\n"
        "instance p20: P20C base id 0x20000\n"
        "module template P20T(instance i: P20I) {\n  topology Top {\n    instance i\n  }\n}\n"
        "module P20M {\n  expand P20T(instance p20)\n}\n",
    ),
    ("BuildSpecLocMap", 'locate constant p21 at "p21a.fpp"\nlocate constant p21 at "p21b.fpp"\n'),
    ("CheckSpecLocs", 'locate constant p22 at "p22.fpp"\nconstant p22 = 0\n'),
    ("CheckDictionaryDefs", "dictionary constant p23 = { x = 1 }\n"),
    (
        "ConstructDictionaryMap",
        "passive component P24C {\n  time get port timeGetOut\n  telemetry port tlmOut\n"
        "  telemetry T: U32\n}\n"
        "instance p24: P24C base id 0x24000\n"
        "deployment topology P24T {\n  instance p24\n  telemetry packets P {\n"
        "    packet P group 0 {\n      p24.T\n    }\n    packet P group 1 {\n      p24.T\n    }\n"
        "  }\n}\n",
    ),
    ("CheckSystemDefs", "topology P25T {}\nsystem P25S: P25T\n"),
]


def model(parts):
    """The prelude and `parts`, in that order."""
    prelude = PRELUDE.read_text()
    text = ""
    for part in parts:
        if isinstance(part, tuple):
            old, new = part
            assert old in prelude, old
            prelude = prelude.replace(old, new)
        else:
            text += part
    return prelude + text


def run(binary, directory):
    """(status, stdout, stderr) of `binary` on the model in `directory`."""
    process = subprocess.run(
        [str(binary), "model.fpp"], cwd=directory, capture_output=True, timeout=300
    )
    return process.returncode, process.stdout, process.stderr


def compare(case):
    name, parts = case
    with tempfile.TemporaryDirectory(prefix="fpp-pass-boundary-") as directory:
        pathlib.Path(directory, "model.fpp").write_text(model(parts))
        # The same directory for both, so that the paths in the messages agree
        reference = run(REFERENCE_BIN / "fpp-check", directory)
        rust = run(RUST_BIN / "fpp-check", directory)
    return name, reference, rust


def message(result):
    """The first `error:` line of a result of the reference, without the
    scratch directory, or None."""
    lines = [line for line in result[2].split(b"\n") if line.startswith(b"error: ")]
    if result[0] != 1 or not lines or result[1]:
        return None
    words = [word.rsplit(b"/", 1)[-1] if word.startswith(b"/") else word for word in lines[0].split(b" ")]
    return b" ".join(words)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 1)
    parser.add_argument("--list", action="store_true", help="print the passes and the results")
    arguments = parser.parse_args()

    erroring = [(index, name, part) for index, (name, part) in enumerate(PASSES) if part is not None]
    cases = [((index,), [part]) for index, _, part in erroring]
    cases += [
        ((first, second), [later, earlier])
        for first, _, earlier in erroring
        for second, _, later in erroring
        if first < second
    ]
    with concurrent.futures.ThreadPoolExecutor(arguments.jobs) as pool:
        results = {name: (reference, rust) for name, reference, rust in pool.map(compare, cases)}

    failed = 0
    messages = {}
    for index, name, _ in erroring:
        reference, _ = results[(index,)]
        messages[index] = message(reference)
        if messages[index] is None:
            print(f"table: the reference reports no error on the part of {name}: {reference}")
            failed += 1
        if arguments.list:
            print(f"{index:2} {name}: {(messages[index] or b'').decode()}")
    if len(set(messages.values())) != len(messages):
        print("table: two parts report the same message")
        failed += 1
    for key, (reference, rust) in sorted(results.items()):
        label = " then ".join(PASSES[index][0] for index in key)
        if len(key) == 2 and message(reference) != messages[key[0]]:
            print(f"table: on {label} the reference reports {message(reference)}")
            failed += 1
        if reference != rust:
            print(f"differ: {label}\n  reference: {reference}\n  fpp-rust:  {rust}")
            failed += 1
    boundaries = len(PASSES)
    print(
        f"{len(results)} models compared ({len(erroring)} of {boundaries} passes report an error; "
        f"{len(results) - len(erroring)} pairs), {failed} failed"
    )
    return 1 if failed or not results else 0


if __name__ == "__main__":
    sys.exit(main())
