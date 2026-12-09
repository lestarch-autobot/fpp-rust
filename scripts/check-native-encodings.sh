#!/bin/sh
# Compare the character sets that fpp takes for the locale
# (fpp_xml_fpp_writer/src/xml/native_charset.rs, used by
# fpp/src/native_encoding.rs) with those of a Java runtime (FPP_REF_JAVA,
# JAVA_HOME or PATH; FPP_JAVAC names the compiler), through
# scripts/jdk-probe/NativeProbe.java: the bytes of every character, as a file
# name and written to a stream, and what random bytes decode to, for each
# character set of scripts/jdk-probe/native-charsets.txt.
#
#   scripts/check-native-encodings.sh            # native_deltas.txt is current, and all agree
#   scripts/check-native-encodings.sh --update   # write native_deltas.txt again
set -e
cd "$(dirname "$0")/.."
if test -n "$FPP_REF_JAVA"; then java=$FPP_REF_JAVA
elif test -n "$JAVA_HOME"; then java=$JAVA_HOME/bin/java
else java=java
fi
unset JDK_JAVA_OPTIONS
scripts/check-reference-jdk.sh "$java"
out=target/native-encodings
cases=scripts/jdk-probe/native-cases.py
deltas=fpp_xml_fpp_writer/src/xml/native_deltas.txt
mkdir -p "$out"
"${FPP_JAVAC:-javac}" -d "$out" scripts/jdk-probe/NativeProbe.java
cargo build --quiet --release -p fpp_xml_fpp_writer --features probe --example jdk_probe
rust=target/release/examples/jdk_probe

"$cases" encode > "$out/encode.cases"
FPP_PROBE_ROWS=1 "$java" -cp "$out" NativeProbe < "$out/encode.cases" > "$out/rows.java.txt"
FPP_PROBE_ROWS=1 FPP_PROBE_INVERTED=1 "$rust" native < "$out/encode.cases" > "$out/rows.rust.txt"
"$cases" deltas "$out/rows.java.txt" "$out/rows.rust.txt" > "$out/native_deltas.txt"
if test "$1" = --update; then
  cp "$out/native_deltas.txt" "$deltas"
  cargo build --quiet --release -p fpp_xml_fpp_writer --features probe --example jdk_probe
elif ! cmp -s "$out/native_deltas.txt" "$deltas"; then
  echo "$deltas differs from what the Java runtime gives" >&2
  exit 1
fi
"$cases" decode "${GITHUB_RUN_ID:-1}" "${FPP_PROBE_CASES:-20000}" > "$out/decode.cases"
for part in encode decode; do
  "$java" -cp "$out" NativeProbe < "$out/$part.cases" > "$out/$part.java.txt"
  "$rust" native < "$out/$part.cases" > "$out/$part.rust.txt"
  if ! cmp -s "$out/$part.java.txt" "$out/$part.rust.txt"; then
    echo "$part: differs from the Java runtime" >&2
    diff "$out/$part.java.txt" "$out/$part.rust.txt" | head -20 >&2
    exit 1
  fi
  echo "$part: $(wc -l < "$out/$part.cases") cases agree"
done
