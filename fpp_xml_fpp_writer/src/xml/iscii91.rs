//! x-ISCII91 as the Java runtime decodes it: the Devanagari script of the
//! Indian Script Code for Information Interchange (IS 13194:1991).
//!
//! Written from the standard, whose annex gives the Unicode characters of
//! the bytes and the meaning of the nukta and the halant after other bytes,
//! and from what the runtime is seen to do (`scripts/jdk-probe`;
//! `scripts/check-jdk-probes.sh` compares this decoder with the runtime on
//! every byte in every context, on every sequence of four of the bytes
//! that depend on their neighbours, and on random input). What the runtime does and the standard does not say:
//!
//! - a character that a nukta can change is held back until the next byte.
//!   If that is not the nukta, the runtime writes the held character and
//!   holds the new one instead, whatever it is, so that from there on it is
//!   one character behind until a nukta joins a held character or an
//!   attribute code comes; what it holds at the end of the input is lost;
//! - while it is behind, it looks at no context: a halant after a halant is
//!   a halant, and a byte that has no character is U+FFFF;
//! - the attribute code and the extension code make themselves and the byte
//!   after them U+FFFD; while behind, the code writes the held character
//!   instead of its own U+FFFD;
//! - the byte 0x80 is U+007F.

use super::jvm_reader::{Decoder, Step};

/// The names of the character set in upper case: those of the encoding map
/// of Xerces, then the names and aliases of the Java runtime.
pub(super) const NAMES: &[&str] = &[
    "CSISO153GOST1976874",
    "ISCII",
    "ISCII91",
    "ISO-IR-153",
    "ST_SEV_358-88",
    "X-ISCII91",
];

/// No character.
const NONE: u16 = 0xFFFF;
const HALANT: u16 = 0x094D;
const NUKTA: u16 = 0x093C;
const ZERO_WIDTH_NON_JOINER: u16 = 0x200C;
const ZERO_WIDTH_JOINER: u16 = 0x200D;

/// The characters of the bytes 0xA1 to 0xFA (annex of IS 13194; the byte
/// 0xD9, the invisible consonant, is the zero width joiner).
#[rustfmt::skip]
const DEVANAGARI: [u16; 0x5A] = [
    0x0901, 0x0902, 0x0903, 0x0905, 0x0906, 0x0907, 0x0908, 0x0909, 0x090A, 0x090B,
    0x090E, 0x090F, 0x0910, 0x090D, 0x0912, 0x0913, 0x0914, 0x0911, 0x0915, 0x0916,
    0x0917, 0x0918, 0x0919, 0x091A, 0x091B, 0x091C, 0x091D, 0x091E, 0x091F, 0x0920,
    0x0921, 0x0922, 0x0923, 0x0924, 0x0925, 0x0926, 0x0927, 0x0928, 0x0929, 0x092A,
    0x092B, 0x092C, 0x092D, 0x092E, 0x092F, 0x095F, 0x0930, 0x0931, 0x0932, 0x0933,
    0x0934, 0x0935, 0x0936, 0x0937, 0x0938, 0x0939, 0x200D, 0x093E, 0x093F, 0x0940,
    0x0941, 0x0942, 0x0943, 0x0946, 0x0947, 0x0948, 0x0945, 0x094A, 0x094B, 0x094C,
    0x0949, HALANT, NUKTA,  0x0964, NONE,   NONE,   NONE,   NONE,   NONE,   NONE,
    0x0966, 0x0967, 0x0968, 0x0969, 0x096A, 0x096B, 0x096C, 0x096D, 0x096E, 0x096F,
];

/// The character of a byte, `NONE` if it has none.
fn character(byte: u8) -> u16 {
    match byte {
        0x00..=0x7F => u16::from(byte),
        0x80 => 0x7F,
        0xA1..=0xFA => DEVANAGARI[usize::from(byte - 0xA1)],
        _ => NONE,
    }
}

/// What a character becomes when a nukta follows it, for the characters
/// that the runtime holds back.
fn with_nukta(character: u16) -> Option<u16> {
    Some(match character {
        0x0901 => 0x0950, // candrabindu: om
        0x0907 => 0x090C, // i: vocalic l
        0x0908 => 0x0961, // ii: vocalic ll
        0x090B => 0x0960, // vocalic r: vocalic rr
        0x093F => 0x0962, // vowel sign i: vowel sign vocalic l
        0x0940 => 0x0963, // vowel sign ii: vowel sign vocalic ll
        0x0943 => 0x0944, // vowel sign vocalic r: vowel sign vocalic rr
        0x0964 => 0x093D, // danda: avagraha
        _ => return None,
    })
}

/// The decoder of the Java runtime for x-ISCII91.
pub(super) struct Iscii91Decoder {
    /// The character before this one, `NONE` at the start
    last: u16,
    /// Whether `last` is held back: not written yet
    held: bool,
    /// Whether the byte before this one is an attribute or extension code
    attribute: bool,
}

impl Iscii91Decoder {
    /// A decoder at the start of its input.
    pub(super) fn new() -> Iscii91Decoder {
        Iscii91Decoder {
            last: NONE,
            held: false,
            attribute: false,
        }
    }

    /// The step at a byte while a character is held back.
    fn behind(&mut self, byte: u8) -> Step {
        let held = self.last;
        match (byte, with_nukta(held)) {
            (0xE9, Some(joined)) => {
                self.last = NONE;
                self.held = false;
                Step::unit(1, joined)
            }
            (0xEF | 0xF0, _) => {
                self.held = false;
                self.attribute = true;
                Step::unit(1, held)
            }
            _ => {
                self.last = character(byte);
                Step::unit(1, held)
            }
        }
    }
}

impl Decoder for Iscii91Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&byte) = input.first() else {
            return Step::Underflow;
        };
        if self.attribute {
            self.attribute = false;
            self.last = NONE;
            return Step::Replace(1);
        }
        if self.held {
            return self.behind(byte);
        }
        let character = character(byte);
        match byte {
            0xEF | 0xF0 => {
                self.attribute = true;
                Step::Replace(1)
            }
            _ if character == NONE => Step::Replace(1),
            0xE8 if self.last == HALANT => Step::unit(1, ZERO_WIDTH_NON_JOINER),
            0xE9 if self.last == HALANT => {
                self.last = NUKTA;
                Step::unit(1, ZERO_WIDTH_JOINER)
            }
            _ => {
                self.last = character;
                self.held = with_nukta(character).is_some();
                match self.held {
                    true => Step::Skip(1),
                    false => Step::unit(1, character),
                }
            }
        }
    }
}
