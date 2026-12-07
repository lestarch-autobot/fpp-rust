//! x-JISAutoDetect of the Java runtime: a decoder that reads the first bytes
//! of a document to tell which Japanese character set it is in, and from
//! then on decodes as that one.
//!
//! Written from what a running Java runtime answers (docs/PROVENANCE.md):
//! `scripts/jdk-probe/reader-cases.py jisautodetect` has the cases, and
//! `scripts/check-jdk-probes.sh` compares this module with the runtime on
//! them. What was observed:
//!
//! - Bytes below 0x80 other than the escape character are characters as
//!   they are, and decide nothing.
//! - At the first other byte the decoder decides, from that byte and all
//!   that follow it in the bytes at hand (the bytes that the reader has
//!   read from the stream and not decoded: the choice depends on how the
//!   stream hands out its bytes). It never decides again.
//! - At an escape character it is ISO-2022-JP if the bytes at hand have no
//!   error in ISO-2022-JP; a sequence that is cut off is not an error.
//! - Else it is Shift_JIS or EUC-JP:
//!   - the one in which the bytes have no error, Shift_JIS if both have one;
//!   - else the one that leaves fewer bytes of a character that is cut off
//!     at the end;
//!   - else EUC-JP if the bytes, read as EUC-JP, have two hiragana (the
//!     voicing and iteration marks included) or two half-width katakana,
//!     and Shift_JIS if not.
//! - A single byte that starts a character in both is left for the next
//!   bytes to decide.

use super::jvm_reader::{Decoder, Step};
use super::multibyte;
use std::rc::Rc;

/// The name of the character set in the Java runtime.
pub(super) const NAME: &str = "x-JISAutoDetect";

const ESCAPE: u8 = 0x1B;

/// The decoder: the one that it decided on, once it has.
pub(super) struct JisAutoDetectDecoder {
    decided: Option<Box<dyn Decoder>>,
}

/// The character sets that the decoder chooses among, by their names in
/// the tables of `multibyte`.
#[derive(Clone, Copy)]
enum Candidate {
    ShiftJis,
    EucJp,
    Iso2022Jp,
}

/// A decoder of a candidate. The tables of the three are read once.
fn decoder(candidate: Candidate) -> Box<dyn Decoder> {
    thread_local! {
        static CANDIDATES: [Rc<multibyte::Charset>; 3] = ["SHIFT_JIS", "EUC-JP", "ISO-2022-JP"].map(|name| {
            let place = multibyte::find(name).expect("a character set of the Java runtime");
            multibyte::Charset::read(place).into()
        });
    }
    CANDIDATES.with(|candidates| Box::new(candidates[candidate as usize].clone().decoder()))
}

/// Decode `input` as `candidate`, as far as its characters are complete. Return
/// the number of bytes that are left, `None` if a character is replaced.
fn left_over(candidate: Candidate, mut input: &[u8]) -> Option<usize> {
    let mut decoder = decoder(candidate);
    loop {
        let consumed = match decoder.step(input) {
            Step::Underflow => return Some(input.len()),
            Step::Replace(_) | Step::ReplaceWide(_) => return None,
            Step::Skip(consumed) => consumed,
            Step::Output {
                consumed, units, ..
            } => {
                if units[0] == 0xFFFD {
                    return None;
                }
                consumed
            }
        };
        input = &input[consumed..];
    }
}

/// Whether `input`, which has no error in EUC-JP, has two hiragana or two
/// half-width katakana in it.
fn has_kana_of_euc_jp(input: &[u8]) -> bool {
    let (mut hiragana, mut katakana) = (0, 0);
    let mut bytes = input.iter().copied();
    while let Some(first) = bytes.next() {
        match first {
            0x00..0x80 => {}
            // a character of JIS X 0212, in three bytes
            0x8F => {
                bytes.nth(1);
            }
            _ => match (first, bytes.next()) {
                (0xA4, Some(_)) | (0xA1, Some(0xAB | 0xAC | 0xB5 | 0xB6)) => hiragana += 1,
                (0x8E, Some(0xA5..=0xDF)) => katakana += 1,
                _ => {}
            },
        }
    }
    hiragana >= 2 || katakana >= 2
}

/// The character set of `input`, which starts with a byte above
/// 0x7F or follows an escape character that does not start ISO-2022-JP:
/// Shift_JIS or EUC-JP. `None` if more bytes are needed.
fn shift_jis_or_euc_jp(input: &[u8]) -> Option<Candidate> {
    use Candidate::{EucJp, ShiftJis};
    let Some(of_euc_jp) = left_over(EucJp, input) else {
        return Some(ShiftJis);
    };
    let Some(of_shift_jis) = left_over(ShiftJis, input) else {
        return Some(EucJp);
    };
    if input.len() == 1 && of_shift_jis == 1 && of_euc_jp == 1 {
        return None;
    }
    Some(if of_euc_jp < of_shift_jis {
        EucJp
    } else if of_shift_jis < of_euc_jp {
        ShiftJis
    } else if has_kana_of_euc_jp(input) {
        EucJp
    } else {
        ShiftJis
    })
}

