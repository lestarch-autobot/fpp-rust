//! The character encodings of a document: which reader Xerces makes for a
//! name, and the decoders of the Java runtime for the encodings that Xerces
//! leaves to it.

use super::charsets::{CHARSETS, Charset};
use super::java_io::{BufferedReader, Decoder, Step, StreamDecoder};
use super::readers::CharReader;
use super::{iscii91, iso2022cn, multibyte};

/// A character encoding of a document.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Encoding {
    /// UTF-8, read by Xerces: a malformed sequence is an error
    Utf8,
    /// UTF-8, read by the Java runtime: a malformed sequence is U+FFFD
    Utf8Lossy,
    /// UTF-16, read by the Java runtime: a malformed sequence is U+FFFD
    Utf16Lossy { big_endian: bool },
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
    /// US-ASCII, read by Xerces: a byte above 0x7F is an error
    Ascii,
    /// US-ASCII, read by the Java runtime: a byte above 0x7F is U+FFFD
    AsciiLossy,
}

impl Encoding {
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
                .map(Encoding::SingleByte)
                .or_else(|| multibyte::find(name).map(Encoding::MultiByte))
                .or_else(|| iscii91::DATA.has_name(name).then_some(Encoding::Iscii91))
                .or_else(|| {
                    iso2022cn::DATA
                        .has_name(name)
                        .then_some(Encoding::Iso2022Cn)
                }),
        }
    }

    /// The reader that the entity manager of Xerces makes for an encoding
    /// that it detects and leaves to the Java runtime.
    pub fn buffered_reader(self) -> CharReader {
        match self.reader("") {
            CharReader::Java(decoder) => CharReader::BufferedJava(BufferedReader::new(decoder)),
            reader => reader,
        }
    }

    /// The reader that Xerces makes for the encoding. `name` is the name in
    /// the encoding declaration, which decides whether the decoder of the
    /// Java runtime for UTF-16 looks for a byte order mark.
    pub fn reader(self, name: &str) -> CharReader {
        let java = |decoder: Box<dyn Decoder>| CharReader::Java(StreamDecoder::new(decoder));
        match self {
            Encoding::Utf8 => CharReader::utf8(),
            Encoding::Ascii => CharReader::ascii(),
            Encoding::Utf8Lossy => java(Box::new(Utf8Decoder)),
            Encoding::AsciiLossy => java(Box::new(AsciiDecoder)),
            Encoding::Utf16Lossy { big_endian } => {
                let marked = !name.to_ascii_uppercase().ends_with('E');
                java(Box::new(Utf16Decoder {
                    big_endian,
                    marked,
                    started: false,
                }))
            }
            Encoding::Utf32Lossy { big_endian, marked } => java(Box::new(Utf32Decoder {
                big_endian,
                marked,
                started: false,
            })),
            Encoding::Cesu8 => java(Box::new(Cesu8Decoder)),
            Encoding::Latin1 => java(Box::new(Latin1Decoder)),
            Encoding::SingleByte(charset) => java(Box::new(SingleByteDecoder::new(charset))),
            Encoding::Iso2022Cn => java(Box::new(iso2022cn::Iso2022CnDecoder::new())),
            Encoding::Iscii91 => java(Box::new(iscii91::Iscii91Decoder::new())),
            Encoding::MultiByte(place) => java(Box::new(multibyte::Charset::at(place).decoder())),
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

fn is_continuation(byte: u8) -> bool {
    byte & 0xC0 == 0x80
}

/// The decoder of the Java runtime for UTF-8 (`sun.nio.cs.UTF_8`). The
/// length of a malformed sequence is what its `malformedN` computes.
struct Utf8Decoder;

impl Decoder for Utf8Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&b0) = input.first() else {
            return Step::Underflow;
        };
        let (b0, rest) = (u32::from(b0), &input[1..]);
        let malformed_2 = |b1: u8| (b0 == 0xE0 && b1 & 0xE0 == 0x80) || !is_continuation(b1);
        let malformed_4_2 = |b1: u8| {
            (b0 == 0xF0 && !(0x90..=0xBF).contains(&b1))
                || (b0 == 0xF4 && b1 & 0xF0 != 0x80)
                || !is_continuation(b1)
        };
        match b0 {
            0..0x80 => Step::unit(1, b0 as u16),
            0xC2..0xE0 => match rest {
                [] => Step::Underflow,
                [b1, ..] if !is_continuation(*b1) => Step::Replace(1),
                [b1, ..] => Step::code_point(2, ((b0 & 0x1F) << 6) | (u32::from(*b1) & 0x3F)),
            },
            0xE0..0xF0 => match rest {
                [b1, ..] if rest.len() < 2 && malformed_2(*b1) => Step::Replace(1),
                [] | [_] => Step::Underflow,
                [b1, _, ..] if malformed_2(*b1) => Step::Replace(1),
                [_, b2, ..] if !is_continuation(*b2) => Step::Replace(2),
                [b1, b2, ..] => {
                    let code = ((b0 & 0x0F) << 12)
                        | ((u32::from(*b1) & 0x3F) << 6)
                        | (u32::from(*b2) & 0x3F);
                    // the encoding of a surrogate is malformed as a whole
                    Step::code_point(3, code)
                }
            },
            0xF0..0xF8 => match rest {
                [b1, ..] if rest.len() < 3 && malformed_4_2(*b1) => Step::Replace(1),
                [_, b2] if !is_continuation(*b2) => Step::Replace(2),
                [] | [_] | [_, _] => Step::Underflow,
                [b1, ..] if b0 > 0xF4 || malformed_4_2(*b1) => Step::Replace(1),
                [_, b2, ..] if !is_continuation(*b2) => Step::Replace(2),
                [_, _, b3, ..] if !is_continuation(*b3) => Step::Replace(3),
                [b1, b2, b3, ..] => {
                    let code = ((b0 & 0x07) << 18)
                        | ((u32::from(*b1) & 0x3F) << 12)
                        | ((u32::from(*b2) & 0x3F) << 6)
                        | (u32::from(*b3) & 0x3F);
                    Step::code_point(4, code)
                }
            },
            _ => Step::Replace(1),
        }
    }
}

