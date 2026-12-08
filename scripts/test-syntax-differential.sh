#!/bin/sh
# Self-test of the `syntax` Differential part: plant a defect in the error
# selection of the parser and check that the part reports it.
#
# The defect: the production of `omit { ... }` in a telemetry packet set no
# longer commits after its opening brace (`omit ~>! lbrace` in Parser.scala).
# The parser then accepts the same inputs, and reports a missing brace at
# another place with another message.
#
# usage: scripts/test-syntax-differential.sh
set -eu
cd "$(dirname "$0")/.."

file=fpp_parser/src/parser/grammar/topology.rs
committed='p.accept(LeftCurly).commit(p)?;'
planted='p.accept(LeftCurly)?;'
[ "$(grep -cF "$committed" "$file")" = 1 ] || {
    echo "test-syntax-differential: the production to plant the defect in has changed" >&2
    exit 1
}
corpus=reference/fpp/compiler/tools/fpp-syntax/test/syntax.fpp

cp "$file" "$file.orig"
# The restored file is touched: cargo rebuilds what is newer than its output
trap 'mv "$file.orig" "$file"; touch "$file"; cargo build --release -p fpp --quiet' EXIT

sed -i.bak "s/$committed/$planted/" "$file" && rm -f "$file.bak"
cargo build --release -p fpp --quiet
if scripts/fuzz-syntax.py --deletions --allow-reference-crashes "$corpus" >target/planted-defect.log 2>&1; then
    cat target/planted-defect.log
    echo "test-syntax-differential: the planted defect was not detected" >&2
    exit 1
fi
grep -q "of .* files identical" target/planted-defect.log || {
    cat target/planted-defect.log
    echo "test-syntax-differential: the comparison did not run" >&2
    exit 1
}
echo "test-syntax-differential: the planted defect was detected:"
grep -v "identical" target/planted-defect.log | head -20
