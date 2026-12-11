#!/bin/sh -e
# ----------------------------------------------------------------------
# Download the GraalVM that builds the native image of the reference tools:
# GraalVM Community for the pinned release of the JDK (scripts/reference.sh),
# checksum-verified.
#
# usage: scripts/fetch-reference-graalvm.sh [dest-dir]
#        (default: target/reference/graalvm)
#
# Prints the directory to set FPP_GRAALVM_JAVA_HOME to, for
# scripts/build-reference-native.sh:
#
#   FPP_GRAALVM_JAVA_HOME=$(scripts/fetch-reference-graalvm.sh) scripts/build-reference-native.sh
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) platform=linux-x64 checksum=$FPP_REFERENCE_GRAALVM_SHA256_linux_x64 ;;
  Linux-aarch64) platform=linux-aarch64 checksum=$FPP_REFERENCE_GRAALVM_SHA256_linux_aarch64 ;;
  Darwin-arm64) platform=macos-aarch64 checksum=$FPP_REFERENCE_GRAALVM_SHA256_macos_aarch64 ;;
  *)
    echo "error: no pinned GraalVM for $(uname -s) $(uname -m)" 1>&2
    exit 1
    ;;
esac

dest=${1:-$root/target/reference/graalvm}
made=.made-by-fetch-reference-graalvm
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)

sha256()
{
  if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

# The archive has one directory; on macOS the JDK is in Contents/Home of it
home()
{
  for candidate in "$dest"/*/Contents/Home "$dest"/*
  do
    if test -x "$candidate/bin/native-image"
    then
      echo "$candidate"
      return
    fi
  done
  return 1
}

if ! home > /dev/null || ! test -f "$dest/$checksum"
then
  # Only a directory that this script filled is emptied: it has the marker
  if test -n "$(ls -A "$dest")"
  then
    "$root/scripts/remove-tree.sh" --marker "$made" "$dest"
  fi
  mkdir -p "$dest"
  : > "$dest/$made"
  url="${FPP_REFERENCE_GRAALVM_URL}_${platform}_bin.tar.gz"
  curl --fail --location --silent --show-error --retry 3 -o "$dest/graalvm.tar.gz" "$url"
  if test "$(sha256 "$dest/graalvm.tar.gz")" != "$checksum"
  then
    echo "error: checksum mismatch for $url" 1>&2
    exit 1
  fi
  tar -xzf "$dest/graalvm.tar.gz" -C "$dest"
  rm "$dest/graalvm.tar.gz"
  : > "$dest/$checksum"
fi
home
