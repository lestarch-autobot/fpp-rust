#!/usr/bin/env bash
# Run a command with FPP_TEST_TREES in a directory that folds the case and
# the Unicode form of names, and FPP_TEST_FOLDS saying so:
#   scripts/in-folding-directory.sh cargo test -p fpp_lsp_server --test real_paths -- --include-ignored
# Linux: a directory of ext4 made for it (needs sudo for the mount). macOS:
# a directory of target/, on the volume of the checkout, which must fold
# (the default; a case-sensitive volume is refused).
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
dir="$root/target/folding.$$"
mkdir -p "$dir"
if [ "$(uname)" = Darwin ]; then
  trap '"$root/scripts/remove-tree.sh" "$dir"' EXIT
  mkdir "$dir/trees"
  touch "$dir/trees/A"
  test -e "$dir/trees/a" || { echo "$dir/trees does not fold names" >&2; exit 1; }
  rm "$dir/trees/A"
  FPP_TEST_TREES="$dir/trees" FPP_TEST_FOLDS=case,form "$@"
  exit
fi
truncate -s 256M "$dir.img"
mkfs.ext4 -q -O casefold "$dir.img"
sudo mount -o loop "$dir.img" "$dir"
trap 'sudo umount "$dir"; "$root/scripts/remove-tree.sh" "$dir"; rm -f "$dir.img"' EXIT
sudo chown "$(id -u)" "$dir"
mkdir "$dir/trees"
chattr +F "$dir/trees"
touch "$dir/trees/A"
test -e "$dir/trees/a" || { echo "$dir/trees does not fold names" >&2; exit 1; }
rm "$dir/trees/A"
FPP_TEST_TREES="$dir/trees" FPP_TEST_FOLDS=case,form "$@"
