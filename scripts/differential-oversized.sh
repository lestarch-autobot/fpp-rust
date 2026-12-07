#!/bin/sh
# Compares fpp-to-dict with the reference tool at the lengths where the
# reference can no longer print a dictionary into one Java string: the
# status, the first line of standard error (the frames of the stack trace
# are not compared) and the checksum of the dictionary file.
#
#   scripts/differential-oversized.sh
#
# Not run by CI: the reference needs a heap of 26 GB for these models
# (with less it ends with `Java heap space` before it reaches the limit),
# about 15 s for each, and the files have up to 2 GB. Needs the reference
# tools (scripts/fetch-reference.sh) and the release build.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
generators=$root/tests/generators/unit-d
reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
rust_bin=${FPP_RUST_BIN:-$root/target/release}
FPP_REF_JAVA_OPTIONS=${FPP_REF_JAVA_OPTIONS:--Xmx26g}
export FPP_REF_JAVA_OPTIONS
base=$(mktemp -d "${TMPDIR:-/tmp}/fpp-oversized.XXXXXX")
trap 'rm -rf "$base"' EXIT
failed=0
count=0

# compare <name> <arguments of dict_boundary.py ...>
compare() {
  name=$1
  shift
  count=$((count + 1))
  for side in reference rust
  do
    if test $side = reference; then bin=$reference_bin; else bin=$rust_bin; fi
    work=$base/work
    rm -rf "$work"
    mkdir -p "$work"
    cp "$generators/prelude.fpp" "$work"
    python3 "$generators/dict_boundary.py" "$@" > "$work/model.fpp" || exit 2
    (
      cd "$work" || exit 1
      "$bin/fpp-to-dict" -i prelude.fpp model.fpp > stdout 2> stderr
      echo "status $?"
      head -n 1 stderr
      cat stdout
      cksum TTopologyDictionary.json
    ) > "$base/$side.result" 2>&1
  done
  if cmp -s "$base/reference.result" "$base/rust.result"
  then
    echo "identical: $name: $(tr '\n' ' ' < "$base/rust.result")"
  else
    failed=$((failed + 1))
    echo "DIFFERENT: $name"
    diff "$base/reference.result" "$base/rust.result"
  fi
}

# Latin-1: the name is the length of the file in bytes
compare latin1_2147483646 213900 10000 327327
compare latin1_2147483647 213900 10000 327328
compare latin1_2147483648 213900 10000 327329
compare latin1_2147483649 213900 10000 327330
# One character outside of Latin-1: the name is the length in UTF-16 units
compare utf16_817213655 80611 10000 8012318 unicode
compare utf16_817213656 80612 10000 8002281 unicode
compare utf16_1073741823 106900 10000 651504 unicode

echo "$((count - failed)) identical, $failed different"
test $failed -eq 0
