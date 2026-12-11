#!/bin/sh
# Fail when the branch `main` of nasa/fpp is not the pinned commit
# (FPP_REFERENCE_COMMIT of scripts/reference.sh): fpp-rust implements "FPP
# as it is now", so a reference that moved is work to do (AGENTS.md, "To
# move the pin"). A scheduled workflow runs this; a pull request does not,
# since the reference moving is no fault of a change.
#
# usage: scripts/check-reference-current.sh [repository URL, default https://github.com/nasa/fpp]
set -eu
cd "$(dirname "$0")/.."
. scripts/reference.sh

url=${1:-https://github.com/nasa/fpp}
head=$(git ls-remote "$url" refs/heads/main | cut -f 1)
test -n "$head" || { echo "error: cannot read refs/heads/main of $url" >&2; exit 2; }
if test "$head" = "$FPP_REFERENCE_COMMIT"
then
    echo "the reference pin is the head of main of $url: $head"
    exit 0
fi
echo "error: main of $url is at $head, the reference pin at $FPP_REFERENCE_COMMIT" >&2
echo "       $url/compare/$FPP_REFERENCE_COMMIT...$head" >&2
exit 1
