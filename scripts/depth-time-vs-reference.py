#!/usr/bin/env python3
"""Time of the reference and of our tools at the same depth, for the
constructs that some developer tool does not finish in time at the depth
bound (docs/depth-bound.md).

For each construct, at the greatest depth the native image of the pin accepts
(measured by measure-reference-depth.py): the time of `fpp-check` of the
native image, of our `fpp-check`, and of `fpp.analyze` of the bindings. usage: depth-time-vs-reference.py
[--timeout SECONDS] [--python PYTHON]
[CONSTRUCT=DEPTH ...]"""
import argparse
import importlib.util
import os
import resource
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
spec = importlib.util.spec_from_file_location("depth_shapes", os.path.join(ROOT, "scripts", "depth_shapes.py"))
shapes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shapes)

# The greatest depth the native image accepts (docs/depth-bound.md)
DEPTHS = {
    "array_value": 2496, "mixed_value": 1136, "modules": 13, "modules_distinct": 13, "states": 12,
    "states_distinct": 12, "const_array_chain": 576, "topology_import_chain": 2880,
    "sm_state_transitions_up": 11, "component_in_modules": 11, "topology_in_modules": 12, "crlf_deep": 2496,
}
PYTHON = "import sys, fpp\nfpp.analyze(sys.argv[1])\n"


def timed(command, timeout):
    start = time.monotonic()
    child = subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    try:
        child.wait(timeout=timeout)
    except subprocess.TimeoutExpired:
        os.killpg(child.pid, 9)
        child.wait()
        return "over %d s" % timeout
    return "%.2f s (status %d)" % (time.monotonic() - start, child.returncode)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--timeout", type=float, default=300)
    parser.add_argument("--python", default=sys.executable, help="an interpreter that has the bindings")
    parser.add_argument("constructs", nargs="*")
    options = parser.parse_args()
    depths = dict(DEPTHS)
    if options.constructs:
        depths = {name: int(depth) for name, depth in (c.split("=") for c in options.constructs)}
    # Measurements of an image of another commit are not those of the pin
    if subprocess.run([os.path.join(ROOT, "scripts", "check-reference-native.sh")], check=False).returncode != 0:
        sys.exit(1)
    release = os.path.join(ROOT, "target", "release")
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    print("| Construct | Depth | Native image, `fpp-check` | Ours, `fpp-check` | `fpp.analyze` |")
    print("| --- | --- | --- | --- | --- |")
    with tempfile.TemporaryDirectory() as scratch:
        for name, depth in depths.items():
            path = os.path.join(scratch, name + ".fpp")
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(shapes.SHAPES[name](depth))
            commands = [
                [os.path.join(ROOT, "target", "reference", "native", "fpp-check"), path],
                [os.path.join(release, "fpp-check"), path],
                [options.python, "-c", PYTHON, path],
            ]
            print("| `%s` | %d | %s |" % (name, depth, " | ".join(timed(c, options.timeout) for c in commands)), flush=True)


if __name__ == "__main__":
    main()
