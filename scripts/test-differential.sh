#!/bin/sh
# ----------------------------------------------------------------------
# Tests of scripts/differential.sh: arguments and directories with spaces
# and non-ASCII characters reach the tools unchanged, and paths that leave
# the current directory are usage errors.
#
# usage: scripts/test-differential.sh   (needs both tool sets; see AGENTS.md)
# ----------------------------------------------------------------------
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
failures=0

# expect <status> <description> <tool arguments ...>: run differential.sh in
# the current directory and check its exit status.
expect()
{
  want=$1
  what=$2
  shift 2
  "$root/scripts/differential.sh" "$@" > "$work/log" 2>&1 < /dev/null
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

mkdir -p "$work/dir with space/sub dir" "$work/dir with space/modèle"
cd "$work/dir with space" || exit 2
echo 'module M { constant a = 1 }' > "sub dir/a b.fpp"
echo 'constant b = M.a' > "modèle/é.fpp"
echo 'constant c = undefined' > "bad file.fpp"

expect 0 "file name with a space" fpp-check "sub dir/a b.fpp"
expect 0 "non-ASCII file name" fpp-check "sub dir/a b.fpp" "modèle/é.fpp"
expect 0 "error message naming a file with a space" fpp-check "bad file.fpp"
expect 0 "absolute path with a space" fpp-check "$PWD/sub dir/a b.fpp"
expect 0 "-p prefix with a space" fpp-to-cpp -d "out dir" -p "$PWD/sub dir" "sub dir/a b.fpp"
expect 0 "comma-separated list with spaces" fpp-depend "modèle/é.fpp" -i "sub dir/a b.fpp,bad file.fpp"
expect 0 "locations of a file with a space" fpp-locate-defs -d "$PWD/sub dir" "sub dir/a b.fpp"
expect 2 "relative path leaving the directory" fpp-check "../x.fpp"
expect 2 "absolute path outside the directory" fpp-check "/tmp/x.fpp"
expect 2 "-p prefix outside the directory" fpp-to-cpp -p "/usr" "sub dir/a b.fpp"
expect 2 "unknown tool" fpp-no-such-tool

test $failures -eq 0
