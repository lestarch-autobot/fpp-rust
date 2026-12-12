#!/bin/sh
# Run the conformance check of this tree with the ratchet of the base commit:
# the Python modules of `scripts` (scripts/conformance.py, scripts/ratchet.py,
# the comparison of scripts/supplemental.py and scripts/reference_suites.py,
# scripts/vacuous.py) as they are at <base>, on the tests, the lists of
# `conformance` and the tools of the work tree. A change that weakens the
# ratchet and loses a test in the same commit passes its own ratchet and
# fails this one. A change of the harness that new tests need lands before
# those tests, in a change of its own.
#
# usage: scripts/base-ratchet.sh <base> [arguments of scripts/conformance.py]
set -eu
cd "$(dirname "$0")/.."

base=${1:?usage: $0 <base> [arguments of scripts/conformance.py]}
shift

# A directory at the root: the modules find the repository two levels above
# themselves, as from `scripts`
copy=.base-ratchet
# Only a directory that this script made is removed: it has the marker
made=.made-by-base-ratchet
scripts/remove-tree.sh --marker "$made" "$copy"
mkdir "$copy"
: > "$copy/$made"
trap 'scripts/remove-tree.sh --marker "$made" "$copy"' EXIT
if ! git archive "$base" -- scripts | tar -x -C "$copy" --strip-components=1 --wildcards 'scripts/*.py'
then
    echo "error: cannot read the scripts of the base commit $base" >&2
    exit 1
fi
test -f "$copy/conformance.py" || { echo "error: $base has no scripts/conformance.py" >&2; exit 1; }

echo "The ratchet of $base ($(git rev-parse --short "$base")) on this tree:"
python3 "$copy/conformance.py" --base "$base" "$@"
