//! Integer and floating-point conversions and shifts with the results of the JVM.

use super::MathError;
use fpp_ast::IntegerKind;
use num_bigint::BigInt;
use num_integer::Integer;
use num_traits::ToPrimitive;

/// Truncates an integer to the width and signedness of `kind`, wrapping modulo
/// the type's range.
pub(super) fn truncate_int(value: &BigInt, kind: IntegerKind) -> BigInt {
    let (bits, signed) = match kind {
        IntegerKind::I8 => (8, true),
        IntegerKind::I16 => (16, true),
        IntegerKind::I32 => (32, true),
        IntegerKind::I64 => (64, true),
        IntegerKind::U8 => (8, false),
        IntegerKind::U16 => (16, false),
        IntegerKind::U32 => (32, false),
        IntegerKind::U64 => (64, false),
    };
    let modulus = BigInt::from(1) << bits;
    let truncated = value.mod_floor(&modulus);
    if signed && truncated >= (&modulus >> 1) {
        truncated - modulus
    } else {
        truncated
    }
}

/// The double nearest to an integer; infinite if the integer is beyond the
/// range of a double
pub(super) fn int_to_double(value: &BigInt) -> f64 {
    // The conversion of a `BigInt` always yields a value
    value.to_f64().unwrap_or(f64::NAN)
}

/// The single-precision float nearest to an integer; infinite if the integer
/// is beyond the range of a float
pub(super) fn int_to_float(value: &BigInt) -> f32 {
    // The conversion of a `BigInt` always yields a value
    value.to_f32().unwrap_or(f32::NAN)
}

/// Narrows a float to an integer value, rounding towards zero.
///
/// The result is the float's integer part clamped to the range of an `i32`, with
/// a NaN going to zero, whatever the width of the target kind. The `i32` width
/// is part of the language's constant semantics, not an artifact: a subsequent
/// [`Value::truncate`] to the target kind reduces the retained bits modulo the
/// kind's width, so keeping more of the value would change the constant.
/// `array A = [1] I32 default [1.0e300]` is `2147483647`.
pub(super) fn float_to_int(value: f64) -> BigInt {
    // `as` on a float is a saturating cast in Rust, so this cannot trap however
    // large the float is
    BigInt::from(value as i32)
}

/// The amount of a shift as a machine integer
///
/// The constant evaluator accepts only the amounts 0 to 255, so the guard is
/// reachable only from direct callers of the `Value` layer.
fn shift_amount(amount: &BigInt) -> Result<u32, MathError> {
    amount
        .to_u32()
        .filter(|amount| *amount <= 255)
        .ok_or(MathError::InvalidInputs)
}

/// Shifts `value` left by `amount` bits.
pub(super) fn shift_left(value: &BigInt, amount: &BigInt) -> Result<BigInt, MathError> {
    Ok(value << shift_amount(amount)?)
}

/// Shifts `value` right by `amount` bits, arithmetically.
pub(super) fn shift_right(value: &BigInt, amount: &BigInt) -> Result<BigInt, MathError> {
    Ok(value >> shift_amount(amount)?)
}
