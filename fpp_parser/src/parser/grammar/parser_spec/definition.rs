//! The tests of the productions of `grammar/definition.rs`

use super::*;
use fpp_ast::{Expr, ExprKind, RangeBoundKind, TypeNameKind};

#[test]
fn def_abs_type_ok() {
    parse_all_ok(|p| p.def_abs_type(), &["type t"]);
}

#[test]
fn def_alias_type_ok() {
    parse_all_ok(
        |p| p.def_alias_type(),
        &[
            "type a = U32",
            "type a = F32",
            "dictionary type a = string",
            "type a = U8 in [0, 10]",
            "dictionary type a = F32 in (--, 10.5)",
        ],
    );
}

#[test]
fn def_array_ok() {
    parse_all_ok(
        |p| p.def_array(),
        &[
            "array a = [10] U32",
            "array a = [10] U32 default 0",
            "array a = [10] U32 default 0 format \"{} counts\"",
            "dictionary array a = [10] U32",
            "array a = [10] U32 in [1, 5] default 1",
        ],
    );
}

#[test]
fn def_constant_ok() {
    parse_all_ok(
        |p| p.def_constant(),
        &[
            "constant a = 0",
            "dictionary constant a = 0",
            "constant a = sizeof(bool)",
        ],
    );
}

#[test]
fn def_enum_ok() {
    parse_all_ok(
        |p| p.def_enum(),
        &[
            "enum E { X, Y }",
            "enum E { X = 0, Y = 1 }",
            "enum E {
          @ Pre
          X = 0 @< Post
          @ Pre
          Y = 1 @< Post
        }",
            "dictionary enum E { X = 0 }",
        ],
    );
}

#[test]
fn def_module_ok() {
    parse_all_ok(
        |p| p.def_module(),
        &[
            "module M {}",
            "module M {
          active component C {}
          instance i: C base id 0x100
          constant a = 0
          module M {}
          port P
          struct S {}
          topology T {}
          locate component C at \"c.fpp\"
          type T
          type K = T
          array A = [10] U32
          enum E { X, Y }
          include \"a.fpp\"
        }",
            "module M {
          @ Pre
          active component C {} @< Post
        }",
        ],
    );
}

#[test]
fn def_port_ok() {
    parse_all_ok(
        |p| p.def_port(),
        &[
            "port P",
            "port P()",
            "port P(x: U32)",
            "port P(x: U32) -> U32",
        ],
    );
}

#[test]
fn def_struct_ok() {
    parse_all_ok(
        |p| p.def_struct(),
        &[
            "struct S {}",
            "struct S { x: U32, y: F32 }",
            "struct S { x: U32 format \"{} steps\", y: F32 format \"{} m/s\" }",
            "struct S { x: U32, y: F32 } default { x = 1, y = 2 }",
            "struct S { x: [3] U32 }",
            "struct S {
          @ Pre
          x: U32 @< Post
          @ Pre
          y: F32 @< Post
        }",
            "dictionary struct S { x: [3] U32 }",
        ],
    );
}

#[test]
fn formal_param_list_ok() {
    parse_all_ok(
        |p| p.formal_param_list(),
        &[
            "",
            "()",
            "(x: U32)",
            "(x: U32, y: F64)",
            "(
             x: U32
             y: F64
           )",
            "(
             @ Pre
             x: U32 @< Post
             @ Pre
             y: F64 @< Post
           )",
            "(
             x: U32,
             y: F64
           )",
            "(
             @ Pre
             x: U32, @< Post
             @ Pre
             y: F64 @< Post
           )",
            "(
             x: U32,
             y: F64,
           )",
            "(
             @ Pre
             x: U32, @< Post
             @ Pre
             y: F64, @< Post
           )",
            "(ref x: string)",
            "(ref x: string size 256)",
        ],
    );
}

#[test]
fn spec_include_ok() {
    parse_all_ok(|p| p.spec_include(), &["include \"file.fpp\""]);
}

#[test]
fn spec_location_ok() {
    parse_all_ok(
        |p| p.spec_loc(),
        &[
            "locate component a.b at \"c.fpp\"",
            "locate component .a.b at \"c.fpp\"",
            "locate constant a.b at \"c.fpp\"",
            "locate constant .a.b at \"c.fpp\"",
            "locate instance a.b at \"c.fpp\"",
            "locate port a.b at \"c.fpp\"",
            "locate state machine a.b at \"c.fpp\"",
            "locate system a.b at \"c.fpp\"",
            "locate type a.b at \"c.fpp\"",
            "locate dictionary type a.b at \"c.fpp\"",
            "locate dictionary constant a.b at \"c.fpp\"",
            "locate template a.b at \"c.fpp\"",
            "locate template $template at \"c.fpp\"",
        ],
    );
}

