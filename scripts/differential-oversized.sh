#!/bin/sh
# Compares fpp-to-dict with the reference tool at the lengths where the
# reference can no longer print a dictionary into one Java string: the
# status, the first line of standard error (the frames of the stack trace
# are not compared) and the checksum of the dictionary file.
#
#   scripts/differential-oversized.sh [native image]
#
# The reference is the native image of the reference tools if its path is
# given (the `fpp` executable that scripts/build-reference-native.sh builds
# from the pinned commit: target/reference/native/fpp), and the jar otherwise
# (scripts/fetch-reference.sh). fpp-to-dict follows the native image. The
# Java runtime of the jar has one more limit: where the native image holds
# an array of 2^31 - 2 bytes, it ends with `Requested array size exceeds VM
# limit`; the models marked `jvm` below are those, and with the jar they
# are checked for that line instead.
#
# The message line depends on the release of the JDK that runs the jar or
# built the native image. fpp-to-dict has that of 25.0.5; up to 25.0.4
# (also the native image of fprime-fpp 4.0.0a2) the models beyond the
# largest array by more than one byte end with `Required array length <n> +
# <m> is too large` instead and are reported as different.
#
# Not run by CI: the reference needs about 26 GB for these models (with
# less it ends with `Java heap space` before it reaches the limit), up to
# a minute for each, and the files have up to 2 GB. Needs the release build.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
generators=$root/tests/generators/unit-d
reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
rust_bin=${FPP_RUST_BIN:-$root/target/release}
FPP_REF_JAVA_OPTIONS=${FPP_REF_JAVA_OPTIONS:--Xmx26g}
export FPP_REF_JAVA_OPTIONS
native=${1:-}
# The reference is the pinned release of the JDK only (the native image has
# its own, see scripts/build-reference-native.sh)
test -n "$native" || "$root/scripts/check-reference-jdk.sh" || exit 1
# and the native image is the one of the pinned commit
test -z "$native" || "$root/scripts/check-reference-native.sh" "$(dirname "$native")" || exit 1
base=$(mktemp -d "${TMPDIR:-/tmp}/fpp-oversized.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
trap '"$root/scripts/remove-tree.sh" "$base"' EXIT
failed=0
count=0

# compare <name> <same or jvm> <arguments of dict_boundary.py ...>
compare() {
  name=$1
  jvm=$2
  shift 2
  count=$((count + 1))
  for side in reference rust
  do
    work=$base/work
    "$root/scripts/remove-tree.sh" "$work"
    mkdir -p "$work"
    cp "$generators/prelude.fpp" "$work"
    python3 "$generators/dict_boundary.py" "$@" > "$work/model.fpp" || exit 2
    (
      cd "$work" || exit 1
      if test $side = rust
      then
        "$rust_bin/fpp-to-dict" -i prelude.fpp model.fpp > stdout 2> stderr
      elif test -n "$native"
      then
        "$native" to-dict -i prelude.fpp model.fpp > stdout 2> stderr
      else
        "$reference_bin/fpp-to-dict" -i prelude.fpp model.fpp > stdout 2> stderr
      fi
      echo "status $?"
      head -n 1 stderr
      cat stdout
      cksum TTopologyDictionary.json
    ) > "$base/$side.result" 2>&1
  done
  vm_limit='java.lang.OutOfMemoryError: Requested array size exceeds VM limit'
  if test -z "$native" && test "$jvm" = jvm
  then
    if grep -q "$vm_limit" "$base/reference.result"
    then
      echo "as documented: $name: the Java runtime ends with the VM limit"
    else
      failed=$((failed + 1))
      echo "DIFFERENT: $name: the Java runtime was to end with the VM limit"
      cat "$base/reference.result"
    fi
  elif cmp -s "$base/reference.result" "$base/rust.result"
  then
    echo "identical: $name: $(tr '\n' ' ' < "$base/rust.result")"
  else
    failed=$((failed + 1))
    echo "DIFFERENT: $name"
    diff "$base/reference.result" "$base/rust.result"
  fi
}

# Latin-1: the name is the length of the file in bytes
compare latin1_2147483646 same 213900 10000 327327
compare latin1_2147483647 jvm 213900 10000 327328
compare latin1_2147483648 same 213900 10000 327329
compare latin1_2147483649 jvm 213900 10000 327330
compare latin1_far same 300000 10000 10
# One character outside of Latin-1 at the end: the name is the length in
# UTF-16 units
compare unicode_817213655 same 80611 10000 8012318 unicode
compare unicode_817213656 same 80612 10000 8002281 unicode
compare unicode_1073741823 same 106900 10000 651504 unicode
# UTF-16 from the first element on: the first and second models are the
# longest that the native image prints
compare utf16_0 same 106900 10000 340823 utf16
compare utf16_1 jvm 106900 10000 340824 utf16
compare utf16_2 same 106900 10000 340825 utf16
compare utf16_3 jvm 106900 10000 340826 utf16
compare utf16_4 same 106900 10000 340827 utf16

echo "$((count - failed)) identical or as documented, $failed different"
test $failed -eq 0