/// The decoder of the Java runtime for CESU-8: sequences of up to three
/// bytes, each a UTF-16 code unit.
struct Cesu8Decoder;

impl Decoder for Cesu8Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&b0) = input.first() else {
            return Step::Underflow;
        };
        let (b0, rest) = (u16::from(b0), &input[1..]);
        let malformed_2 = |b1: u8| (b0 == 0xE0 && b1 & 0xE0 == 0x80) || !is_continuation(b1);
        match b0 {
            0..0x80 => Step::unit(1, b0),
            0xC2..0xE0 => match rest {
                [] => Step::Underflow,
                [b1, ..] if !is_continuation(*b1) => Step::Replace(1),
                [b1, ..] => Step::unit(2, ((b0 & 0x1F) << 6) | (u16::from(*b1) & 0x3F)),
            },
            0xE0..0xF0 => match rest {
                [b1, ..] if rest.len() < 2 && malformed_2(*b1) => Step::Replace(1),
                [] | [_] => Step::Underflow,
                [b1, _, ..] if malformed_2(*b1) => Step::Replace(1),
                [_, b2, ..] if !is_continuation(*b2) => Step::Replace(2),
                [b1, b2, ..] => Step::unit(
                    3,
                    ((b0 & 0x0F) << 12) | ((u16::from(*b1) & 0x3F) << 6) | (u16::from(*b2) & 0x3F),
                ),
            },
            _ => Step::Replace(1),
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

    fn reset(&mut self) {
        self.started = false;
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

    fn reset(&mut self) {
        self.started = false;
    }
}
