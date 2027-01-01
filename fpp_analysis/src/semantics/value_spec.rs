#![cfg(test)]

use crate::semantics::spec::*;
use crate::semantics::{
    AbsTypeValue, AnonArrayValue, AnonStructValue, ArrayValue, BooleanValue, EnumConstantValue,
    FloatValue, IntegerValue, MathError, MathResult, PrimitiveIntegerValue, StringValue,
    StructValue, Type, Value,
};
use indexmap::IndexMap;
use std::sync::Arc;

mod conversions;
mod rust_only;

/// Structural equality on `Value` (which does not derive `PartialEq`): Scala's
/// case-class equality. Named types compare by definition.
///
/// Floats use exact `f64` equality because every test uses whole/half numbers.
fn values_eq(a: &Value, b: &Value) -> bool {
    match (a, b) {
        (
            Value::PrimitiveInteger(PrimitiveIntegerValue {
                value: v1,
                kind: k1,
            }),
            Value::PrimitiveInteger(PrimitiveIntegerValue {
                value: v2,
                kind: k2,
            }),
        ) => v1 == v2 && k1 == k2,
        (Value::Integer(IntegerValue(v1)), Value::Integer(IntegerValue(v2))) => v1 == v2,
        (
            Value::Float(FloatValue {
                value: v1,
                kind: k1,
            }),
            Value::Float(FloatValue {
                value: v2,
                kind: k2,
            }),
        ) => v1 == v2 && k1 == k2,
        (Value::Boolean(BooleanValue(v1)), Value::Boolean(BooleanValue(v2))) => v1 == v2,
        (Value::String(StringValue(v1)), Value::String(StringValue(v2))) => v1 == v2,
        (
            Value::EnumConstant(EnumConstantValue { value: v1, ty: t1 }),
            Value::EnumConstant(EnumConstantValue { value: v2, ty: t2 }),
        ) => v1 == v2 && t1.node.node_id == t2.node.node_id,
        (Value::AnonArray(a1), Value::AnonArray(a2)) => anon_arrays_eq(a1, a2),
        (
            Value::Array(ArrayValue {
                anon_array: a1,
                ty: t1,
            }),
            Value::Array(ArrayValue {
                anon_array: a2,
                ty: t2,
            }),
        ) => anon_arrays_eq(a1, a2) && t1.node.node_id == t2.node.node_id,
        (
            Value::AnonStruct(AnonStructValue { members: m1 }),
            Value::AnonStruct(AnonStructValue { members: m2 }),
        ) => members_eq(m1, m2),
        (
            Value::Struct(StructValue {
                anon_struct: AnonStructValue { members: m1 },
                ty: t1,
            }),
            Value::Struct(StructValue {
                anon_struct: AnonStructValue { members: m2 },
                ty: t2,
            }),
        ) => members_eq(m1, m2) && t1.node.node_id == t2.node.node_id,
        (Value::AbsType(AbsTypeValue { ty: t1 }), Value::AbsType(AbsTypeValue { ty: t2 })) => {
            t1.node.node_id == t2.node.node_id
        }
        _ => false,
    }
}

fn anon_arrays_eq(a1: &AnonArrayValue, a2: &AnonArrayValue) -> bool {
    let scalars_eq = match (&a1.scalar, &a2.scalar) {
        (Some(s1), Some(s2)) => values_eq(s1, s2),
        (None, None) => true,
        _ => false,
    };
    scalars_eq && a1.len() == a2.len() && a1.iter().zip(a2.iter()).all(|(x, y)| values_eq(x, y))
}

fn members_eq(m1: &IndexMap<String, Value>, m2: &IndexMap<String, Value>) -> bool {
    m1.len() == m2.len()
        && m1
            .iter()
            .all(|(name, v1)| m2.get(name).is_some_and(|v2| values_eq(v1, v2)))
}

/// Drives a table of `(lhs, rhs, expected)` cases through a binary op.
/// `Some(v)` means `Ok` (checked with `values_eq`); `None` means that the
/// operation does not apply to the values.
#[track_caller]
fn check_binop(
    op_name: &str,
    op: impl Fn(&Value, &Value) -> MathResult,
    cases: Vec<(Value, Value, Option<Value>)>,
) {
    for (a, b, expected) in cases {
        let got = op(&a, &b);
        match (&got, &expected) {
            (Ok(g), Some(e)) => {
                assert!(values_eq(g, e), "{a} {op_name} {b}: expected {e}, got {g}")
            }
            (Err(MathError::InvalidInputs), None) => {}
            (Err(err), None) => panic!("{a} {op_name} {b}: expected InvalidInputs, got {err:?}"),
            (Ok(g), None) => panic!("{a} {op_name} {b}: expected error, got {g}"),
            (Err(_), Some(e)) => panic!("{a} {op_name} {b}: expected {e}, got error"),
        }
    }
}

