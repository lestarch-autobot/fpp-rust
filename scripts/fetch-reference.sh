#!/bin/sh -e
# ----------------------------------------------------------------------
# Download the pre-built reference (Scala) FPP tools: the fpp.jar built
# from the pinned nasa/fpp commit by scripts/build-reference.sh and
# published as a release asset of this repository.
#
# usage: scripts/fetch-reference.sh [dest-dir]     (default: target/reference/bin)
#
# Running the tools needs the pinned release of the Java runtime
# (FPP_REFERENCE_JDK of scripts/reference.sh; FPP_REF_JAVA, else JAVA_HOME,
# else `java` on PATH): the script fails after installing the tools if the
# runtime is another one (scripts/check-reference-jdk.sh). No JDK, sbt or
# submodule checkout is needed.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

dest=${1:-$root/target/reference/bin}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)

sha256()
{
  if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

if ! test -f "$dest/fpp.jar" || test "$(sha256 "$dest/fpp.jar")" != "$FPP_REFERENCE_JAR_SHA256"
then
  curl --fail --location --silent --show-error --retry 3 -o "$dest/fpp.jar.tmp" "$FPP_REFERENCE_JAR_URL"
  if test "$(sha256 "$dest/fpp.jar.tmp")" != "$FPP_REFERENCE_JAR_SHA256"
  then
    echo "error: checksum mismatch for $FPP_REFERENCE_JAR_URL" 1>&2
    exit 1
  fi
  mv "$dest/fpp.jar.tmp" "$dest/fpp.jar"
fi

write_wrapper "$dest/fpp" ""
for tool in $FPP_REFERENCE_TOOLS
do
  write_wrapper "$dest/fpp-$tool" "$tool"
done

echo "$FPP_REFERENCE_COMMIT" > "$dest/REFERENCE_COMMIT"
echo "Reference tools installed at $dest"
"$root/scripts/check-reference-jdk.sh"
