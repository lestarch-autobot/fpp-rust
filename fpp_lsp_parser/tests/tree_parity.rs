//! The lossless parser and the compiler parser build the same expression
//! trees: see `parity/mod.rs` for what is compared. The corpus and its
//! mutations are in `corpus_parity.rs`; these cases need no checkout.

mod parity;

/// Both parsers accept `text` and give it the same expression trees.
fn check(text: &str) {
    assert!(parity::compiler_parser_accepts(text), "{text}");
    assert_eq!(parity::disagreement(text), None, "{text}");
}

#[test]
fn every_kind_of_expression() {
    check("constant a = -(b.c[1] + 2 * 3) - [1, {x = sizeof(U32)}].y\n");
    check("constant a = [true, 1.5e3, 0x10, \"s\", \"\"\"\nt\n\"\"\"]\n");
    check("constant a = {x = {y = [[1], [2]]}, z = 1}\n");
}

#[test]
fn precedence_and_associativity() {
    for (a, b) in [("+", "-"), ("-", "+"), ("*", "/"), ("/", "*")] {
        check(&format!("constant a = 1 {a} 2 {b} 3 {a} 4\n"));
    }
    for (low, high) in [
        ("+", "*"),
        ("-", "/"),
        ("<<", "+"),
        (">>", "-"),
        ("<<", "*"),
    ] {
        check(&format!(
            "constant a = 1 {low} 2 {high} 3 {low} 4 {high} 5\n"
        ));
        check(&format!(
            "constant a = 1 {high} 2 {low} 3 {high} 4 {low} 5\n"
        ));
    }
    check("constant a = 1 << 2 >> 3 << 4\n");
    check("constant a = - 1 + 2\n");
    check("constant a = -(-1) * -2\n");
    check("constant a = -a.b[1].c + 2\n");
    check("constant a = -(1 + 2) * 3 - (4 - (5 - 6))\n");
}

#[test]
fn expressions_in_definitions() {
    check("array A = [2 + 3 * 4] U32 default [1 - 2 - 3, 4]\n");
    check("enum E : U8 { A = 1 << 2 + 3, B = (4) } default E.A\n");
    check("struct S { x: [2 * 3] U32, y: string size 4 + 5 * 6 } default { x = [1, 2] }\n");
    check(
        "active component C {\n  async command X(a: U32) opcode 0x10 - 1 priority 1 + 2 * 3\n}\n",
    );
    check("instance c: C base id 0x100 + 2 * 0x10 queue size 10 - 1 - 2\n");
}

#[test]
fn comments_and_line_continuations() {
    check("constant a = 1 + \\\n  2 * # why\n  3\n");
    check("constant a = [\n  1 # one\n  2 + 3\n]\n");
    check("constant a = (\n  1 +\n  2\n)\n");
}
