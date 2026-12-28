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
#   project       generate && build of a project outside the F Prime
#                 repository (project.sh), in a directory whose name has a
#                 space and non-ASCII letters; not one of the default builds
#
# Environment:
#   FPRIME_GENERATE_ARGS  extra arguments of `fprime-util generate`
#   FPRIME_BUILD_JOBS     parallel jobs (default: the number of processors)
#   FPRIME_KEEP_CACHE=1   keep the build caches (default: removed after the
#                         generated files are collected, so that the next
#                         tool set builds at the same absolute path)
#   FPRIME_CHECK=1        after a unit-test build, run its tests
#                         (`fprime-util check --all`)
#   FPRIME_KEEP_GOING=1   when the build fails, build on past the failure
#                         (`-k`), write the compiler errors to
#                         <output-dir>/<b>.failures (failures.py) and go on:
#                         the generated files are collected all the same.
#                         A build that fails without a compiler error still
#                         stops here. Without a failure the file is empty.
#                         Compare the files of two tool sets with
#                         compare-failures.sh: a failure is the F Prime
#                         sources' own only if the reference tools have it too
#   FPRIME_FPP_IMPLEMENTATION=fpp-rust|nasa
#                         fail before building unless the installed
#                         fprime-fpp is that one (check-implementation.sh)
#
# The generated files of build <b> are copied to <output-dir>/<b>; the log is
# <output-dir>/<b>.log. Every run of an FPP tool by the build is recorded in
# <output-dir>/<b>/fpp-invocations/<tool>/<checksum of directory and
# arguments>: its directory and arguments, standard output, standard error
# and exit status (not the runs with --help, which print the version).
# Compare two output directories with compare.sh.
# ----------------------------------------------------------------------
set -euo pipefail

fprime=$(cd "$1" && pwd)
mkdir -p "$2"
out=$(cd "$2" && pwd)
# The only recursive delete: below the output directory or the project
remove=$(cd "$(dirname "$0")/.." && pwd)/remove-tree.sh
shift 2
builds=${*:-framework ref framework-ut ref-ut fpptest-ut}
jobs=${FPRIME_BUILD_JOBS:-$(getconf _NPROCESSORS_ONLN)}

if test -n "${FPRIME_FPP_IMPLEMENTATION:-}"
then
  "$(dirname "$0")/check-implementation.sh" "$FPRIME_FPP_IMPLEMENTATION" > /dev/null
fi

tools="fpp fpp-check fpp-depend fpp-filenames fpp-from-xml fpp-locate-defs
  fpp-locate-uses fpp-syntax fpp-to-cpp fpp-to-dict fpp-to-fpp fpp-to-layout"

# Put a directory first on PATH that holds, for each FPP tool on PATH, a
# script that runs the tool and records the run below $FPP_RECORD.
record_tools()
{
  local shims=$out/.shims tool real
  "$remove" --below "$out" "$shims"
  mkdir -p "$shims"
  for tool in $tools
  do
    real=$(command -v "$tool") || continue
    cat > "$shims/$tool" <<EOF
#!/bin/bash
case " \$* " in *" --help "*|*" -h "*) exec "$real" "\$@" ;; esac
# Outside build.sh (a build cache kept with FPRIME_KEEP_CACHE): only run.
test -n "\${FPP_RECORD:-}" || exec "$real" "\$@"
key=\$FPP_RECORD/$tool/\$(printf '%s\n' "\$PWD" "\$@" | cksum | cut -d ' ' -f 1)
# Two different runs with one checksum get directories of their own; the
# same run again (a rebuild) replaces its record.
run=\$key
n=1
# (no pipe into cmp, which ends at the first difference: check-pipes.py)
while test -e "\$run/arguments" && test "\$(printf '%s\n' "\$PWD" "\$@")" != "\$(cat "\$run/arguments")"
do
  n=\$((n + 1))
  run=\$key.\$n
done
mkdir -p "\$run"
printf '%s\n' "\$PWD" "\$@" > "\$run/arguments"
"$real" "\$@" > "\$run/stdout" 2> "\$run/stderr"
status=\$?
echo \$status > "\$run/status"
cat "\$run/stdout"
cat "\$run/stderr" >&2
exit \$status
EOF
    chmod +x "$shims/$tool"
  done
  PATH=$shims:$PATH
}

