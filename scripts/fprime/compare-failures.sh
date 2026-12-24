#!/bin/bash
# ----------------------------------------------------------------------
# Compare the compiler failures of two builds of F Prime that ran with
# FPRIME_KEEP_GOING=1 (build.sh): the build with the reference tools and
# the build with fpp-rust.
#
# usage: scripts/fprime/compare-failures.sh <expected-dir> <actual-dir> [build ...]
#        scripts/fprime/compare-failures.sh --self-test
#
# The same failures with both tool sets are a defect of the F Prime sources
# for this compiler, not of the tools: they are printed, with the compiler,
# and the status is 0. Status 1 when a build of one tool set fails where the
# other does not, or fails differently, or has no record of its failures.
# ----------------------------------------------------------------------
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)

if test "${1:-}" = --self-test
then
  work=$(mktemp -d) || exit 1
  mkdir "$work/a" "$work/b" "$work/c" "$work/d"
  printf 'FAILED x.o\nx.cpp:1:1: error: e\n' > "$work/a/framework-ut.failures"
  cp "$work/a/framework-ut.failures" "$work/b/framework-ut.failures"
  : > "$work/c/framework-ut.failures"
  bad=0
  "$0" "$work/a" "$work/b" framework-ut > /dev/null || { echo "self-test: equal failures refused"; bad=1; }
  "$0" "$work/c" "$work/c" framework-ut > /dev/null || { echo "self-test: no failure refused"; bad=1; }
  "$0" "$work/c" "$work/a" framework-ut > /dev/null 2>&1 && { echo "self-test: a failure of the actual tools alone passed"; bad=1; }
  "$0" "$work/a" "$work/c" framework-ut > /dev/null 2>&1 && { echo "self-test: a failure of the expected tools alone passed"; bad=1; }
  printf 'FAILED bin/Ref\nFAILED x.o\nx.cpp:1:1: error: e\n' > "$work/d/framework-ut.failures"
  "$0" "$work/a" "$work/d" framework-ut > /dev/null 2>&1 && { echo "self-test: a failed step that is not an object, of the actual tools alone, passed"; bad=1; }
  "$0" "$work/a" "$work/b" ref > /dev/null 2>&1 && { echo "self-test: a build without a record passed"; bad=1; }
  "$here/../remove-tree.sh" "$work"
  test "$bad" = 0 && echo "self-test: 6 cases as expected"
  exit "$bad"
fi

if test $# -lt 3
then
  echo "usage: $0 <expected-dir> <actual-dir> build ..." >&2
  exit 2
fi
expected=$1
actual=$2
shift 2
status=0
for build in "$@"
do
  e=$expected/$build.failures
  a=$actual/$build.failures
  if ! test -f "$e" || ! test -f "$a"
  then
    echo "DIFFERENT $build: no record of failures ($e, $a)" >&2
    status=1
  elif ! diff "$e" "$a" > /dev/null
  then
    echo "DIFFERENT $build: the compiler failures differ between the tool sets ($expected, $actual):" >&2
    diff "$e" "$a" >&2
    status=1
  elif test -s "$a"
  then
    echo "identical $build: fails to compile the same way with both tool sets, a defect of the F Prime sources with $(c++ --version | head -n 1) on $(uname -m):"
    sed 's/^/  /' "$a"
    test -z "${GITHUB_ACTIONS:-}" || echo "::warning::F Prime build $build: $(grep -c '^FAILED ' "$a") build steps fail, with the reference tools as with fpp-rust (see the log and docs/FPRIME.md)"
  else
    echo "identical $build: compiles with both tool sets"
  fi
done
exit $status
