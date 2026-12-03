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

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

unit_tests=true
if test "$1" = "--no-unit-tests"; then unit_tests=false; fi
branch=${FPP_COVERAGE_BRANCH:+--branch}

# Instrument every build below and collect the profiles under target/
eval "$(cargo llvm-cov show-env --export-prefix $branch)"
cargo llvm-cov clean --workspace

cargo build -p fpp
if $unit_tests; then cargo test --workspace; fi
python3 scripts/conformance.py --bin-dir "${CARGO_TARGET_DIR:-$root/target}/debug" --no-baseline

out="$root/target/coverage"
mkdir -p "$out"
cargo llvm-cov report $branch --json --summary-only --output-path "$out/summary.json"
cargo llvm-cov report $branch --lcov --output-path "$out/lcov.info"
cargo llvm-cov report $branch --html --output-dir "$out"
python3 scripts/coverage-summary.py "$out/summary.json" | tee "$out/summary.txt"
echo "Line-by-line report: $out/html/index.html"
