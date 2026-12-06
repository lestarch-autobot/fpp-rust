//! ISO-2022-CN as the Java runtime decodes it (also under the names
//! x-ISO-2022-CN-GB and x-ISO-2022-CN-CNS).
//!
//! Written from RFC 1922, which defines the escape sequences and the shifts,
//! and from what the runtime is seen to do with input that the RFC leaves
//! open (`scripts/jdk-probe/DecodeProbe.java`; `scripts/check-jdk-probes.sh`
//! compares this decoder with the runtime on every pair of bytes of every
//! character set, and on random input):
//!
//! - GB 2312 is what a shift selects until an escape sequence names CNS
//!   11643 plane 1, and again after any other escape sequence, well-formed
//!   or not; the end of a line resets nothing;
//! - outside a shift every byte, also one above 0x7F, is the character of
//!   its number;
//! - inside a shift two bytes are a character or, whatever they are, U+FFFD;
//!   the high bit of a byte is not looked at, and a character outside the
//!   Basic Multilingual Plane is U+FFFD;
//! - the single shifts need no designation: `ESC N` and `ESC O` take the two
//!   bytes after them from the planes 2 and 3 of CNS 11643;
//! - an escape sequence that the runtime does not know is U+FFFD, as long as
//!   the part of it that names something.
//!
//! The characters are those of the tables of `multibyte` for GB2312 and
//! x-EUC-TW, the EUC forms of the same character sets.

use super::jvm_reader::{Decoder, Step};
use super::multibyte;

/// The names of the character set in upper case: those of the encoding map
/// of Xerces, then the names and aliases of the Java runtime.
pub(super) const NAMES: &[&str] = &[
    "CSISO2022CN",
    "ISO-2022-CN",
    "ISO-2022-CN-CNS",
    "ISO-2022-CN-GB",
    "ISO2022CN",
    "ISO2022CN_CNS",
    "ISO2022CN_GB",
    "X-ISO-2022-CN-CNS",
    "X-ISO-2022-CN-GB",
];

const ESCAPE: u8 = 0x1B;
const SHIFT_OUT: u8 = 0x0E;
const SHIFT_IN: u8 = 0x0F;

/// The decoder of the Java runtime for ISO-2022-CN.
pub(super) struct Iso2022CnDecoder {
    /// GB 2312 in its EUC form
    gb2312: Box<dyn Decoder>,
    /// CNS 11643 in its EUC form
    cns11643: Box<dyn Decoder>,
    /// Whether a shift is in effect: two bytes are a character
    shifted: bool,
    /// Whether the shift selects plane 1 of CNS 11643 rather than GB 2312
    cns: bool,
}

impl Iso2022CnDecoder {
    /// A decoder at the start of its input.
    pub(super) fn new() -> Iso2022CnDecoder {
        let table = |name| {
            let place = multibyte::find(name).expect("a character set of the generated tables");
            Box::new(multibyte::Charset::at(place).decoder()) as Box<dyn Decoder>
        };
        Iso2022CnDecoder {
            gb2312: table("GB2312"),
            cns11643: table("X-EUC-TW"),
            shifted: false,
            cns: false,
        }
    }

    /// The character of two bytes of a character set, behind `prefix` in its
    /// EUC form; `consumed` bytes stand for it.
    fn character(table: &mut dyn Decoder, prefix: &[u8], pair: [u8; 2], consumed: usize) -> Step {
        let mut bytes = prefix.to_vec();
        bytes.extend(pair.map(|byte| byte | 0x80));
        match table.step(&bytes) {
            Step::Output {
                units, count: 1, ..
            } => Step::unit(consumed, units[0]),
            _ => Step::Replace(consumed),
        }
    }

    /// The step at an escape character. Whatever follows it, other than the
    /// designation of CNS 11643 plane 1, leaves GB 2312 as what a shift
    /// selects.
    fn escape(&mut self, input: &[u8]) -> Step {
        let step = self.sequence(input);
        if !matches!(step, Step::Underflow) {
            self.cns = matches!(input, [_, b'$', b')', b'G', ..]);
        }
        step
    }

    /// The step that an escape sequence is, apart from what it designates.
    fn sequence(&mut self, input: &[u8]) -> Step {
        match *input {
            [_] | [_, b'$' | b'N' | b'O'] | [_, b'N' | b'O', _] => Step::Underflow,
            [_, b'N', first, second, ..] => {
                Self::character(&mut *self.cns11643, &[0x8E, 0xA2], [first, second], 4)
            }
            [_, b'O', first, second, ..] => {
                Self::character(&mut *self.cns11643, &[0x8E, 0xA3], [first, second], 4)
            }
            [_, b'$', b'A', ..] => Step::Skip(3),
            [_, b'$', b')' | b'*' | b'+'] => Step::Underflow,
            [_, b'$', b')', b'A' | b'G', ..]
            | [_, b'$', b'*', b'H', ..]
            | [_, b'$', b'+', b'I', ..] => Step::Skip(4),
            [_, b'$', b')' | b'*' | b'+', ..] => Step::Replace(4),
            [_, b'$', ..] => Step::Replace(3),
            _ => Step::Replace(2),
        }
    }
}

impl Decoder for Iso2022CnDecoder {
    fn step(&mut self, input: &[u8]) -> Step {
        match *input {
            [] => Step::Underflow,
            [ESCAPE, ..] => self.escape(input),
            [shift @ (SHIFT_OUT | SHIFT_IN), ..] => {
                self.shifted = shift == SHIFT_OUT;
                Step::Skip(1)
            }
            [byte, ..] if !self.shifted => Step::unit(1, u16::from(byte)),
            [_] => Step::Underflow,
            [first, second, ..] if self.cns => {
                Self::character(&mut *self.cns11643, &[], [first, second], 2)
            }
            [first, second, ..] => Self::character(&mut *self.gb2312, &[], [first, second], 2),
        }
    }
}
