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

/// The largest number of significant decimal digits that the shortest decimal
/// identifying a double can have.
const MAX_DIGITS: usize = 17;

/// The decimal digits `d1 d2 ... dn` that `java.lang.Double.toString` selects
/// for the positive number `value`, and the exponent `e` of
/// `d1.d2...dn * 10^e`, without trailing zeros.
///
/// Java (since JDK 19) specifies the result as follows. Let `R` be the set of
/// decimals that round to `value`, and `n` the smallest number of digits of a
/// decimal in `R`. Among the decimals in `R` of `n` digits (of one or two
/// digits when `n` is one), the result is the one closest to `value`, or the
/// one whose last digit is even when two are equally close. So the smallest
/// double prints as `4.9E-324`, not `5.0E-324`.
///
/// The decimal of `n` digits closest to `value`, with ties to the even digit,
/// is what the standard library formats with a precision, exactly rounded.
/// `R` is an interval around `value`, so if that decimal is not in `R`, the
/// only other decimal of `n` digits that can be is its neighbor on the other
/// side of `value` (when `value` is a power of two, `R` extends twice as far
/// above it as below). Hence the first `n`, from two, for which one of them
/// rounds back to `value` gives the result.
fn shortest_digits(value: f64) -> (String, i64) {
    let (digits, exponent) = (2..MAX_DIGITS)
        .find_map(|n| {
            let closest = closest_decimal(value, n);
            let candidates = [closest, neighbor(closest, n, 1), neighbor(closest, n, -1)];
            candidates
                .into_iter()
                .find(|decimal| rounds_to(*decimal, n, value))
        })
        .unwrap_or_else(|| closest_decimal(value, MAX_DIGITS));
    let digits = digits.to_string();
    let digits = digits.trim_end_matches('0');
    (digits.to_string(), exponent)
}

/// A positive decimal `d1.d2...dn * 10^e`, as the integer `d1 d2 ... dn` and
/// the exponent `e`.
type Decimal = (u64, i64);

/// The decimal of `n` digits closest to the positive number `value`, the one
/// with an even last digit if two are equally close.
fn closest_decimal(value: f64, n: usize) -> Decimal {
    let scientific = format!("{value:.precision$e}", precision = n - 1);
    let (mantissa, exponent) = scientific.split_once('e').unwrap_or((&scientific, "0"));
    let digits = mantissa.replace('.', "");
    (digits.parse().unwrap_or(0), exponent.parse().unwrap_or(0))
}

/// The decimal of `n` digits that follows (`step` 1) or precedes (`step` -1)
/// `decimal`.
fn neighbor((digits, exponent): Decimal, n: usize, step: i64) -> Decimal {
    let (min, max) = (10u64.pow(n as u32 - 1), 10u64.pow(n as u32) - 1);
    match digits.checked_add_signed(step) {
        Some(digits) if digits > max => (min, exponent + 1),
        Some(digits) if digits < min => (max, exponent - 1),
        Some(digits) => (digits, exponent),
        None => (max, exponent - 1),
    }
}

/// Whether the decimal of `n` digits rounds to `value` as a double.
fn rounds_to((digits, exponent): Decimal, n: usize, value: f64) -> bool {
    let scale = exponent - (n as i64 - 1);
    format!("{digits}e{scale}").parse() == Ok(value)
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

    /// Check lines of `<bits of the double in hexadecimal> <Double.toString>`,
    /// as produced by a JVM.
    fn check_java_doubles(table: &str) {
        for line in table.lines() {
            let (bits, expected) = line.split_once(' ').expect("two columns");
            let value = f64::from_bits(u64::from_str_radix(bits, 16).expect("hexadecimal bits"));
            assert_eq!(JsonNumber::Double(value).to_string(), expected, "{bits}");
        }
    }

    /// Edge cases and random doubles (random bits, binary fractions, short
    /// decimals) with the output of `Double.toString` of JDK 25. It includes
    /// `723971460510092.25`, which is halfway between two shortest decimals.
    #[test]
    fn doubles_print_like_the_java_table() {
        check_java_doubles(include_str!("../testdata/java_doubles.txt"));
    }

    /// The same check on a larger table, named by `FPP_JAVA_DOUBLES`.
    #[test]
    fn doubles_print_like_an_external_java_table() {
        if let Ok(path) = std::env::var("FPP_JAVA_DOUBLES") {
            check_java_doubles(&std::fs::read_to_string(path).expect("readable table"));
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
