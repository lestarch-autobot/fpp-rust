#!/usr/bin/env python3
"""Find the tests that carry no evidence: those a tool doing nothing passes.

Two stub tool sets stand in for the real tools: `silent` prints nothing and
succeeds, `failing` prints an error and fails. A test that a stub passes is
vacuous: the conformance report counts it apart from the real passes. A test
that both stubs pass cannot fail at all and is kept out of the baseline.

Usage:
  scripts/vacuous.py            check conformance/vacuous.txt against the stubs
  scripts/vacuous.py --update   rewrite it
"""

import argparse
import sys

import ratchet
import reference_suites
import supplemental

STUBS = {
    "silent": "#!/bin/sh\nexit 0\n",
    "failing": "#!/bin/sh\necho 'error: stub tool' 1>&2\nexit 1\n",
}
STUB_ROOT = ratchet.ROOT / "target" / "conformance" / "stubs"


def install_stub(name):
    """Write the stub tool set `name`; return its directory."""
    directory = STUB_ROOT / name
    directory.mkdir(parents=True, exist_ok=True)
    for tool in reference_suites.tool_names():
        (directory / tool).write_text(STUBS[name])
        (directory / tool).chmod(0o755)
    return directory


def measure():
    """Run every suite against every stub; return {test id: stubs passing it}."""
    vacuous = {}
    for name in STUBS:
        bin_dir = install_stub(name)
        results = reference_suites.run_all(bin_dir)
        results.update({
            ratchet.SUPPLEMENTAL + test: passed
            for test, passed in supplemental.run_all(bin_dir).items()
        })
        for test, passed in results.items():
            if passed:
                vacuous.setdefault(test, set()).add(name)
    return vacuous


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--update", action="store_true", help="rewrite conformance/vacuous.txt")
    args = parser.parse_args()
    measured = measure()
    for name in STUBS:
        print(f"stub '{name}' passes {sum(name in stubs for stubs in measured.values())} tests")
    if args.update:
        ratchet.write_vacuous(measured)
        print(f"Updated {ratchet.VACUOUS}")
    elif measured != ratchet.read_vacuous():
        sys.exit(f"error: {ratchet.VACUOUS} is out of date; run scripts/vacuous.py --update")


if __name__ == "__main__":
    main()
