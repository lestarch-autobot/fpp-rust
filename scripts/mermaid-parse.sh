#!/usr/bin/env bash
# Parse the Mermaid text of every state-machine diagram with Mermaid itself
# (the version of the lock file of editors/code, the one the state-machine
# view of the extension renders with):
#
# - every state machine of the models of the reference tests and of the
#   tests of fpp_diagram, and of F Prime when a checkout is named;
# - a state machine for every word of the lexer of the Mermaid state
#   grammar (read from that Mermaid), in each case, as the name of states,
#   of a choice, of signals and of actions.
#
# Each text must be accepted and must hold exactly the states, choices and
# transitions of the state machine.
#
#   (cd editors/code && yarn install --frozen-lockfile)
#   scripts/mermaid-parse.sh [--fprime path/to/fprime]
set -euo pipefail
cd "$(dirname "$0")/.."

fprime=
if [ "${1:-}" = --fprime ]; then
    fprime=$(cd "$2" && pwd)
fi

out=target/mermaid-parse
scripts/remove-tree.sh "$out"
mkdir -p "$out"

words=$(cd editors/code && node test/mermaid-parse.mjs --words)
FPP_MERMAID_OUT=$PWD/$out FPP_MERMAID_WORDS=$words FPP_MERMAID_MODELS=$fprime \
    cargo test --release -p fpp_diagram --test ids -- --ignored --nocapture \
    write_the_mermaid_of_every_state_machine
(cd editors/code && node test/mermaid-parse.mjs "../../$out")
