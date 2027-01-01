#![cfg(test)]
use crate::semantics::Type;
use crate::semantics::spec::*;
use std::sync::Arc;

mod ranges;
mod rust_only;
mod size_of;

// ---------------------------------------------------------------------------
// "type identity" should ...
// ---------------------------------------------------------------------------

#[test]
fn type_identity_holds_for_identical_pairs() {
    with_test_ctx(|| {
        let cases: Vec<(Arc<Type>, Arc<Type>)> = vec![
            duplicate(default_abs_type()),
            duplicate(default_array()),
            duplicate(default_enum()),
            duplicate(default_struct()),
            duplicate(default_alias_type()),
            duplicate(boolean()),
            duplicate(f32()),
            duplicate(f64()),
            duplicate(i16()),
            duplicate(i32()),
            duplicate(i64()),
            duplicate(i8()),
            duplicate(integer()),
            duplicate(u16()),
            duplicate(u32()),
            duplicate(u64()),
            duplicate(u8()),
        ];
        for (a, b) in cases {
            assert!(Type::identical(&a, &b), "expected identical: {a} == {b}");
        }
    });
}

#[test]
fn type_identity_does_not_hold_for_distinct_pairs() {
    with_test_ctx(|| {
        use fpp_ast::IntegerKind::*;
        let cases: Vec<(Arc<Type>, Arc<Type>)> = vec![
            (abs_type("T0", 0), abs_type("T1", 1)),
            (enumeration("E0", I32, 0), enumeration("E1", U32, 1)),
            (
                array("A0", anon_array(None, i32()), 0),
                array("A1", anon_array(None, u32()), 1),
            ),
            (
                struct_("S0", anon_struct(&[]), 0, &[]),
                struct_("S1", anon_struct(&[]), 1, &[]),
            ),
            (
                array("A", anon_array(None, i32()), 0),
                struct_("S0", anon_struct(&[]), 1, &[]),
            ),
            (default_abs_type(), default_enum()),
            (default_array(), default_struct()),
            (boolean(), string(None)),
            duplicate(string(None)),
            (f32(), f64()),
            (i8(), u32()),
            duplicate(anon_array(None, i32())),
            duplicate(anon_struct(&[])),
            (alias_type("TAliasU32", u32(), 0), u32()),
            (
                alias_type("AliasE", enumeration("E", I32, 0), 1),
                enumeration("E", I32, 0),
            ),
        ];
        for (a, b) in cases {
            assert!(
                !Type::identical(&a, &b),
                "expected NOT identical: {a} vs {b}"
            );
        }
    });
}

// ---------------------------------------------------------------------------
// "type conversion" should ...
// ---------------------------------------------------------------------------

fn may_be_converted(from: &Arc<Type>, to: &Arc<Type>) -> bool {
    Type::convert(from, to).is_ok()
}

