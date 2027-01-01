//! The tests of the productions of `grammar/expr.rs`

use super::*;

#[test]
fn expression_ok() {
    parse_all_ok(
        |p| p.expr_node(),
        &[
            "-1",
            "1+1",
            "1-1",
            "1*1",
            "1/1",
            "[0, 1, 2]",
            "[
             0
             1
             2
           ]",
            "[
             0,
             1,
             2
           ]",
            "[
             0,
             1,
             2,
           ]",
            "true",
            "false",
            "a.b",
            "a.b.c",
            ".a",
            ".a.b",
            ".a.b.c",
            "1.0",
            "a",
            "1",
            "\"abc\"",
            "{ x = 1, y = 2, z = 3 }",
            "{
             x = 1
             y = 2
             z = 3
           }",
            "{
             x = 1,
             y = 2,
             z = 3
           }",
            "{
             x = 1,
             y = 2,
             z = 3,
           }",
            "sizeof(U32)",
            "sizeof(string size 10)",
            "sizeof(a.b.c)",
            "sizeof(U32 in [0, 10])",
            "1 - -1",
        ],
    );
}

#[test]
fn expression_error() {
    parse_all_error(
        |p| p.expr_node(), // `--` is a single token, not two minus signs
        &["a.", "bool", "--1", "1--1"],
    );
}

#[test]
fn expression_error_annotation() {
    parse_all_error(|p| p.expr_node(), &["@"]);
}

// Rust-only: a subscript that fails before its commit point, or at the end
// of the input, is not a selector, so the expression ends before it, and
// what must follow the expression fails at the bracket, or where the
// subscript fails if that does not commit
#[test]
fn trans_unit_subscript_error() {
    let cases = [
        ("module M {\n  constant a = b[ * 3\n}\n", (2, 17)),
        ("module M {\n  constant a = (b[ * 3\n}\n", (2, 20)),
        ("constant a = (b[)\n", (1, 17)),
        ("constant a = a[b[ * 3]\n", (1, 17)),
        ("array A = [b[ * 3] U32\n", (1, 13)),
        ("constant a = (b[1", (1, 16)),
        ("constant a = a[b[1", (1, 17)),
        ("array A = [b[1", (1, 13)),
        ("constant a = sizeof(string size b[1", (1, 34)),
        ("module M {\n  constant a = a[b[1", (2, 19)),
        ("instance i: C base id 0 {\n  phase b[1", (2, 10)),
        (
            "module M {\n  passive component C {\n    event E severity fatal id b[1",
            (3, 32),
        ),
    ];
    for (s, location) in cases {
        assert_eq!(first_error_location(s), Some(location), "{s}");
    }

    // Files of members, such as an included file holds
    let cases: [(&str, EntryPoint, (u32, u32)); 3] = [
        (
            "event E severity fatal id b[1",
            |p| {
                p.component_members();
            },
            (1, 28),
        ),
        (
            "packet A id b[1",
            |p| {
                p.tlm_packet_set_members();
            },
            (1, 14),
        ),
        (
            "packet A group b[ * 3\n",
            |p| {
                p.tlm_packet_set_members();
            },
            (1, 17),
        ),
    ];
    for (s, entry, location) in cases {
        assert_eq!(first_error_location_in(s, entry), Some(location), "{s}");
    }
}
