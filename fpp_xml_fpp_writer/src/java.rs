//! String operations of the Java library that the reference translator uses,
//! with their edge cases: they decide the text that reaches the output.

/// `String.split` with a literal separator: the trailing empty strings are
/// dropped, and a string without the separator is returned whole.
pub fn split<'a>(text: &'a str, separator: &str) -> Vec<&'a str> {
    if text.is_empty() {
        return vec![""];
    }
    let mut parts: Vec<&str> = text.split(separator).collect();
    while parts.last().is_some_and(|part| part.is_empty()) {
        parts.pop();
    }
    parts
}

/// `String.trim`: strips the characters up to U+0020 at both ends.
pub fn trim(text: &str) -> &str {
    text.trim_matches(|c| c <= ' ')
}

/// The lines of `text`, trimmed: `text.split("\n").map(_.trim)`.
pub fn trimmed_lines(text: &str) -> Vec<String> {
    split(text, "\n")
        .into_iter()
        .map(|line| trim(line).to_string())
        .collect()
}

/// `text.replaceAll("^\"|\"$", "")`: removes a quote at the start, and a
/// quote at the end or before the line terminator that ends the text.
pub fn strip_quotes(text: &str) -> String {
    let text = text.strip_prefix('"').unwrap_or(text);
    let terminator = TERMINATORS
        .into_iter()
        .find(|terminator| text.ends_with(terminator))
        .unwrap_or("");
    let body = &text[..text.len() - terminator.len()];
    // The pattern matches before the terminator, which stays
    let body = body.strip_suffix('"').unwrap_or(body);
    format!("{body}{terminator}")
}

/// The line terminators before which `$` matches at the end of a text.
const TERMINATORS: [&str; 6] = ["\r\n", "\n", "\r", "\u{85}", "\u{2028}", "\u{2029}"];

/// `text.replaceAll(suffix + "$", replacement)` for a literal `suffix`:
/// replaces it at the end, or before the line terminator that ends the text.
pub fn replace_suffix(text: &str, suffix: &str, replacement: &str) -> String {
    let terminator = TERMINATORS
        .into_iter()
        .find(|terminator| text.ends_with(terminator))
        .unwrap_or("");
    let body = &text[..text.len() - terminator.len()];
    if let Some(body) = body.strip_suffix(suffix) {
        return format!("{body}{replacement}{terminator}");
    }
    match text.strip_suffix(suffix) {
        Some(text) => format!("{text}{replacement}"),
        None => text.to_string(),
    }
}

/// A decimal integer of any size: `java.math.BigInteger`, as far as the
/// translator uses it. The digits have no leading zeros.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BigInt {
    negative: bool,
    /// The decimal digits, most significant first
    digits: Vec<u8>,
}

impl BigInt {
    /// The integer 0.
    pub fn zero() -> BigInt {
        BigInt {
            negative: false,
            digits: vec![0],
        }
    }

    /// `new BigInteger(text)`: an optional sign, then one or more decimal
    /// digits of any script.
    pub fn parse(text: &str) -> Option<BigInt> {
        let (negative, digits) = match text.strip_prefix('-') {
            Some(digits) => (true, digits),
            None => (false, text.strip_prefix('+').unwrap_or(text)),
        };
        if digits.is_empty() {
            return None;
        }
        let digits: Option<Vec<u8>> = digits.chars().map(decimal_digit).collect();
        let mut digits = digits?;
        let leading_zeros = digits.iter().take_while(|&&digit| digit == 0).count();
        digits.drain(..leading_zeros.min(digits.len() - 1));
        let negative = negative && digits != [0];
        Some(BigInt { negative, digits })
    }

    /// The integer plus one.
    pub fn successor(&self) -> BigInt {
        let mut digits = self.digits.clone();
        if self.negative {
            // Subtract one from the magnitude, which is at least one
            for digit in digits.iter_mut().rev() {
                if *digit == 0 {
                    *digit = 9;
                } else {
                    *digit -= 1;
                    break;
                }
            }
            if digits.len() > 1 && digits[0] == 0 {
                digits.remove(0);
            }
            let negative = digits != [0];
            return BigInt { negative, digits };
        }
        let mut carry = true;
        for digit in digits.iter_mut().rev() {
            if *digit == 9 {
                *digit = 0;
            } else {
                *digit += 1;
                carry = false;
                break;
            }
        }
        if carry {
            digits.insert(0, 1);
        }
        BigInt {
            negative: false,
            digits,
        }
    }
}

