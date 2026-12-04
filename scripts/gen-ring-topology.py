#!/usr/bin/env python3
"""Print a self-contained model with a ring topology of n active instances
and 4n connections, for timing the analysis and generation of a large topology.

Usage: scripts/gen-ring-topology.py <n> > ring.fpp
       time target/release/fpp-check ring.fpp

The time must grow about linearly with n (n = 2400: well under a second).
"""

import sys


def main():
    n = int(sys.argv[1])
    lines = [
        "module Svc { port Sched(c: U32) }",
        "active component W {",
        "  async input port i: [4] Svc.Sched",
        "  output port o: [4] Svc.Sched",
        "}",
    ]
    for i in range(n):
        lines.append(
            f"instance w{i}: W base id {0x1000 * (i + 1)} "
            f"queue size {i % 7 + 1} priority {i % 50}"
        )
    lines.append("deployment topology Big {")
    lines.extend(f"  instance w{i}" for i in range(n))
    lines.append("  connections Ring {")
    for i in range(n):
        for k in range(4):
            lines.append(f"    w{i}.o -> w{(i * 7 + k * 13 + 1) % n}.i")
    lines.append("  }")
    lines.append("}")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
