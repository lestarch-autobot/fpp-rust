#!/usr/bin/env python3
"""Find the tests that carry no evidence: those a tool doing nothing passes.

Two stub tool sets stand in for the real tools: `silent` prints nothing and
succeeds, `failing` prints an error and fails. A test that a stub passes is
vacuous: the conformance report counts it apart from the real passes. A test
that both stubs pass cannot fail at all.

Usage:
  scripts/vacuous.py            print the vacuous tests and the stubs that pass them
"""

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


def measure(tools=(), jobs=None):
    """Run the suites of `tools` (all by default) against every stub; return
    {test id: stubs passing it}."""
    vacuous = {}
    for name in STUBS:
        bin_dir = install_stub(name)
        results = reference_suites.run_all(bin_dir, tools, jobs)
        results.update({
            ratchet.SUPPLEMENTAL + test: passed
            for test, passed in supplemental.run_all(bin_dir).items()
            if not tools or ratchet.tool_of(test) in tools
        })
        for test, passed in results.items():
            if passed:
                vacuous.setdefault(test, set()).add(name)
    return vacuous


def main():
    for test, stubs in sorted(measure().items()):
        print(test, *sorted(stubs))


if __name__ == "__main__":
    main()
