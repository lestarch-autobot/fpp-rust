#!/bin/sh
# ----------------------------------------------------------------------
# Tests of scripts/upstream-tests.sh: it accepts the tools as built, and it
# fails when one tool does nothing and when a `run` script of the reference
# skips work (fpp-to-dict validates its dictionaries only when the Python
# package jsonschema can be imported, and passes without it).
#
# usage: scripts/test-upstream-tests.sh [directory of the tools, default target/release]
#        (needs jsonschema; see AGENTS.md)
# ----------------------------------------------------------------------
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
bin=$(cd "${1:-$root/target/release}" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-upstream-test.XXXXXX")
trap '"$root/scripts/remove-tree.sh" "$work"' EXIT
failures=0

# expect <status> <text of the output, or ''> <description> <command ...>
expect()
{
  want=$1
  text=$2
  what=$3
  shift 3
  "$@" > "$work/log" 2>&1 < /dev/null
  got=$?
  if test "$got" = "$want" && grep -q -e "$text" "$work/log"
  then
    echo "PASSED $what"
  else
    echo "FAILED $what: exit status $got, expected $want and the text '$text'"
    sed 's/^/  /' "$work/log"
    failures=$((failures + 1))
  fi
}

expect 0 'all tools  *\([0-9]*\) of  *\1 passed' 'the tools as built pass' \
  "$root/scripts/upstream-tests.sh" "$bin"

# Every tool but one; that one does nothing and exits 0
mkdir "$work/stub"
for tool in "$bin"/fpp-*
do
  test -x "$tool" && ln -s "$tool" "$work/stub/"
done
rm "$work/stub/fpp-to-layout"
printf '#!/bin/sh\nexit 0\n' > "$work/stub/fpp-to-layout"
chmod +x "$work/stub/fpp-to-layout"
expect 1 'FAILED' 'a tool that does nothing fails' \
  "$root/scripts/upstream-tests.sh" "$work/stub"

# A python3 that cannot import jsonschema, and is python3 otherwise
mkdir "$work/path"
cat > "$work/path/python3" <<EOF
#!/bin/sh
case "\$*" in *'import jsonschema'*) exit 1 ;; esac
exec "$(command -v python3)" "\$@"
EOF
chmod +x "$work/path/python3"
expect 1 'fpp-to-dict/test/top skipped work' 'a suite that skips the schema validation fails' \
  env PATH="$work/path:$PATH" "$root/scripts/upstream-tests.sh" "$bin"

test "$failures" -eq 0 || { echo "$failures tests of upstream-tests.sh failed"; exit 1; }
echo "all tests of upstream-tests.sh passed"
