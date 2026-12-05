//! Decoding of the bytes of an XML document, as the readers of Xerces do.

use super::charsets::{CHARSETS, Charset};

/// A character encoding of a document.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Encoding {
    /// UTF-8, read by Xerces: a malformed sequence is an error
    Utf8,
    /// UTF-8, read by the Java runtime: a malformed sequence is U+FFFD
    Utf8Lossy,
    /// UTF-16 that Xerces detected, read by Xerces: half a code unit at the
    /// end is an error
    Utf16 { big_endian: bool },
    /// UTF-16, read by the Java runtime: a malformed sequence is U+FFFD
    Utf16Lossy { big_endian: bool },
    /// UCS-2, read by Xerces: a partial code unit at the end is padded
    Ucs2 { big_endian: bool },
    /// UCS-4, read by Xerces, which keeps the low 16 bits of each character
    Ucs4 { big_endian: bool },
    /// UTF-32, read by the Java runtime, in the byte order of its byte order
    /// mark if `marked` allows one of either order, else in the given order
    Utf32Lossy { big_endian: bool, marked: bool },
    /// CESU-8, read by the Java runtime
    Cesu8,
    /// ISO-8859-1
    Latin1,
    /// A single-byte character set of the Java runtime that extends
    /// US-ASCII, given by the characters of the bytes 0x80 to 0xFF
    SingleByte(&'static Charset),
    /// US-ASCII, read by Xerces: a byte above 0x7F is an error
    Ascii,
    /// US-ASCII, read by the Java runtime: a byte above 0x7F is U+FFFD
    AsciiLossy,
}

/// The characters decoded from a document, up to the first malformed byte
/// sequence.
#[derive(Debug, Default)]
pub struct Decoded {
    /// The characters before the first malformed sequence
    pub chars: Vec<char>,
    /// The message of Xerces for the malformed sequence that ends `chars`
    pub error: Option<String>,
    /// The unpaired surrogates of a UTF-16 document: the index in `chars` of
    /// the [`UNPAIRED_SURROGATE`] that stands for each, and its code unit
    pub surrogates: Vec<(usize, u16)>,
}

/// The character that stands for an unpaired surrogate in [`Decoded::chars`].
/// Like a surrogate, it is not a character of XML.
pub const UNPAIRED_SURROGATE: char = '\u{FFFF}';

impl Decoded {
    /// The code that Xerces reports for the character `c` at `index`: the
    /// code unit of an unpaired surrogate, else the code point.
    pub fn code(&self, index: usize, c: char) -> u32 {
        match self.surrogates.binary_search_by_key(&index, |&(at, _)| at) {
            Ok(found) => u32::from(self.surrogates[found].1),
            Err(_) => u32::from(c),
        }
    }
}

impl Encoding {
    /// Detect the encoding from the first bytes of a document, as
    /// `XMLEntityManager.getEncodingName` does. Returns the encoding and the
    /// length of the byte order mark.
    pub fn detect(bytes: &[u8]) -> (Encoding, usize) {
        match bytes {
            [0xFE, 0xFF, ..] => (Encoding::Utf16 { big_endian: true }, 2),
            [0xFF, 0xFE, ..] => (Encoding::Utf16 { big_endian: false }, 2),
            [0xEF, 0xBB, 0xBF, ..] => (Encoding::Utf8, 3),
            [0x00, 0x00, 0x00, 0x3C, ..] => (Encoding::Ucs4 { big_endian: true }, 0),
            [0x3C, 0x00, 0x00, 0x00, ..] => (Encoding::Ucs4 { big_endian: false }, 0),
            [0x00, 0x3C, 0x00, 0x3F, ..] => (Encoding::Utf16 { big_endian: true }, 0),
            [0x3C, 0x00, 0x3F, 0x00, ..] => (Encoding::Utf16 { big_endian: false }, 0),
            // `<?xm` in EBCDIC, which Xerces reads as IBM037
            [0x4C, 0x6F, 0xA7, 0x94, ..] => {
                (Encoding::from_name("CP037").unwrap_or(Encoding::Utf8), 0)
            }
            _ => (Encoding::Utf8, 0),
        }
    }

