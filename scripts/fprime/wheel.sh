#!/bin/bash
# ----------------------------------------------------------------------
# Build the `fprime-fpp` wheel of the FPP compiler tools: the package that
# `pip install` puts in place of the nasa/fpp tools in an F Prime
# environment.
#
# usage: scripts/fprime/wheel.sh [maturin build arguments ...]
#   e.g. scripts/fprime/wheel.sh --target aarch64-apple-darwin
#
# The wheel is written to target/wheels, or to the directory of an --out
# argument; it is compiled in target/wheel, so target/release is untouched. Requires maturin (`python3 -m pip install 'maturin>=1.7,<2.0'`).
#
# The platform tag of a wheel built here is that of this machine: on Linux
# `manylinux_2_<n>` for its glibc, so the wheel runs on this glibc and later.
# CI builds in the manylinux 2.28 container (.github/actions/fprime-wheel);
# for the same locally, add `--zig --compatibility manylinux_2_28`
# (`pip install ziglang`).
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
for file in LICENSE NOTICE
do
  cmp "$file" "fpp/$file.txt" || { echo "error: copy $file to fpp/$file.txt" >&2; exit 1; }
done
# The time stamp of the files in the wheel: that of the last commit, so that
# two builds of one commit are the same file.
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct)}
export SOURCE_DATE_EPOCH
cd fpp
# A target directory of its own: the tools of target/release report the
# version of the checkout, which the conformance tests expect, not $FPP_VERSION.
# fpp/pyproject.toml sets the feature multicall and the same version.
grep -q "^config = \['env.FPP_VERSION=\"$FPP_VERSION\"'\]$" pyproject.toml \
  || { echo "error: fpp/pyproject.toml does not set FPP_VERSION to $FPP_VERSION" >&2; exit 1; }
set -- --release --target-dir ../target/wheel "$@"
case " $* " in
  *" --out "*|*" -o "*) exec maturin build "$@" ;;
  *) exec maturin build --out ../target/wheels "$@" ;;
esac
