#!/bin/bash
# ----------------------------------------------------------------------
# Build F Prime with the FPP tools found first on PATH, and collect every
# file that the build generated into a directory, for comparison.
#
# usage: scripts/fprime/build.sh <fprime-checkout> <output-dir> [build ...]
#
# Builds (default: all):
#   framework     fprime-util generate && build --all, at the root
#   ref           the same in TestDeploymentsProject (the Ref deployment)
#   framework-ut  generate --ut && build --ut --all, at the root
#   ref-ut        the same in TestDeploymentsProject
#   fpptest-ut    the same in FppTestProject (a unit-test project: F Prime
#                 does not build it without --ut)
#
# Environment:
#   FPRIME_GENERATE_ARGS  extra arguments of `fprime-util generate`
#   FPRIME_BUILD_JOBS     parallel jobs (default: the number of processors)
#   FPRIME_KEEP_CACHE=1   keep the build caches (default: removed after the
#                         generated files are collected, so that the next
#                         tool set builds at the same absolute path)
#
# The generated files of build <b> are copied to <output-dir>/<b>; the log is
# <output-dir>/<b>.log. Compare two output directories with compare.sh.
# ----------------------------------------------------------------------
set -euo pipefail

fprime=$(cd "$1" && pwd)
mkdir -p "$2"
out=$(cd "$2" && pwd)
shift 2
builds=${*:-framework ref framework-ut ref-ut fpptest-ut}
jobs=${FPRIME_BUILD_JOBS:-$(getconf _NPROCESSORS_ONLN)}

# Files of a build cache that are not products of the FPP tools or of the
# CMake code that runs them: compiler and linker output, the state of CMake,
# of the generator and of cargo (the Rust crate of Svc/WasmSequencer), and
# test results.
collect()
{
  local cache=$1 dest=$2
  rm -rf "$dest"
  mkdir -p "$dest"
  (cd "$cache" && find . -type f \
      -not -path '*/CMakeFiles/*' -not -path './bin/*' -not -path './lib/*' \
      -not -path '*/Testing/*' -not -path '*/fprime_spacewasm_target/*' \
      -not -name '*.o' -not -name '*.a' -not -name '*.so' -not -name '*.dylib' \
      -not -name '*.gcno' -not -name '*.gcda' -not -name '*.timestamp' \
      -not -name 'CMakeCache.txt' -not -name 'Makefile' -not -name '*.ninja' \
      -not -name '.ninja_*' -not -name 'cmake_install.cmake' \
      -not -name 'CTestTestfile.cmake' -not -name 'compile_commands.json' \
      -not -perm -u+x -print0 | sort -z | tar -cf - --null -T -) | tar -xf - -C "$dest"
}

run_build()
{
  local name=$1 dir cache ut=
  case "$name" in
    framework*) dir=$fprime ;;
    ref*)       dir=$fprime/TestDeploymentsProject ;;
    fpptest*)   dir=$fprime/FppTestProject ;;
    *) echo "error: unknown build $name" >&2; exit 2 ;;
  esac
  cache=$dir/build-fprime-automatic-native
  case "$name" in *-ut) ut=--ut; cache=$cache-ut ;; esac
  rm -rf "$cache"
  echo "== $name: generate and build with $(command -v fpp-to-cpp)"
  if ! (
    cd "$dir"
    # shellcheck disable=SC2086
    fprime-util generate $ut ${FPRIME_GENERATE_ARGS:-}
    # shellcheck disable=SC2086
    fprime-util build $ut --all -j "$jobs"
  ) > "$out/$name.log" 2>&1
  then
    tail -n 40 "$out/$name.log" >&2
    echo "error: build $name failed; see $out/$name.log" >&2
    exit 1
  fi
  collect "$cache" "$out/$name"
  echo "== $name: $(find "$out/$name" -type f | wc -l) generated files collected"
  test -n "${FPRIME_KEEP_CACHE:-}" || rm -rf "$cache"
}

for build in $builds
do
  run_build "$build"
done