/// Drives a table of `(value, type, expected)` cases through `Value::convert`.
#[track_caller]
fn check_convert(cases: Vec<(Value, Arc<Type>, Option<Value>)>) {
    for (value, ty, expected) in cases {
        let got = value.convert(&ty);
        match (&got, &expected) {
            (Some(g), Some(e)) => {
                assert!(
                    values_eq(g, e),
                    "convert {value} to {ty}: expected {e}, got {g}"
                )
            }
            (None, None) => {}
            (Some(g), None) => panic!("convert {value} to {ty}: expected None, got {g}"),
            (None, Some(e)) => panic!("convert {value} to {ty}: expected {e}, got None"),
        }
    }
}

// ---------------------------------------------------------------------------
// "getType" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_get_type() {
    with_test_ctx(|| {
        let pairs: Vec<(Value, Arc<Type>)> = vec![
            (default_i8(), i8()),
            (default_i16(), i16()),
            (default_i32(), i32()),
            (default_i64(), i64()),
            (default_u8(), u8()),
            (default_u16(), u16()),
            (default_u32(), u32()),
            (default_u64(), u64()),
            (default_integer(), integer()),
            (default_f32(), f32()),
            (default_f64(), f64()),
            (default_boolean(), boolean()),
            (default_string(), string(None)),
            (default_anon_array_3_u32(), default_anon_array_3_u32_type()),
            (array_value(), array_type()),
            (enumeration_value(), enum_type()),
            (anon_struct_value(), anon_struct_type()),
            (struct_value(), struct_type()),
        ];
        for (v, expected) in pairs {
            assert!(
                types_structurally_eq(&v.get_type(), &expected),
                "get_type({v}) expected `{expected}`, got `{}`",
                v.get_type()
            );
        }
    });
}

// ---------------------------------------------------------------------------
// "add" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_add() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (create_i8(1), create_i8(2), Some(create_integer(3))),
            (create_i8(1), create_integer(2), Some(create_integer(3))),
            (create_i8(1), create_f32(2.0), Some(create_f64(3.0))),
            (create_f32(1.0), create_f32(2.0), Some(create_f64(3.0))),
            (create_f32(1.0), create_f64(2.0), Some(create_f64(3.0))),
            (enumeration_value(), create_i32(1), Some(create_integer(1))),
            (enumeration_value(), create_i16(1), Some(create_integer(1))),
            (create_i32(1), create_string("abc"), None),
            (create_i32(1), default_anon_array_3_u32(), None),
            (create_i32(1), array_value(), None),
            (create_i32(1), anon_struct_value(), None),
            (create_i32(1), struct_value(), None),
            (
                create_string("abc"),
                create_string("def"),
                Some(create_string("abcdef")),
            ),
        ];
        check_binop("+", |a, b| a.add(b), cases);
    });
}

// ---------------------------------------------------------------------------
// "sub" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_sub() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (create_i8(1), create_i8(2), Some(create_integer(-1))),
            (create_i8(1), create_integer(2), Some(create_integer(-1))),
            (create_i8(1), create_f32(2.0), Some(create_f64(-1.0))),
            (create_f32(1.0), create_f32(2.0), Some(create_f64(-1.0))),
            (create_f32(1.0), create_f64(2.0), Some(create_f64(-1.0))),
            (enumeration_value(), create_i32(1), Some(create_integer(-1))),
            (enumeration_value(), create_i16(1), Some(create_integer(-1))),
            (create_i32(1), create_string("abc"), None),
            (create_i32(1), default_anon_array_3_u32(), None),
            (create_i32(1), array_value(), None),
            (create_i32(1), anon_struct_value(), None),
            (create_i32(1), struct_value(), None),
            (create_string("abc"), create_string("def"), None),
        ];
        check_binop("-", |a, b| a.sub(b), cases);
    });
}

// ---------------------------------------------------------------------------
// "mul" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_mul() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (create_i8(1), create_i8(2), Some(create_integer(2))),
            (create_i8(1), create_integer(2), Some(create_integer(2))),
            (create_i8(1), create_f32(2.0), Some(create_f64(2.0))),
            (create_f32(1.0), create_f32(2.0), Some(create_f64(2.0))),
            (create_f32(1.0), create_f64(2.0), Some(create_f64(2.0))),
            (enumeration_value(), create_i32(1), Some(create_integer(0))),
            (enumeration_value(), create_i16(1), Some(create_integer(0))),
            (create_i32(1), create_string("abc"), None),
            (create_i32(1), default_anon_array_3_u32(), None),
            (create_i32(1), array_value(), None),
            (create_i32(1), anon_struct_value(), None),
            (create_i32(1), struct_value(), None),
            (create_string("abc"), create_string("def"), None),
        ];
        check_binop("*", |a, b| a.mul(b), cases);
    });
}

