#!/bin/bash
# ----------------------------------------------------------------------
# Compare, byte for byte, the generated files that scripts/fprime/build.sh
# collected for two tool sets. Nothing is normalized.
#
# usage: scripts/fprime/compare.sh <expected-dir> <actual-dir> [build ...]
#
# Prints one line per build and exits with status 1 if a file differs, is
# missing or is extra.
# ----------------------------------------------------------------------
set -uo pipefail

expected=$1
actual=$2
shift 2
builds=${*:-$(cd "$expected" && find . -mindepth 1 -maxdepth 1 -type d | sed 's|^\./||' | sort)}

status=0
for build in $builds
do
  if ! test -d "$expected/$build" || ! test -d "$actual/$build"
  then
    echo "$build: MISSING in $(test -d "$expected/$build" && echo "$actual" || echo "$expected")"
    status=1
    continue
  fi
  files=$(find "$expected/$build" -type f | wc -l)
  autocode=$(find "$expected/$build" -type f -name '*Ac.*' | wc -l)
  if report=$(diff -rq "$expected/$build" "$actual/$build")
  then
    echo "$build: identical ($files files, $autocode of them *Ac.*)"
  else
    echo "$build: DIFFERENT ($(echo "$report" | wc -l) of $files files)"
    echo "$report" | sed 's/^/  /' | head -n "${FPRIME_COMPARE_LINES:-50}"
    status=1
  fi
done
exit $status