// Rust-only: only a constant or a type location may be a dictionary location
#[test]
fn spec_location_error() {
    parse_all_error(
        |p| p.spec_loc(),
        &[
            "locate dictionary component a.b at \"c.fpp\"",
            "locate dictionary instance a.b at \"c.fpp\"",
            "locate dictionary state machine a.b at \"c.fpp\"",
            "locate foo a.b at \"c.fpp\"",
        ],
    );
}

#[test]
fn spec_import_ok() {
    parse_all_ok(|p| p.spec_import(), &["import a", "import a.b"]);
}

#[test]
fn type_name_ok() {
    parse_all_ok(
        |p| p.type_name(),
        &[
            "I8",
            "I16",
            "I32",
            "I64",
            "U8",
            "U16",
            "U32",
            "U64",
            "F32",
            "F64",
            "bool",
            "string",
            "a",
            "a.b",
            "a.b.c",
            "U8 in [0, 10]",
            "U8 in (0, 10)",
            "U8 in [0, 10)",
            "U8 in (0, 10]",
            "I16 in (--, 10)",
            "I16 in [--, 10)",
            "U16 in [0, --)",
            "U16 in [0, --]",
            "U16 in [--, --]",
            "F32 in [-1.5, 10.5)",
            "U32 in [a, a + b * 2]",
            "U32 in [(0), sizeof(U8)]",
            "a.b in [0, 10]",
            ".a.b in [0, 10]",
            "T in [0, --] in (--, 5]",
            "U8 in [
             0,
             10
           ]",
            "U8 in (
             --,
             10
           )",
        ],
    );
}

#[test]
fn type_name_error() {
    parse_all_error(
        |p| p.type_name(),
        &[
            "a.",
            "1+3",
            // Missing range
            "U8 in",
            // Missing brackets or parentheses
            "U8 in 0, 10",
            "U8 in [0, 10",
            "U8 in 0, 10]",
            // Wrong brackets
            "U8 in {0, 10}",
            // Missing comma
            "U8 in [0 10]",
            // Wrong number of bounds
            "U8 in []",
            "U8 in [0]",
            "U8 in [0, ]",
            "U8 in [, 10]",
            "U8 in [0, 1, 2]",
            // Bound is not an expression or --
            "U8 in [-, 10]",
            "U8 in [0, U8]",
            // in is a reserved word
            "in",
        ],
    );
}

/// The type name of `s`, its bounds (the kind and the integer literal) and
/// the column where it starts, from the outermost range inwards
fn range_type_name(s: &str) -> Vec<(u32, String)> {
    use fpp_core::Spanned;
    fn bound(kind: &RangeBoundKind, bound: &Option<Expr>) -> String {
        match bound.as_ref().map(|e| &e.kind) {
            None => format!("{kind:?} --"),
            Some(ExprKind::LiteralInt(n)) => format!("{kind:?} {n}"),
            Some(other) => panic!("unexpected bound {other:?}"),
        }
    }
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(std::io::sink()));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("input.fpp", s.to_string());
        let parsed = parse(source, |p| p.type_name(), None);
        let type_name = parsed.unwrap_or_else(|_| panic!("no type name: {s}"));
        let mut out = vec![];
        let mut next = &type_name;
        loop {
            let column = next.span().start().column();
            match &next.kind {
                TypeNameKind::Range {
                    type_name,
                    lower_kind,
                    lower,
                    upper,
                    upper_kind,
                } => {
                    let (lower, upper) = (bound(lower_kind, lower), bound(upper_kind, upper));
                    out.push((column, format!("{lower}, {upper}")));
                    next = type_name;
                }
                other => {
                    out.push((column, format!("{other:?}")));
                    return out;
                }
            }
        }
    })
}

#[test]
fn type_name_range_ast() {
    let ranges = range_type_name("I16 in (--, 10]");
    assert_eq!(ranges[0].1, "Exclusive --, Inclusive 10");
    assert_eq!(ranges[1].1, "Integer(I16)");

    // Chained ranges associate to the left, and each starts where its type
    // name does
    let ranges = range_type_name("  U8 in [0, --] in (--, 5)");
    assert_eq!(ranges[0].1, "Exclusive --, Exclusive 5");
    assert_eq!(ranges[1].1, "Inclusive 0, Inclusive --");
    let columns: Vec<_> = ranges.iter().map(|(column, _)| *column).collect();
    assert_eq!(columns, [2, 2, 2]);
}

#[test]
fn type_name_error_annotation() {
    parse_all_error(|p| p.type_name(), &["@"]);
}
