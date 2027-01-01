//! The range types of `TypeSpec.scala` at `6bad79fb9`.

use super::{assert_common_type_eq, may_be_converted};
use crate::semantics::spec::*;
use crate::semantics::{FloatValue, Type, Value};
use fpp_ast::IntegerKind;
use std::ops::Deref;
use std::sync::Arc;

fn u8_incl() -> Arc<Type> {
    range(u8(), incl(create_u8(2)), incl(create_u8(10)))
}

fn u8_excl() -> Arc<Type> {
    range(u8(), excl(create_u8(2)), excl(create_u8(10)))
}

fn f64_upper() -> Arc<Type> {
    range(f64(), None, excl(create_f64(10.5)))
}

fn is_valid_value(t: &Arc<Type>, v: &Value) -> bool {
    let Type::Range(t) = t.deref() else {
        panic!("not a range type: {t}");
    };
    t.is_valid_value(v)
}

#[test]
fn range_bounds_are_printed() {
    with_test_ctx(|| {
        for (t, expected) in [
            (u8_incl(), "U8 in [2: U8, 10: U8]"),
            (u8_excl(), "U8 in (2: U8, 10: U8)"),
            (range(u8(), None, None), "U8 in (--, --)"),
            (range(u8(), unknown(), unknown()), "U8 in [?, ?]"),
        ] {
            assert_eq!(t.to_string(), expected);
        }
    });
}

#[test]
fn range_valid_values() {
    with_test_ctx(|| {
        let cases = vec![
            // Inclusive and exclusive integer bounds
            (u8_incl(), create_u8(2), true),
            (u8_incl(), create_u8(10), true),
            (u8_incl(), create_u8(1), false),
            (u8_incl(), create_u8(11), false),
            (u8_excl(), create_u8(2), false),
            (u8_excl(), create_u8(3), true),
            (u8_excl(), create_u8(9), true),
            (u8_excl(), create_u8(10), false),
            // No bounds, and bounds whose values are not known
            (range(u8(), None, None), create_u8(0), true),
            (range(u8(), None, None), create_u8(255), true),
            (range(u8(), unknown(), unknown()), create_u8(255), true),
            // A value of another type is not a value of the range type
            (u8_incl(), create_i8(5), false),
            (u8_incl(), create_integer(5), false),
            // Floating-point bounds
            (f64_upper(), create_f64(10.5), false),
            (f64_upper(), create_f64((10.5f64).next_down()), true),
            (f64_upper(), create_f64(f64::NEG_INFINITY), true),
            (f64_upper(), create_f64(f64::NAN), false),
            (range(f64(), None, None), create_f64(f64::NAN), true),
            (
                range(f64(), incl(create_f64(0.0)), None),
                create_f64(-0.0),
                true,
            ),
            (
                range(f64(), excl(create_f64(0.0)), None),
                create_f64(-0.0),
                false,
            ),
            // A NaN bound is never satisfied
            (
                range(f64(), incl(create_f64(f64::NAN)), None),
                create_f64(0.0),
                false,
            ),
            (
                range(f64(), None, incl(create_f64(f64::NAN))),
                create_f64(0.0),
                false,
            ),
            // Infinite bounds
            (
                range(f64(), None, excl(create_f64(f64::INFINITY))),
                create_f64(f64::MAX),
                true,
            ),
            (
                range(f64(), None, excl(create_f64(f64::INFINITY))),
                create_f64(f64::INFINITY),
                false,
            ),
        ];
        for (t, v, expected) in cases {
            assert_eq!(is_valid_value(&t, &v), expected, "{v} in {t}");
        }
    });
}

