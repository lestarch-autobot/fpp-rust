//! The tests of the productions of `grammar/common.rs`

use super::*;

#[test]
fn annotation_ok() {
    let s = "

      @ Line 1

      @ Line 2

      active component C {} @< Line 3

                            @< Line 4

      ";
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let (pre, post) = fpp_core::run(&mut ctx, || {
        let source_file = SourceFile::new("input.fpp", s.to_string());
        let tu = parse(source_file, |p| p.trans_unit(), None);
        assert_eq!(tu.0.len(), 1);
        (tu.0[0].pre_annotation(), tu.0[0].post_annotation())
    });
    drop(ctx);
    assert!(diagnostics.is_empty());
    assert_eq!(pre, vec!["Line 1", "Line 2"]);
    assert_eq!(post, vec!["Line 3", "Line 4"]);
}

#[test]
fn comment_ok() {
    parse_all_ok(trans_unit, &["# This is a comment"]);
}

#[test]
fn qual_ident_ok() {
    parse_all_ok(
        |p| p.qual_ident(),
        &["a", "a.b", "a.b.c", ".a", ".a.b", ".a.b.c"],
    );
}

#[test]
fn trans_unit_ok() {
    parse_all_ok(
        trans_unit,
        &[
            "",
            "
        # Some newlines


        ",
            "
        active component C {}
        instance i: C base id 0x100
        constant a = 0
        module M {}
        module template TT () {}
        port P
        struct S {}
        topology T {}
        locate component C at \"c.fpp\"
        type T
        array A = [10] U32
        enum E { X, Y }
        expand TT (constant 1, constant 2, constant 3, constant {member=[1, 2, 3]}, type TypeName, instance i)
        include \"a.fpp\"
        ",
            "
        @ Pre
        active component C {} @< Post
        ",
            "


        constant a = 0


        constant b = 1


        ",
        ],
    );
}

#[test]
fn trans_unit_error() {
    parse_all_error(trans_unit, &["$", "abcd", "1+1"]);
}

// Rust-only: a translation unit must consume all of its input, and
// pre-annotations commit to an element
#[test]
fn trans_unit_all_input_error() {
    parse_all_error(
        trans_unit,
        &[
            "constant a = 1\n}\nconstant b = 2\n",
            "module M { constant a = 1 } }\n",
            "module M {\n  @ dangling\n}\n",
            "constant a = 1\n@ dangling\n",
        ],
    );
}

// Rust-only: when the input ends inside a member, the first error is where
// the Scala parser reports it, at the furthest failure of the alternatives
// of the member
#[test]
fn trans_unit_end_of_input_error() {
    let cases = [
        // A module template definition fails at the name of a module
        ("@ M\nmodule M {", (2, 8)),
        // A module definition expects a name where `template` is
        ("module template T(", (1, 8)),
        ("passive component C {\n  param get port", (2, 9)),
        // The members that share the keyword of the member fail after it
        (
            "passive component C {\n  @ c\n  product container C id",
            (3, 11),
        ),
        (
            "passive component C {\n  @ e\n  event E(a: U32) severity",
            (3, 9),
        ),
        (
            "passive component C {\n  @ t\n  telemetry T: U32 id",
            (3, 13),
        ),
        ("passive component C {\n  @ c\n  async command", (3, 9)),
        (
            "passive component C {\n  @ c\n  async command C(a: U32",
            (3, 17),
        ),
        (
            "passive component C {\n  @ p\n  sync input port p: T priority",
            (3, 8),
        ),
        ("passive component C {\n  @ s\n  state machine S {", (3, 17)),
        (
            "passive component C {\n  @ s\n  state machine instance s: S priority",
            (3, 17),
        ),
        (
            "passive component C {\n  @ p\n  param p: U32 default",
            (3, 9),
        ),
        ("topology T {\n  @ p\n  telemetry packets P {", (3, 13)),
        (
            "topology T {\n  @ p\n  telemetry connections instance a {",
            (3, 13),
        ),
        ("@ d\ndictionary constant c = 1 +", (2, 12)),
        (
            "passive component C {\n  @ p\n  async product recv",
            (3, 17),
        ),
        ("passive component C {\n  @ p\n  command reg", (3, 11)),
        // Without a pre-annotation, the member ends the sequence before it
        ("module M {\n  module N {", (2, 3)),
    ];
    for (s, location) in cases {
        assert_eq!(first_error_location(s), Some(location), "{s}");
    }
}

