#!/bin/sh
# Regenerate the character sets of fpp-from-xml from the Java runtime of the
# reference (FPP_REF_JAVA, JAVA_HOME or PATH; the JDK that runs the reference
# tools; FPP_JAVAC names a Java compiler if `javac` is not the one to use) and
# fail if a file in the repository differs: the single-byte sets
# (src/xml/charsets.rs) and the multi-byte sets (src/xml/multibyte.bin), which
# the generator also checks against the runtime on random input, and the
# tables and samples of the decoders ported by hand (src/xml/iscii91.bin,
# src/xml/iso2022cn.bin), and the collation elements of the collator of the
# runtime (src/collation.bin).
#
#   scripts/check-charsets.sh            # check
#   scripts/check-charsets.sh --update   # rewrite the files
set -e
cd "$(dirname "$0")/.."
if test -n "$FPP_REF_JAVA"; then java=$FPP_REF_JAVA
elif test -n "$JAVA_HOME"; then java=$JAVA_HOME/bin/java
else java=java
fi
unset JDK_JAVA_OPTIONS
source=fpp_xml_fpp_writer/src/xml
tools=fpp_xml_fpp_writer/tools
opens=java.xml/com.sun.org.apache.xerces.internal.util=ALL-UNNAMED
mkdir -p target/charsets
"${FPP_JAVAC:-javac}" -d target/charsets "$tools/Charsets.java" "$tools/Multibyte.java" \
  "$tools/Ported.java" "$tools/Collation.java"
"$java" --add-opens "$opens" -cp target/charsets Charsets > target/charsets.rs
rustfmt --edition 2024 target/charsets.rs
"$java" -Xmx3g --add-opens "$opens" -cp target/charsets Multibyte \
  > target/multibyte.bin 2> target/multibyte.log
for name in iscii91 iso2022cn; do
  "$java" --add-opens "$opens" --add-opens jdk.charsets/sun.nio.cs.ext=ALL-UNNAMED \
    -cp target/charsets Ported "$name" > "target/$name.bin"
done
"$java" -cp target/charsets Collation > target/collation.bin
for file in charsets.rs multibyte.bin iscii91.bin iso2022cn.bin ../collation.bin; do
  generated=target/$(basename "$file")
  if test "$1" = --update; then
    cp "$generated" "$source/$file"
  elif ! cmp -s "$generated" "$source/$file"; then
    echo "$source/$file differs from what the Java runtime generates" >&2
    test "$file" != charsets.rs || diff "$source/$file" "$generated" | head -20 >&2
    exit 1
  fi
done
# the character sets that have no table, for the record of a run
cat target/multibyte.log