#[test]
fn range_default_values() {
    with_test_ctx(|| {
        let cases = vec![
            // integer(): zero, if it is in the range
            (range(u8(), None, None), create_u8(0)),
            (range(u8(), unknown(), unknown()), create_u8(0)),
            (range(u8(), None, incl(create_u8(10))), create_u8(0)),
            (range(u8(), None, excl(create_u8(10))), create_u8(0)),
            (
                range(i8(), incl(create_i8(-10)), incl(create_i8(10))),
                create_i8(0),
            ),
            (
                range(i8(), excl(create_i8(-1)), excl(create_i8(1))),
                create_i8(0),
            ),
            // integer(): otherwise a lower bound that is not negative
            (u8_incl(), create_u8(2)),
            (u8_excl(), create_u8(3)),
            (range(u8(), excl(create_u8(0)), None), create_u8(1)),
            (
                range(i8(), excl(create_i8(0)), incl(create_i8(5))),
                create_i8(1),
            ),
            // integer(): otherwise the upper bound, since zero is above the range
            (range(i8(), None, incl(create_i8(-10))), create_i8(-10)),
            (range(i8(), None, excl(create_i8(-10))), create_i8(-11)),
            (
                range(i8(), incl(create_i8(-5)), incl(create_i8(-1))),
                create_i8(-1),
            ),
            (
                range(i8(), incl(create_i8(-5)), excl(create_i8(-1))),
                create_i8(-2),
            ),
            (range(i8(), None, excl(create_i8(0))), create_i8(-1)),
            // An exclusive bound at the end of the base type stays in the base type
            (range(u8(), excl(create_u8(255)), None), create_u8(255)),
            (range(u8(), None, excl(create_u8(0))), create_u8(0)),
            (range(i8(), excl(create_i8(127)), None), create_i8(127)),
            (range(i8(), None, excl(create_i8(-128))), create_i8(-128)),
            // An empty integer range has a default value outside the range
            (
                range(u8(), incl(create_u8(2)), incl(create_u8(1))),
                create_u8(3),
            ),
            (
                range(i8(), incl(create_i8(-1)), incl(create_i8(-2))),
                create_i8(-3),
            ),
            // Floating point: zero, if it is in the range
            (range(f64(), None, None), create_f64(0.0)),
            (f64_upper(), create_f64(0.0)),
            (range(f32(), None, excl(create_f32(10.5))), create_f32(0.0)),
            (
                range(f64(), excl(create_f64(f64::NEG_INFINITY)), None),
                create_f64(0.0),
            ),
            (
                range(f64(), incl(create_f64(-1.5)), incl(create_f64(1.5))),
                create_f64(0.0),
            ),
            // Negative zero is equal to zero, so it does not exclude zero
            (range(f64(), incl(create_f64(-0.0)), None), create_f64(0.0)),
            (range(f64(), None, incl(create_f64(-0.0))), create_f64(0.0)),
            // Floating point: otherwise a lower bound that is not negative
            (range(f64(), incl(create_f64(1.5)), None), create_f64(1.5)),
            (
                range(f64(), excl(create_f64(1.5)), None),
                create_f64((1.5f64).next_up()),
            ),
            (
                range(f32(), excl(create_f32(1.5)), None),
                create_f32(f64::from(1.5f32.next_up())),
            ),
            (
                range(f32(), excl(create_f32(0.0)), None),
                create_f32(f64::from(f32::from_bits(1))),
            ),
            (
                range(f64(), excl(create_f64(-0.0)), None),
                create_f64(f64::from_bits(1)),
            ),
            (
                range(f64(), excl(create_f64(f64::INFINITY)), None),
                create_f64(f64::INFINITY),
            ),
            // Floating point: otherwise the upper bound, since zero is above the range
            (
                range(f64(), None, incl(create_f64(-10.5))),
                create_f64(-10.5),
            ),
            (
                range(f64(), None, excl(create_f64(-10.5))),
                create_f64((-10.5f64).next_down()),
            ),
            (
                range(f32(), None, excl(create_f32(-10.5))),
                create_f32(f64::from((-10.5f32).next_down())),
            ),
            (
                range(f64(), None, excl(create_f64(0.0))),
                create_f64(-f64::from_bits(1)),
            ),
            (
                range(f64(), None, excl(create_f64(-0.0))),
                create_f64(-f64::from_bits(1)),
            ),
            (
                range(f64(), incl(create_f64(-5.0)), incl(create_f64(-1.0))),
                create_f64(-1.0),
            ),
            (
                range(f64(), None, excl(create_f64(f64::NEG_INFINITY))),
                create_f64(f64::NEG_INFINITY),
            ),
        ];
        for (t, expected) in cases {
            let got = t.default_value().expect("a default value");
            // With the type and the sign of a zero
            assert_eq!(format!("{got:?}"), format!("{expected:?}"), "{t}");
        }
    });
}

