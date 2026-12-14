#!/bin/sh
# ----------------------------------------------------------------------
# Fail unless the native image of the reference tools in a directory was
# built from the pinned commit (FPP_REFERENCE_COMMIT of
# scripts/reference.sh).
#
# usage: scripts/check-reference-native.sh [directory]
#        (default: target/reference/native)
#
# scripts/build-reference-native.sh records the commit in the file
# REFERENCE_COMMIT of the directory. An image that stays in target/ when the
# pin moves is the reference of another commit: a comparison with it reports
# differences that are not ours, and measurements of it are not those of
# the pin. Every script that takes the native image calls this first.
# ----------------------------------------------------------------------

root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/scripts/reference.sh"

dir=${1:-$root/target/reference/native}
if ! test -f "$dir/REFERENCE_COMMIT"
then
  echo "error: $dir/REFERENCE_COMMIT does not exist: the native image of the reference there is of an unrecorded commit; run scripts/build-reference-native.sh" >&2
  exit 1
fi
commit=$(cat "$dir/REFERENCE_COMMIT")
if test "$commit" != "$FPP_REFERENCE_COMMIT"
then
  echo "error: the native image of the reference in $dir was built from $commit, the reference pin is $FPP_REFERENCE_COMMIT; run scripts/build-reference-native.sh" >&2
  exit 1
fi
version=$("$dir/fpp" --version) || exit 1
if test "$version" != "fpp $FPP_REFERENCE_VERSION"
then
  echo "error: the native image of the reference in $dir is '$version', the reference pin is 'fpp $FPP_REFERENCE_VERSION'; run scripts/build-reference-native.sh" >&2
  exit 1
fi
