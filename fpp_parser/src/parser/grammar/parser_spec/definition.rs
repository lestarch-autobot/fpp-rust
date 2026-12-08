//! The tests of the productions of `grammar/definition.rs`

use super::*;

#[test]
fn def_abs_type_ok() {
    parse_all_ok(|p| p.def_abs_type(), &["type t"]);
}

#[test]
fn def_alias_type_ok() {
    parse_all_ok(
        |p| p.def_alias_type(),
        &["type a = U32", "type a = F32", "dictionary type a = string"],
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
            "I8", "I16", "I32", "I64", "U8", "U16", "U32", "U64", "F32", "F64", "bool", "string",
            "a", "a.b", "a.b.c",
        ],
    );
}

#[test]
fn type_name_error() {
    parse_all_error(|p| p.type_name(), &["a.", "1+3"]);
}

#[test]
fn type_name_error_annotation() {
    parse_all_error(|p| p.type_name(), &["@"]);
}