/// A NaN bound gives the default value NaN, so that the range is reported as
/// invalid
#[test]
fn range_default_value_of_a_nan_bound() {
    with_test_ctx(|| {
        let nan = || create_f64(f64::NAN);
        for t in [
            range(f64(), excl(nan()), None),
            range(f64(), incl(nan()), None),
            range(f64(), None, incl(nan())),
            range(f64(), incl(nan()), incl(create_f64(-1.0))),
        ] {
            match t.default_value() {
                Some(Value::Float(FloatValue { value, .. })) => assert!(value.is_nan(), "{t}"),
                other => panic!("{t}: {other:?}"),
            }
        }
    });
}

/// The default value is a value of the range if and only if the type is valid
#[test]
fn range_default_value_of_an_empty_range() {
    with_test_ctx(|| {
        let t = range(f64(), excl(create_f64(-1.0)), excl(create_f64(-1.0)));
        let v = t.default_value().expect("a default value");
        assert_eq!(v.to_string(), create_f64((-1.0f64).next_down()).to_string());
        assert!(!is_valid_value(&t, &v));
    });
}

#[test]
fn range_conversions() {
    with_test_ctx(|| {
        let allowed = vec![
            (u8_incl(), u8()),
            (u8(), u8_incl()),
            (u8_incl(), f32()),
            (integer(), u8_incl()),
            (f64(), f64_upper()),
            (u8_incl(), u8_excl()),
            (u8_incl(), anon_array(Some(3), u8())),
            (anon_array(Some(3), u8_incl()), anon_array(Some(3), u32())),
            (u8_incl(), anon_struct(&[("x", u32())])),
            (enumeration("E", IntegerKind::I32, 0), u8_incl()),
        ];
        for (from, to) in allowed {
            assert!(may_be_converted(&from, &to), "{from} -> {to}");
        }
        let disallowed = vec![
            (u8_incl(), string(None)),
            (string(None), u8_incl()),
            (boolean(), u8_incl()),
            (u8_incl(), enumeration("E", IntegerKind::I32, 0)),
        ];
        for (from, to) in disallowed {
            assert!(!may_be_converted(&from, &to), "{from} -> {to}");
        }
    });
}

#[test]
fn range_common_types() {
    with_test_ctx(|| {
        let allowed = vec![
            // Range types are never identical, but their base types may be
            ((u8_incl(), u8()), u8()),
            ((u8(), u8_incl()), u8()),
            ((u8_incl(), u8_excl()), u8()),
            ((u8_incl(), i8()), integer()),
            ((u8_incl(), f32()), f64()),
            ((f64_upper(), integer()), f64()),
            (
                (u8_incl(), anon_array(Some(3), u8())),
                anon_array(Some(3), u8()),
            ),
            (
                (u8_incl(), anon_array(Some(3), i8())),
                anon_array(Some(3), integer()),
            ),
            (
                (enumeration("E", IntegerKind::I32, 0), u8_incl()),
                integer(),
            ),
        ];
        for ((t1, t2), expected) in allowed {
            assert_common_type_eq(&Type::common_type(&t1, &t2), &expected);
        }
        let disallowed = vec![
            (u8_incl(), string(None)),
            (string(None), u8_incl()),
            (u8_incl(), boolean()),
        ];
        for (t1, t2) in disallowed {
            assert!(Type::common_type(&t1, &t2).is_none(), "{t1}, {t2}");
        }
    });
}