#[test]
fn type_conversion_allowed_pairs() {
    with_test_ctx(|| {
        use fpp_ast::IntegerKind::*;
        // (from, to) pairs that must be convertible.
        let cases: Vec<(Arc<Type>, Arc<Type>)> = vec![
            (i32(), i32()),
            (i32(), f32()),
            (enumeration("E", I32, 0), i32()),
            (anon_array(None, i32()), anon_array(None, i32())),
            (anon_array(Some(3), i32()), anon_array(Some(3), i32())),
            (
                anon_array(Some(3), i32()),
                anon_array(Some(3), anon_array(None, u32())),
            ),
            (anon_array(None, i32()), anon_array(Some(3), i32())),
            (anon_array(Some(3), i32()), anon_array(None, i32())),
            (
                anon_array(None, enumeration("E", I32, 0)),
                anon_array(None, i32()),
            ),
            (
                array("A", anon_array(None, i32()), 0),
                anon_array(None, u32()),
            ),
            (
                array("A0", anon_array(None, i32()), 0),
                array("A1", anon_array(None, u32()), 1),
            ),
            (string(None), anon_array(None, string(None))),
            (enumeration("E", I32, 0), anon_array(None, i32())),
            (
                anon_array(Some(3), i32()),
                anon_array(Some(3), anon_array(Some(3), i32())),
            ),
            (anon_struct(&[("x", i32())]), anon_struct(&[("x", i32())])),
            (
                anon_struct(&[("x", i32())]),
                anon_struct(&[("x", anon_array(None, i32()))]),
            ),
            (
                anon_struct(&[("x", i32())]),
                anon_struct(&[("x", i32()), ("y", i32())]),
            ),
            (
                struct_("S", anon_struct(&[("x", i32())]), 0, &[]),
                anon_struct(&[("x", i32())]),
            ),
            (
                struct_("S0", anon_struct(&[("x", i32())]), 0, &[]),
                struct_("S1", anon_struct(&[("x", i32())]), 1, &[]),
            ),
            (string(None), anon_struct(&[("x", string(None))])),
            (
                anon_struct(&[("x", i32())]),
                anon_struct(&[("x", anon_struct(&[("y", i32())]))]),
            ),
            (default_alias_type(), default_alias_type()),
            (
                enumeration("E", I32, 0),
                alias_type("AliasE", enumeration("E", I32, 0), 1),
            ),
            (
                alias_type("AliasE", enumeration("E", I32, 0), 1),
                enumeration("E", I32, 0),
            ),
            (alias_type("AliasE", enumeration("E", I32, 0), 1), i32()),
            (default_alias_type(), default_abs_type()),
            (alias_type("AliasU32", u32(), 0), u32()),
            (u32(), alias_type("AliasU32", u32(), 0)),
        ];
        for (from, to) in cases {
            assert!(
                may_be_converted(&from, &to),
                "expected convertible: {from} -> {to}"
            );
        }
    });
}

#[test]
fn type_conversion_disallowed_pairs() {
    with_test_ctx(|| {
        use fpp_ast::IntegerKind::*;
        let cases: Vec<(Arc<Type>, Arc<Type>)> = vec![
            (string(None), boolean()),
            (i32(), enumeration("E", I32, 0)),
            (
                anon_array(None, i32()),
                anon_array(None, enumeration("E", I32, 0)),
            ),
            (anon_array(Some(3), i32()), anon_array(Some(4), i32())),
            (
                array("A", anon_array(None, i32()), 0),
                anon_array(None, string(None)),
            ),
            (
                array("A0", anon_array(None, i32()), 0),
                array("A1", anon_array(None, string(None)), 1),
            ),
            (string(None), anon_array(None, i32())),
            (
                anon_struct(&[("x", i32())]),
                anon_struct(&[("x", string(None))]),
            ),
            (anon_struct(&[("x", i32())]), anon_struct(&[("y", i32())])),
            (
                struct_("S", anon_struct(&[("x", i32())]), 0, &[]),
                anon_struct(&[("x", string(None))]),
            ),
            (
                struct_("S0", anon_struct(&[("x", i32())]), 0, &[]),
                struct_("S1", anon_struct(&[("x", string(None))]), 1, &[]),
            ),
            (string(None), anon_struct(&[("x", i32())])),
            (anon_array(None, i32()), anon_struct(&[])),
            (anon_struct(&[]), anon_array(None, i32())),
            (i32(), alias_type("AliasE", enumeration("E", I32, 0), 1)),
            (
                struct_("S", anon_struct(&[("x", i32())]), 0, &[]),
                alias_type("U32Alias", enumeration("E", U16, 1), 2),
            ),
        ];
        for (from, to) in cases {
            assert!(
                !may_be_converted(&from, &to),
                "expected NOT convertible: {from} -> {to}"
            );
        }
    });
}

// ---------------------------------------------------------------------------
// "common types" should ...
// ---------------------------------------------------------------------------

