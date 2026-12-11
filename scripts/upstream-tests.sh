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
if test "$status" -ne 0 || ! tail -n 1 "$scratch/output.txt" | grep -a -q 'All tests .*PASSED'
then
    echo "error: compiler/test of nasa/fpp $FPP_REFERENCE_COMMIT fails with the fpp-rust tools (exit status $status; output in $scratch/output.txt)" >&2
    exit 1
fi

# A `run` script of the reference may skip work and still exit 0. The tests
# passed per group (a tool, or a directory of compiler/lib), against the
# tests that conformance/manifest.txt lists for the tool; and no group may
# say that it skipped anything, but those of ALLOWED_SKIPS.
#
# ALLOWED_SKIPS: lib/test/codegen/CppWriter compiles a Scala source against
# the Scala library of the reference with `scalac` and tests that library,
# not a tool; without scalac (CI installs none) it prints `compilation
# failed` and exits 0.
ALLOWED_SKIPS='lib/test/codegen/CppWriter'
awk -v allowed="$ALLOWED_SKIPS" -v manifest=conformance/manifest.txt '
    function group_of(run,    parts) {
        split(run, parts, "/")
        return parts[1] == "tools" ? parts[2] : run
    }
    BEGIN {
        while ((getline line < manifest) > 0)
            if (line !~ /^#/ && line != "") { split(line, parts, "/"); expected[parts[1]]++ }
        split(allowed, names, " ")
        for (i in names) may_skip[names[i]] = 1
    }
    /^\[ .* \]$/ {
        run = $2; sub(/\/run$/, "", run); group = group_of(run)
        if (!(group in passed)) { passed[group] = 0; order[++groups] = group }
        next
    }
    /PASSED/ && group != "" { passed[group]++; total++ }
    /skipping|compilation failed|cannot run/ {
        if (group in may_skip) skipped[group] = 1
        else { printf "error: %s skipped work: %s\n", run, $0; bad = 1 }
    }
    END {
        # The verdict of the driver is the last PASSED line, of no test
        passed[group]--
        for (i = 1; i <= groups; i++) {
            group = order[i]
            note = group in skipped ? " (skipped: allowed, see scripts/upstream-tests.sh)" : ""
            if (group in expected) {
                printf "%-28s %4d of %4d passed\n", group, passed[group], expected[group]
                if (passed[group] != expected[group]) bad = 1
                tools += passed[group]; listed += expected[group]; delete expected[group]
            } else
                printf "%-28s %4d passed%s\n", group, passed[group], note
        }
        for (group in expected) { printf "error: no test of %s ran (%d listed)\n", group, expected[group]; bad = 1; listed += expected[group] }
        printf "%-28s %4d of %4d passed\n", "all tools", tools, listed
        if (tools != listed) { print "error: the tests passed are not the tests of " manifest; bad = 1 }
        exit bad
    }
' "$scratch/output.txt" || {
    echo "error: compiler/test of nasa/fpp $FPP_REFERENCE_COMMIT did not run every test (output in $scratch/output.txt)" >&2
    exit 1
}
passed=$(grep -a -c 'PASSED' "$scratch/output.txt")
echo "compiler/test of nasa/fpp $FPP_REFERENCE_COMMIT: all tests passed ($((passed - 1)) lines PASSED, none FAILED)"
