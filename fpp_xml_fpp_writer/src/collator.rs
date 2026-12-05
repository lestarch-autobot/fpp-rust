//! `java.text.Collator.getInstance()` of the Java runtime for the root
//! locale and for English: a port of `RuleBasedCollator.compare`.
//!
//! The Java runtime orders the listing of a directory that is read as a
//! file with it. `collation.bin` holds the collation elements of the
//! characters that the rules of the collator name and samples for the
//! tests, generated from the runtime of the reference by
//! `tools/Collation.java` (`scripts/check-charsets.sh`), which describes
//! the format.

use std::cmp::Ordering;
use std::collections::HashMap;

/// The generated elements and samples.
static DATA: &[u8] = include_bytes!("collation.bin");

/// The first element of a code point that the rules do not name.
const UNMAPPED: u32 = 0x7FFF_0000;

/// A reader of the little-endian integers of the data.
struct Cursor {
    at: usize,
}

impl Cursor {
    fn u8(&mut self) -> u8 {
        self.at += 1;
        DATA[self.at - 1]
    }

    fn u16(&mut self) -> u16 {
        u16::from(self.u8()) | u16::from(self.u8()) << 8
    }

    fn u32(&mut self) -> u32 {
        u32::from(self.u16()) | u32::from(self.u16()) << 16
    }

    fn elements(&mut self) -> Vec<u32> {
        (0..self.u8()).map(|_| self.u32()).collect()
    }
}

/// The collator.
pub struct Collator {
    /// The elements of the characters that the rules name
    named: HashMap<u16, Vec<u32>>,
    /// The elements of two characters that are one in the rules
    contractions: HashMap<[u16; 2], Vec<u32>>,
    /// Where the samples start in the data
    #[cfg_attr(not(test), allow(dead_code))]
    samples: usize,
}

impl Default for Collator {
    fn default() -> Collator {
        Collator::new()
    }
}

impl Collator {
    /// The collator of the root locale.
    pub fn new() -> Collator {
        let mut cursor = Cursor { at: 0 };
        let named = (0..cursor.u32())
            .map(|_| (cursor.u16(), cursor.elements()))
            .collect();
        let contractions = (0..cursor.u16())
            .map(|_| ([cursor.u16(), cursor.u16()], cursor.elements()))
            .collect();
        Collator {
            named,
            contractions,
            samples: cursor.at,
        }
    }

    /// The collation elements of a text (`CollationElementIterator`).
    fn elements(&self, text: &str) -> Vec<u32> {
        let mut elements = Vec::new();
        let mut points = text.chars().map(u32::from).peekable();
        while let Some(point) = points.next() {
            let pair = points.peek().and_then(|&next| {
                let pair = [u16::try_from(point).ok()?, u16::try_from(next).ok()?];
                self.contractions.get(&pair)
            });
            if let Some(together) = pair {
                points.next();
                elements.extend(together);
                continue;
            }
            // the runtime looks a code point of the planes 4, 8, 12 and 16
            // up by its low 16 bits
            let named = (point >> 16).is_multiple_of(4);
            match self.named.get(&(point as u16)).filter(|_| named) {
                Some(named) => elements.extend(named),
                None if point < 0x10000 => elements.extend([UNMAPPED, point << 16]),
                None => {
                    let point = point - 0x10000;
                    let (high, low) = (0xD800 + (point >> 10), 0xDC00 + (point & 0x3FF));
                    elements.extend([UNMAPPED, high << 16, low << 16]);
                }
            }
        }
        elements
    }

    /// `compare(source, target)` at the strength `TERTIARY`, without
    /// decomposition and without French secondary ordering.
    pub fn compare(&self, source: &str, target: &str) -> Ordering {
        if source == target {
            return Ordering::Equal;
        }
        let (source, target) = (self.elements(source), self.elements(target));
        let (mut source, mut target) =
            (source.into_iter().peekable(), target.into_iter().peekable());
        let mut result = Ordering::Equal;
        let (mut check_sec_ter, mut check_tertiary) = (true, true);
        // an element is taken from a side unless the other is to be kept
        while let (Some(&s), Some(&t)) = (source.peek(), target.peek()) {
            let (s_primary, t_primary) = (primary(s), primary(t));
            if s == t {
                source.next();
                target.next();
            } else if s_primary != t_primary {
                if s == 0 {
                    // completely ignorable
                    source.next();
                } else if t == 0 {
                    target.next();
                } else if s_primary == 0 {
                    // ignorable at the primary strength: a secondary
                    // difference
                    if check_sec_ter {
                        result = Ordering::Greater;
                        check_sec_ter = false;
                    }
                    source.next();
                } else if t_primary == 0 {
                    if check_sec_ter {
                        result = Ordering::Less;
                        check_sec_ter = false;
                    }
                    target.next();
                } else {
                    return s_primary.cmp(&t_primary);
                }
            } else {
                if check_sec_ter {
                    if secondary(s) != secondary(t) {
                        result = secondary(s).cmp(&secondary(t));
                        check_sec_ter = false;
                    } else if check_tertiary && tertiary(s) != tertiary(t) {
                        result = tertiary(s).cmp(&tertiary(t));
                        check_tertiary = false;
                    }
                }
                source.next();
                target.next();
            }
        }
        // what is left of the longer one
        let (rest, longer) = if source.peek().is_some() {
            (source, Ordering::Greater)
        } else {
            (target, Ordering::Less)
        };
        for element in rest {
            if primary(element) != 0 {
                return longer;
            }
            if secondary(element) != 0 && check_sec_ter {
                result = longer;
                check_sec_ter = false;
            }
        }
        result
    }
}

/// `CollationElementIterator.primaryOrder`
fn primary(element: u32) -> u32 {
    element >> 16
}

/// `CollationElementIterator.secondaryOrder`
fn secondary(element: u32) -> u32 {
    element >> 8 & 0xFF
}

/// `CollationElementIterator.tertiaryOrder`
fn tertiary(element: u32) -> u32 {
    element & 0xFF
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The samples compare as in the Java runtime. Those with a surrogate
    /// that is not in a pair are not strings here.
    #[test]
    fn samples_compare_as_in_the_java_runtime() {
        let collator = Collator::new();
        let mut cursor = Cursor {
            at: collator.samples,
        };
        let count = cursor.u16();
        let text = |cursor: &mut Cursor| {
            let units: Vec<u16> = (0..cursor.u16()).map(|_| cursor.u16()).collect();
            String::from_utf16(&units).ok()
        };
        let mut compared = 0;
        for _ in 0..count {
            let (first, second) = (text(&mut cursor), text(&mut cursor));
            let expected =
                [Ordering::Less, Ordering::Equal, Ordering::Greater][usize::from(cursor.u8())];
            if let (Some(first), Some(second)) = (first, second) {
                assert_eq!(
                    collator.compare(&first, &second),
                    expected,
                    "{first:?} {second:?}"
                );
                compared += 1;
            }
        }
        assert_eq!(cursor.at, DATA.len());
        assert!(compared > 2000, "{compared}");
    }
}
