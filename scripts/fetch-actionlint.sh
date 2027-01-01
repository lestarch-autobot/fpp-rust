#!/bin/sh -e
# ----------------------------------------------------------------------
# Download the pinned release of actionlint for this platform from its
# GitHub release, checksum-verified.
#
# usage: scripts/fetch-actionlint.sh [dest-dir]
#        (default: target/actionlint)
#
# Prints the path of the executable.
# ----------------------------------------------------------------------

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
version=1.7.7

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) platform=linux_amd64 checksum=023070a287cd8cccd71515fedc843f1985bf96c436b7effaecce67290e7e0757 ;;
  Linux-aarch64) platform=linux_arm64 checksum=401942f9c24ed71e4fe71b76c7d638f66d8633575c4016efd2977ce7c28317d0 ;;
  Darwin-arm64) platform=darwin_arm64 checksum=2693315b9093aeacb4ebd91a993fea54fc215057bf0da2659056b4bc033873db ;;
  Darwin-x86_64) platform=darwin_amd64 checksum=28e5de5a05fc558474f638323d736d822fff183d2d492f0aecb2b73cc44584f5 ;;
  *)
    echo "error: no pinned actionlint for $(uname -s) $(uname -m)" 1>&2
    exit 1
    ;;
esac

sha256()
{
  if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

dest=${1:-$root/target/actionlint}
mkdir -p "$dest"
url=https://github.com/rhysd/actionlint/releases/download/v$version/actionlint_${version}_$platform.tar.gz
curl --fail --location --silent --show-error --retry 5 -o "$dest/actionlint.tar.gz" "$url"
if test "$(sha256 "$dest/actionlint.tar.gz")" != "$checksum"
then
  echo "error: checksum mismatch for $url" 1>&2
  exit 1
fi
tar -xzf "$dest/actionlint.tar.gz" -C "$dest" actionlint
rm "$dest/actionlint.tar.gz"
echo "$dest/actionlint"