// ---------------------------------------------------------------------------
// "div" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_div() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (create_i8(1), create_i8(2), Some(create_integer(0))),
            (create_i8(1), create_integer(2), Some(create_integer(0))),
            (create_i8(1), create_f32(2.0), Some(create_f64(0.5))),
            (create_f32(1.0), create_f32(2.0), Some(create_f64(0.5))),
            (create_f32(1.0), create_f64(2.0), Some(create_f64(0.5))),
            (enumeration_value(), create_i32(1), Some(create_integer(0))),
            (enumeration_value(), create_i16(1), Some(create_integer(0))),
            (create_i32(1), create_string("abc"), None),
            (create_i32(1), default_anon_array_3_u32(), None),
            (create_i32(1), array_value(), None),
            (create_i32(1), anon_struct_value(), None),
            (create_i32(1), struct_value(), None),
            (create_string("abc"), create_string("def"), None),
        ];
        check_binop("/", |a, b| a.div(b), cases);
    });
}

// ---------------------------------------------------------------------------
// "lshift" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_lshift() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (create_i8(1), create_i8(2), Some(create_integer(4))),
            (create_i32(1), create_i32(3), Some(create_integer(8))),
            (create_i8(-1), create_i8(1), Some(create_integer(-2))),
            (create_i32(1), create_integer(4), Some(create_integer(16))),
            (create_integer(1), create_i32(5), Some(create_integer(32))),
            (
                create_integer(1),
                create_integer(10),
                Some(create_integer(1024)),
            ),
            (enumeration_value(), create_i32(3), Some(create_integer(0))),
            (
                enumeration_value(),
                create_integer(3),
                Some(create_integer(0)),
            ),
            (create_i32(1), enumeration_value(), Some(create_integer(1))),
            (
                create_integer(1),
                enumeration_value(),
                Some(create_integer(1)),
            ),
            (create_i32(1), create_f32(2.0), None),
            (create_f32(1.0), create_i32(2), None),
            (create_i32(1), default_string(), None),
            (default_string(), create_i32(2), None),
            (create_i32(1), default_boolean(), None),
            (default_boolean(), create_i32(2), None),
            (create_i32(1), default_anon_array_3_u32(), None),
            (create_i32(1), array_value(), None),
            (create_i32(1), anon_struct_value(), None),
            (create_i32(1), struct_value(), None),
        ];
        check_binop("<<", |a, b| a.shl(b), cases);
    });
}

// ---------------------------------------------------------------------------
// "rshift" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_rshift() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (create_i8(8), create_i8(1), Some(create_integer(4))),
            (create_i32(16), create_i32(2), Some(create_integer(4))),
            (create_i8(-8), create_i8(1), Some(create_integer(-4))),
            (create_i32(16), create_integer(2), Some(create_integer(4))),
            (create_integer(32), create_i32(2), Some(create_integer(8))),
            (
                create_integer(64),
                create_integer(3),
                Some(create_integer(8)),
            ),
            (enumeration_value(), create_i32(1), Some(create_integer(0))),
            (
                enumeration_value(),
                create_integer(1),
                Some(create_integer(0)),
            ),
            (
                create_i32(16),
                enumeration_value(),
                Some(create_integer(16)),
            ),
            (
                create_integer(16),
                enumeration_value(),
                Some(create_integer(16)),
            ),
            (create_i32(16), create_f32(2.0), None),
            (create_f32(16.0), create_i32(2), None),
            (create_i32(16), default_string(), None),
            (default_string(), create_i32(2), None),
            (create_i32(16), default_boolean(), None),
            (default_boolean(), create_i32(2), None),
            (create_i32(16), default_anon_array_3_u32(), None),
            (create_i32(16), array_value(), None),
            (create_i32(16), anon_struct_value(), None),
            (create_i32(16), struct_value(), None),
        ];
        check_binop(">>", |a, b| a.shr(b), cases);
    });
}

// ---------------------------------------------------------------------------
// "is zero" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_is_zero() {
    with_test_ctx(|| {
        assert!(!create_i32(1).is_zero());
        assert!(create_i32(0).is_zero());
        // default_enum's "X" constant with value 0 is zero.
        assert!(enumeration_value().is_zero());
        assert!(!create_f32(1.0).is_zero());
        assert!(create_f32(0.0).is_zero());
        assert!(!array_value().is_zero());
        assert!(!default_anon_array_3_u32().is_zero());
        assert!(!struct_value().is_zero());
        assert!(!anon_struct_value().is_zero());
    });
}

