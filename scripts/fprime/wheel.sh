#!/bin/bash
# ----------------------------------------------------------------------
# Build the `fprime-fpp` wheel of the FPP compiler tools: the package that
# `pip install` puts in place of the nasa/fpp tools in an F Prime
# environment.
#
# usage: scripts/fprime/wheel.sh [maturin build arguments ...]
#   e.g. scripts/fprime/wheel.sh --target aarch64-apple-darwin
#
# The wheel is written to target/wheels. Requires maturin
# (`python3 -m pip install 'maturin>=1.7,<2.0'`).
#
# The tools of the wheel report the version of the package (`fpp-check
# --help` prints `fpp-check v4.0.0a2`), because the F Prime build compares
# the version in the usage text of the tools with the version of
# `fprime-fpp` that its requirements.txt pins.
# ----------------------------------------------------------------------
set -euo pipefail

cd "$(dirname "$0")/../.."
FPP_VERSION=$(scripts/fprime/wheel-version.sh)
export FPP_VERSION
cd fpp
exec maturin build --release --out ../target/wheels "$@"
