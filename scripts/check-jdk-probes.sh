#!/bin/sh
# Compare fpp-from-xml with a Java runtime on the probes of scripts/jdk-probe:
# small Java programs that call the public API of the runtime and print what
# they observe, and `examples/jdk_probe.rs` of fpp_xml_fpp_writer, which
# prints the same from the Rust code. The runtime is that of the reference
# (FPP_REF_JAVA, JAVA_HOME or PATH; FPP_JAVAC names the compiler).
#
#   scripts/check-jdk-probes.sh            # recorded runs are current; seeds 2 to 5 and the corpora agree
#   scripts/check-jdk-probes.sh --update   # record the runs again
#   FPP_PROBE_SEEDS="7 8 9" FPP_PROBE_CASES=20000 scripts/check-jdk-probes.sh
set -eu
cd "$(dirname "$0")/.."
if test -n "${FPP_REF_JAVA-}"; then java=$FPP_REF_JAVA
elif test -n "${JAVA_HOME-}"; then java=$JAVA_HOME/bin/java
else java=java
fi
unset JDK_JAVA_OPTIONS
# The recorded runs are those of the pinned release of the JDK
scripts/check-reference-jdk.sh "$java"
out=target/jdk-probe
probes=scripts/jdk-probe
recorded=fpp_xml_fpp_writer/tests
mkdir -p "$out"
"${FPP_JAVAC:-javac}" -d "$out" "$probes"/*.java
cargo build --quiet --release -p fpp_xml_fpp_writer --features probe --example jdk_probe
rust=target/release/examples/jdk_probe

# compare NAME CASES [PROBE MODE]: the runtime and the Rust code on the same cases
compare() {
  "$java" -XX:-UsePerfData -cp "$out" "${3:-ReaderProbe}" < "$2" > "$out/$1.java.txt"
  "$rust" "${4:-reader}" < "$2" > "$out/$1.rust.txt"
  if ! cmp -s "$out/$1.java.txt" "$out/$1.rust.txt"; then
    echo "$1: differs from the Java runtime" >&2
    diff "$out/$1.java.txt" "$out/$1.rust.txt" | head -20 >&2
    exit 1
  fi
  echo "$1: $(wc -l < "$2") cases agree"
}

"$probes/reader-cases.py" 1 700 > "$out/cases.txt"
"$java" -XX:-UsePerfData -cp "$out" ReaderProbe < "$out/cases.txt" > "$out/trace.txt"
for file in cases.txt trace.txt; do
  if test "${1-}" = --update; then
    cp "$out/$file" "$recorded/reader-probe/$file"
  elif ! cmp -s "$out/$file" "$recorded/reader-probe/$file"; then
    echo "$recorded/reader-probe/$file differs from what the probe records" >&2
    exit 1
  fi
done
for seed in ${FPP_PROBE_SEEDS:-2 3 4 5}; do
  "$probes/reader-cases.py" "$seed" "${FPP_PROBE_CASES:-5000}" > "$out/reader-$seed.cases"
  compare "reader-$seed" "$out/reader-$seed.cases"
done
for corpus in utf8 iso2022cn iscii91 jisautodetect; do
  "$probes/reader-cases.py" "$corpus" > "$out/reader-$corpus.cases"
  compare "reader-$corpus" "$out/reader-$corpus.cases"
done
# x-JISAutoDetect again, on other random text for each run of CI
"$probes/reader-cases.py" jisautodetect "${GITHUB_RUN_ID:-$$}" > "$out/reader-jisautodetect-run.cases"
compare reader-jisautodetect-run "$out/reader-jisautodetect-run.cases"
for seed in ${FPP_PROBE_SEEDS:-2 3 4 5}; do
  "$probes/collate-cases.py" "$seed" "${FPP_PROBE_COLLATIONS:-200000}" > "$out/collate-$seed.cases"
  compare "collate-$seed" "$out/collate-$seed.cases" CollateProbe collate
done

# String.toUpperCase and toLowerCase in the languages of a default locale,
# which fpp_core/src/jvm_case.rs follows: the recorded run, which the unit
# tests of that crate replay, and other seeds
cargo build --quiet --release -p fpp_core --example case_probe
"$probes/case-cases.py" 1 3000 > "$out/case-cases.txt"
"$java" -XX:-UsePerfData -cp "$out" CaseProbe < "$out/case-cases.txt" > "$out/case-trace.txt"
for file in cases.txt trace.txt; do
  if test "${1-}" = --update; then
    cp "$out/case-$file" "fpp_core/tests/case-probe/$file"
  elif ! cmp -s "$out/case-$file" "fpp_core/tests/case-probe/$file"; then
    echo "fpp_core/tests/case-probe/$file differs from what the probe records" >&2
    exit 1
  fi
done
for seed in ${FPP_PROBE_SEEDS:-2 3 4 5}; do
  "$probes/case-cases.py" "$seed" "${FPP_PROBE_COLLATIONS:-200000}" > "$out/case-$seed.cases"
  "$java" -XX:-UsePerfData -cp "$out" CaseProbe < "$out/case-$seed.cases" > "$out/case-$seed.java.txt"
  target/release/examples/case_probe < "$out/case-$seed.cases" > "$out/case-$seed.rust.txt"
  if ! cmp -s "$out/case-$seed.java.txt" "$out/case-$seed.rust.txt"; then
    echo "case-$seed: differs from the Java runtime" >&2
    diff "$out/case-$seed.java.txt" "$out/case-$seed.rust.txt" | head -20 >&2
    exit 1
  fi
  echo "case-$seed: $(wc -l < "$out/case-$seed.cases") cases agree"
done

# Files.createDirectories, which fpp_layout_writer/src/java_files.rs follows:
# the recorded answers, which the unit tests of that crate replay, are those
# of the runtime (run as a user that permissions apply to, not as root)
files=fpp_layout_writer/tests/files-probe
if test -d target/files-probe; then chmod -R u+rwx target/files-probe; fi
scripts/remove-tree.sh target/files-probe
mkdir -p target/files-probe
(cd fpp_layout_writer && "$java" -XX:-UsePerfData -cp "../$out" FilesProbe ../target/files-probe \
  < tests/files-probe/cases.txt > "../$out/files.txt")
if test "${1-}" = --update; then
  cp "$out/files.txt" "$files/expected.txt"
elif ! cmp -s "$out/files.txt" "$files/expected.txt"; then
  echo "$files/expected.txt differs from what the probe records" >&2
  diff "$out/files.txt" "$files/expected.txt" | head -20 >&2
  exit 1
fi
echo "files: $(grep -c '^case ' "$files/expected.txt") cases recorded as the Java runtime answers"
cargo test --quiet --release -p fpp_layout_writer java_files
