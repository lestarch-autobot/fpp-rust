//! The character encodings of a document: which reader Xerces makes for a
//! name, and the decoders of the Java runtime for the encodings that Xerces
//! leaves to it.

use super::charsets::{CHARSETS, Charset, RUNTIME_NAMES, XERCES_READERS};
use super::jvm_reader::{BufferedReader, Decoder, Step, StreamDecoder};
use super::readers::CharReader;
use super::{iscii91, iso2022cn, jis_auto_detect, multibyte};

/// A character encoding of a document.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Encoding {
    /// UTF-8, read by Xerces: a malformed sequence is an error
    Utf8,
    /// UTF-8, read by the Java runtime: a malformed sequence is U+FFFD
    Utf8Lossy,
    /// UTF-16, read by the Java runtime: a malformed sequence is U+FFFD. A
    /// byte order mark at the start sets the byte order if `marked`, else
    /// the order is the given one.
    Utf16Lossy { big_endian: bool, marked: bool },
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
    /// A multi-byte character set of the Java runtime whose decoder keeps no
    /// state between characters, by its place in the tables of `multibyte`
    MultiByte(usize),
    /// x-ISCII91 of the Java runtime
    Iscii91,
    /// ISO-2022-CN of the Java runtime
    Iso2022Cn,
    /// x-JISAutoDetect of the Java runtime
    JisAutoDetect,
    /// US-ASCII, read by Xerces: a byte above 0x7F is an error
    Ascii,
    /// US-ASCII, read by the Java runtime: a byte above 0x7F is U+FFFD
    AsciiLossy,
}

impl Encoding {
    /// The encoding named in an encoding declaration, if it is supported:
    /// the reader of Xerces if it has one for the name, else the decoder of
    /// the character set that the Java runtime has under the name
    /// (`RUNTIME_NAMES`, which the runtime generates).
    pub fn from_name(name: &str) -> Option<Encoding> {
        let upper = name.to_ascii_uppercase();
        if upper == "UTF-8" {
            return Some(Encoding::Utf8);
        }
        if let Ok(place) = XERCES_READERS.binary_search_by_key(&upper.as_str(), |(name, _)| name) {
            return Some(match XERCES_READERS[place].1 {
                "ASCII" => Encoding::Ascii,
                _ => Encoding::Latin1,
            });
        }
        let place = RUNTIME_NAMES
            .binary_search_by_key(&upper.as_str(), |(name, _)| name)
            .ok()?;
        Encoding::of_charset(RUNTIME_NAMES[place].1)
    }

    /// The decoder of the character set that the Java runtime has under the
    /// canonical name `charset`.
    pub fn of_charset(charset: &str) -> Option<Encoding> {
        let upper = charset.to_ascii_uppercase();
        let utf16 = |big_endian, marked| Encoding::Utf16Lossy { big_endian, marked };
        let utf32 = |big_endian, marked| Encoding::Utf32Lossy { big_endian, marked };
        match charset {
            "UTF-8" => Some(Encoding::Utf8Lossy),
            "UTF-16" => Some(utf16(true, true)),
            "UTF-16BE" => Some(utf16(true, false)),
            "UTF-16LE" => Some(utf16(false, false)),
            "x-UTF-16LE-BOM" => Some(utf16(false, true)),
            "UTF-32" => Some(utf32(true, true)),
            "UTF-32BE" | "X-UTF-32BE-BOM" => Some(utf32(true, false)),
            "UTF-32LE" | "X-UTF-32LE-BOM" => Some(utf32(false, false)),
            "CESU-8" => Some(Encoding::Cesu8),
            "US-ASCII" => Some(Encoding::AsciiLossy),
            "ISO-8859-1" => Some(Encoding::Latin1),
            jis_auto_detect::NAME => Some(Encoding::JisAutoDetect),
            _ if iscii91::NAMES.contains(&upper.as_str()) => Some(Encoding::Iscii91),
            _ if iso2022cn::NAMES.contains(&upper.as_str()) => Some(Encoding::Iso2022Cn),
            _ => CHARSETS
                .iter()
                .find(|charset| charset.names.contains(&upper.as_str()))
                .map(Encoding::SingleByte)
                .or_else(|| multibyte::find(&upper).map(Encoding::MultiByte)),
        }
    }

    /// The reader that the entity manager of Xerces makes for an encoding
    /// that it detects and leaves to the Java runtime.
    pub fn buffered_reader(self) -> CharReader {
        match self.reader() {
            CharReader::Java(decoder) => CharReader::BufferedJava(BufferedReader::new(decoder)),
            reader => reader,
        }
    }

