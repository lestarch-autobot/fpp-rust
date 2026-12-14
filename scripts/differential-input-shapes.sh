#!/bin/bash
# Compares the tools that read standard input with the reference tools, live,
# on the inputs that are not files of text (sixth review of unit A): standard
# input that is closed, that cannot be read, that is a directory or the null
# device; an input without end (`/dev/zero`); and a valid model of more than
# 16 MiB, as a file and on standard input. Standard output is compared by
# its checksum, standard error and the status as they are.
#
#   scripts/differential-input-shapes.sh [--no-endless | --only-endless |
#                                          --record-endless | --recorded-endless]
#
# The reference is the jar (scripts/fetch-reference.sh), or the tools in
# FPP_REFERENCE_BIN. On `/dev/zero` the JVM of the jar took 52 s and 6.6 GB
# (Linux x86-64; with a heap of 4.5 GB it ends with `Java heap space`,
# which is not what is compared here), the native image 107 s and 4.2 GB:
# --no-endless leaves that input out, --only-endless compares nothing else,
# so that a machine with less memory can take the native image for it.
# A machine that cannot hold the reference on that input at all (the macOS
# runners of CI) runs --recorded-endless: only our tool, compared with what
# the reference wrote, which --record-endless generates on Linux from the
# native image into tests/corpus/endless-input.
# Needs the release build.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
rust_bin=${FPP_RUST_BIN:-$root/target/release}
endless=yes
shapes=yes
case ${1:-} in
--no-endless) endless=no ;;
--only-endless) shapes=no ;;
--record-endless) shapes=no; endless=record ;;
--recorded-endless) shapes=no; endless=recorded ;;
"") ;;
*) echo "usage: $0 [--no-endless | --only-endless | --record-endless | --recorded-endless]" >&2; exit 2 ;;
esac
recorded=$root/tests/corpus/endless-input
test -n "${FPP_REFERENCE_BIN:-}" || test $endless = recorded ||
  "$root/scripts/check-reference-jdk.sh" || exit 1
# A native image of the reference (it has the one executable `fpp`) must be
# the one of the pinned commit
if test -n "${FPP_REFERENCE_BIN:-}" && test -x "$reference_bin/fpp"
then "$root/scripts/check-reference-native.sh" "$reference_bin" || exit 1
fi
base=$(mktemp -d "${TMPDIR:-/tmp}/fpp-input-shapes.XXXXXX") || { echo "no scratch directory" >&2; exit 2; }
trap 'cd "$root" && "$root/scripts/remove-tree.sh" "$base"' EXIT
mkdir "$base/directory"
failed=0
count=0

# A valid model of a little more than 16 MiB
awk 'BEGIN { for (i = 0; i < 620000; i++) printf "constant c%07d = %d # filler\n", i, i }' \
  > "$base/large.fpp"
test "$(wc -c < "$base/large.fpp")" -gt 16777216 || { echo "the model is too small" >&2; exit 2; }

# run <side> <bin> <tool> <shell words after the tool: arguments and redirections>
run() {
  out=$base/$1
  "$root/scripts/remove-tree.sh" "$out"
  mkdir "$out"
  (
    cd "$base" || exit 1
    # The words are redirections of the shell, so they are evaluated
    eval "\"$2/$3\" $4" > "$out/stdout" 2> "$out/stderr"
    echo $? > "$out/status"
  )
  cksum < "$out/stdout" > "$out/stdout.cksum"
  rm "$out/stdout"
}

# compare <tool> <shell words>
compare() {
  count=$((count + 1))
  run reference "$reference_bin" "$1" "$2"
  run rust "$rust_bin" "$1" "$2"
  if diff -r "$base/reference" "$base/rust" > "$base/diff" 2>&1
  then
    echo "identical: $1 $2 (status $(cat "$base/rust/status"))"
  else
    echo "DIFFERENT: $1 $2"
    sed 's/^/    /' "$base/diff" | head -20
    failed=$((failed + 1))
  fi
}

if test $shapes = yes
then
  for tool in fpp-syntax fpp-check fpp-depend fpp-to-fpp
  do
    compare $tool '0<&-'
    compare $tool '0>/dev/null'
    compare $tool '0>>appended'
    compare $tool '0<>/dev/null'
    compare $tool '0</dev/null'
    compare $tool '0<>appended'
    compare $tool '0<directory'
    # The write end of a pipe
    compare $tool '0> >(cat > /dev/null)'
    test -e /dev/full && compare $tool '0>/dev/full'
  done
  compare fpp-syntax 'large.fpp'
  compare fpp-syntax '-a large.fpp'
  compare fpp-syntax '< large.fpp'
fi
# endless <name> <shell words>: fpp-syntax on an input without end
endless() {
  case $endless in
  yes) compare fpp-syntax "$2" ;;
  record)
    run reference "$reference_bin" fpp-syntax "$2"
    "$root/scripts/remove-tree.sh" --below "$recorded" "$recorded/${1:?}"
    mkdir -p "$recorded/$1"
    cp "$base/reference/"* "$recorded/$1"
    echo "recorded: fpp-syntax $2 (status $(cat "$recorded/$1/status"))"
    ;;
  recorded)
    count=$((count + 1))
    run rust "$rust_bin" fpp-syntax "$2"
    if diff -r "$recorded/$1" "$base/rust" > "$base/diff" 2>&1
    then
      echo "as recorded: fpp-syntax $2 (status $(cat "$base/rust/status"))"
    else
      echo "DIFFERENT from the record: fpp-syntax $2"
      sed 's/^/    /' "$base/diff" | head -20
      failed=$((failed + 1))
    fi
    ;;
  esac
}
if test $endless != no
then
  endless stdin '< /dev/zero'
  endless file '/dev/zero'
fi
test $endless != record || exit 0

echo "$((count - failed)) of $count input shapes identical"
test $failed -eq 0
