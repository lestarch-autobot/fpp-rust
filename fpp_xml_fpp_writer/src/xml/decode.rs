//! Decoding of the bytes of an XML document, as the readers of Xerces do.

use super::charsets::CHARSETS;

/// A character encoding of a document.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Encoding {
    /// UTF-8, read by Xerces: a malformed sequence is an error
    Utf8,
    /// UTF-8, read by the Java runtime: a malformed sequence is U+FFFD
    Utf8Lossy,
    /// UTF-16, big endian if the flag is set
    Utf16 { big_endian: bool },
    /// ISO-8859-1
    Latin1,
    /// A single-byte character set of the Java runtime that extends
    /// US-ASCII, given by the characters of the bytes 0x80 to 0xFF
    SingleByte(&'static str),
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
            [0x00, 0x3C, 0x00, 0x3F, ..] => (Encoding::Utf16 { big_endian: true }, 0),
            [0x3C, 0x00, 0x3F, 0x00, ..] => (Encoding::Utf16 { big_endian: false }, 0),
            _ => (Encoding::Utf8, 0),
        }
    }

    /// The encoding named in an encoding declaration, if it is supported.
    pub fn from_name(name: &str) -> Option<Encoding> {
        match name.to_ascii_uppercase().as_str() {
            "UTF-8" => Some(Encoding::Utf8),
            "UTF8" | "UNICODE-1-1-UTF-8" => Some(Encoding::Utf8Lossy),
            "UTF-16" | "UTF_16" | "UNICODE" | "UNICODEBIG" | "UTF-16BE" | "UTF_16BE"
            | "X-UTF-16BE" | "UNICODEBIGUNMARKED" => Some(Encoding::Utf16 { big_endian: true }),
            "UTF-16LE" | "UTF_16LE" | "X-UTF-16LE" | "UNICODELITTLEUNMARKED" => {
                Some(Encoding::Utf16 { big_endian: false })
            }
            "US-ASCII" => Some(Encoding::Ascii),
            "ISO-8859-1" | "ISO8859-1" | "ISO8859_1" | "ISO_8859-1" | "ISO_8859_1" | "LATIN1"
            | "L1" | "IBM819" | "CP819" | "ISO-IR-100" | "CSISOLATIN1" | "819" => {
                Some(Encoding::Latin1)
            }
            "ASCII" | "ISO646-US" | "ANSI_X3.4-1968" | "ANSI_X3.4-1986" | "ISO_646.IRV:1991"
            | "ISO-IR-6" | "US" | "IBM367" | "CP367" | "CSASCII" | "646" | "ISO_646.IRV:1983"
            | "ASCII7" | "DEFAULT" => Some(Encoding::AsciiLossy),
            name => CHARSETS
                .iter()
                .find(|charset| charset.names.contains(&name))
                .map(|charset| Encoding::SingleByte(charset.high)),
        }
    }

    /// Decode `bytes`. `first_chunk` is the number of characters that Xerces
    /// reads first: it reads the rest in chunks of [`CHUNK`] characters.
    pub fn decode(self, bytes: &[u8], first_chunk: usize) -> Decoded {
        match self {
            Encoding::Utf8 => decode_utf8(bytes, first_chunk),
            Encoding::Utf8Lossy => Decoded {
                chars: String::from_utf8_lossy(bytes).chars().collect(),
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
            Encoding::Utf16 { big_endian } => decode_utf16(bytes, big_endian),
            Encoding::Latin1 => Decoded {
                chars: bytes.iter().map(|&byte| char::from(byte)).collect(),
                ..Decoded::default()
            },
            Encoding::SingleByte(high) => {
                let high: Vec<char> = high.chars().collect();
                let decode = |&byte: &u8| match byte.checked_sub(0x80) {
                    Some(index) => high[usize::from(index)],
                    None => char::from(byte),
                };
                Decoded {
                    chars: bytes.iter().map(decode).collect(),
                    ..Decoded::default()
                }
            }
            Encoding::Ascii => decode_ascii(bytes, first_chunk),
        }
    }
}

fn invalid_byte(position: u8, count: u8) -> String {
    format!("Invalid byte {position} of {count}-byte UTF-8 sequence.")
}

fn expected_byte(position: u8, count: u8) -> String {
    format!("Expected byte {position} of {count}-byte UTF-8 sequence.")
}

/// Decode one UTF-8 sequence at the start of `bytes`, which is not empty, with
/// the checks and the messages of `UTF8Reader`.
fn utf8_sequence(bytes: &[u8]) -> Result<(u32, usize), String> {
    let b0 = u32::from(bytes[0]);
    let continuation = |index: usize, count: u8| -> Result<u32, String> {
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
            return Err(format!(
                "High surrogate bits in UTF-8 sequence must not exceed 0x10 but found 0x{high:x}."
            ));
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
fn drop_chunk(chars: &mut Vec<char>, first_chunk: usize) {
    let length = chars.len();
    let start = if length < first_chunk {
        0
    } else {
        first_chunk + (length - first_chunk) / CHUNK * CHUNK
    };
    chars.truncate(start);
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
            Err(message) => {
                if message.starts_with("High surrogate") {
                    drop_chunk(&mut decoded.chars, first_chunk);
                }
                decoded.error = Some(message);
                break;
            }
        }
    }
    decoded
}

fn decode_utf16(bytes: &[u8], big_endian: bool) -> Decoded {
    let units = bytes.as_chunks::<2>().0.iter().map(|&pair| {
        if big_endian {
            u16::from_be_bytes(pair)
        } else {
            u16::from_le_bytes(pair)
        }
    });
    let mut decoded = Decoded::default();
    for unit in char::decode_utf16(units) {
        decoded.chars.push(unit.unwrap_or_else(|error| {
            let surrogate = (decoded.chars.len(), error.unpaired_surrogate());
            decoded.surrogates.push(surrogate);
            UNPAIRED_SURROGATE
        }));
    }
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
