//! Tests without a counterpart in `ValueSpec.scala`.

use super::{check_binop, values_eq};
use crate::semantics::spec::*;
use crate::semantics::{
    AnonArrayValue, AnonStructValue, EnumConstantValue, FloatValue, IntegerValue, MathError, Value,
};
use indexmap::IndexMap;

// ---------------------------------------------------------------------------
// Rust-only
// ---------------------------------------------------------------------------

/// A primitive integer shifted by a primitive integer of another kind keeps its
/// own kind
#[test]
fn value_shift_keeps_the_left_kind() {
    with_test_ctx(|| {
        check_binop(
            "<<",
            |a, b| a.shl(b),
            vec![(create_i8(1), create_i32(2), Some(create_i8(4)))],
        );
        check_binop(
            ">>",
            |a, b| a.shr(b),
            vec![(create_i8(16), create_i32(2), Some(create_i8(4)))],
        );
    });
}

/// An arbitrary-precision right shift by an amount at or beyond the width of the
/// value saturates to `0` or `-1`, which an `i128` shift reproduces.
#[test]
fn value_rshift_saturates_past_the_value_width() {
    with_test_ctx(|| {
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            (
                create_integer(2),
                create_integer(200),
                Some(create_integer(0)),
            ),
            (
                create_integer(-2),
                create_integer(200),
                Some(create_integer(-1)),
            ),
            (
                create_integer(2),
                create_integer(255),
                Some(create_integer(0)),
            ),
            (create_i32(-1), create_i32(255), Some(create_i32(-1))),
        ];
        check_binop(">>", |a, b| a.shr(b), cases);
    });
}

/// Integers have arbitrary precision: no operation overflows.
#[test]
fn value_arithmetic_is_arbitrary_precision() {
    with_test_ctx(|| {
        let big = |digits: &str| {
            Value::Integer(IntegerValue(
                digits.parse().expect("a decimal integer literal"),
            ))
        };
        let max = create_integer(i128::MAX);
        let min = create_integer(i128::MIN);
        let two_pow_127 = "170141183460469231731687303715884105728";
        let cases = [
            (
                create_integer(1).shl(&create_integer(127)),
                big(two_pow_127),
            ),
            (
                create_integer(1).shl(&create_integer(255)),
                big(
                    "57896044618658097711785492504343953926634992332820282019728792003956564819968",
                ),
            ),
            (create_integer(0).shl(&create_integer(255)), big("0")),
            (max.add(&create_integer(1)), big(two_pow_127)),
            (min.negate(), big(two_pow_127)),
            (min.div(&create_integer(-1)), big(two_pow_127)),
            (
                min.sub(&create_integer(1)),
                big("-170141183460469231731687303715884105729"),
            ),
            (
                max.mul(&create_integer(2)),
                big("340282366920938463463374607431768211454"),
            ),
        ];
        for (actual, expected) in cases {
            assert!(values_eq(&actual.expect("a value"), &expected));
        }
    });
}

/// Floats saturate at infinity instead of overflowing, so no arithmetic on them
/// is reported.
#[test]
fn value_float_arithmetic_saturates() {
    with_test_ctx(|| {
        match create_f64(f64::MAX).mul(&create_f64(2.0)) {
            Ok(Value::Float(FloatValue { value, .. })) => assert!(value.is_infinite()),
            other => panic!("expected an infinite float, got {other:?}"),
        }
        match create_f64(f64::MIN).add(&create_f64(f64::MIN)) {
            Ok(Value::Float(FloatValue { value, .. })) => {
                assert!(value.is_infinite() && value.is_sign_negative())
            }
            other => panic!("expected -inf, got {other:?}"),
        }
    });
}

