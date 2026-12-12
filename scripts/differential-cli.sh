#!/bin/sh
# ----------------------------------------------------------------------
# Compare the command-line interface of every fpp-rust tool with the
# reference tools: usage text, version output and option errors. This
# part of each tool is complete, so any difference is a failure.
#
# usage: scripts/differential-cli.sh
#
# Uses scripts/differential.sh; see there for the environment variables.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-cli.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
cd "$work" || exit 2
failures=0

# check <tool> [arguments ...]: compare one command line
check()
{
  if ! "$root/scripts/differential.sh" "$@" < /dev/null > "$work/log" 2>&1
  then
    echo "== $*"
    cat "$work/log"
    failures=$((failures + 1))
  fi
  rm -f "$work/log"
}

for tool in $FPP_REFERENCE_TOOLS
do
  check "fpp-$tool" -h
  check "fpp-$tool" --help
  check "fpp-$tool" --bogus
  check "fpp-$tool" -x -h
  check "fpp-$tool" -hx
  check "fpp" "$tool" --help
done

check fpp
check fpp -h
check fpp --version
check fpp -v
check fpp bogus
check fpp --bogus
check fpp -h check
check fpp-syntax -e -e
check fpp-syntax -ee
check fpp-syntax -eh
check fpp-syntax -e-h
check fpp-syntax -e1
check fpp-syntax --expand=1 -x=1
check fpp-syntax -
check fpp-syntax -- -e
check fpp-check -u
check fpp-check -ufile
check fpp-check --unconnected
check fpp-check missing.fpp

cd "$root" && "$root/scripts/remove-tree.sh" "$work"
if test $failures -ne 0
then
  echo "$failures command lines differ from the reference"
  exit 1
fi
echo "The command-line interface matches the reference."