impl std::fmt::Display for BigInt {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        if self.negative {
            f.write_str("-")?;
        }
        let digits: String = self.digits.iter().map(|&d| char::from(b'0' + d)).collect();
        f.write_str(&digits)
    }
}

/// The digits zero of the Basic Multilingual Plane (Unicode 16, as in JDK
/// 25): the nine characters after each are the digits one to nine.
const ZERO_DIGITS: [u16; 37] = [
    0x30, 0x660, 0x6F0, 0x7C0, 0x966, 0x9E6, 0xA66, 0xAE6, 0xB66, 0xBE6, 0xC66, 0xCE6, 0xD66,
    0xDE6, 0xE50, 0xED0, 0xF20, 0x1040, 0x1090, 0x17E0, 0x1810, 0x1946, 0x19D0, 0x1A80, 0x1A90,
    0x1B50, 0x1BB0, 0x1C40, 0x1C50, 0xA620, 0xA8D0, 0xA900, 0xA9D0, 0xA9F0, 0xAA50, 0xABF0, 0xFF10,
];

/// `Character.digit(c, 10)` for one UTF-16 code unit, as `BigInteger` calls
/// it: a digit outside the Basic Multilingual Plane is not a digit.
fn decimal_digit(c: char) -> Option<u8> {
    let c = u16::try_from(u32::from(c)).ok()?;
    let index = ZERO_DIGITS
        .partition_point(|&zero| zero <= c)
        .checked_sub(1)?;
    u8::try_from(c - ZERO_DIGITS[index])
        .ok()
        .filter(|&digit| digit < 10)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn split_drops_trailing_empty_strings() {
        assert_eq!(split("A::B", "::"), ["A", "B"]);
        assert_eq!(split("::A::", "::"), ["", "A"]);
        assert_eq!(split("::", "::"), Vec::<&str>::new());
        assert_eq!(split("", "::"), [""]);
        assert_eq!(split("a", "::"), ["a"]);
    }

    #[test]
    fn trims_like_java() {
        assert_eq!(trim(" \t\u{1}a b\n"), "a b");
        assert_eq!(trim("\u{A0}a"), "\u{A0}a");
        assert_eq!(trimmed_lines(" a \n\n b\n\n"), ["a", "", "b"]);
    }

    #[test]
    fn strips_quotes() {
        assert_eq!(strip_quotes("\"abc\""), "abc");
        assert_eq!(strip_quotes("abc"), "abc");
        assert_eq!(strip_quotes("\""), "");
        assert_eq!(strip_quotes("\"a\"b\""), "a\"b");
        assert_eq!(strip_quotes("\"a\"\n"), "a\n");
        assert_eq!(strip_quotes("a\"\r\n"), "a\r\n");
        assert_eq!(strip_quotes("a\n"), "a\n");
        assert_eq!(strip_quotes("a\"\n\n"), "a\"\n\n");
    }

    #[test]
    fn big_integers() {
        let parse = |text: &str| BigInt::parse(text).map(|value| value.to_string());
        assert_eq!(parse("007").as_deref(), Some("7"));
        assert_eq!(parse("-0").as_deref(), Some("0"));
        assert_eq!(parse("+12").as_deref(), Some("12"));
        assert_eq!(parse("0x10"), None);
        assert_eq!(parse("\u{663}").as_deref(), Some("3"));
        assert_eq!(parse("-\u{FF11}2\u{96F}").as_deref(), Some("-129"));
        assert_eq!(parse("\u{1D7CF}"), None);
        assert_eq!(parse("\u{B2}"), None);
        assert_eq!(parse(""), None);
        assert_eq!(parse("-"), None);
        let next = |text: &str| BigInt::parse(text).map(|value| value.successor().to_string());
        assert_eq!(
            next("99999999999999999999").as_deref(),
            Some("100000000000000000000")
        );
        assert_eq!(next("-1").as_deref(), Some("0"));
        assert_eq!(next("-100").as_deref(), Some("-99"));
        assert_eq!(BigInt::zero().successor().to_string(), "1");
    }
}
