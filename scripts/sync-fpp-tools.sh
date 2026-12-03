#!/bin/sh -e
# ----------------------------------------------------------------------
# Merge new upstream work from fprime-community/fpp-tools.
#
# This repository is a fork-style import: the fpp-tools crates sit at the
# repository root with their full history, so a sync is an ordinary merge.
#
# usage: scripts/sync-fpp-tools.sh [ref]     (default: master)
#
# Run on a feature branch with a clean work tree. Resolve conflicts if
# there are any, run the checks in AGENTS.md, and land the branch with a
# merge commit (not a squash) so that upstream history stays reachable.
# ----------------------------------------------------------------------

upstream=https://github.com/fprime-community/fpp-tools.git
ref=${1:-master}

cd "$(dirname "$0")/.."
git fetch "$upstream" "$ref"
echo "Merging fpp-tools $(git rev-parse FETCH_HEAD)"
git merge --no-ff --no-commit FETCH_HEAD || true
echo "Review the merge, then commit it. Files this repository replaced (README.md,"
echo ".github/workflows) should keep our version."