impl JisAutoDetectDecoder {
    pub(super) fn new() -> JisAutoDetectDecoder {
        JisAutoDetectDecoder { decided: None }
    }
}

impl Decoder for JisAutoDetectDecoder {
    fn step(&mut self, input: &[u8]) -> Step {
        use Candidate::Iso2022Jp;
        if self.decided.is_none() {
            let candidate = match input.first() {
                None => return Step::Underflow,
                Some(&ESCAPE) if left_over(Iso2022Jp, input).is_some() => Iso2022Jp,
                Some(&byte) if byte < 0x80 && byte != ESCAPE => {
                    return Step::unit(1, u16::from(byte));
                }
                Some(_) => match shift_jis_or_euc_jp(input) {
                    None => return Step::Underflow,
                    Some(candidate) => candidate,
                },
            };
            self.decided = Some(decoder(candidate));
        }
        match &mut self.decided {
            Some(decoder) => decoder.step(input),
            None => unreachable!("the decoder has decided"),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::xml::jvm_reader::decode_all;

    fn decode(input: &[u8]) -> Vec<u16> {
        decode_all(&mut JisAutoDetectDecoder::new(), input)
    }

    #[test]
    fn bytes_that_are_an_error_in_one_character_set_are_in_the_other() {
        // U+3042 in Shift_JIS, no character of EUC-JP
        assert_eq!(decode(b"A\x82\xA0"), [0x41, 0x3042]);
        // U+65E5 in EUC-JP, an unknown character of Shift_JIS
        assert_eq!(decode(b"\xC6\xFC\xCB\xDC"), [0x65E5, 0x672C]);
        // an error in both
        assert_eq!(decode(b"\x80"), [0xFFFD]);
    }

    #[test]
    fn two_hiragana_or_two_half_width_katakana_make_it_euc_jp() {
        assert_eq!(decode(b"\xA4\xA2"), [0xFF64, 0xFF62]);
        assert_eq!(decode(b"\xA4\xA2\xA4\xA4"), [0x3042, 0x3044]);
        assert_eq!(
            decode(b"\xA4\xA2\xB1\xB1\xA1\xAB"),
            [0x3042, 0x81FC, 0x309B]
        );
        assert_eq!(
            decode(b"\xA5\xA2\xA5\xA4"),
            [0xFF65, 0xFF62, 0xFF65, 0xFF64]
        );
        assert_eq!(decode(b"\x8E\xB1A\x8E\xB1"), [0xFF71, 0x41, 0xFF71]);
        assert_eq!(decode(b"\xA4\xA2\x8E\xB1"), [0xFF64, 0xFF62, 0x7AFA]);
    }

    #[test]
    fn the_character_set_that_leaves_fewer_bytes_is_taken() {
        // Shift_JIS leaves 0xE0, EUC-JP nothing
        assert_eq!(decode(b"\xA4\xE0"), [0x3080]);
        // EUC-JP leaves 0x8F 0xA1, Shift_JIS nothing, whatever the hiragana
        assert_eq!(
            decode(b"\xA4\xB9\xA4\xA2\x8F\xA1"),
            [0xFF64, 0xFF79, 0xFF64, 0xFF62, 0x5347]
        );
    }

    #[test]
    fn an_escape_sequence_makes_it_iso_2022_jp_if_all_is() {
        assert_eq!(decode(b"A\x1B$B$\"\x1B(BA"), [0x41, 0x3042, 0x41]);
        // not a sequence of ISO-2022-JP
        assert_eq!(decode(b"\x1BAAA"), [0x1B, 0x41, 0x41, 0x41]);
        // a byte above 0x7F after the sequence
        assert_eq!(
            decode(b"\x1B$B\xA4\xA2"),
            [0x1B, 0x24, 0x42, 0xFF64, 0xFF62]
        );
        // cut off: ISO-2022-JP, in which the two bytes are one error
        assert_eq!(decode(b"\x1B\xB1"), [0xFFFD]);
    }

    #[test]
    fn it_decides_once_from_the_bytes_at_hand() {
        let mut decoder = JisAutoDetectDecoder::new();
        // one hiragana: Shift_JIS, also for the bytes that come later
        assert_eq!(decode_all(&mut decoder, b"\xA4\xA2"), [0xFF64, 0xFF62]);
        assert_eq!(
            decode_all(&mut decoder, b"\xA4\xA2\xA4\xA2"),
            [0xFF64, 0xFF62, 0xFF64, 0xFF62]
        );
        // a byte that starts a character in both decides nothing
        let mut decoder = JisAutoDetectDecoder::new();
        assert!(matches!(decoder.step(b"\xE0"), Step::Underflow));
        assert_eq!(decode_all(&mut decoder, b"\xE0\xFE"), [0x73F1]);
    }
}
