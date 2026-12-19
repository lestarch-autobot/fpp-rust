#!/bin/bash
# ----------------------------------------------------------------------
# Check out nasa/fprime at the pinned commit (scripts/fprime/pins.sh) and
# apply the patches in scripts/fprime/patches.
#
# usage: scripts/fprime/checkout.sh <directory>
#
# The patches adapt the models of F Prime to the FPP version that fpp-rust
# tracks, where the pinned F Prime commit still targets an older one. Each
# patch says in its header why it is needed. They change models only; both
# the reference tools and fpp-rust build the patched checkout. There is no
# patch while the pinned F Prime commit targets the pinned FPP commit.
# ----------------------------------------------------------------------
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=scripts/fprime/pins.sh
. "$here/pins.sh"
directory=$1

if ! test -d "$directory/.git"
then
  git init -q "$directory"
  git -C "$directory" remote add origin "$FPRIME_REPOSITORY"
fi
git -C "$directory" fetch -q --depth 1 origin "$FPRIME_COMMIT"
git -C "$directory" checkout -q -f FETCH_HEAD
git -C "$directory" submodule update -q --init --recursive --depth 1
for patch in "$here"/patches/*.patch
do
  test -e "$patch" || continue
  git -C "$directory" apply "$patch"
  echo "applied $(basename "$patch")"
done
