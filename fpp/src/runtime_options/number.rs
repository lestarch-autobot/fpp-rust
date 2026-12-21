//! Numbers as the runtime of the native image reads them in an option.

/// The first of each run of ten decimal digits that `Character.digit`
/// knows below U+10000 (answers of the Java runtime of the reference).
const ZEROS: [u32; 37] = [
    0x0030, 0x0660, 0x06F0, 0x07C0, 0x0966, 0x09E6, 0x0A66, 0x0AE6, 0x0B66, 0x0BE6, 0x0C66, 0x0CE6,
    0x0D66, 0x0DE6, 0x0E50, 0x0ED0, 0x0F20, 0x1040, 0x1090, 0x17E0, 0x1810, 0x1946, 0x19D0, 0x1A80,
    0x1A90, 0x1B50, 0x1BB0, 0x1C40, 0x1C50, 0xA620, 0xA8D0, 0xA900, 0xA9D0, 0xA9F0, 0xAA50, 0xABF0,
    0xFF10,
];

fn digit(character: char) -> Option<i128> {
    let code = u32::from(character);
    ZEROS
        .iter()
        .find(|zero| (**zero..**zero + 10).contains(&code))
        .map(|zero| i128::from(code - zero))
}

/// `Long.parseLong`: a sign, then decimal digits of any script, within 64
/// bits.
pub(super) fn parse_long(text: &str) -> Option<i64> {
    let (negative, digits) = match text.strip_prefix(['+', '-']) {
        Some(digits) => (text.starts_with('-'), digits),
        None => (false, text),
    };
    if digits.is_empty() {
        return None;
    }
    let mut magnitude: i128 = 0;
    for character in digits.chars() {
        magnitude = magnitude * 10 + digit(character)?;
        if magnitude > 1 << 63 {
            return None;
        }
    }
    i64::try_from(if negative { -magnitude } else { magnitude }).ok()
}

/// A number with an optional unit `k`, `m`, `g` or `t` (in either case)
/// between characters up to the space, which are dropped. The product
/// wraps at 64 bits.
pub(super) fn parse(text: &str) -> Option<i64> {
    let text = text.trim_matches(|character| character <= ' ');
    let (digits, shift) = match text.chars().next_back() {
        Some('k' | 'K') => (&text[..text.len() - 1], 10),
        Some('m' | 'M') => (&text[..text.len() - 1], 20),
        Some('g' | 'G') => (&text[..text.len() - 1], 30),
        Some('t' | 'T') => (&text[..text.len() - 1], 40),
        _ => (text, 0),
    };
    Some(parse_long(digits)?.wrapping_shl(shift))
}

/// A size as the runtime prints it: unsigned in the largest unit that
/// divides it, or else the signed number.
pub(super) fn size(bytes: i64) -> String {
    let unsigned = bytes as u64;
    for (unit, shift) in [('t', 40), ('g', 30), ('m', 20), ('k', 10)] {
        if unsigned != 0 && unsigned.trailing_zeros() >= shift {
            return format!("{}{unit}", unsigned >> shift);
        }
    }
    bytes.to_string()
}
