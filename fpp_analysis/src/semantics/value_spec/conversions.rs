//! The numeric and the range conversions of `ValueSpec.scala` at
//! `6bad79fb9`, with the operations on operands that `F64` holds exactly.

use super::{check_binop, check_convert};
use crate::semantics::spec::*;
use crate::semantics::{
    AnonArrayValue, AnonStructValue, EnumConstantValue, IntegerValue, MathError,
    PrimitiveIntegerValue, Type, Value,
};
use fpp_ast::IntegerKind;
use num_bigint::BigInt;
use std::sync::Arc;

fn pow2(n: u32) -> BigInt {
    BigInt::from(1) << n
}

fn big(value: impl Into<BigInt>) -> Value {
    Value::Integer(IntegerValue(value.into()))
}

fn prim_u64(value: BigInt) -> Value {
    Value::PrimitiveInteger(PrimitiveIntegerValue {
        value,
        kind: IntegerKind::U64,
    })
}

/// The smallest integer that rounds to infinity at `F32`
fn f32_overflow() -> BigInt {
    pow2(128) - pow2(103)
}

fn u8_enum(member: &str, value: i128) -> Value {
    Value::EnumConstant(EnumConstantValue::new(
        member.to_string(),
        value.into(),
        as_enum_ty(&enumeration("E", IntegerKind::U8, 5)),
    ))
}

fn anon_array_value(elements: Vec<Value>) -> Value {
    Value::AnonArray(AnonArrayValue::new(elements))
}

fn anon_struct_of(members: Vec<(&str, Value)>) -> Value {
    let members: indexmap::IndexMap<_, _> = members
        .into_iter()
        .map(|(name, v)| (name.to_string(), v))
        .collect();
    Value::AnonStruct(AnonStructValue::from(members))
}

/// The operands are converted to `F64`, so there is no loss of precision; an
/// integer that is too large for `F64` has no result
#[test]
fn value_operations_on_large_integers() {
    with_test_ctx(|| {
        type Op = fn(&Value, &Value) -> Result<Value, MathError>;
        let ops: [(&str, Op, [f64; 2]); 4] = [
            ("+", |a, b| a.add(b), [16777218.0, 16777218.0]),
            ("-", |a, b| a.sub(b), [16777216.0, -16777216.0]),
            ("*", |a, b| a.mul(b), [16777217.0, 16777217.0]),
            ("/", |a, b| a.div(b), [16777217.0, 1.0 / 16777217.0]),
        ];
        for (name, op, [left, right]) in ops {
            let mut cases = Vec::new();
            for n in [create_integer(16777217), create_i64(16777217)] {
                cases.push((n.clone(), create_f64(1.0), Some(create_f64(left))));
                cases.push((create_f64(1.0), n, Some(create_f64(right))));
            }
            for n in [pow2(1024), -pow2(1024)] {
                cases.push((big(n.clone()), create_f64(1.0), None));
                cases.push((create_f64(1.0), big(n), None));
            }
            check_binop(name, op, cases);
        }
    });
}

/// Floating-point zero is exact: both signs of zero, and nothing else
#[test]
fn value_floating_point_zero_is_exact() {
    with_test_ctx(|| {
        for v in [create_f32(-0.0), create_f64(0.0), create_f64(-0.0)] {
            assert!(v.is_zero(), "{v}");
        }
        for v in [
            1e-7,
            1e-8,
            -1e-8,
            1e-300,
            f64::from_bits(1),
            f64::NAN,
            f64::INFINITY,
            f64::NEG_INFINITY,
        ] {
            assert!(!create_f64(v).is_zero(), "{v}");
        }
        assert!(!create_f32(f64::from(f32::from_bits(1))).is_zero());
    });
}