    /// The encoding named in an encoding declaration, if it is supported.
    pub fn from_name(name: &str) -> Option<Encoding> {
        match name.to_ascii_uppercase().as_str() {
            "UTF-8" => Some(Encoding::Utf8),
            "UTF8" | "UNICODE-1-1-UTF-8" => Some(Encoding::Utf8Lossy),
            "UTF-16" | "UTF_16" | "UNICODE" | "UNICODEBIG" | "UTF-16BE" | "UTF_16BE"
            | "X-UTF-16BE" | "UNICODEBIGUNMARKED" => {
                Some(Encoding::Utf16Lossy { big_endian: true })
            }
            "UTF-16LE"
            | "UTF_16LE"
            | "X-UTF-16LE"
            | "UNICODELITTLEUNMARKED"
            | "X-UTF-16LE-BOM"
            | "UNICODELITTLE" => Some(Encoding::Utf16Lossy { big_endian: false }),
            "UTF-32" | "UTF_32" | "UTF32" => Some(Encoding::Utf32Lossy {
                big_endian: true,
                marked: true,
            }),
            "UTF-32BE" | "UTF_32BE" | "X-UTF-32BE" | "X-UTF-32BE-BOM" | "UTF_32BE_BOM"
            | "UTF-32BE-BOM" => Some(Encoding::Utf32Lossy {
                big_endian: true,
                marked: false,
            }),
            "UTF-32LE" | "UTF_32LE" | "X-UTF-32LE" | "X-UTF-32LE-BOM" | "UTF_32LE_BOM"
            | "UTF-32LE-BOM" => Some(Encoding::Utf32Lossy {
                big_endian: false,
                marked: false,
            }),
            "CESU-8" | "CESU8" | "CSCESU-8" => Some(Encoding::Cesu8),
            "US-ASCII" => Some(Encoding::Ascii),
            "ISO-8859-1" | "ISO8859-1" | "ISO8859_1" | "ISO_8859-1" | "ISO_8859_1" | "LATIN1"
            | "L1" | "IBM819" | "CP819" | "ISO-IR-100" | "CSISOLATIN1" | "819" => {
                Some(Encoding::Latin1)
            }
            // the names that the `EncodingMap` of Xerces maps to its own reader
            "ASCII" | "ISO646-US" | "ANSI_X3.4-1968" | "ANSI_X3.4-1986" | "ISO_646.IRV:1991"
            | "ISO-IR-6" | "US" | "IBM367" | "CP367" | "CSASCII" => Some(Encoding::Ascii),
            // the names that only the Java runtime knows
            "646" | "ISO_646.IRV:1983" | "ASCII7" => Some(Encoding::AsciiLossy),
            name => CHARSETS
                .iter()
                .find(|charset| charset.names.contains(&name))
                .map(Encoding::SingleByte),
        }
    }

    /// Decode `bytes`. `first_chunk` is the number of characters that Xerces
    /// reads first: it reads the rest in chunks of [`CHUNK`] characters.
    pub fn decode(self, bytes: &[u8], first_chunk: usize) -> Decoded {
        match self {
            Encoding::Utf8 => decode_utf8(bytes, first_chunk),
            Encoding::Utf8Lossy => Decoded {
                chars: decode_utf8_lossy(bytes),
                ..Decoded::default()
            },
            Encoding::AsciiLossy => Decoded {
                chars: bytes
                    .iter()
                    .map(|&byte| {
                        if byte < 0x80 {
                            char::from(byte)
                        } else {
                            '\u{FFFD}'
                        }
                    })
                    .collect(),
                ..Decoded::default()
            },
            Encoding::Utf16 { big_endian } => decode_utf16(bytes, big_endian, first_chunk),
            Encoding::Utf16Lossy { big_endian } => decode_utf16_lossy(bytes, big_endian),
            Encoding::Ucs2 { big_endian } => decode_ucs(bytes, big_endian, 2),
            Encoding::Ucs4 { big_endian } => decode_ucs(bytes, big_endian, 4),
            Encoding::Utf32Lossy { big_endian, marked } => {
                decode_utf32_lossy(bytes, big_endian, marked)
            }
            Encoding::Cesu8 => decode_cesu8(bytes),
            Encoding::Latin1 => Decoded {
                chars: bytes.iter().map(|&byte| char::from(byte)).collect(),
                ..Decoded::default()
            },
            Encoding::SingleByte(charset) => {
                let table: Vec<char> = match charset.low {
                    Some(low) => low.chars().chain(charset.high.chars()).collect(),
                    None => (0..0x80)
                        .map(char::from)
                        .chain(charset.high.chars())
                        .collect(),
                };
                Decoded {
                    chars: bytes.iter().map(|&byte| table[usize::from(byte)]).collect(),
                    ..Decoded::default()
                }
            }
            Encoding::Ascii => decode_ascii(bytes, first_chunk),
        }
    }
}