    /// The reader that Xerces makes for the encoding.
    pub fn reader(self) -> CharReader {
        match self {
            Encoding::Utf8 => CharReader::utf8(),
            Encoding::Ascii => CharReader::ascii(),
            _ => CharReader::Java(StreamDecoder::new(self.decoder())),
        }
    }

    /// The decoder of the Java runtime for the encoding.
    pub(super) fn decoder(self) -> Box<dyn Decoder> {
        match self {
            Encoding::Utf8 | Encoding::Utf8Lossy => Box::new(Utf8Decoder),
            Encoding::Ascii | Encoding::AsciiLossy => Box::new(AsciiDecoder),
            Encoding::Utf16Lossy { big_endian, marked } => Box::new(Utf16Decoder {
                big_endian,
                marked,
                started: false,
            }),
            Encoding::Utf32Lossy { big_endian, marked } => Box::new(Utf32Decoder {
                big_endian,
                marked,
                started: false,
            }),
            Encoding::Cesu8 => Box::new(Cesu8Decoder),
            Encoding::Latin1 => Box::new(Latin1Decoder),
            Encoding::SingleByte(charset) => Box::new(SingleByteDecoder::new(charset)),
            Encoding::Iso2022Cn => Box::new(iso2022cn::Iso2022CnDecoder::new()),
            Encoding::Iscii91 => Box::new(iscii91::Iscii91Decoder::new()),
            Encoding::JisAutoDetect => Box::new(jis_auto_detect::JisAutoDetectDecoder::new()),
            Encoding::MultiByte(place) => Box::new(multibyte::Charset::at(place).decoder()),
        }
    }
}

/// The decoder of the Java runtime for US-ASCII.
struct AsciiDecoder;

impl Decoder for AsciiDecoder {
    fn step(&mut self, input: &[u8]) -> Step {
        match input.first() {
            None => Step::Underflow,
            Some(&byte) if byte < 0x80 => Step::unit(1, u16::from(byte)),
            Some(_) => Step::Replace(1),
        }
    }
}

/// The decoder of the Java runtime for ISO-8859-1.
struct Latin1Decoder;

impl Decoder for Latin1Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        match input.first() {
            None => Step::Underflow,
            Some(&byte) => Step::unit(1, u16::from(byte)),
        }
    }
}

/// The decoder of a single-byte character set of the Java runtime.
struct SingleByteDecoder {
    /// The code unit of each byte
    table: Vec<u16>,
}

impl SingleByteDecoder {
    fn new(charset: &Charset) -> SingleByteDecoder {
        let units = |text: &str| text.encode_utf16().collect::<Vec<u16>>();
        let mut table = match charset.low {
            Some(low) => units(low),
            None => (0..0x80).collect(),
        };
        table.extend(units(charset.high));
        SingleByteDecoder { table }
    }
}

impl Decoder for SingleByteDecoder {
    fn step(&mut self, input: &[u8]) -> Step {
        match input.first() {
            None => Step::Underflow,
            Some(&byte) => Step::unit(1, self.table[usize::from(byte)]),
        }
    }
}

/// The well-formed byte sequences of UTF-8 (the Unicode Standard, table
/// 3-7) that start with `lead`: their length, and the least and the greatest
/// second byte. Every later byte is 0x80 to 0xBF. The runtime takes all of
/// 0xED 0xA0..0xBF 0x80..0xBF, a surrogate, for one malformed sequence, so
/// the second bytes of 0xED are not narrowed here.
fn utf8_sequence(lead: u8) -> Option<(usize, u8, u8)> {
    match lead {
        0xC2..=0xDF => Some((2, 0x80, 0xBF)),
        0xE0 => Some((3, 0xA0, 0xBF)),
        0xE1..=0xEF => Some((3, 0x80, 0xBF)),
        0xF0 => Some((4, 0x90, 0xBF)),
        0xF1..=0xF3 => Some((4, 0x80, 0xBF)),
        0xF4 => Some((4, 0x80, 0x8F)),
        _ => None,
    }
}

/// The number that the sequence of UTF-8 at the start of `input` encodes
/// and its length, or the step of a decoder that has no character: a byte
/// that starts no sequence of at most `longest` bytes is replaced, and so
/// are the bytes of a sequence before the first that cannot follow them.
fn utf8_number(input: &[u8], longest: usize) -> Result<(u32, usize), Step> {
    let Some((&lead, rest)) = input.split_first() else {
        return Err(Step::Underflow);
    };
    if lead < 0x80 {
        return Ok((u32::from(lead), 1));
    }
    let Some((length, low, high)) = utf8_sequence(lead).filter(|sequence| sequence.0 <= longest)
    else {
        return Err(Step::Replace(1));
    };
    let mut number = u32::from(lead) & (0x7F >> length);
    for (place, &byte) in rest.iter().take(length - 1).enumerate() {
        let (low, high) = if place == 0 {
            (low, high)
        } else {
            (0x80, 0xBF)
        };
        if !(low..=high).contains(&byte) {
            // the runtime looks at the fourth byte once it has room for a pair
            return Err(match place {
                2 => Step::ReplaceWide(3),
                _ => Step::Replace(place + 1),
            });
        }
        number = (number << 6) | (u32::from(byte) & 0x3F);
    }
    if input.len() < length {
        return Err(Step::Underflow);
    }
    Ok((number, length))
}

