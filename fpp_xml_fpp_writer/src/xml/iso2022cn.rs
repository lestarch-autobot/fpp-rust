//! The character sets ISO-2022-CN, x-ISO-2022-CN-CNS and x-ISO-2022-CN-GB
//! of the Java runtime: a port of the decoder of
//! `sun.nio.cs.ext.ISO2022_CN`, which the three share.
//!
//! An escape sequence that is malformed still changes the state of the
//! decoder, so the tries of `multibyte.rs` cannot describe it.
//! `iso2022cn.bin` holds its names, the characters of GB 2312 and of the
//! planes 1 to 3 of CNS 11643, and samples (`ported.rs`).

use super::java_io::{Decoder, Step};
use super::ported::Data;

/// The generated names, table and samples.
pub(super) static DATA: Data = Data(include_bytes!("iso2022cn.bin"));

const ESC: u8 = 0x1B;
const SO: u8 = 0x0E;
const SI: u8 = 0x0F;
/// The byte after ESC of a single shift to plane 2 (`ISO_SS2_7`)
const SS2: u8 = 0x4E;
/// The byte after ESC of a single shift to plane 3 (`ISO_SS3_7`)
const SS3: u8 = 0x4F;

/// A table of 94 by 94 characters, by its place among those of the data.
#[derive(Clone, Copy)]
enum Set {
    Gb2312 = 0,
    CnsPlane1 = 1,
    CnsPlane2 = 2,
    CnsPlane3 = 3,
}

/// The decoder of ISO-2022-CN.
pub(super) struct Iso2022CnDecoder {
    table: Vec<u16>,
    /// `shiftOut`: whether a character is two bytes of the designated set
    shift_out: bool,
    /// `currentSODesig`: the set that SO shifts to
    designated: Set,
}

impl Iso2022CnDecoder {
    pub(super) fn new() -> Iso2022CnDecoder {
        Iso2022CnDecoder {
            table: DATA.table(),
            shift_out: false,
            designated: Set::Gb2312,
        }
    }

    /// The character of two bytes in a set, of which the high bits do not
    /// count: `length` bytes are that character, or unmappable.
    fn character(&self, set: Set, first: u8, second: u8, length: usize) -> Step {
        let place = |byte: u8| {
            (0x21..=0x7E)
                .contains(&(byte & 0x7F))
                .then(|| usize::from(byte & 0x7F) - 0x21)
        };
        let unit = match (place(first), place(second)) {
            (Some(row), Some(column)) => self.table[(set as usize * 94 + row) * 94 + column],
            _ => 0xFFFD,
        };
        if unit == 0xFFFD {
            Step::Replace(length)
        } else {
            Step::unit(length, unit)
        }
    }

    /// An escape sequence: `input` starts with ESC.
    fn escape(&mut self, input: &[u8]) -> Step {
        // before the sequence is read, and whatever it turns out to be
        self.designated = Set::Gb2312;
        let Some(&second) = input.get(1) else {
            return Step::Underflow;
        };
        if second >= 0x80 {
            return Step::Replace(2);
        }
        match second {
            b'$' => {
                let Some(&third) = input.get(2) else {
                    return Step::Underflow;
                };
                if third >= 0x80 {
                    return Step::Replace(3);
                }
                // what the fourth byte has to be, and the set it designates
                let fourth: &[(u8, Option<Set>)] = match third {
                    b'A' => return Step::Skip(3),
                    b')' => &[(b'A', Some(Set::Gb2312)), (b'G', Some(Set::CnsPlane1))],
                    b'*' => &[(b'H', None)],
                    b'+' => &[(b'I', None)],
                    _ => return Step::Replace(3),
                };
                let Some(last) = input.get(3) else {
                    return Step::Underflow;
                };
                match fourth.iter().find(|(byte, _)| byte == last) {
                    Some((_, set)) => {
                        if let Some(set) = set {
                            self.designated = *set;
                        }
                        Step::Skip(4)
                    }
                    None => Step::Replace(4),
                }
            }
            SS2 | SS3 => {
                let [_, _, first, second_byte, ..] = *input else {
                    return Step::Underflow;
                };
                let set = if second == SS2 {
                    Set::CnsPlane2
                } else {
                    Set::CnsPlane3
                };
                self.character(set, first, second_byte, 4)
            }
            _ => Step::Replace(2),
        }
    }
}

impl Decoder for Iso2022CnDecoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&first) = input.first() else {
            return Step::Underflow;
        };
        match first {
            ESC => self.escape(input),
            SO | SI => {
                self.shift_out = first == SO;
                Step::Skip(1)
            }
            _ if !self.shift_out => Step::unit(1, u16::from(first)),
            _ => match input.get(1) {
                Some(&second) => self.character(self.designated, first, second, 2),
                None => Step::Underflow,
            },
        }
    }

    fn reset(&mut self) {
        self.shift_out = false;
        self.designated = Set::Gb2312;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::xml::java_io;

    /// The samples decode as an `InputStreamReader` of the Java runtime
    /// reads them.
    #[test]
    fn samples_decode_as_in_the_java_runtime() {
        let samples = DATA.samples();
        assert!(samples.len() >= 1000);
        for (bytes, expected) in samples {
            let decoded = java_io::decode_all(&mut Iso2022CnDecoder::new(), bytes);
            assert_eq!(decoded, expected, "{bytes:02X?}");
        }
    }

    #[test]
    fn names_are_those_of_xerces_and_the_runtime() {
        for name in [
            "ISO-2022-CN",
            "X-ISO-2022-CN-CNS",
            "X-ISO-2022-CN-GB",
            "ISO2022CN",
        ] {
            assert!(DATA.has_name(name), "{name}");
        }
    }
}