fn invalid_byte(position: u8, count: u8) -> Malformed {
    Malformed::Byte(format!(
        "Invalid byte {position} of {count}-byte UTF-8 sequence."
    ))
}

fn expected_byte(position: u8, count: u8) -> Malformed {
    Malformed::Byte(format!(
        "Expected byte {position} of {count}-byte UTF-8 sequence."
    ))
}

/// Decode one UTF-8 sequence at the start of `bytes`, which is not empty, with
/// the checks and the messages of `UTF8Reader`.
/// A malformed UTF-8 sequence.
enum Malformed {
    /// A byte that the sequence may not have, or a missing one: the message
    Byte(String),
    /// The bits of a code point above U+10FFFF
    HighSurrogate(u32),
}

impl Malformed {
    fn message(self) -> String {
        match self {
            Malformed::Byte(message) => message,
            Malformed::HighSurrogate(high) => format!(
                "High surrogate bits in UTF-8 sequence must not exceed 0x10 but found 0x{high:x}."
            ),
        }
    }
}

fn utf8_sequence(bytes: &[u8]) -> Result<(u32, usize), Malformed> {
    let b0 = u32::from(bytes[0]);
    let continuation = |index: usize, count: u8| -> Result<u32, Malformed> {
        let position = u8::try_from(index + 1).unwrap_or(u8::MAX);
        match bytes.get(index) {
            None => Err(expected_byte(position, count)),
            Some(&byte) if byte & 0xC0 != 0x80 => Err(invalid_byte(position, count)),
            Some(&byte) => Ok(u32::from(byte)),
        }
    };
    if b0 < 0x80 {
        Ok((b0, 1))
    } else if b0 & 0xE0 == 0xC0 && b0 & 0x1E != 0 {
        let b1 = continuation(1, 2)?;
        Ok((((b0 & 0x1F) << 6) | (b1 & 0x3F), 2))
    } else if b0 & 0xF0 == 0xE0 {
        let b1 = continuation(1, 3)?;
        if (b0 == 0xED && b1 >= 0xA0) || (b0 & 0x0F == 0 && b1 & 0x20 == 0) {
            return Err(invalid_byte(2, 3));
        }
        let b2 = continuation(2, 3)?;
        Ok((((b0 & 0x0F) << 12) | ((b1 & 0x3F) << 6) | (b2 & 0x3F), 3))
    } else if b0 & 0xF8 == 0xF0 {
        let b1 = continuation(1, 4)?;
        if b1 & 0x30 == 0 && b0 & 0x07 == 0 {
            return Err(invalid_byte(2, 4));
        }
        let b2 = continuation(2, 4)?;
        let b3 = continuation(3, 4)?;
        let high = ((b0 << 2) & 0x1C) | ((b1 >> 4) & 0x03);
        if high > 0x10 {
            return Err(Malformed::HighSurrogate(high));
        }
        let code = ((b0 & 0x07) << 18) | ((b1 & 0x3F) << 12) | ((b2 & 0x3F) << 6) | (b3 & 0x3F);
        Ok((code, 4))
    } else {
        Err(invalid_byte(1, 1))
    }
}

/// The number of characters that Xerces reads at a time.
pub const CHUNK: usize = 8192;

/// Drop the characters of the chunk that an error interrupts: a reader of
/// Xerces that fails in the middle of a chunk delivers none of it.
fn drop_chunk<T>(chars: &mut Vec<T>, first_chunk: usize) {
    let length = chars.len();
    let start = if length < first_chunk {
        0
    } else {
        first_chunk + (length - first_chunk) / CHUNK * CHUNK
    };
    chars.truncate(start);
}

