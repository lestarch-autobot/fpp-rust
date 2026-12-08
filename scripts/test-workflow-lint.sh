#!/bin/sh
# ----------------------------------------------------------------------
# Tests of the workflow lint of CI (scripts/ci-differential.sh cli): it
# rejects the planted workflows of tests/workflow-lint, each for the reason
# in its name, and accepts the good one. actionlint leaves out the checks of
# shell and Python steps without a word when shellcheck or pyflakes is not
# installed, so both must be there and both must report.
#
# usage: scripts/test-workflow-lint.sh <actionlint>
# ----------------------------------------------------------------------
actionlint=${1:?usage: $0 <actionlint>}
root=$(cd "$(dirname "$0")/.." && pwd)
cases=$root/tests/workflow-lint
failures=0

for tool in shellcheck pyflakes
do
  command -v "$tool" > /dev/null ||
    { echo "error: $tool is not installed: actionlint would skip its checks" >&2; exit 1; }
done

# expect <status> <file> <text>: the lint ends with the status and, where it
# fails, reports the text.
expect()
{
  output=$(SHELLCHECK_OPTS='-S warning' "$actionlint" "$cases/$2" 2>&1)
  status=$?
  if test "$status" = "$1" && { test -z "$3" || echo "$output" | grep -q "$3"; }
  then
    echo "PASSED $2"
  else
    echo "FAILED $2: exit status $status, expected $1 and \"$3\""
    echo "$output" | sed 's/^/  /'
    failures=$((failures + 1))
  fi
}

expect 0 good.yml ''
expect 1 bad-shell.yml 'shellcheck reported issue'
expect 1 bad-python.yml 'pyflakes reported issue'
expect 1 bad-workflow.yml 'needs job "nonexistent"'
expect 1 bad-workflow.yml 'property "nope" is not defined'
expect 1 bad-workflow.yml 'input "bogus_input" is not defined'

test "$failures" = 0
