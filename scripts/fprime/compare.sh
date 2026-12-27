#!/bin/bash
# ----------------------------------------------------------------------
# Compare, byte for byte, what scripts/fprime/build.sh collected for two
# tool sets: the generated files, their permissions, and the recorded runs
# of the FPP tools (arguments, standard output, standard error, exit
# status). Nothing is normalized.
#
# usage: scripts/fprime/compare.sh <expected-dir> <actual-dir> [build ...]
#
# Prints one line per build and exits with status 1 if a file differs, is
# missing or is extra, or if a build holds less than a build of F Prime
# generates (so that two empty directories are not "identical"); status 2
# on a usage error.
# ----------------------------------------------------------------------
set -uo pipefail

if test $# -lt 2
then
  echo "usage: $0 <expected-dir> <actual-dir> [build ...]" >&2
  exit 2
fi
expected=$1
actual=$2
shift 2
builds=${*:-$(cd "$expected" && find . -mindepth 1 -maxdepth 1 -type d -not -name '.*' | sed 's|^\./||' | sort)}
if test -z "${builds// /}"
then
  echo "error: no build to compare" >&2
  exit 2
fi

# Number of files below directory $1 whose path matches the pattern $2.
count() { find "$1" -type f -path "$2" | wc -l | tr -d ' '; }

# Permissions and path of every file below directory $1.
modes()
{
  (cd "$1" && python3 -c 'import os
for d, _, fs in os.walk("."):
    for f in fs:
        print(oct(os.stat(os.path.join(d, f)).st_mode & 0o777), os.path.join(d, f))' | sort)
}

# The least that a build generates: component and type code, the location
# file, recorded tool runs and, with a deployment, a dictionary.
floor()
{
  local build=$1 dir=$2 autocode=$3
  test "$autocode" -ge 500 || { echo "  only $autocode *Ac.* files"; return 1; }
  test "$(count "$dir" '*/locs.fpp')" -ge 1 || { echo "  no locs.fpp"; return 1; }
  test "$(count "$dir" '*/fpp-invocations/fpp-to-cpp/*/status')" -ge 100 \
    || { echo "  less than 100 recorded runs of fpp-to-cpp"; return 1; }
  case "$build" in
    framework*) ;;
    *) test "$(count "$dir" '*TopologyDictionary.json')" -ge 1 || { echo "  no dictionary"; return 1; } ;;
  esac
}

status=0
for build in $builds
do
  if ! test -d "$expected/$build" || ! test -d "$actual/$build"
  then
    echo "$build: MISSING in $(test -d "$expected/$build" && echo "$actual" || echo "$expected")"
    status=1
    continue
  fi
  files=$(count "$expected/$build" '*')
  autocode=$(count "$expected/$build" '*Ac.*')
  runs=$(count "$expected/$build" '*/fpp-invocations/*/status')
  if ! report=$(floor "$build" "$expected/$build" "$autocode")
  then
    echo "$build: TOO FEW files to be a build ($files files)"
    echo "$report"
    status=1
  elif ! report=$(diff -rq "$expected/$build" "$actual/$build")
  then
    echo "$build: DIFFERENT ($(echo "$report" | wc -l) of $files files)"
    echo "$report" | sed 's/^/  /' | sed -n "1,${FPRIME_COMPARE_LINES:-50}p"
    status=1
  elif ! report=$(diff <(modes "$expected/$build") <(modes "$actual/$build"))
  then
    echo "$build: DIFFERENT permissions"
    echo "$report" | sed 's/^/  /' | sed -n "1,${FPRIME_COMPARE_LINES:-50}p"
    status=1
  else
    # The generated sources and the tool runs are the evidence; most of the
    # other files are dependency lists, the four records of each tool run
    # and files of fprime-util.
    echo "$build: identical ($autocode generated sources (*Ac.*), $runs tool runs; $files files compared in all)"
  fi
done
exit $status
