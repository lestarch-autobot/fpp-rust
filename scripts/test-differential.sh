#!/bin/sh
# ----------------------------------------------------------------------
# Tests of scripts/differential.sh: arguments and directories with spaces
# and non-ASCII characters reach the tools unchanged, and paths that leave
# the current directory are usage errors.
#
# usage: scripts/test-differential.sh   (needs both tool sets; see AGENTS.md)
# ----------------------------------------------------------------------
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-test.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
trap 'cd "$root" && "$root/scripts/remove-tree.sh" "$work"' EXIT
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

# The current directory reached through a symbolic link: a path below it in
# the spelling of the caller is below the current directory (the temporary
# directory of macOS is below such a link)
ln -s "dir with space" "$work/link"
cd "$work/link" || exit 2
case $PWD in
  */link) ;;
  *) echo "FAILED the shell does not keep the spelling of the link in PWD: $PWD"; failures=$((failures + 1)) ;;
esac
expect 0 "absolute path through a link" fpp-check "$PWD/sub dir/a b.fpp"
expect 0 "-p prefix through a link" fpp-to-cpp -d "out dir" -p "$PWD/sub dir" "sub dir/a b.fpp"
expect 0 "list of absolute paths through a link" fpp-depend "modèle/é.fpp" -i "$PWD/sub dir/a b.fpp,$PWD/bad file.fpp"
expect 0 "resolved absolute path below a link" fpp-check "$(pwd -P)/sub dir/a b.fpp"
expect 2 "absolute path outside the directory, through a link" fpp-check "/tmp/x.fpp"
cd "$work/dir with space" || exit 2
expect 2 "absolute path outside the directory" fpp-check "/tmp/x.fpp"
expect 2 "-p prefix outside the directory" fpp-to-cpp -p "/usr" "sub dir/a b.fpp"
expect 2 "unknown tool" fpp-no-such-tool

# -f drops the stack frames of the reference and nothing else: a tool that
# reports another message, or that prints frames of its own, still differs
printf 'passive component C {\n}\ninstance c: C base id [1,2]\n' > trace.fpp
expect 1 "JVM stack trace of the reference" fpp-check trace.fpp
expect 0 "-f: all but the frames is identical" -f fpp-check trace.fpp
mkdir "$work/other"
printf '#!/bin/sh\necho "Exception in thread \\"main\\" internal error: other" 1>&2\nexit 1\n' > "$work/other/fpp-check"
chmod +x "$work/other/fpp-check"
FPP_RUST_BIN=$work/other expect 1 "-f: another exception message differs" -f fpp-check trace.fpp
message='Exception in thread \"main\" internal error: cannot convert value [ 1, 2 ] to type Integer'
printf '#!/bin/sh\nprintf "%%s\\n\\tat frame\\n" "%s" 1>&2\nexit 1\n' "$message" > "$work/other/fpp-check"
FPP_RUST_BIN=$work/other expect 1 "-f: frames of the tool under test differ" -f fpp-check trace.fpp

test $failures -eq 0