/// A divisor is tested for zero before the operator is applied, using
/// `Value::is_zero`, so a float nearer zero than `EPSILON` is a division by
/// zero.
#[test]
fn value_div_by_zero_uses_is_zero() {
    with_test_ctx(|| {
        for divisor in [
            create_integer(0),
            create_i32(0),
            create_enum_constant("X", 0),
        ] {
            assert!(matches!(
                create_integer(1).div(&divisor),
                Err(MathError::DivByZero)
            ));
            assert!(matches!(
                create_f64(1.0).div(&divisor),
                Err(MathError::DivByZero)
            ));
        }
        // Nearer zero than EPSILON = 1e-7
        assert!(matches!(
            create_f64(1.0).div(&create_f64(1e-8)),
            Err(MathError::DivByZero)
        ));
        assert!(matches!(
            create_integer(1).div(&create_f64(-1e-8)),
            Err(MathError::DivByZero)
        ));
        // Just outside EPSILON: an ordinary division
        assert!(create_f64(1.0).div(&create_f64(1e-6)).is_ok());
    });
}

/// A scalar promotes to a *named* array/struct target, yielding a `Value::Array`
/// / `Value::Struct` (the promotion arms that build named aggregates).
#[test]
fn value_convert_scalar_to_named_aggregates() {
    with_test_ctx(|| {
        // Scalar -> named array `A = [2] U32`.
        let arr_ty = array("A", anon_array(Some(2), u32()), 500);
        match create_i32(7).convert(&arr_ty) {
            Some(Value::Array(a)) => {
                assert_eq!(a.anon_array.len(), 2);
                assert!(a.anon_array.iter().all(|e| values_eq(e, &create_u32(7))));
            }
            other => panic!("expected Value::Array, got {other:?}"),
        }

        // Scalar -> named struct `S { a: U32, b: U32 }`.
        let s_ty = struct_("S", anon_struct(&[("a", u32()), ("b", u32())]), 501, &[]);
        match create_i32(3).convert(&s_ty) {
            Some(Value::Struct(s)) => {
                assert_eq!(s.anon_struct.members.len(), 2);
                assert!(values_eq(
                    s.anon_struct.members.get("a").unwrap(),
                    &create_u32(3)
                ));
                assert!(values_eq(
                    s.anon_struct.members.get("b").unwrap(),
                    &create_u32(3)
                ));
            }
            other => panic!("expected Value::Struct, got {other:?}"),
        }
    });
}

/// Float-value conversions: `F64 -> {I32, F32, Integer}` and a non-numeric
/// target (`bool`) which fails.
#[test]
fn value_convert_float_source() {
    with_test_ctx(|| {
        assert!(values_eq(
            &create_f64(2.0).convert(&i32()).unwrap(),
            &create_i32(2)
        ));
        assert!(values_eq(
            &create_f64(2.0).convert(&f32()).unwrap(),
            &create_f32(2.0)
        ));
        assert!(values_eq(
            &create_f64(2.0).convert(&integer()).unwrap(),
            &create_integer(2)
        ));
        assert!(create_f64(2.0).convert(&boolean()).is_none());
    });
}

#[test]
fn value_convert_float_narrows_to_i32_width() {
    with_test_ctx(|| {
        const I32_MAX: i128 = i32::MAX as i128;
        const I32_MIN: i128 = i32::MIN as i128;

        // Saturating, not wrapping: the low bits of a wider result would make
        // `[1] I32 default [1.0e300]` come out as -1
        assert!(values_eq(
            &create_f64(1.0e300).convert(&i32()).unwrap(),
            &create_i32(I32_MAX)
        ));
        assert!(values_eq(
            &create_f64(-1.0e300).convert(&i32()).unwrap(),
            &create_i32(I32_MIN)
        ));

        // A wider target kind does not widen the conversion
        assert!(values_eq(
            &create_f64(1.0e18).convert(&i64()).unwrap(),
            &create_i64(I32_MAX)
        ));
        assert!(values_eq(
            &create_f64(1.0e18).convert(&integer()).unwrap(),
            &create_integer(I32_MAX)
        ));

        // NaN and the infinities land at zero and the ends of the range
        assert!(values_eq(
            &create_f64(f64::NAN).convert(&i32()).unwrap(),
            &create_i32(0)
        ));
        assert!(values_eq(
            &create_f64(f64::INFINITY).convert(&integer()).unwrap(),
            &create_integer(I32_MAX)
        ));
        assert!(values_eq(
            &create_f64(f64::NEG_INFINITY).convert(&integer()).unwrap(),
            &create_integer(I32_MIN)
        ));

        // Values inside the range round towards zero
        assert!(values_eq(
            &create_f64(2.9).convert(&i32()).unwrap(),
            &create_i32(2)
        ));
        assert!(values_eq(
            &create_f64(-2.9).convert(&i32()).unwrap(),
            &create_i32(-2)
        ));
    });
}