/// Decode as the UTF-8 decoder of the Java runtime does, which replaces each
/// malformed sequence with U+FFFD. It differs from the standard library in
/// one case: the encoding of a surrogate (`ED A0..BF`, with or without its
/// third byte) is one malformed sequence.
fn decode_utf8_lossy(bytes: &[u8]) -> Vec<char> {
    let mut chars = Vec::new();
    let mut rest = bytes;
    while let Some(start) = rest
        .windows(2)
        .position(|pair| pair[0] == 0xED && (0xA0..=0xBF).contains(&pair[1]))
    {
        chars.extend(String::from_utf8_lossy(&rest[..start]).chars());
        chars.push('\u{FFFD}');
        let third = rest.get(start + 2).is_some_and(|b| b & 0xC0 == 0x80);
        rest = &rest[start + 2 + usize::from(third)..];
    }
    chars.extend(String::from_utf8_lossy(rest).chars());
    chars
}

fn decode_utf8(bytes: &[u8], first_chunk: usize) -> Decoded {
    let mut decoded = Decoded::default();
    let mut index = 0;
    while index < bytes.len() {
        match utf8_sequence(&bytes[index..]) {
            Ok((code, length)) => {
                // Not reached for a surrogate: the checks above exclude them
                decoded
                    .chars
                    .push(char::from_u32(code).unwrap_or('\u{FFFD}'));
                index += length;
            }
            Err(malformed) => {
                if matches!(malformed, Malformed::HighSurrogate(_)) {
                    drop_chunk(&mut decoded.chars, first_chunk);
                }
                decoded.error = Some(malformed.message());
                break;
            }
        }
    }
    decoded
}

impl Decoded {
    /// Append the characters of UTF-16 code units. An unpaired surrogate
    /// becomes [`UNPAIRED_SURROGATE`] and is recorded.
    fn push_units(&mut self, units: impl IntoIterator<Item = u16>) {
        for unit in char::decode_utf16(units) {
            let c = unit.unwrap_or_else(|error| {
                let surrogate = (self.chars.len(), error.unpaired_surrogate());
                self.surrogates.push(surrogate);
                UNPAIRED_SURROGATE
            });
            self.chars.push(c);
        }
    }
}

/// The code unit of a pair of bytes.
fn code_unit(pair: [u8; 2], big_endian: bool) -> u16 {
    if big_endian {
        u16::from_be_bytes(pair)
    } else {
        u16::from_le_bytes(pair)
    }
}

/// Decode as `UTF16Reader` does. `first_chunk` counts code units.
fn decode_utf16(bytes: &[u8], big_endian: bool, first_chunk: usize) -> Decoded {
    let (pairs, rest) = bytes.as_chunks::<2>();
    let mut units: Vec<u16> = pairs
        .iter()
        .map(|&pair| code_unit(pair, big_endian))
        .collect();
    let mut decoded = Decoded::default();
    if !rest.is_empty() {
        drop_chunk(&mut units, first_chunk);
        // The reader shares this message with the reader of UTF-8
        decoded.error = Some(expected_byte(2, 2).message());
    }
    decoded.push_units(units);
    decoded
}

/// Decode as the UTF-16 decoders of the Java runtime do: an unpaired low
/// surrogate, a high surrogate together with the code unit after it, and
/// what is left at the end of the document are U+FFFD.
fn decode_utf16_lossy(bytes: &[u8], big_endian: bool) -> Decoded {
    let (pairs, rest) = bytes.as_chunks::<2>();
    let mut chars = Vec::with_capacity(pairs.len());
    let mut units = pairs.iter().map(|&pair| code_unit(pair, big_endian));
    let mut truncated = !rest.is_empty();
    while let Some(unit) = units.next() {
        let c = match unit {
            0xD800..0xDC00 => match units.next() {
                Some(low @ 0xDC00..0xE000) => {
                    let code =
                        0x10000 + ((u32::from(unit) - 0xD800) << 10) + u32::from(low) - 0xDC00;
                    char::from_u32(code).unwrap_or('\u{FFFD}')
                }
                Some(_) => '\u{FFFD}',
                None => {
                    // One malformed sequence with the rest of the document
                    truncated = false;
                    '\u{FFFD}'
                }
            },
            unit => char::from_u32(u32::from(unit)).unwrap_or('\u{FFFD}'),
        };
        chars.push(c);
    }
    if truncated {
        chars.push('\u{FFFD}');
    }
    Decoded {
        chars,
        ..Decoded::default()
    }
}