#[test]
fn common_types_allowed_pairs() {
    with_test_ctx(|| {
        use fpp_ast::IntegerKind::*;
        // ((t1, t2), expected)
        type P = (Arc<Type>, Arc<Type>);
        let cases: Vec<(P, Arc<Type>)> = vec![
            ((i32(), i32()), i32()),
            ((default_abs_type(), default_abs_type()), default_abs_type()),
            ((default_array(), default_array()), default_array()),
            ((default_enum(), default_enum()), default_enum()),
            ((default_struct(), default_struct()), default_struct()),
            ((i32(), i8()), integer()),
            ((f32(), f64()), f64()),
            ((i32(), f64()), f64()),
            ((f64(), i32()), f64()),
            // Enums
            ((enumeration("E", I32, 0), i32()), i32()),
            ((enumeration("E", I32, 0), f64()), f64()),
            ((i32(), enumeration("E", I32, 0)), i32()),
            ((f64(), enumeration("E", I32, 0)), f64()),
            (
                (enumeration("E0", I32, 0), enumeration("E1", I32, 1)),
                i32(),
            ),
            (
                (enumeration("E0", I32, 0), enumeration("E1", I8, 1)),
                integer(),
            ),
            // Arrays
            (
                (anon_array(Some(3), i32()), anon_array(Some(3), i8())),
                anon_array(Some(3), integer()),
            ),
            (
                (integer(), anon_array(Some(3), integer())),
                anon_array(Some(3), integer()),
            ),
            (
                (anon_array(Some(3), integer()), integer()),
                anon_array(Some(3), integer()),
            ),
            (
                (
                    anon_array(Some(3), integer()),
                    anon_array(Some(3), anon_array(Some(4), integer())),
                ),
                anon_array(Some(3), anon_array(Some(4), integer())),
            ),
            (
                (
                    array("A0", anon_array(Some(3), i32()), 0),
                    array("A1", anon_array(Some(3), i8()), 1),
                ),
                anon_array(Some(3), integer()),
            ),
            (
                (
                    anon_array(Some(3), i32()),
                    array("A1", anon_array(Some(3), i8()), 1),
                ),
                anon_array(Some(3), integer()),
            ),
            (
                (
                    array("A0", anon_array(Some(3), i32()), 0),
                    anon_array(Some(3), i8()),
                ),
                anon_array(Some(3), integer()),
            ),
            // Structs
            (
                (anon_struct(&[("x", i32())]), anon_struct(&[("x", i32())])),
                anon_struct(&[("x", i32())]),
            ),
            (
                (anon_struct(&[("x", i32())]), anon_struct(&[("x", i8())])),
                anon_struct(&[("x", integer())]),
            ),
            (
                (anon_struct(&[("x", i32())]), anon_struct(&[("y", i8())])),
                anon_struct(&[("x", i32()), ("y", i8())]),
            ),
            (
                (
                    anon_struct(&[("x", i32())]),
                    anon_struct(&[("x", i8()), ("y", i8())]),
                ),
                anon_struct(&[("x", integer()), ("y", i8())]),
            ),
            (
                (integer(), anon_struct(&[("x", integer())])),
                anon_struct(&[("x", integer())]),
            ),
            (
                (anon_struct(&[("x", integer())]), integer()),
                anon_struct(&[("x", integer())]),
            ),
            (
                (
                    anon_struct(&[("x", i32())]),
                    anon_struct(&[("x", anon_struct(&[("x", i8())]))]),
                ),
                anon_struct(&[("x", anon_struct(&[("x", integer())]))]),
            ),
            (
                (
                    struct_("S0", anon_struct(&[("x", i32())]), 0, &[]),
                    struct_("A1", anon_struct(&[("x", i8())]), 1, &[]),
                ),
                anon_struct(&[("x", integer())]),
            ),
            (
                (
                    anon_struct(&[("x", i32())]),
                    struct_("A1", anon_struct(&[("x", i8())]), 1, &[]),
                ),
                anon_struct(&[("x", integer())]),
            ),
            (
                (
                    struct_("S0", anon_struct(&[("x", i32())]), 0, &[]),
                    anon_struct(&[("x", i8())]),
                ),
                anon_struct(&[("x", integer())]),
            ),
            // (enum E, type E1 = E) -> E
            (
                (
                    enumeration("E", I32, 0),
                    alias_type("E1", enumeration("E", I32, 0), 1),
                ),
                enumeration("E", I32, 0),
            ),
            // Simple common underlying type
            (
                (
                    alias_type("E1", enumeration("E", I32, 0), 1),
                    alias_type("E2", enumeration("E", I32, 0), 2),
                ),
                enumeration("E", I32, 0),
            ),
            // Common ancestor #1
            (
                (
                    alias_type("E3", alias_type("E1", enumeration("E", I32, 0), 2), 4),
                    alias_type("E2", alias_type("E1", enumeration("E", I32, 0), 2), 5),
                ),
                alias_type("E1", enumeration("E", I32, 0), 2),
            ),
            // Common ancestor #2
            (
                (
                    alias_type("E2", alias_type("E1", enumeration("E", I32, 0), 2), 5),
                    alias_type(
                        "E4",
                        alias_type("E3", alias_type("E1", enumeration("E", I32, 0), 2), 4),
                        6,
                    ),
                ),
                alias_type("E1", enumeration("E", I32, 0), 2),
            ),
            // No common ancestor -> compute using the underlying type
            (
                (
                    alias_type("A1", enumeration("E0", I32, 0), 3),
                    alias_type("A2", enumeration("E1", I32, 1), 4),
                ),
                i32(),
            ),
        ];
        for ((t1, t2), expected) in cases {
            let ct = Type::common_type(&t1, &t2);
            assert_common_type_eq(&ct, &expected);
        }
    });
}