/// The decoder of the Java runtime for UTF-8.
struct Utf8Decoder;

impl Decoder for Utf8Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        match utf8_number(input, 4) {
            Ok((code, length)) => Step::code_point(length, code),
            Err(step) => step,
        }
    }
}

/// The decoder of the Java runtime for CESU-8: sequences of up to three
/// bytes, each a UTF-16 code unit.
struct Cesu8Decoder;

impl Decoder for Cesu8Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        match utf8_number(input, 3) {
            Ok((unit, length)) => Step::unit(length, unit as u16),
            Err(step) => step,
        }
    }
}

/// The decoders of the Java runtime for UTF-16: an unpaired low surrogate,
/// and a high surrogate together with the code unit after it, are malformed.
struct Utf16Decoder {
    big_endian: bool,
    /// Whether a byte order mark at the start sets the byte order
    marked: bool,
    started: bool,
}

impl Utf16Decoder {
    fn unit(&self, pair: [u8; 2]) -> u16 {
        if self.big_endian {
            u16::from_be_bytes(pair)
        } else {
            u16::from_le_bytes(pair)
        }
    }
}

impl Decoder for Utf16Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&first) = input.first_chunk::<2>() else {
            return Step::Underflow;
        };
        if !std::mem::replace(&mut self.started, true) && self.marked {
            match first {
                [0xFE, 0xFF] => {
                    self.big_endian = true;
                    return Step::Skip(2);
                }
                [0xFF, 0xFE] => {
                    self.big_endian = false;
                    return Step::Skip(2);
                }
                _ => {}
            }
        }
        match self.unit(first) {
            unit @ 0xD800..0xDC00 => match input[2..].first_chunk::<2>() {
                None => Step::Underflow,
                Some(&second) => match self.unit(second) {
                    low @ 0xDC00..0xE000 => Step::Output {
                        consumed: 4,
                        units: [unit, low],
                        count: 2,
                    },
                    _ => Step::Replace(4),
                },
            },
            0xDC00..0xE000 => Step::Replace(2),
            unit => Step::unit(2, unit),
        }
    }
}

/// The decoders of the Java runtime for UTF-32: they skip a byte order
/// mark, pass on a surrogate, and a code above U+10FFFF is malformed.
struct Utf32Decoder {
    big_endian: bool,
    /// Whether a byte order mark of the other byte order changes the order
    marked: bool,
    started: bool,
}

impl Decoder for Utf32Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&quad) = input.first_chunk::<4>() else {
            return Step::Underflow;
        };
        let code = |big_endian: bool| {
            if big_endian {
                u32::from_be_bytes(quad)
            } else {
                u32::from_le_bytes(quad)
            }
        };
        if !std::mem::replace(&mut self.started, true) {
            if code(self.big_endian) == 0xFEFF {
                return Step::Skip(4);
            }
            if self.marked && code(!self.big_endian) == 0xFEFF {
                self.big_endian = !self.big_endian;
                return Step::Skip(4);
            }
        }
        match code(self.big_endian) {
            code @ 0..0x10000 => Step::unit(4, code as u16),
            code => Step::code_point(4, code),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_name_of_the_runtime_has_a_decoder() {
        let missing: Vec<_> = RUNTIME_NAMES
            .iter()
            .filter(|(name, _)| Encoding::from_name(name).is_none())
            .collect();
        assert_eq!(missing, Vec::<&(&str, &str)>::new());
    }

    #[test]
    fn names_are_looked_up_without_regard_to_case() {
        let utf16 = Encoding::Utf16Lossy {
            big_endian: true,
            marked: true,
        };
        for name in ["utf16", "UTF16", "Utf16", "UnicodeBig", "utf-16"] {
            assert_eq!(Encoding::from_name(name), Some(utf16), "{name}");
        }
        assert_eq!(Encoding::from_name("utf-8"), Some(Encoding::Utf8));
        assert_eq!(Encoding::from_name("utf8"), Some(Encoding::Utf8Lossy));
        assert_eq!(Encoding::from_name("ascii"), Some(Encoding::Ascii));
        assert_eq!(Encoding::from_name("ascii7"), Some(Encoding::AsciiLossy));
        assert_eq!(Encoding::from_name("no-such-set"), None);
    }
}