#[test]
fn value_convert_numeric_values() {
    with_test_ctx(|| {
        let f32_overflow_double = 2f64.powi(128) - 2f64.powi(103);
        check_convert(vec![
            // Primitive integer to primitive integer: check bounds
            (create_u16(0x1234), u8(), None),
            (create_i16(-0x12), i8(), Some(create_i8(-0x12))),
            (create_i8(-1), u16(), None),
            (create_i64(-1), u64(), None),
            (create_u8(200), i8(), None),
            // Float to integer: truncate toward zero, then check bounds
            (create_f64(2.7), i8(), Some(create_i8(2))),
            (create_f64(-2.7), i8(), Some(create_i8(-2))),
            (create_f64(255.5), u8(), Some(create_u8(255))),
            (create_f64(-0.5), u8(), Some(create_u8(0))),
            (create_f64(256.5), u8(), None),
            (create_f64(-1.5), u8(), None),
            (create_f64(3e9), u32(), Some(create_u32(3000000000))),
            (create_f64(3e9), i32(), None),
            (create_f64(1e10), i32(), None),
            (create_f64(1e10), i64(), Some(create_i64(10000000000))),
            (
                create_f64(1e10),
                integer(),
                Some(create_integer(10000000000)),
            ),
            (
                create_f64(-1e10),
                integer(),
                Some(create_integer(-10000000000)),
            ),
            (create_f64(2f64.powi(63)), i64(), None),
            (create_f64(2f64.powi(63)), u64(), Some(prim_u64(pow2(63)))),
            (create_f64(2f64.powi(64)), u64(), None),
            (
                create_f64(1e30),
                integer(),
                Some(create_integer(1e30f64 as i128)),
            ),
            // Non-finite float to integer: error
            (create_f64(f64::NAN), i32(), None),
            (create_f64(f64::INFINITY), u64(), None),
            (create_f64(f64::NEG_INFINITY), integer(), None),
            // Float to float
            (create_f32(1.5), f64(), Some(create_f64(1.5))),
            (create_f64(0.1), f32(), Some(create_f32(f64::from(0.1f32)))),
            (create_f64(1e300), f32(), None),
            (create_f64(-1e300), f32(), None),
            (create_f64(f32_overflow_double), f32(), None),
            (
                create_f64(f32_overflow_double.next_down()),
                f32(),
                Some(create_f32(f64::from(f32::MAX))),
            ),
            (
                create_f64(f64::INFINITY),
                f32(),
                Some(create_f32(f64::INFINITY)),
            ),
            // Integer to float: round once, error if the result is not finite
            (create_i8(-1), f64(), Some(create_f64(-1.0))),
            (
                create_integer(16777217),
                f32(),
                Some(create_f32(16777216.0)),
            ),
            // Rounding via Double would give 2^60 here
            (
                big(pow2(60) + pow2(36) + 1),
                f32(),
                Some(create_f32(2f64.powi(60) + 2f64.powi(37))),
            ),
            (
                prim_u64(pow2(64) - 1),
                f32(),
                Some(create_f32(2f64.powi(64))),
            ),
            (
                prim_u64(pow2(64) - 1),
                f64(),
                Some(create_f64(2f64.powi(64))),
            ),
            (big(f32_overflow()), f32(), None),
            (
                big(f32_overflow() - 1),
                f32(),
                Some(create_f32(f64::from(f32::MAX))),
            ),
            (big(BigInt::from(10).pow(39)), f32(), None),
            (big(BigInt::from(10).pow(39)), f64(), Some(create_f64(1e39))),
            (big(pow2(1024)), f64(), None),
            (big(-pow2(1024)), f64(), None),
            // Enum to numeric: proceed as if the value had the representation type
            (u8_enum("A", 3), u16(), Some(create_u16(3))),
            (u8_enum("A", 3), f32(), Some(create_f32(3.0))),
            (u8_enum("A", 3), integer(), Some(create_integer(3))),
            (u8_enum("B", 200), i8(), None),
        ]);
    });
}

#[test]
fn value_convert_integer_bounds() {
    with_test_ctx(|| {
        use IntegerKind::*;
        // Written out, so that the test does not depend on the code that
        // computes the bounds
        for (kind, min, max) in [
            (I8, -128, 127),
            (I16, -32768, 32767),
            (I32, -2147483648, 2147483647),
            (I64, -9223372036854775808, 9223372036854775807),
            (U8, 0, 255),
            (U16, 0, 65535),
            (U32, 0, 4294967295),
            (U64, 0, 18446744073709551615i128),
        ] {
            let ty = Arc::new(Type::PrimitiveInt(kind));
            let value = |value: i128| {
                Value::PrimitiveInteger(PrimitiveIntegerValue {
                    value: value.into(),
                    kind,
                })
            };
            check_convert(vec![
                (big(min), ty.clone(), Some(value(min))),
                (big(max), ty.clone(), Some(value(max))),
                (big(min - 1), ty.clone(), None),
                (big(max + 1), ty, None),
            ]);
        }
    });
}