#[test]
fn common_types_disallowed_pairs() {
    with_test_ctx(|| {
        type P = (Arc<Type>, Arc<Type>);
        let cases: Vec<P> = vec![
            (string(None), boolean()),
            (anon_array(None, i32()), anon_struct(&[])),
            (anon_struct(&[]), anon_array(None, i32())),
            (anon_array(Some(3), i32()), anon_array(Some(4), i8())),
            (
                anon_array(Some(3), i32()),
                anon_array(Some(3), string(None)),
            ),
            (string(None), anon_array(Some(3), integer())),
            (anon_array(Some(3), integer()), string(None)),
            (
                anon_array(Some(4), integer()),
                anon_array(Some(3), anon_array(Some(4), integer())),
            ),
            (
                anon_struct(&[("x", integer())]),
                anon_struct(&[("x", string(None))]),
            ),
            (string(None), anon_struct(&[("x", integer())])),
            (anon_struct(&[("x", integer())]), string(None)),
            (default_array(), default_struct()),
            (default_struct(), default_array()),
            (default_array(), anon_struct(&[])),
            (anon_struct(&[]), default_array()),
            (default_struct(), anon_array(None, i32())),
            (anon_array(None, i32()), default_struct()),
        ];
        for (t1, t2) in cases {
            let ct = Type::common_type(&t1, &t2);
            assert!(
                ct.is_none(),
                "expected no common type for ({t1}, {t2}), got {}",
                ct.map(|t| t.to_string()).unwrap_or_default()
            );
        }
    });
}

// ---------------------------------------------------------------------------
// "displayable type" should ...
// ---------------------------------------------------------------------------

#[test]
fn displayable_types() {
    with_test_ctx(|| {
        let displayable: Vec<Arc<Type>> = vec![
            i32(),
            f32(),
            boolean(),
            string(None),
            default_enum(),
            default_array(),
            default_struct(),
            array(
                "A1",
                anon_array(None, array("A2", anon_array(None, i32()), 10)),
                11,
            ),
            struct_("S1", anon_struct(&[("x", i32())]), 12, &[]),
        ];
        for ty in displayable {
            assert!(ty.is_displayable(), "expected displayable: {ty}");
        }

        let not_displayable: Vec<Arc<Type>> = vec![
            integer(),
            anon_array(None, i32()),
            anon_struct(&[]),
            default_abs_type(),
            array("A3", anon_array(None, default_abs_type()), 20),
            array(
                "A4",
                anon_array(None, array("A5", anon_array(None, default_abs_type()), 21)),
                22,
            ),
            struct_("S2", anon_struct(&[("x", default_abs_type())]), 23, &[]),
            struct_(
                "S3",
                anon_struct(&[(
                    "x",
                    struct_("S4", anon_struct(&[("x", default_abs_type())]), 24, &[]),
                )]),
                25,
                &[],
            ),
        ];
        for ty in not_displayable {
            assert!(!ty.is_displayable(), "expected NOT displayable: {ty}");
        }
    });
}
