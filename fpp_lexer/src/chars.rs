//! Constants and classifier methods for characters

use crate::identifier_part::IDENTIFIER_PART;

/// Line feed
pub const LF: char = '\u{000A}';

/// Carriage return
pub const CR: char = '\u{000D}';

/// Form feed: whitespace that also starts a new line in locations
pub const FF: char = '\u{000C}';

/// The character the reference implementation uses for the end of the input
/// (ASCII SUB). It reads one in the text as the end of the input too.
pub const SU: char = '\u{001A}';

/// Convert a character digit to an integer according to the given base,
/// `None` if no success
pub fn digit2int(ch: char, base: u32) -> Option<u32> {
    let num = match ch {
        '0'..='9' => ch as u32 - '0' as u32,
        'a'..='z' => ch as u32 - 'a' as u32 + 10,
        'A'..='Z' => ch as u32 - 'A' as u32 + 10,
        _ => return None,
    };

    if num < base { Some(num) } else { None }
}

/// Whether `c` may be part of a Unicode identifier.
///
/// The test is the one of the reference (`Chars.isIdentifierPart`), Java's
/// `Character.isUnicodeIdentifierPart` of a single UTF-16 code unit, with the
/// Unicode version of the pinned Java runtime. A character outside the Basic
/// Multilingual Plane is two surrogate code units, neither of which is part
/// of an identifier.
pub fn is_identifier_part(c: char) -> bool {
    let Ok(unit) = u16::try_from(u32::from(c)) else {
        return false;
    };
    let after = IDENTIFIER_PART.partition_point(|(first, _)| *first <= unit);
    after > 0 && unit <= IDENTIFIER_PART[after - 1].1
}
