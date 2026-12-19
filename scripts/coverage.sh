#!/bin/sh -e
# ----------------------------------------------------------------------
# Measure which Rust code the tests exercise, per crate.
#
# usage: scripts/coverage.sh [--no-unit-tests]
#
# Builds the tools with coverage instrumentation, runs the unit tests of
# the workspace and then the reference and supplemental suites
# (scripts/conformance.py) against the instrumented tools, and prints
# line, function and region coverage per crate. With --no-unit-tests the
# numbers show what the reference and supplemental suites alone cover.
#
# Fails if the line coverage of a crate is below its floor in
# conformance/coverage-floor.txt. Raise a floor when coverage has grown;
# lowering one needs a reason in the commit message.
#
# Output:
#   target/coverage/summary.txt   the per-crate table
#   target/coverage/html/         line-by-line report (open index.html)
#   target/coverage/lcov.info     for editors and other tools
#
# Requires cargo-llvm-cov: `cargo install cargo-llvm-cov --locked` and
# `rustup component add llvm-tools-preview`. Branch coverage needs a
# nightly toolchain: run with `cargo +nightly` semantics by setting
# RUSTUP_TOOLCHAIN=nightly and FPP_COVERAGE_BRANCH=1.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

unit_tests=true
if test "${1:-}" = "--no-unit-tests"; then unit_tests=false; fi
branch=${FPP_COVERAGE_BRANCH:+--branch}

# Instrument every build below and collect the profiles under target/
eval "$(cargo llvm-cov show-env --export-prefix $branch)"

# The profiles (a file for each process: tens of gigabytes for the suites)
# are removed when the script ends, also where it fails or is interrupted:
# the reports are written by then, and the files once filled a disk.
profiles=$(dirname "${LLVM_PROFILE_FILE:?no profiles: cargo llvm-cov show-env failed}")
#
# So are the instrumented builds of the workspace: cargo does not see the
# instrumentation (a compiler wrapper adds it), so a later `cargo test`
# would take them for its own, run slower, and leave a profile
# `default_*.profraw` in the working directory of every process.
remove_profiles()
{
  find "$profiles" -maxdepth 1 -type f -name '*.profraw' \
    -exec "$root/scripts/remove-tree.sh" {} +
  cargo llvm-cov clean --workspace
}
trap remove_profiles EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
cargo llvm-cov clean --workspace

cargo build -p fpp
if $unit_tests; then cargo test --workspace; fi
python3 scripts/conformance.py --bin-dir "${CARGO_TARGET_DIR:-$root/target}/debug" --no-check

out="$root/target/coverage"
mkdir -p "$out"
# A server that a test ends by signal may leave a profile cut short; the
# others are merged
cargo llvm-cov report $branch --failure-mode all --json --summary-only --output-path "$out/summary.json"
cargo llvm-cov report $branch --failure-mode all --lcov --output-path "$out/lcov.info"
cargo llvm-cov report $branch --failure-mode all --html --output-dir "$out"
# No pipe: a coverage below the floor must fail this script.
if python3 scripts/coverage-summary.py "$out/summary.json" --floor conformance/coverage-floor.txt > "$out/summary.txt"
then status=0; else status=$?; fi
cat "$out/summary.txt"
echo "Line-by-line report: $out/html/index.html"
exit $status
