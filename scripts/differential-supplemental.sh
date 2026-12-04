#!/bin/sh
# ----------------------------------------------------------------------
# Run the supplemental tests of some tools live through both
# implementations (scripts/differential.sh) and compare standard output,
# standard error, the exit status and the generated files.
#
# usage: scripts/differential-supplemental.sh [<tool> ...]
#        (default: fpp-to-dict fpp-to-layout)
#
# Unlike scripts/supplemental.py, which compares with the checked-in
# output of the reference tools, this runs the reference tools themselves,
# so it also guards against expected output that went stale.
#
# A test that differs fails the run if conformance/baseline.txt lists it
# as passing; the other differences (known deviations, see STATUS.md) are
# only reported.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
tests=$root/tests/supplemental
baseline=$root/conformance/baseline.txt
test $# -gt 0 || set -- fpp-to-dict fpp-to-layout

identical=0
known=0
failed=0
for tool in "$@"
do
  for dir in "$tests/$tool"/*/
  do
    name=$tool/$(basename "$dir")
    work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-supplemental.XXXXXX")
    cp -R "$dir." "$work"
    rm -rf "$work/expected" "$work/args" "$work/stdin"
    args=$(cat "$dir/args" 2> /dev/null)
    stdin=/dev/null
    if test -f "$dir/stdin"; then stdin=$dir/stdin; fi
    if (cd "$work" && eval "\"$root/scripts/differential.sh\" $tool $args" < "$stdin" > "$work.log" 2>&1)
    then
      identical=$((identical + 1))
    elif grep -q -x "supplemental/$name" "$baseline"
    then
      failed=$((failed + 1))
      echo "DIFFERENT: $name"
      cat "$work.log"
    else
      known=$((known + 1))
      echo "DIFFERENT (not in the baseline): $name"
    fi
    rm -rf "$work" "$work.log"
  done
done

echo "$identical identical, $known different and not in the baseline, $failed different"
test $failed -eq 0
