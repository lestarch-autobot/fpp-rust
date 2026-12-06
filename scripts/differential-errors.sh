#!/bin/sh
# Differential test of the error paths of fpp-check and fpp-to-cpp: generate
# seeded invalid models (tests/generators/unit-s/errors.py: one error behind
# include specifiers, template expansions, annotations, blank lines and
# comments at every nesting level) and compare standard output, standard
# error, exit status and written files of both implementations.
#
# usage: scripts/differential-errors.sh [count [first seed]]
set -eu
cd "$(dirname "$0")/.."
count=${1:-200}
first=${2:-1}
models=target/differential-errors
rm -rf "$models"
seed=$first
while [ "$seed" -lt $((first + count)) ]; do
    python3 tests/generators/unit-s/errors.py "$seed" "$models/$seed"
    seed=$((seed + 1))
done
exec scripts/differential-corpus.py --tools fpp-check,fpp-to-cpp "$models"