/// A bool converts to `bool` and nothing else; a string converts to any string.
#[test]
fn value_convert_bool_and_string() {
    with_test_ctx(|| {
        assert!(values_eq(
            &create_boolean(true).convert(&boolean()).unwrap(),
            &create_boolean(true)
        ));
        assert!(create_boolean(true).convert(&i32()).is_none());

        assert!(values_eq(
            &create_string("hi").convert(&string(Some(8))).unwrap(),
            &create_string("hi")
        ));
        assert!(create_string("hi").convert(&boolean()).is_none());
    });
}

/// A value whose type is a named definition converts to that same definition
/// via the identity fast path (no structural rebuild).
#[test]
fn value_convert_named_identity() {
    with_test_ctx(|| {
        // Same enum definition id -> identity conversion succeeds.
        let e = enumeration("E", fpp_ast::IntegerKind::I32, 510);
        let ec = Value::EnumConstant(EnumConstantValue::new(
            "X".to_string(),
            1.into(),
            as_enum_ty(&e),
        ));
        assert!(ec.convert(&e).is_some());
    });
}

/// `Integer`-left and `Float`-left arithmetic arms (mixed operands).
#[test]
fn value_binop_integer_and_float_left() {
    with_test_ctx(|| {
        // (lhs, rhs, expected) using the existing `check_binop` (Some=Ok, None=Err).
        let cases: Vec<(Value, Value, Option<Value>)> = vec![
            // Integer-left arm
            (create_integer(1), create_f32(2.0), Some(create_f64(3.0))),
            (
                create_integer(1),
                create_integer(2),
                Some(create_integer(3)),
            ),
            (
                create_integer(4),
                create_enum_constant("X", 1),
                Some(create_integer(5)),
            ),
            (create_integer(1), create_string("x"), None),
            // Float-left arm
            (create_f64(1.0), create_integer(2), Some(create_f64(3.0))),
            (create_f32(1.0), create_f64(2.0), Some(create_f64(3.0))),
            (create_f64(1.0), create_string("x"), None),
            // enum-left arm with matching rep type -> keeps the primitive kind
            (
                create_enum_constant("X", 2),
                create_i32(3),
                Some(create_i32(5)),
            ),
        ];
        check_binop("+", |a, b| a.add(b), cases);

        // Integer / 0 -> DivByZero (Value::div tests the divisor with is_zero)
        assert!(matches!(
            create_integer(1).div(&create_integer(0)),
            Err(MathError::DivByZero)
        ));
    });
}

/// An array default holds `size` references to one element value, so a
/// nested array default costs the SUM of the nested sizes and not their
/// PRODUCT.
///
/// The pointer-identity assertions are what bound the memory: with an
/// independent copy per element, `array Inner = [n] U8` +
/// `array Outer = [n] Inner` would build n^2 values, which at the size bound
/// (n = 2^31-1) cannot complete.
#[test]
fn array_default_shares_its_repeated_element() {
    const N: usize = 2000;

    let inner = anon_array(Some(N), u8());
    let outer = anon_array(Some(N), inner);

    let Some(Value::AnonArray(outer_default)) = outer.default_value() else {
        panic!("expected an anonymous array default");
    };
    assert_eq!(outer_default.len(), N);

    // The outer array stores the one inner array ...
    let first = outer_default
        .repeated_element()
        .expect("the outer array's elements are not shared");

    // ... and that inner array stores its own repeated element in turn, so
    // the whole default holds 2 values
    let Value::AnonArray(inner_default) = first else {
        panic!("expected an anonymous array element");
    };
    assert_eq!(inner_default.len(), N);
    let inner_first = inner_default
        .repeated_element()
        .expect("the inner array's elements are not shared");
    assert!(values_eq(inner_first, &create_u8(0)));

    // Reading the value is unaffected by the sharing
    assert_eq!(inner_default.iter().count(), N);
    assert!(inner_default.iter().all(|e| e.to_string() == "0: U8"));
    assert!(inner_default.get(N - 1).is_some());
    assert!(inner_default.get(N).is_none());
}

