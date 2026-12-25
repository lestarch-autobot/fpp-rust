#!/bin/sh -e
# ----------------------------------------------------------------------
# Download the JDK that runs the reference tools: Temurin of the pinned
# release (scripts/reference.sh), from the release of its archives on
# GitHub, checksum-verified. The workflows install it with this script and
# not with actions/setup-java, which asks api.adoptium.net for the archive:
# that service was offline for more than a day (2026-12-24) and every job
# that compares with the reference failed at this step.
#
# usage: scripts/fetch-reference-jdk.sh [dest-dir]
#        (default: target/reference/jdk)
#
# Prints the directory to set JAVA_HOME to.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) platform=x64_linux checksum=$FPP_REFERENCE_TEMURIN_SHA256_x64_linux ;;
  Linux-aarch64) platform=aarch64_linux checksum=$FPP_REFERENCE_TEMURIN_SHA256_aarch64_linux ;;
  Darwin-arm64) platform=aarch64_mac checksum=$FPP_REFERENCE_TEMURIN_SHA256_aarch64_mac ;;
  Darwin-x86_64) platform=x64_mac checksum=$FPP_REFERENCE_TEMURIN_SHA256_x64_mac ;;
  *)
    echo "error: no pinned Temurin for $(uname -s) $(uname -m)" 1>&2
    exit 1
    ;;
esac

dest=${1:-$root/target/reference/jdk}
made=.made-by-fetch-reference-jdk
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
    if test -x "$candidate/bin/java"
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
  url="${FPP_REFERENCE_TEMURIN_URL}_${platform}_${FPP_REFERENCE_TEMURIN_FILE}.tar.gz"
  curl --fail --location --silent --show-error --retry 3 -o "$dest/jdk.tar.gz" "$url"
  if test "$(sha256 "$dest/jdk.tar.gz")" != "$checksum"
  then
    echo "error: checksum mismatch for $url" 1>&2
    exit 1
  fi
  tar -xzf "$dest/jdk.tar.gz" -C "$dest"
  rm "$dest/jdk.tar.gz"
  : > "$dest/$checksum"
fi
home