// ---------------------------------------------------------------------------
// "convert to type" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_convert_to_type() {
    with_test_ctx(|| {
        // anon_struct_value() with the member c = default_i8() added
        let abc_struct = {
            let Value::AnonStruct(AnonStructValue { ref members }) = anon_struct_value() else {
                unreachable!("anon_struct_value is an anonymous struct value")
            };
            let mut members = IndexMap::clone(members);
            members.insert("c".to_string(), default_i8());
            Value::AnonStruct(AnonStructValue::from(members))
        };
        let cases: Vec<(Value, Arc<Type>, Option<Value>)> = vec![
            (create_i8(1), i8(), Some(create_i8(1))),
            (create_i8(1), i16(), Some(create_i16(1))),
            (create_i8(1), f32(), Some(create_f32(1.0))),
            (create_integer(1), i8(), Some(create_i8(1))),
            (create_i8(1), integer(), Some(create_integer(1))),
            (create_f64(1.0), integer(), Some(create_integer(1))),
            (create_f64(1.0), f32(), Some(create_f32(1.0))),
            (enumeration_value(), f32(), Some(create_f32(0.0))),
            (create_i32(0), enum_type(), None),
            (
                create_i32(42),
                default_anon_array_3_u32_type(),
                Some(create_anon_array(3, create_u32(42))),
            ),
            (anon_struct_value(), default_anon_array_3_u32_type(), None),
            (
                array_value(),
                default_anon_array_3_u32_type(),
                Some(default_anon_array_3_u32()),
            ),
            (anon_struct_value(), array_type(), None),
            (
                create_anon_array(2, create_i8(1)),
                default_anon_array_3_u32_type(),
                None,
            ),
            (
                anon_struct_value(),
                anon_struct_type(),
                Some(anon_struct_value()),
            ),
            (
                anon_struct_value(),
                anon_struct(&[("a", string(None))]),
                None,
            ),
            (
                anon_struct_value(),
                anon_struct(&[("a", u32()), ("b", string(None)), ("c", i8())]),
                Some(abc_struct.clone()),
            ),
            (
                struct_value(),
                anon_struct(&[("a", u32()), ("b", string(None)), ("c", i8())]),
                Some(abc_struct),
            ),
            (create_i32(0), anon_struct_type(), None),
            (
                create_i32(0),
                anon_struct(&[("a", u32())]),
                Some(Value::AnonStruct(AnonStructValue::from(IndexMap::from([
                    ("a".to_string(), default_u32()),
                ])))),
            ),
        ];
        check_convert(cases);
    });
}

// ---------------------------------------------------------------------------
// "negate" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_negate() {
    with_test_ctx(|| {
        assert!(values_eq(
            &create_i8(1).negate().unwrap(),
            &create_integer(-1)
        ));
        assert!(values_eq(
            &create_f32(1.0).negate().unwrap(),
            &create_f64(-1.0)
        ));
        assert!(values_eq(
            &create_integer(1).negate().unwrap(),
            &create_integer(-1)
        ));
        assert!(default_string().negate().is_err());
        assert!(default_anon_array_3_u32().negate().is_err());
        assert!(anon_struct_value().negate().is_err());
        assert!(values_eq(
            &create_enum_constant("X", 1).negate().unwrap(),
            &create_integer(-1)
        ));
    });
}

// ---------------------------------------------------------------------------
// "truncate" should ...
// ---------------------------------------------------------------------------

#[test]
fn value_truncate() {
    with_test_ctx(|| {
        // Scalar truncation wraps modulo the type width.
        assert!(values_eq(&create_u8(256).truncate(), &create_u8(0)));
        assert!(values_eq(&create_i8(256).truncate(), &create_i8(0)));
        assert!(values_eq(&create_u8(257).truncate(), &create_u8(1)));
        assert!(values_eq(&create_i8(257).truncate(), &create_i8(1)));
        assert!(values_eq(&create_u8(-1).truncate(), &create_u8(255)));

        // Array truncation is elementwise.
        assert!(values_eq(
            &create_anon_array(3, create_u8(256)).truncate(),
            &create_anon_array(3, create_u8(0))
        ));
        assert!(values_eq(
            &create_anon_array(3, create_i8(256)).truncate(),
            &create_anon_array(3, create_i8(0))
        ));
        assert!(values_eq(
            &create_anon_array(3, create_u8(257)).truncate(),
            &create_anon_array(3, create_u8(1))
        ));
        assert!(values_eq(
            &create_anon_array(3, create_i8(257)).truncate(),
            &create_anon_array(3, create_i8(1))
        ));
        assert!(values_eq(
            &create_anon_array(3, create_u8(-1)).truncate(),
            &create_anon_array(3, create_u8(255))
        ));
    });
}
