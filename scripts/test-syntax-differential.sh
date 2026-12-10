#!/bin/sh
# Self-test of the `syntax` Differential part: plant defects in the error
# selection of the parser, one at a time, and check that the part reports
# each.
#
# A defect is a production that no longer commits where Parser.scala does
# (`~!`, `~>!`, `<~!`). The parser then accepts the same inputs, and reports
# an error at another place with another message. One is planted in each
# grammar area that has such commits: the opening brace of `omit { ... }` in a
# telemetry packet set, the closing brace of a choice of a state machine, the
# `]` of a subscript, the size of an array, the size of a queue or stack and
# the name of a module template. One commit is added where Parser.scala has
# none, and more defects are planted in the lexer and the reporting (below).
#
# scripts/production-coverage.py makes the same check for every commit of
# the grammar, inside the Rust parser; this one runs a few of them through
# the comparison with the reference.
#
# usage: scripts/test-syntax-differential.sh
set -eu
cd "$(dirname "$0")/.."

grammar=fpp_parser/src/parser/grammar
file=
restore() {
    [ -z "$file" ] || { mv "$file.orig" "$file"; touch "$file"; }
    file=
}
# The tools with a defect are debug builds: they build in a fraction of the
# time, and the release build that the other checks use stays as it is. The
# restored file is touched: cargo rebuilds what is newer than its output
trap restore EXIT
FPP_RUST_BIN=$PWD/target/debug
export FPP_RUST_BIN

# plant <file> <line that commits, a regular expression> <line without the commit> <source>
# The source is one of scripts/syntax-productions.txt, whose token deletions
# show the defect; the part runs them over all of those sources
plant() {
    source=$4
    grep -qx "$source" scripts/syntax-productions.txt || {
        echo "test-syntax-differential: not a source of the productions: $source" >&2
        exit 1
    }
    plant_in "$grammar/$1" "$2" "$3" --deletions "$source"
}

# plant_in <file> <line, a regular expression> <line with the defect> <arguments of fuzz-syntax.py>
plant_in() {
    restore
    file=$1
    [ "$(grep -c "$2" "$file")" = 1 ] || {
        echo "test-syntax-differential: the line to plant the defect in has changed: $1: $2" >&2
        exit 1
    }
    cp "$file" "$file.orig"
    sed -i.bak "s/$2/$3/" "$file" && rm -f "$file.bak"
    cargo build -p fpp --quiet
    planted=$2
    shift 3
    if scripts/fuzz-syntax.py --allow-reference-crashes "$@" >target/planted-defect.log 2>&1; then
        cat target/planted-defect.log
        echo "test-syntax-differential: the defect planted in $file was not detected: $planted" >&2
        exit 1
    fi
    grep -q "of .* files identical" target/planted-defect.log || {
        cat target/planted-defect.log
        echo "test-syntax-differential: the comparison did not run" >&2
        exit 1
    }
    echo "test-syntax-differential: the defect planted in $file was detected:"
    grep -v "identical" target/planted-defect.log | head -5
}

syntax=reference/fpp/compiler/tools/fpp-syntax/test
plant topology.rs 'p.accept(LeftCurly).commit(p)?;' 'p.accept(LeftCurly)?;' "$syntax/syntax.fpp"
plant state_machine.rs '^            p.accept(RightCurly).commit(p)?;$' '            p.accept(RightCurly)?;' "$syntax/state-machine.fpp"
plant expr.rs 'p.accept(RightSquare).commit(p)?;' 'p.accept(RightSquare)?;' "$syntax/syntax.fpp"
plant definition.rs 'let size = p.index().commit(p)?;' 'let size = p.index()?;' "$syntax/syntax.fpp"
plant topology.rs 'p.keyword(Size).commit(p)?;' 'p.keyword(Size)?;' "$syntax/syntax.fpp"
plant template.rs 'let name = p.name().commit(p)?;' 'let name = p.name()?;' "$syntax/syntax.fpp"
# The opposite defect, a commit that Parser.scala does not have: after `(`
# the expression. An error inside parentheses inside a subscript is then
# `expression expected` where the reference says `unexpected token`
plant expr.rs 'let inner = p.expr_node()?;' 'let inner = p.expr_node().commit(p)?;' \
    tests/corpus/syntax-productions/review5-parens.fpp

# The lexer of the reference stops at an error that leaves it without a
# token; the defect is a lexer that goes on, and reports the errors after it
plant_in fpp_lexer/src/lexer.rs 'self.reference_stopped |= !self.reference_has_token;' \
    'self.reference_stopped |= false;' --lexer-errors --count 0

# The reference stops at the first file that fails; the defect goes on to
# report the invalid tokens of the file included after it
plant_in fpp/src/reference_emitter.rs 'if !last.ptr_eq(&file) =>' 'if false =>' --lexer-includes

# The parts of an identifier are those of the Java runtime; the defect
# leaves out the first character of each range of them
plant_in fpp_lexer/src/chars.rs 'partition_point(|(first, _)| \*first <= unit)' \
    'partition_point(|(first, _)| *first < unit)' --code-points
