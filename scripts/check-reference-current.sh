#!/bin/sh
# Fail when the branch `main` of nasa/fpp is not the pinned commit
# (FPP_REFERENCE_COMMIT of scripts/reference.sh): fpp-rust implements "FPP
# as it is now", so a reference that moved is work to do (AGENTS.md, "To
# move the pin"). A scheduled workflow runs this; a pull request does not,
# since the reference moving is no fault of a change.
#
# Exit status: 0 the pin is the head; 1 the head is another commit (the pin
# has to move); 2 the head cannot be read (network, or the branch is gone).
#
# usage: scripts/check-reference-current.sh [repository URL, default https://github.com/nasa/fpp]
set -eu
cd "$(dirname "$0")/.."
. scripts/reference.sh

url=${1:-https://github.com/nasa/fpp}
head=$(git ls-remote "$url" refs/heads/main | cut -f 1)
if test -z "$head"
then
    # Not a moved pin: nothing is known about the reference
    echo "error: cannot read refs/heads/main of $url: the network, or the repository or its branch \`main\` was renamed or removed" >&2
    echo "       this is not a moved pin: the head of the reference is unknown" >&2
    exit 2
fi
if test "$head" = "$FPP_REFERENCE_COMMIT"
then
    echo "the reference pin is the head of main of $url: $head"
    exit 0
fi
echo "error: main of $url is at $head, the reference pin at $FPP_REFERENCE_COMMIT" >&2
echo "       $url/compare/$FPP_REFERENCE_COMMIT...$head" >&2
exit 1
