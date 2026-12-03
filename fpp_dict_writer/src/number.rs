//! JSON numbers, printed as the Scala implementation prints them.

use std::fmt;

/// A JSON number.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum JsonNumber {
    /// An integer, printed in decimal.
    Integer(i128),
    /// A finite floating-point number, printed as `java.lang.Double.toString`
    /// prints it.
    Double(f64),
}

impl JsonNumber {
    /// The number as `unscaled * 10^-scale`, where `unscaled` is not a
    /// multiple of ten; `None` for zero. `unscaled` is given by its sign and
    /// its decimal digits.
    pub(crate) fn sig_and_exp(&self) -> Option<(bool, String, i64)> {
        let (negative, digits, scale) = match self {
            JsonNumber::Integer(value) => (*value < 0, value.unsigned_abs().to_string(), 0),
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

/// The decimal digits `d1 d2 ... dn` that `java.lang.Double.toString` selects
/// for the non-negative number `value`, and the exponent `e` of
/// `d1.d2...dn * 10^e`: the shortest digits that identify `value`, except that
/// when one digit is enough, Java takes the two-digit decimal closest to
/// `value` (so the smallest double prints as `4.9E-324`, not `5.0E-324`).
fn shortest_digits(value: f64) -> (String, i64) {
    let shortest = format!("{value:e}");
    let scientific = if shortest.contains('.') {
        shortest
    } else {
        format!("{value:.1e}")
    };
    let (mantissa, exponent) = scientific
        .split_once('e')
        .expect("scientific notation has an exponent");
    let digits = mantissa.replace('.', "");
    let digits = digits.strip_suffix('0').unwrap_or(&digits);
    (
        digits.to_string(),
        exponent.parse().expect("the exponent is an integer"),
    )
}

/// Format a finite number as `java.lang.Double.toString` does: plain decimal
/// notation from `1e-3` up to `1e7`, computerized scientific notation
/// elsewhere, and always at least one digit after the decimal point.
fn java_double_to_string(value: f64) -> String {
    let sign = if value.is_sign_negative() { "-" } else { "" };
    if value == 0.0 {
        return format!("{sign}0.0");
    }
    let (digits, exponent) = shortest_digits(value.abs());
    let n = digits.len() as i64;
    let body = if (-3..7).contains(&exponent) {
        if exponent < 0 {
            format!("0.{}{digits}", "0".repeat((-exponent - 1) as usize))
        } else if n <= exponent + 1 {
            format!("{digits}{}.0", "0".repeat((exponent + 1 - n) as usize))
        } else {
            let (integer, fraction) = digits.split_at((exponent + 1) as usize);
            format!("{integer}.{fraction}")
        }
    } else {
        let (first, rest) = digits.split_at(1);
        let rest = if rest.is_empty() { "0" } else { rest };
        format!("{first}.{rest}E{exponent}")
    };
    format!("{sign}{body}")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn doubles_print_like_java() {
        let cases = [
            (0.0, "0.0"),
            (-0.0, "-0.0"),
            (1.0, "1.0"),
            (-2.5, "-2.5"),
            (100.0, "100.0"),
            (1234567.0, "1234567.0"),
            (1.0e7, "1.0E7"),
            (1.5e10, "1.5E10"),
            (0.001, "0.001"),
            (0.0001, "1.0E-4"),
            (1.234e-5, "1.234E-5"),
            (0.1, "0.1"),
            (3.4028234663852886e38, "3.4028234663852886E38"),
        ];
        for (value, expected) in cases {
            assert_eq!(JsonNumber::Double(value).to_string(), expected);
        }
        for (value, expected) in [(5e-324, "4.9E-324"), (2e23, "2.0E23"), (9e-5, "9.0E-5")] {
            assert_eq!(JsonNumber::Double(value).to_string(), expected);
        }
    }

    #[test]
    fn integers_print_in_decimal() {
        assert_eq!(JsonNumber::Integer(-12).to_string(), "-12");
    }

    #[test]
    fn sig_and_exp_strips_trailing_zeros() {
        let parts = |n: JsonNumber| n.sig_and_exp();
        assert_eq!(parts(JsonNumber::Integer(0)), None);
        assert_eq!(parts(JsonNumber::Double(0.0)), None);
        assert_eq!(
            parts(JsonNumber::Integer(-1200)),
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