/// A scalar promoted to an array of known size shares the promoted element
/// too, and an array of unknown size records it as the array's scalar.
#[test]
fn promoted_scalar_shares_its_element() {
    const N: usize = 1000;
    let scalar = create_u32(7);

    let u32_array = |size| anon_array(size, u32());
    let Some(Value::AnonArray(promoted)) = scalar.convert(&u32_array(Some(N))) else {
        panic!("expected an anonymous array");
    };
    assert_eq!(promoted.len(), N);
    assert!(promoted.repeated_element().is_some());

    // Unknown size: no elements, and the value is kept as the scalar
    let Some(Value::AnonArray(unsized_array)) = scalar.convert(&u32_array(None)) else {
        panic!("expected an anonymous array");
    };
    assert!(unsized_array.is_empty());
    assert!(unsized_array.scalar.is_some());
}

/// Converting and truncating an array preserve the sharing, so neither turns
/// a shared default back into one copy per element.
#[test]
fn array_conversion_preserves_sharing() {
    const N: usize = 2000;
    let u8_array = anon_array(Some(N), u8());
    let u32_array = anon_array(Some(N), u32());
    let value = u8_array.default_value().expect("an array default");

    for converted in [
        value.convert(&u32_array),
        value.truncate().convert(&u8_array),
        Some(value.truncate()),
    ] {
        let Some(Value::AnonArray(a)) = converted else {
            panic!("expected an anonymous array");
        };
        assert_eq!(a.len(), N);
        assert!(a.repeated_element().is_some(), "sharing was not preserved");
    }
}

/// `Display` for every `Value` variant: the Scala `Value.toString`.
#[test]
fn value_display() {
    with_test_ctx(|| {
        assert_eq!(create_i8(5).to_string(), "5: I8");
        assert_eq!(create_u8(200).to_string(), "200: U8");
        assert_eq!(create_integer(-3).to_string(), "-3");
        assert_eq!(create_f64(1.5).to_string(), "1.5: F64");
        assert_eq!(create_f64(2.0).to_string(), "2.0: F64");
        assert_eq!(
            create_f32(0.1_f32 as f64).to_string(),
            "0.10000000149011612: F32"
        );
        assert_eq!(create_f64(1.0e300).to_string(), "1.0E300: F64");
        assert_eq!(create_f64(1.5e-5).to_string(), "1.5E-5: F64");
        assert_eq!(create_f64(0.001).to_string(), "0.001: F64");
        assert_eq!(create_f64(1234567.0).to_string(), "1234567.0: F64");
        assert_eq!(create_f64(12345678.0).to_string(), "1.2345678E7: F64");
        assert_eq!(create_f64(-0.5).to_string(), "-0.5: F64");
        assert_eq!(create_boolean(true).to_string(), "true");
        assert_eq!(create_string("hi").to_string(), "\"hi\"");
        assert_eq!(create_enum_constant("X", 7).to_string(), "(X,7): E");
        // An enum constant wider than 32 bits displays in full
        assert_eq!(
            create_enum_constant("X", 0xFFFFFFFFFFFFFFFF_u64 as i128).to_string(),
            "(X,18446744073709551615): E"
        );
        assert_eq!(
            create_anon_array(2, create_u32(0)).to_string(),
            "[ 0: U32, 0: U32 ]"
        );
        assert_eq!(
            Value::AnonArray(AnonArrayValue::promoted(create_u32(1))).to_string(),
            "[ 1: U32, ... ]"
        );
        assert_eq!(array_value().to_string(), "[ 0: I32, 0: I32, 0: I32 ]: A");
        assert_eq!(anon_struct_value().to_string(), "{ a = 0: U32, b = \"\" }");
        assert_eq!(
            Value::AnonStruct(AnonStructValue {
                members: IndexMap::new()
            })
            .to_string(),
            "{ }"
        );
        assert_eq!(struct_value().to_string(), "{ a = 0: U32, b = \"\" }: S");
    });
}
