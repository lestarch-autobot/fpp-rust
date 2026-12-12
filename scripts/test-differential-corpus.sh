#!/bin/sh
# ----------------------------------------------------------------------
# Tests of scripts/differential-corpus.py with two sets of stand-in tools:
# it ignores the stack frames of the reference and nothing else.
#
# usage: scripts/test-differential-corpus.sh
# ----------------------------------------------------------------------
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-corpus-test.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
trap '"$root/scripts/remove-tree.sh" "$work"' EXIT
failures=0
mkdir "$work/reference" "$work/rust" "$work/models" "$work/empty"
echo 'constant a = 1' > "$work/models/a.fpp"

# expect <status> <description> <reference tool> <tool under test> [directory]:
# the bodies of two shell scripts that stand for fpp-check
expect()
{
  want=$1
  what=$2
  printf '#!/bin/sh\n%s\n' "$3" > "$work/reference/fpp-check"
  printf '#!/bin/sh\n%s\n' "$4" > "$work/rust/fpp-check"
  chmod +x "$work/reference/fpp-check" "$work/rust/fpp-check"
  FPP_REFERENCE_BIN=$work/reference FPP_RUST_BIN=$work/rust FPP_CORPUS_TIMEOUT=2 \
    "$root/scripts/differential-corpus.py" --tools fpp-check "${5:-$work/models}" > "$work/log" 2>&1
  got=$?
  if test "$got" = "$want"
  then
    echo "PASSED $what"
  else
    echo "FAILED $what: exit status $got, expected $want"
    sed 's/^/  /' "$work/log"
    failures=$((failures + 1))
  fi
}

first='printf "Exception in thread \"main\" boom\n" 1>&2'
frames='printf "\tat a.b(C.scala:1)\n\t... 3 more\n" 1>&2'
expect 0 "the frames of the reference are ignored" "$first; $frames; exit 1" "$first; exit 1"
expect 1 "frames of the tool under test differ" "$first; $frames; exit 1" "$first; $frames; exit 1"
expect 1 "a missing cause differs" "$first; $frames; echo 'Caused by: x' 1>&2; exit 1" "$first; exit 1"
expect 0 "a cause that is reproduced" "$first; $frames; echo 'Caused by: x' 1>&2; $frames; exit 1" "$first; echo 'Caused by: x' 1>&2; exit 1"
expect 1 "the exit status differs" "$first; exit 1" "$first; exit 2"
expect 1 "text after a frame marker differs" "printf '\t... 3 more lines\n' 1>&2" "true"
expect 1 "both run out of time" "sleep 5" "sleep 5"
expect 1 "no input" "true" "true" "$work/empty"

test $failures -eq 0
