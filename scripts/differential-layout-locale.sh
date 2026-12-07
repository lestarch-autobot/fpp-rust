#!/bin/sh
# Compares fpp-to-layout with the reference tool where the result depends on
# the character set in which the Java runtime names files: stale files whose
# names it cannot read, and output directories whose names it cannot write.
# Such cases are no supplemental tests, because they need a locale in the
# environment and file names that are not UTF-8, which a checkout on macOS
# cannot hold.
#
#   scripts/differential-layout-locale.sh
#
# Needs the reference tools (scripts/fetch-reference.sh) and the release
# build. Linux only: on macOS the runtime uses UTF-8 whatever the locale.
# The Java runtime must be started directly (FPP_REF_JAVA or JAVA_HOME): a
# launcher written in Python, like the `java` of the fprime-jre package,
# replaces the locale C by C.UTF-8 before the runtime sees it, and the cases
# without LC_ALL then differ.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
reference_bin=${FPP_REFERENCE_BIN:-$root/target/reference/bin}
rust_bin=${FPP_RUST_BIN:-$root/target/release}
base=$(mktemp -d "${TMPDIR:-/tmp}/fpp-layout-locale.XXXXXX")
trap 'rm -rf "$base"' EXIT

model='module M {
  port P
  passive component C {
    output port o: P
    sync input port i: P
  }
  instance a: C base id 0x100
  instance b: C base id 0x200
  topology T {
    instance a
    instance b
    connections Z { a.o -> b.i }
  }
}'
not_utf8=$(printf '\377')
failed=0
count=0

# compare <name> <locale assignments> <set-up> <arguments>: run both tools
# in directories of the same content and compare what they print, their
# status and the files that are there afterwards
compare() {
  count=$((count + 1))
  for side in reference rust
  do
    if test $side = reference; then bin=$reference_bin; else bin=$rust_bin; fi
    work=$base/work
    rm -rf "$work"
    mkdir -p "$work"
    printf '%s\n' "$model" > "$work/model.fpp"
    (
      cd "$work" || exit 1
      eval "$3"
      eval "env $2 \"$bin/fpp-to-layout\" $4" > "$base/$side.stdout" 2> "$base/$side.stderr"
      echo "status $?"
      # The exception line; the frames of the stack trace are not compared
      head -n 1 "$base/$side.stderr"
      cat "$base/$side.stdout"
      find . | LC_ALL=C sort
      find . -type f | LC_ALL=C sort | xargs cksum
    ) > "$base/$side.result" 2>&1
  done
  if cmp -s "$base/reference.result" "$base/rust.result"
  then
    echo "identical: $1"
  else
    failed=$((failed + 1))
    echo "DIFFERENT: $1"
    diff "$base/reference.result" "$base/rust.result"
  fi
}

stale='mkdir M_TLayout; touch M_TLayout/ok.txt M_TLayout/'
compare utf8_stale_name_not_utf8 "LC_ALL=C.UTF-8" "$stale$not_utf8.txt" "model.fpp"
compare utf8_stale_name_utf8 "LC_ALL=C.UTF-8" "${stale}é.txt" "model.fpp"
compare c_stale_name "LC_ALL=C" "${stale}é.txt" "model.fpp"
compare posix_stale_name "LC_ALL=POSIX" "${stale}é.txt" "model.fpp"
compare no_locale_stale_name "-u LC_ALL -u LC_CTYPE -u LANG" "${stale}é.txt" "model.fpp"
compare lang_stale_name "-u LC_ALL -u LC_CTYPE LANG=C" "${stale}é.txt" "model.fpp"
compare ctype_over_lang "-u LC_ALL LC_CTYPE=C LANG=C.UTF-8" "${stale}é.txt" "model.fpp"
compare missing_locale_stale_name "LC_ALL=xx_YY.UTF-8" "${stale}é.txt" "model.fpp"
compare utf8_directory "LC_ALL=C.UTF-8" "true" "-d é/ü model.fpp"
compare utf8_directory_not_utf8 "LC_ALL=C.UTF-8" "true" "-d a$not_utf8 model.fpp"
compare c_directory "LC_ALL=C" "true" "-d é/ü model.fpp"
compare c_directory_slashes "LC_ALL=C" "true" "-d é//ü/ model.fpp"
compare c_directory_exists "LC_ALL=C" "mkdir -p é/ü/M_TLayout; touch é/ü/M_TLayout/a.txt" "-d é/ü model.fpp"
compare c_directory_of_question_marks "LC_ALL=C" \
  "mkdir -p '??/??/M_TLayout'; touch '??/??/M_TLayout/a.txt'" "-d é/ü model.fpp"
compare c_directory_three_bytes "LC_ALL=C" "true" "-d ☃ model.fpp"
compare missing_locale_directory "LC_ALL=xx_YY.UTF-8" "true" "-d é model.fpp"
compare c_directory_ascii "LC_ALL=C" "${stale}é.txt" "-d out model.fpp"

echo "$((count - failed)) identical, $failed different"
test $failed -eq 0
