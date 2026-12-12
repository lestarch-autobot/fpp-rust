#!/bin/sh
# Run the test driver of nasa/fpp itself (`compiler/test`), unmodified, with
# `compiler/bin` holding the fpp-rust tools: what a developer of nasa/fpp
# runs after `compiler/install`. scripts/conformance.py runs the same `run`
# scripts one by one and adds the ratchet; this check has no list of known
# failures and no code of ours between the tools and the scripts of the
# reference: every test passes or the check fails.
#
# The tree is the pinned commit as git has it (not the work tree of the
# submodule), exported to target/upstream-tests.
#
# usage: scripts/upstream-tests.sh [directory of the tools, default target/release]
set -eu
cd "$(dirname "$0")/.."
. scripts/reference.sh

bin=$(cd "${1:-target/release}" && pwd)
scratch=target/upstream-tests
scripts/remove-tree.sh "$scratch"
mkdir -p "$scratch"
git -C reference/fpp archive "$FPP_REFERENCE_COMMIT" compiler | tar -x -C "$scratch"

mkdir "$scratch/compiler/bin"
for tool in $FPP_REFERENCE_TOOLS
do
    test -x "$bin/fpp-$tool" || { echo "error: $bin/fpp-$tool does not exist; build the tools first (cargo build --release -p fpp)" >&2; exit 1; }
    ln -s "$bin/fpp-$tool" "$scratch/compiler/bin/fpp-$tool"
done

# As scripts/reference_suites.py: the tests print paths relative to the
# tree, and LOCAL_PATH_PREFIX of the caller would change them
unset LOCAL_PATH_PREFIX
status=0
"$scratch/compiler/test" < /dev/null > "$scratch/output.txt" 2>&1 || status=$?
# The lines of the tests that did not pass, then the verdict of the driver
grep -a 'FAILED' "$scratch/output.txt" || true
passed=$(grep -a -c 'PASSED' "$scratch/output.txt" || true)
if test "$status" -ne 0 || ! tail -n 1 "$scratch/output.txt" | grep -a -q 'All tests .*PASSED'
then
    echo "error: compiler/test of nasa/fpp $FPP_REFERENCE_COMMIT fails with the fpp-rust tools (exit status $status; output in $scratch/output.txt)" >&2
    exit 1
fi
# The last line is the verdict of the driver, not a test
echo "compiler/test of nasa/fpp $FPP_REFERENCE_COMMIT: all tests passed ($((passed - 1)) lines PASSED, none FAILED)"