/// Decode as `UCSReader` does, in code units of `width` bytes: it pads the
/// last code unit with zero bytes and keeps the low 16 bits of each.
fn decode_ucs(bytes: &[u8], big_endian: bool, width: usize) -> Decoded {
    let units = bytes.chunks(width).map(|chunk| {
        let mut unit = [0; 4];
        unit[..chunk.len()].copy_from_slice(chunk);
        let unit = match (width, big_endian) {
            (2, true) => u32::from(u16::from_be_bytes([unit[0], unit[1]])),
            (2, false) => u32::from(u16::from_le_bytes([unit[0], unit[1]])),
            (_, true) => u32::from_be_bytes(unit),
            (_, false) => u32::from_le_bytes(unit),
        };
        (unit & 0xFFFF) as u16
    });
    let mut decoded = Decoded::default();
    decoded.push_units(units);
    decoded
}

/// Decode as the UTF-32 decoders of the Java runtime do: they skip a byte
/// order mark, pass on a surrogate, and make U+FFFD of a code above
/// U+10FFFF and of what is left at the end of the document.
fn decode_utf32_lossy(bytes: &[u8], big_endian: bool, marked: bool) -> Decoded {
    let (mut big_endian, mut bytes) = (big_endian, bytes);
    let code = |quad: [u8; 4], big_endian: bool| {
        if big_endian {
            u32::from_be_bytes(quad)
        } else {
            u32::from_le_bytes(quad)
        }
    };
    if let Some(&first) = bytes.first_chunk::<4>() {
        if code(first, big_endian) == 0xFEFF {
            bytes = &bytes[4..];
        } else if marked && code(first, !big_endian) == 0xFEFF {
            big_endian = !big_endian;
            bytes = &bytes[4..];
        }
    }
    let (quads, rest) = bytes.as_chunks::<4>();
    let mut units = Vec::with_capacity(quads.len());
    for &quad in quads {
        match code(quad, big_endian) {
            code @ 0..0x10000 => units.push(code as u16),
            code => match char::from_u32(code) {
                Some(c) => units.extend_from_slice(c.encode_utf16(&mut [0; 2])),
                None => units.push(0xFFFD),
            },
        }
    }
    if !rest.is_empty() {
        units.push(0xFFFD);
    }
    let mut decoded = Decoded::default();
    decoded.push_units(units);
    decoded
}

/// Decode as the CESU-8 decoder of the Java runtime does: sequences of up
/// to three bytes, each a UTF-16 code unit; anything else is U+FFFD.
fn decode_cesu8(bytes: &[u8]) -> Decoded {
    let mut units = Vec::with_capacity(bytes.len());
    let mut index = 0;
    while index < bytes.len() {
        let b0 = u16::from(bytes[index]);
        let continuation = |offset: usize| {
            bytes
                .get(index + offset)
                .filter(|&&byte| byte & 0xC0 == 0x80)
                .map(|&byte| u16::from(byte & 0x3F))
        };
        let (unit, length) = match b0 {
            0..0x80 => (b0, 1),
            0xC2..0xE0 => match continuation(1) {
                Some(b1) => (((b0 & 0x1F) << 6) | b1, 2),
                None => (0xFFFD, 1),
            },
            0xE0..0xF0 => match (continuation(1), continuation(2)) {
                (Some(b1), _) if b0 == 0xE0 && b1 < 0x20 => (0xFFFD, 1),
                (Some(b1), Some(b2)) => (((b0 & 0x0F) << 12) | (b1 << 6) | b2, 3),
                (Some(_), None) => (0xFFFD, 2),
                (None, _) => (0xFFFD, 1),
            },
            _ => (0xFFFD, 1),
        };
        units.push(unit);
        index += length;
    }
    let mut decoded = Decoded::default();
    decoded.push_units(units);
    decoded
}

