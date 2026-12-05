//! The character set x-ISCII91 of the Java runtime: a port of the decoder
//! of `sun.nio.cs.ext.ISCII91`.
//!
//! The decoder holds some characters back until it has seen the next byte
//! (a nukta after one of them makes another character), so the tries of
//! `multibyte.rs` cannot describe it. `iscii91.bin` holds its names, its
//! table (`directMapTable`) and samples (`ported.rs`).

use super::java_io::{Decoder, Step};
use super::ported::Data;

/// The generated names, table and samples.
pub(super) static DATA: Data = Data(include_bytes!("iscii91.bin"));

const NUKTA: u16 = 0x093C;
const HALANT: u16 = 0x094D;
const ZWNJ: u16 = 0x200C;
const ZWJ: u16 = 0x200D;
/// `INVALID_CHAR`: a byte that has no character, and no context
const INVALID: u16 = 0xFFFF;
/// What the bytes ATR and EXT map to: the next byte is replaced
const REPLACED: u16 = 0xFFFD;

/// The fields of the decoder.
#[derive(Clone, Copy)]
struct State {
    /// `contextChar`: the character before, or the one held back
    context: u16,
    /// `needFlushing`: whether the context is held back
    need_flushing: bool,
}

const START: State = State {
    context: INVALID,
    need_flushing: false,
};

/// The decoder of x-ISCII91.
pub(super) struct Iscii91Decoder {
    /// `directMapTable`
    table: Vec<u16>,
    state: State,
    /// The state before the last step
    before: State,
}

impl Iscii91Decoder {
    pub(super) fn new() -> Iscii91Decoder {
        Iscii91Decoder {
            table: DATA.table(),
            state: START,
            before: START,
        }
    }

    /// Write the character held back and hold `current` in its place, if
    /// one is held back (`needFlushing` stays set).
    fn flush(&mut self, current: u16) -> Option<Step> {
        self.state.need_flushing.then(|| {
            let held = self.state.context;
            self.state.context = current;
            Step::unit(1, held)
        })
    }

    /// Write `unit` for the byte that maps to `current`.
    fn write(&mut self, current: u16, unit: u16) -> Step {
        self.state = State {
            context: current,
            need_flushing: false,
        };
        Step::unit(1, unit)
    }
}

impl Decoder for Iscii91Decoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let Some(&byte) = input.first() else {
            return Step::Underflow;
        };
        self.before = self.state;
        // a negative byte has 255 added, not 256: 0x80 reads as 0x7F
        let index = usize::from(byte) - usize::from(byte >= 0x80);
        let current = self.table[index];
        let context = self.state.context;
        if context == REPLACED {
            return self.write(INVALID, REPLACED);
        }
        match current {
            // the characters that a nukta changes: held back
            0x0901 | 0x0907 | 0x0908 | 0x090B | 0x093F | 0x0940 | 0x0943 | 0x0964 => {
                self.flush(current).unwrap_or_else(|| {
                    self.state = State {
                        context: current,
                        need_flushing: true,
                    };
                    Step::Skip(1)
                })
            }
            NUKTA => {
                let composed = match context {
                    0x0901 => 0x0950,
                    0x0907 => 0x090C,
                    0x0908 => 0x0961,
                    0x090B => 0x0960,
                    0x093F => 0x0962,
                    0x0940 => 0x0963,
                    0x0943 => 0x0944,
                    0x0964 => 0x093D,
                    HALANT => match self.flush(current) {
                        Some(step) => return step,
                        None => ZWJ,
                    },
                    _ => match self.flush(current) {
                        Some(step) => return step,
                        None => NUKTA,
                    },
                };
                self.write(current, composed)
            }
            HALANT => self.flush(current).unwrap_or_else(|| {
                let unit = if context == HALANT { ZWNJ } else { HALANT };
                self.write(current, unit)
            }),
            // unmappable; the context stays
            INVALID => self.flush(current).unwrap_or(Step::Replace(1)),
            _ => self
                .flush(current)
                .unwrap_or_else(|| self.write(current, current)),
        }
    }

    fn revert(&mut self) {
        self.state = self.before;
    }

    fn reset(&mut self) {
        self.state = START;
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
            let decoded = java_io::decode_all(&mut Iscii91Decoder::new(), bytes);
            assert_eq!(decoded, expected, "{bytes:02X?}");
        }
    }

    #[test]
    fn names_are_those_of_the_runtime() {
        assert!(DATA.has_name("X-ISCII91") && DATA.has_name("ISCII91"));
        assert!(!DATA.has_name("ISCII-91"));
    }
}
