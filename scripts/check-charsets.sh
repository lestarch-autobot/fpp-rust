#!/bin/sh
# Regenerate fpp_xml_fpp_writer/src/xml/charsets.rs from the Java runtime of
# the reference (FPP_REF_JAVA, JAVA_HOME or PATH; the JDK that runs the
# reference tools; FPP_JAVAC names a Java compiler if `javac` is not the one
# to use) and fail if the file in the repository differs.
#
#   scripts/check-charsets.sh            # check
#   scripts/check-charsets.sh --update   # rewrite the file
set -e
cd "$(dirname "$0")/.."
if test -n "$FPP_REF_JAVA"; then java=$FPP_REF_JAVA
elif test -n "$JAVA_HOME"; then java=$JAVA_HOME/bin/java
else java=java
fi
unset JDK_JAVA_OPTIONS
table=fpp_xml_fpp_writer/src/xml/charsets.rs
generated=target/charsets.rs
mkdir -p target
"${FPP_JAVAC:-javac}" -d target/charsets fpp_xml_fpp_writer/tools/Charsets.java
"$java" --add-opens java.xml/com.sun.org.apache.xerces.internal.util=ALL-UNNAMED \
  -cp target/charsets Charsets > "$generated"
rustfmt --edition 2024 "$generated"
if test "$1" = --update; then
  cp "$generated" "$table"
elif ! cmp -s "$generated" "$table"; then
  echo "$table differs from what the Java runtime generates:" >&2
  diff "$table" "$generated" | head -20 >&2
  exit 1
fi