// Rust-only: when the input ends inside an expression, a type name or
// another construct with alternatives of its own, the first error is the
// furthest failure of the alternatives of the construct
#[test]
fn trans_unit_end_of_input_construct_error() {
    let cases = [
        // An array is the first alternative of a primary expression, and a
        // unary minus fails at the start of the operand
        ("module M {\n  constant a = [1, 2", (2, 16)),
        // The other primary expressions fail at their start
        ("module M {\n  constant a = (", (2, 16)),
        ("module M {\n  constant a = {x = 1", (2, 16)),
        ("module M {\n  constant a = .", (2, 16)),
        // A parenthesized expression or a size fails where the expression
        // or the type name inside it last fails
        ("module M {\n  constant a = (1 + 2", (2, 21)),
        ("module M {\n  constant a = sizeof(F64", (2, 23)),
        ("module M {\n  constant a = sizeof(string size 2", (2, 35)),
        // A subscript is not a selector, so the expression ends before it
        ("module M {\n  constant a = b[1", (2, 17)),
        // A string type with a size is not a type name
        ("module M {\n  array A = [3] string size 1 +", (2, 17)),
        // A transition fails where its actions do
        ("state machine S {\n  choice C { if g enter", (2, 19)),
        ("state machine S {\n  @ i\n  initial do { a }", (3, 18)),
        (
            "state machine S {\n  state A {\n    on s if g enter",
            (3, 15),
        ),
        // The other severity levels and update kinds fail at the first
        // keyword
        (
            "passive component C {\n  event E severity activity",
            (2, 20),
        ),
        (
            "passive component C {\n  telemetry T: U32 update on",
            (2, 27),
        ),
        // A member selection or qualifier fails after its dot
        ("constant a = (a.)\n", (1, 17)),
        ("constant a = sizeof(A.)\n", (1, 23)),
    ];
    for (s, location) in cases {
        assert_eq!(first_error_location(s), Some(location), "{s}");
    }
}

/// Input nested `depth` times: `open`, then `inner`, then `close`
fn nested_input(open: &str, inner: &str, close: &str, depth: usize) -> String {
    format!("{}{inner}{}", open.repeat(depth), close.repeat(depth))
}

/// Run `test` on the stack of the tools
fn on_deep_stack(test: fn()) {
    fpp_core::stack::with_large_stack(test).unwrap();
}

/// The opening and closing text of the expressions that nest. The last one
/// nests two levels at a time.
const NESTING_EXPRESSIONS: [(&str, &str, usize); 4] = [
    ("(", ")", 1),
    ("[", "]", 1),
    ("{ x = ", " }", 1),
    ("[{ x = ", " }]", 2),
];

/// The reference has no limit on nesting but the stack of its JVM; neither
/// has this parser, which takes more stack as it goes deeper. These depths
/// are above what the native image of the reference accepts (4,866
/// parentheses, 3,254 states).
#[test]
fn deep_nesting_ok() {
    on_deep_stack(deep_nesting);
}

fn deep_nesting() {
    for (open, close, levels) in NESTING_EXPRESSIONS {
        let depth = 20_000 / levels;
        parse_all_ok(|p| p.expr_node(), &[&nested_input(open, "1", close, depth)]);
    }
    let depth = 20_000;
    parse_all_ok(trans_unit, &[&nested_input("module M {", "", "}", depth)]);
    parse_all_ok(
        |p| p.def_state(),
        &[&nested_input("state S {", "", "}", depth)],
    );
}