#[test]
fn value_convert_to_range_types() {
    with_test_ctx(|| {
        let u8_range = range(u8(), incl(create_u8(0)), incl(create_u8(10)));
        let u8_excl = range(u8(), excl(create_u8(0)), excl(create_u8(10)));
        let f32_range = range(f32(), incl(create_f32(0.0)), incl(create_f32(10.0)));
        let f64_upper = range(f64(), None, excl(create_f64(10.5)));
        let u8_lower = range(u8(), incl(create_u8(2)), None);
        // A range type whose base type is an alias, and an alias of a range
        let alias_base = range(
            alias_type("TU8", u8(), 7),
            incl(create_u8(0)),
            incl(create_u8(10)),
        );
        let alias_of_range = alias_type("R", u8_range.clone(), 6);
        let array_of_range = anon_array(Some(3), u8_range.clone());
        let struct_of_range = anon_struct(&[("a", u8_range.clone())]);
        check_convert(vec![
            // The examples in the spec
            (create_integer(5), u8_range.clone(), Some(create_u8(5))),
            (create_integer(11), u8_range.clone(), None),
            (create_integer(300), u8_range.clone(), None),
            (create_f64(2.5), f32_range.clone(), Some(create_f32(2.5))),
            (create_u8(5), integer(), Some(create_integer(5))),
            (create_u8(5), f32(), Some(create_f32(5.0))),
            // Inclusive and exclusive bounds
            (create_integer(0), u8_range.clone(), Some(create_u8(0))),
            (create_integer(10), u8_range.clone(), Some(create_u8(10))),
            (create_integer(-1), u8_range.clone(), None),
            (create_integer(0), u8_excl.clone(), None),
            (create_integer(1), u8_excl.clone(), Some(create_u8(1))),
            (create_integer(9), u8_excl.clone(), Some(create_u8(9))),
            (create_integer(10), u8_excl.clone(), None),
            (create_integer(1), u8_lower.clone(), None),
            (create_integer(255), u8_lower.clone(), Some(create_u8(255))),
            // The source value already has the base type
            (create_u8(10), u8_range.clone(), Some(create_u8(10))),
            (create_u8(11), u8_range.clone(), None),
            // Convert to the base type first, then check the range
            (create_i64(5), u8_range.clone(), Some(create_u8(5))),
            (create_i64(-1), u8_range.clone(), None),
            (create_u16(5), u8_range.clone(), Some(create_u8(5))),
            (create_u16(300), u8_range.clone(), None),
            (create_f64(10.5), u8_range.clone(), Some(create_u8(10))),
            (create_f64(-0.5), u8_range.clone(), Some(create_u8(0))),
            (create_f64(11.0), u8_range.clone(), None),
            (create_f64(f64::NAN), u8_range.clone(), None),
            (create_f64(f64::INFINITY), u8_range.clone(), None),
            (create_u8(5), f32_range.clone(), Some(create_f32(5.0))),
            (create_u8(11), f32_range.clone(), None),
            (create_f64(1e40), f32_range.clone(), None),
            // 10.0000001 rounds to 10.0 at F32, which is in range
            (
                create_f64(10.0000001),
                f32_range.clone(),
                Some(create_f32(10.0)),
            ),
            // Floating-point ranges
            (
                create_integer(10),
                f64_upper.clone(),
                Some(create_f64(10.0)),
            ),
            (create_integer(11), f64_upper.clone(), None),
            (create_f64(10.5), f64_upper.clone(), None),
            (
                create_f64(10.5f64.next_down()),
                f64_upper.clone(),
                Some(create_f64(10.5f64.next_down())),
            ),
            (
                create_f64(f64::NEG_INFINITY),
                f64_upper.clone(),
                Some(create_f64(f64::NEG_INFINITY)),
            ),
            (create_f64(f64::NAN), f64_upper.clone(), None),
            // A bound whose value is not known is treated as no bound
            (
                create_integer(5),
                range(u8(), unknown(), unknown()),
                Some(create_u8(5)),
            ),
            (create_integer(300), range(u8(), unknown(), unknown()), None),
            // Aliases
            (
                create_integer(5),
                alias_of_range.clone(),
                Some(create_u8(5)),
            ),
            (create_integer(11), alias_of_range.clone(), None),
            (create_integer(5), alias_base.clone(), Some(create_u8(5))),
            (create_integer(11), alias_base.clone(), None),
            // Enums are converted through the representation type
            (u8_enum("A", 3), u8_range.clone(), Some(create_u8(3))),
            (u8_enum("B", 200), u8_range.clone(), None),
            // Range types as array element types and struct member types
            (
                create_integer(5),
                array_of_range.clone(),
                Some(create_anon_array(3, create_u8(5))),
            ),
            (create_integer(11), array_of_range.clone(), None),
            (
                create_integer(5),
                struct_of_range.clone(),
                Some(anon_struct_of(vec![("a", create_u8(5))])),
            ),
            (create_integer(11), struct_of_range.clone(), None),
            (
                anon_array_value(vec![
                    create_integer(1),
                    create_integer(2),
                    create_integer(3),
                ]),
                array_of_range.clone(),
                Some(anon_array_value(vec![
                    create_u8(1),
                    create_u8(2),
                    create_u8(3),
                ])),
            ),
            (
                anon_array_value(vec![
                    create_integer(1),
                    create_integer(2),
                    create_integer(11),
                ]),
                array_of_range.clone(),
                None,
            ),
            (
                anon_struct_of(vec![("a", create_integer(5))]),
                struct_of_range.clone(),
                Some(anon_struct_of(vec![("a", create_u8(5))])),
            ),
            (
                anon_struct_of(vec![("a", create_integer(11))]),
                struct_of_range.clone(),
                None,
            ),
            // A missing struct member gets the default value of its type
            (
                anon_struct_of(vec![]),
                anon_struct(&[("a", u8_lower.clone())]),
                Some(anon_struct_of(vec![("a", create_u8(2))])),
            ),
            // Values that cannot be converted to a number cannot be converted to a range
            (default_boolean(), u8_range.clone(), None),
            (default_string(), u8_range.clone(), None),
            (default_anon_array_3_u32(), u8_range.clone(), None),
            (array_value(), u8_range.clone(), None),
            (anon_struct_value(), u8_range.clone(), None),
            (struct_value(), u8_range.clone(), None),
        ]);
    });
}
