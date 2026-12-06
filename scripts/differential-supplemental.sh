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
# A test that differs fails the run unless conformance/known-failures.txt
# or conformance/jvm-stack-traces.txt (only the frames of a JVM stack trace
# differ) lists it; those differences (known deviations, see STATUS.md) are only
# reported. A test that writes outside of its directory (-d /dev/null,
# -d a/../..) cannot be run live (differential.sh refuses, status 2); it
# is counted apart and compared with the checked-in output only.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
tests=$root/tests/supplemental
known_failures=$root/conformance/known-failures.txt
test $# -gt 0 || set -- fpp-to-dict fpp-to-layout

identical=0
skipped=0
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
    (cd "$work" && eval "\"$root/scripts/differential.sh\" $tool $args" < "$stdin" > "$work.log" 2>&1)
    status=$?
    if test $status -eq 0
    then
      identical=$((identical + 1))
    elif test $status -eq 2 && grep -q 'the files written there cannot be compared$' "$work.log"
    then
      skipped=$((skipped + 1))
      echo "NOT RUN (writes outside of its directory): $name"
    elif grep -q -x "supplemental/$name" "$known_failures" "$root/conformance/jvm-stack-traces.txt"
    then
      known=$((known + 1))
      echo "DIFFERENT (a known failure): $name"
    else
      failed=$((failed + 1))
      echo "DIFFERENT: $name"
      cat "$work.log"
    fi
    rm -rf "$work" "$work.log"
  done
done

echo "$identical identical, $known different and known failures, $failed different, $skipped not run"
test $failed -eq 0
