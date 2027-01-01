//! JSON numbers, printed as the Scala implementation prints them.

use num_bigint::{BigInt, Sign};
use std::fmt;

use fpp_analysis::semantics::{java_double_to_string, shortest_digits};

/// A JSON number.
#[derive(Clone, Debug)]
pub enum JsonNumber {
    /// An integer of any size, printed in decimal.
    Integer(BigInt),
    /// A finite floating-point number, printed as `java.lang.Double.toString`
    /// prints it.
    Double(f64),
}

/// Equal numbers print the same: `-0.0` is not `0.0`.
impl PartialEq for JsonNumber {
    fn eq(&self, other: &JsonNumber) -> bool {
        match (self, other) {
            (JsonNumber::Integer(a), JsonNumber::Integer(b)) => a == b,
            (JsonNumber::Double(a), JsonNumber::Double(b)) => a.to_bits() == b.to_bits(),
            _ => false,
        }
    }
}

impl JsonNumber {
    /// The number as `unscaled * 10^-scale`, where `unscaled` is not a
    /// multiple of ten; `None` for zero. `unscaled` is given by its sign and
    /// its decimal digits.
    pub(crate) fn sig_and_exp(&self) -> Option<(bool, String, i64)> {
        let (negative, digits, scale) = match self {
            JsonNumber::Integer(value) => (
                value.sign() == Sign::Minus,
                value.magnitude().to_string(),
                0,
            ),
            JsonNumber::Double(value) => {
                let (digits, exponent) = shortest_digits(value.abs());
                let scale = digits.len() as i64 - 1 - exponent;
                (value.is_sign_negative(), digits, scale)
            }
        };
        let significant = digits.trim_end_matches('0');
        if significant.is_empty() {
            return None;
        }
        let dropped = (digits.len() - significant.len()) as i64;
        Some((negative, significant.to_string(), scale - dropped))
    }
}

impl fmt::Display for JsonNumber {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            JsonNumber::Integer(value) => write!(f, "{value}"),
            JsonNumber::Double(value) => f.write_str(&java_double_to_string(*value)),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn doubles_print_like_java() {
        assert_eq!(JsonNumber::Double(5e-324).to_string(), "4.9E-324");
    }

    #[test]
    fn integers_print_in_decimal() {
        assert_eq!(JsonNumber::Integer((-12).into()).to_string(), "-12");
    }

    #[test]
    fn sig_and_exp_strips_trailing_zeros() {
        let parts = |n: JsonNumber| n.sig_and_exp();
        assert_eq!(parts(JsonNumber::Integer(0.into())), None);
        assert_eq!(parts(JsonNumber::Double(0.0)), None);
        assert_eq!(
            parts(JsonNumber::Integer((-1200).into())),
            Some((true, "12".to_string(), -2))
        );
        assert_eq!(
            parts(JsonNumber::Double(2.5)),
            Some((false, "25".to_string(), 1))
        );
        assert_eq!(
            parts(JsonNumber::Double(1.0e10)),
            Some((false, "1".to_string(), -10))
        );
    }
}
