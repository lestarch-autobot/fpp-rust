#!/bin/sh -e
# ----------------------------------------------------------------------
# Build the native image of the reference (Scala) FPP tools at the pinned
# nasa/fpp commit: what nasa/fpp releases as its native build, and what the
# benchmarks compare fpp-rust with.
#
# usage: scripts/build-reference-native.sh [dest-dir]
#        (default: target/reference/native)
#
# The image is built from the reference jar in target/reference/bin
# (scripts/fetch-reference.sh or scripts/build-reference.sh) with the
# native-image command line of the reference `compiler/release` script; the
# jar carries the native-image configuration of the reference. The result is
# the layout of that script: the executable `fpp` and one `fpp-<tool>` shell
# launcher per tool.
#
# Requirements: GraalVM for the pinned release of the JDK
# (FPP_REFERENCE_JDK of scripts/reference.sh) with native-image, which
# scripts/fetch-reference-graalvm.sh downloads; set FPP_GRAALVM_JAVA_HOME to
# it, as for the reference script. The Java runtime in the image is that of
# the GraalVM, and its messages are part of the output of the tools, so
# another release is refused (scripts/check-reference-jdk.sh). To pass flags to
# native-image, set FPP_NATIVE_IMAGE_FLAGS. Takes one to two minutes.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

if test -z "$FPP_GRAALVM_JAVA_HOME"
then
  echo "error: set FPP_GRAALVM_JAVA_HOME to a GraalVM with native-image" 1>&2
  exit 1
fi
"$root/scripts/check-reference-jdk.sh" "$FPP_GRAALVM_JAVA_HOME/bin/java"
jar="$root/target/reference/bin/fpp.jar"
if ! test -f "$jar"
then
  echo "error: $jar does not exist; run scripts/fetch-reference.sh" 1>&2
  exit 1
fi
# The image is recorded as the pin below, so the jar must be the pin
if test "$(cat "$root/target/reference/bin/REFERENCE_COMMIT" 2> /dev/null)" != "$FPP_REFERENCE_COMMIT"
then
  echo "error: $jar is not of the reference pin $FPP_REFERENCE_COMMIT; run scripts/fetch-reference.sh" 1>&2
  exit 1
fi

dest=${1:-$root/target/reference/native}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)

unset JDK_JAVA_OPTIONS
# shellcheck disable=SC2086  # the flags are words
"$FPP_GRAALVM_JAVA_HOME/bin/native-image" $FPP_NATIVE_IMAGE_FLAGS \
  --sun-misc-unsafe-memory-access=allow \
  --enable-native-access=ALL-UNNAMED \
  -jar "$jar" -o "$dest/fpp"
rm -f "$dest"/*.txt

for tool in $(cat "$root/reference/fpp/compiler/tools.txt")
do
  # The launcher of the reference release script.
  # shellcheck disable=SC2016  # written as is
  echo '#!/bin/sh
  "`dirname $0`/fpp" '"$tool"' "$@"' > "$dest/fpp-$tool"
  chmod +x "$dest/fpp-$tool"
done

echo "$FPP_REFERENCE_COMMIT" > "$dest/REFERENCE_COMMIT"
"$root/scripts/check-reference-native.sh" "$dest"
echo "Native image of the reference tools installed at $dest"