# Files of a build cache that are not products of the FPP tools or of the
# CMake code that runs them: compiler and linker output (every executable
# file, and everything in bin and lib), the state of CMake, of the generator
# and of cargo (the Rust crate of Svc/WasmSequencer), and test results and
# the configuration of CTest, which names the host.
collect()
{
  local cache=$1 dest=$2
  "$remove" --below "$out" "$dest"
  mkdir -p "$dest"
  (cd "$cache" && find . -type f \
      -not -path '*/CMakeFiles/*' -not -path './bin/*' -not -path './lib/*' \
      -not -path '*/Testing/*' -not -path '*/fprime_spacewasm_target/*' \
      -not -name '*.o' -not -name '*.a' -not -name '*.so' -not -name '*.dylib' \
      -not -name '*.gcno' -not -name '*.gcda' -not -name '*.timestamp' \
      -not -name 'CMakeCache.txt' -not -name 'Makefile' -not -name '*.ninja' \
      -not -name '.ninja_*' -not -name 'cmake_install.cmake' \
      -not -name 'CTestTestfile.cmake' -not -name 'compile_commands.json' \
      -not -name 'DartConfiguration.tcl' \
      -not -perm -u+x -print0 | sort -z | tar -cf - --null -T -) | tar -xf - -C "$dest"
}

# Build the cache $2 of build $1 past its failures, with the targets of
# `fprime-util build --all` (`all` and the target of the modules that `all`
# leaves out, where the cache names one), and write the compiler errors of
# both runs to $out/$1.failures. Fails unless the build failed in compiling.
keep_going()
{
  local name=$1 cache=$2 flag=-k universe
  test -f "$cache/build.ninja" && flag='-k 0'
  universe=$(sed -n 's/^FPRIME_UNIVERSE_TARGET:[A-Z]*=//p' "$cache/CMakeCache.txt")
  echo "== $name: failed; building on past the failure"
  # shellcheck disable=SC2086
  cmake --build "$cache" -j "$jobs" --target all $universe -- $flag > "$out/$name.keep-going.log" 2>&1
  python3 "$(dirname "$0")/failures.py" "$fprime" "$out/$name.log" "$out/$name.keep-going.log" > "$out/$name.failures" || return 1
  echo "== $name: $(grep -c ' error: ' "$out/$name.failures") compiler errors in $(grep -c '^FAILED ' "$out/$name.failures") translation units"
}

run_build()
{
  local name=$1 dir cache ut=
  case "$name" in
    framework*) dir=$fprime ;;
    ref*)       dir=$fprime/TestDeploymentsProject ;;
    fpptest*)   dir=$fprime/FppTestProject ;;
    project)
      dir="$(dirname "$fprime")/my proj ünï"
      "$(dirname "$0")/project.sh" "$fprime" "$dir" ;;
    *) echo "error: unknown build $name" >&2; exit 2 ;;
  esac
  cache=$dir/build-fprime-automatic-native
  case "$name" in *-ut) ut=--ut; cache=$cache-ut ;; esac
  "$remove" --below "$dir" "$cache"
  "$remove" --below "$out" "$out/.record"
  export FPP_RECORD=$out/.record
  echo "== $name: generate and build with $real_tool"
  if ! (
    cd "$dir"
    # shellcheck disable=SC2086
    fprime-util generate $ut ${FPRIME_GENERATE_ARGS:-}
    # shellcheck disable=SC2086
    fprime-util build $ut --all -j "$jobs"
  ) > "$out/$name.log" 2>&1
  then
    tail -n 40 "$out/$name.log" >&2
    if test -z "${FPRIME_KEEP_GOING:-}" || ! keep_going "$name" "$cache"
    then
      echo "error: build $name failed; see $out/$name.log" >&2
      exit 1
    fi
  elif test -n "${FPRIME_KEEP_GOING:-}"
  then
    : > "$out/$name.failures"
  fi
  collect "$cache" "$out/$name"
  mv "$out/.record" "$out/$name/fpp-invocations"
  echo "== $name: $(find "$out/$name" -type f | wc -l) generated files collected"
  if test -n "$ut" && test -n "${FPRIME_CHECK:-}"
  then
    echo "== $name: unit tests"
    if ! (cd "$dir" && fprime-util check --all -j "$jobs") > "$out/$name.check.log" 2>&1
    then
      tail -n 60 "$out/$name.check.log" >&2
      echo "error: unit tests of $name failed; see $out/$name.check.log" >&2
      exit 1
    fi
    grep 'tests passed' "$out/$name.check.log"
  fi
  test -n "${FPRIME_KEEP_CACHE:-}" || "$remove" --below "$dir" "$cache"
}

real_tool=$(command -v fpp-to-cpp)
record_tools
for build in $builds
do
  run_build "$build"
done
