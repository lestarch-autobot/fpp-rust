#!/bin/sh
# ----------------------------------------------------------------------
# Run the supplemental tests of some tools live through both
# implementations (scripts/differential.sh) and compare standard output,
# standard error, the exit status and the generated files.
#
# usage: scripts/differential-supplemental.sh [<tool> ...]
#        (default: fpp-to-dict fpp-to-layout)
#
# Unlike scripts/supplemental.py, which compares with the checked-in
# output of the reference tools, this runs the reference tools themselves,
# so it also guards against expected output that went stale.
#
# A test that differs fails the run unless conformance/known-failures.txt
# lists it; that difference (a known deviation, see HISTORY.md) is only
# reported. A test that conformance/jvm-stack-traces.txt lists is compared
# without the frames of the JVM stack trace of the reference
# (differential.sh -f) and must be identical in everything else: the list
# does not excuse any other difference. A test whose arguments leave its
# directory (-d a/../.., -d /dev/null) is refused by differential.sh
# (status 2); it runs here instead, each implementation in a copy of the
# test two levels below a throw-away root, and the whole root is compared.
# Such a test must not climb further, and the only absolute path it may
# name is /dev/null.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
tests=$root/tests/supplemental
known_failures=$root/conformance/known-failures.txt
jvm_stack_traces=$root/conformance/jvm-stack-traces.txt
test $# -gt 0 || set -- fpp-to-dict fpp-to-layout

reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
# The reference is the pinned release of the JDK only
"$root/scripts/check-reference-jdk.sh" || exit 1
rust_bin=${FPP_RUST_BIN:-$root/target/release}

# compare_in_root <tool> <test directory> <arguments> <stdin> <option>
# <JVM options>: status 0 if the implementations agree, 1 if they differ (the
# differences are printed). With the option -f the frames of the JVM stack
# trace of the reference are left out, as differential.sh -f does.
compare_in_root() {
  base=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-root.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
  for side in reference rust
  do
    if test $side = reference; then bin=$reference_bin; else bin=$rust_bin; fi
    # The same path for both, one after the other: messages hold it
    run=$base/root/sub/$(basename "$2")
    mkdir -p "$run" "$base/$side"
    cp -R "$2." "$run"
    "$root/scripts/remove-tree.sh" "$run/expected" "$run/args" "$run/stdin" "$run/java-options"
    (cd "$run" && eval "FPP_REF_JAVA_OPTIONS=\$6 \"$bin/$1\" $3" < "$4" > "$base/$side/stdout" 2> "$base/$side/stderr"
      echo $? > "$base/$side/status")
    mv "$base/root" "$base/$side/root"
  done
  if test "$5" = -f
  then
    tab=$(printf '\t')
    grep -v -e "^${tab}at " -e "^${tab}\.\.\. [0-9][0-9]* more\$" "$base/reference/stderr" > "$base/stderr"
    mv "$base/stderr" "$base/reference/stderr"
  fi
  diff -r --no-dereference "$base/reference" "$base/rust"
  result=$?
  "$root/scripts/remove-tree.sh" "$base"
  return $result
}

identical=0
frames=0
known=0
failed=0
for tool in "$@"
do
  for dir in "$tests/$tool"/*/
  do
    name=$tool/$(basename "$dir")
    work=$(mktemp -d "${TMPDIR:-/tmp}/fpp-differential-supplemental.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
    cp -R "$dir." "$work"
    "$root/scripts/remove-tree.sh" "$work/expected" "$work/args" "$work/stdin" "$work/java-options"
    args=$(cat "$dir/args" 2> /dev/null)
    # The options of the JVM of the reference that the test needs, e.g. its heap
    java_options=${FPP_REF_JAVA_OPTIONS:-}
    if test -f "$dir/java-options"; then java_options=$(cat "$dir/java-options"); fi
    stdin=/dev/null
    if test -f "$dir/stdin"; then stdin=$dir/stdin; fi
    option=
    if grep -q -x "supplemental/$name" "$jvm_stack_traces"; then option=-f; fi
    (cd "$work" && eval "FPP_REF_JAVA_OPTIONS=\$java_options \"$root/scripts/differential.sh\" $option $tool $args" < "$stdin" > "$work.log" 2>&1)
    status=$?
    if test $status -eq 0 && test -n "$option"
    then
      frames=$((frames + 1))
      echo "IDENTICAL but for the frames of a JVM stack trace: $name"
    elif test $status -eq 0
    then
      identical=$((identical + 1))
    elif test $status -eq 2 && grep -q 'the files written there cannot be compared$' "$work.log" &&
      compare_in_root "$tool" "$dir" "$args" "$stdin" "$option" "$java_options" > "$work.log" 2>&1
    then
      if test -n "$option"
      then
        frames=$((frames + 1))
        echo "IDENTICAL in a throw-away root but for the frames of a JVM stack trace: $name"
      else
        identical=$((identical + 1))
        echo "identical in a throw-away root: $name"
      fi
    elif grep -q -x "supplemental/$name" "$known_failures"
    then
      known=$((known + 1))
      echo "DIFFERENT (a known failure): $name"
    else
      failed=$((failed + 1))
      echo "DIFFERENT: $name"
      cat "$work.log"
    fi
    "$root/scripts/remove-tree.sh" "$work" "$work.log"
  done
done

echo "$identical identical, $frames identical but for JVM stack frames, $known different and known failures, $failed different"
test $failed -eq 0
