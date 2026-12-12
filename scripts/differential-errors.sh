#!/bin/sh
# Differential test of the error paths of fpp-check and fpp-to-cpp: generate
# seeded invalid models (tests/generators/unit-s/errors.py: an error behind
# include specifiers, template expansions, annotations, blank lines and
# comments at every nesting level, or an error whose text follows the order
# of a Scala hash collection) and compare standard output, standard error,
# exit status and written files of both implementations.
#
# usage: scripts/differential-errors.sh [count [first seed [window]]]
#
# Two sets of `count` models are compared: the fixed one, seeds `first` to
# `first + count - 1`, which is the same in every run, and a window that
# changes from run to run, seeds `window * 1000` and up. The window is the
# third argument, else FPP_ERRORS_WINDOW, else the number of the CI run
# (GITHUB_RUN_ID), else the time in seconds. It is printed with the command
# that repeats the run. A window of 0 compares the fixed set only.
set -eu
cd "$(dirname "$0")/.."
count=${1:-200}
first=${2:-1}
window=${3:-${FPP_ERRORS_WINDOW:-${GITHUB_RUN_ID:-$(date +%s)}}}
models=target/differential-errors
scripts/remove-tree.sh "$models"
generate() {
    seed=$1
    while [ "$seed" -lt $(($1 + count)) ]; do
        python3 tests/generators/unit-s/errors.py "$seed" "$models/$seed"
        seed=$((seed + 1))
    done
}
generate "$first"
echo "fixed seeds $first to $((first + count - 1))"
if [ "$window" -ne 0 ]; then
    generate $((window * 1000))
    echo "window $window: seeds $((window * 1000)) to $((window * 1000 + count - 1))"
fi
echo "to repeat this run: scripts/differential-errors.sh $count $first $window"
exec scripts/differential-corpus.py --tools fpp-check,fpp-to-cpp "$models"