fn decode_ascii(bytes: &[u8], first_chunk: usize) -> Decoded {
    let mut decoded = Decoded::default();
    for &byte in bytes {
        if byte >= 0x80 {
            drop_chunk(&mut decoded.chars, first_chunk);
            decoded.error = Some(format!(
                "Byte \"{byte}\" is not a member of the (7-bit) ASCII character set."
            ));
            break;
        }
        decoded.chars.push(char::from(byte));
    }
    decoded
}

#[cfg(test)]
mod tests {
    use super::*;

    fn text(encoding: Encoding, bytes: &[u8]) -> String {
        encoding.decode(bytes, 0).chars.iter().collect()
    }

    #[test]
    fn names_of_the_java_runtime() {
        let named = |name: &str| Encoding::from_name(name);
        assert_eq!(named("utf-8"), Some(Encoding::Utf8));
        assert_eq!(named("UTF8"), Some(Encoding::Utf8Lossy));
        assert_eq!(
            named("UnicodeLittle"),
            Some(Encoding::Utf16Lossy { big_endian: false })
        );
        assert_eq!(named("latin1"), Some(Encoding::Latin1));
        assert!(matches!(
            named("windows-1250"),
            Some(Encoding::SingleByte(_))
        ));
        assert_eq!(named("default"), None);
        // Xerces reads the names of its map strictly, the others as Java does
        assert_eq!(named("ascii"), Some(Encoding::Ascii));
        assert_eq!(named("cp367"), Some(Encoding::Ascii));
        assert_eq!(named("ASCII7"), Some(Encoding::AsciiLossy));
        let ebcdic = named("IBM037").map(|encoding| text(encoding, b"\x4C\x81\x61\x6E"));
        assert_eq!(ebcdic.as_deref(), Some("<a/>"));
        assert_eq!(named("Shift_JIS"), None);
    }

    #[test]
    fn detection() {
        let utf16 = |big_endian| Encoding::Utf16 { big_endian };
        assert_eq!(Encoding::detect(b"\xEF\xBB\xBF<a/>"), (Encoding::Utf8, 3));
        assert_eq!(Encoding::detect(b"\xFF\xFE<\0a\0"), (utf16(false), 2));
        assert_eq!(Encoding::detect(b"\xFE\xFF\0<\0a"), (utf16(true), 2));
        assert_eq!(Encoding::detect(b"<\0?\0x\0"), (utf16(false), 0));
        assert_eq!(Encoding::detect(b"<a/>"), (Encoding::Utf8, 0));
    }

    #[test]
    fn lossy_decoders_replace_malformed_input() {
        assert_eq!(text(Encoding::Utf8Lossy, b"a\xFFb"), "a\u{FFFD}b");
        // the encoding of a surrogate is one malformed sequence
        assert_eq!(text(Encoding::Utf8Lossy, b"\xED\xA0\x80a"), "\u{FFFD}a");
        assert_eq!(text(Encoding::Utf8Lossy, b"\xED\xA0a"), "\u{FFFD}a");
        assert_eq!(text(Encoding::Utf8Lossy, b"\xE2\x82a"), "\u{FFFD}a");
        assert_eq!(text(Encoding::AsciiLossy, b"a\x80"), "a\u{FFFD}");
        assert_eq!(text(Encoding::Latin1, b"a\xE9"), "a\u{E9}");
        let little = Encoding::Utf16Lossy { big_endian: false };
        assert_eq!(text(little, b"a\0\x3D\xD8\0\xDE"), "a\u{1F600}");
    }

    #[test]
    fn strict_decoders_stop_at_malformed_input() {
        let decoded = Encoding::Utf8.decode(b"ab\xC3", 0);
        assert_eq!(decoded.chars, ['a', 'b']);
        assert_eq!(
            decoded.error.as_deref(),
            Some("Expected byte 2 of 2-byte UTF-8 sequence.")
        );
        let decoded = Encoding::Utf16 { big_endian: false }.decode(b"a\0b", 0);
        assert_eq!(
            decoded.error.as_deref(),
            Some("Expected byte 2 of 2-byte UTF-8 sequence.")
        );
    }
}
