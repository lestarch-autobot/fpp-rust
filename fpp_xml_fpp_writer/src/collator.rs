//! The order of `java.text.Collator.getInstance()` of the Java runtime for
//! the root locale and for English, which orders the listing of a directory
//! that is read as a file.
//!
//! Written from the documentation of `java.text.Collator`,
//! `CollationElementIterator` and `CollationKey`, and from what the runtime
//! is seen to do (`tools/Collation.java`, `scripts/jdk-probe`):
//!
//! - a string is a sequence of collation elements, each a primary, a
//!   secondary and a tertiary order (16, 8 and 8 bits); an element whose
//!   primary order is 0 has none: an accent, a hyphen, a control character;
//! - the first difference of primary orders decides, else the first of
//!   secondary orders, else the first of tertiary orders;
//! - elements that have a primary order are compared in turn; an element
//!   without one is compared with an element of the other string only if
//!   that has none either, else with nothing. So a control character in
//!   front of an accent orders a string before the string without it, which
//!   is not how the collation keys of the runtime order them.
//!
//! `collation.bin` holds what the runtime answers through that public API:
//! the collation elements of the characters and pairs of characters that
//! have their own, and samples for the tests. `tools/Collation.java`
//! (`scripts/check-charsets.sh`) generates it, describes its format.

use std::cmp::Ordering;
use std::collections::HashMap;

/// The generated collation elements and samples.
static DATA: &[u8] = include_bytes!("collation.bin");

/// The first element of a character that has no elements of its own; its
/// UTF-16 code units follow as primary orders.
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
        u16::from_le_bytes([self.u8(), self.u8()])
    }

    fn u32(&mut self) -> u32 {
        u32::from(self.u16()) | u32::from(self.u16()) << 16
    }

    fn elements(&mut self) -> Vec<u32> {
        (0..self.u8()).map(|_| self.u32()).collect()
    }
}

/// The collator of the root locale of the Java runtime.
pub struct Collator {
    /// The elements of the characters that have their own
    characters: HashMap<u16, Vec<u32>>,
    /// The elements of the pairs of characters that have their own
    pairs: HashMap<[u16; 2], Vec<u32>>,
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
    /// The collator, read from the generated data.
    pub fn new() -> Collator {
        let mut cursor = Cursor { at: 0 };
        let characters = (0..cursor.u32())
            .map(|_| (cursor.u16(), cursor.elements()))
            .collect();
        let pairs = (0..cursor.u16())
            .map(|_| ([cursor.u16(), cursor.u16()], cursor.elements()))
            .collect();
        Collator {
            characters,
            pairs,
            samples: cursor.at,
        }
    }

    /// The elements of a character. One of the planes 4, 8, 12 and 16 has
    /// those of the character of its low 16 bits, if that has its own.
    fn character(&self, character: char) -> Option<&Vec<u32>> {
        let code = u32::from(character);
        let low = (code & 0xFFFF) as u16;
        ((code >> 16) % 4 == 0)
            .then(|| self.characters.get(&low))
            .flatten()
    }

    /// The collation elements of a string.
    fn elements(&self, text: &str) -> Vec<Element> {
        let mut elements = Vec::new();
        let mut characters = text.chars().peekable();
        while let Some(character) = characters.next() {
            let pair = characters
                .peek()
                .and_then(|&next| Some([u16::try_from(character).ok()?, u16::try_from(next).ok()?]))
                .and_then(|pair| self.pairs.get(&pair));
            if let Some(own) = pair {
                characters.next();
                elements.extend(own.iter().copied().map(Element::new));
            } else if let Some(own) = self.character(character) {
                elements.extend(own.iter().copied().map(Element::new));
            } else {
                elements.push(Element::new(UNMAPPED));
                let mut units = [0; 2];
                let units = character.encode_utf16(&mut units).iter();
                elements.extend(units.map(|&unit| Element::new(u32::from(unit) << 16)));
            }
        }
        elements
    }

    /// How the collator orders `source` and `target`: by the first
    /// difference of primary orders, else by the first of secondary orders,
    /// else by the first of tertiary orders.
    pub fn compare(&self, source: &str, target: &str) -> Ordering {
        let (source, target) = (self.elements(source), self.elements(target));
        let (mut source, mut target) = (source.iter().peekable(), target.iter().peekable());
        // the first difference of secondary orders and of tertiary orders
        let mut lower = [Ordering::Equal; 2];
        let mut note = |first: [u8; 2], second: [u8; 2]| {
            for level in 0..2 {
                lower[level] = lower[level].then(first[level].cmp(&second[level]));
            }
        };
        loop {
            // an element without a primary order faces an element of the
            // other string only if that has none either; else it is by
            // itself, as it is at the end of the other string
            let alone = |element: Option<&&Element>, other: Option<&&Element>| {
                element.is_some_and(|element| element.primary == 0)
                    && other.is_none_or(|other| other.primary != 0)
            };
            let (first, second) = (source.peek(), target.peek());
            if alone(first, second) {
                note(source.next().expect("an element").lower, [0; 2]);
            } else if alone(second, first) {
                note([0; 2], target.next().expect("an element").lower);
            } else {
                match (source.next(), target.next()) {
                    (None, None) => break,
                    (Some(_), None) => return Ordering::Greater,
                    (None, Some(_)) => return Ordering::Less,
                    (Some(first), Some(second)) if first.primary != second.primary => {
                        return first.primary.cmp(&second.primary);
                    }
                    (Some(first), Some(second)) => note(first.lower, second.lower),
                }
            }
        }
        lower[0].then(lower[1])
    }
}

/// A collation element.
struct Element {
    /// The primary order; 0 if the element has none
    primary: u16,
    /// The secondary and the tertiary order
    lower: [u8; 2],
}

impl Element {
    /// The element that the runtime gives as one integer.
    fn new(element: u32) -> Element {
        Element {
            primary: (element >> 16) as u16,
            lower: [(element >> 8) as u8, element as u8],
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The samples compare as in the Java runtime. A sample with a
    /// surrogate that is not in a pair is not a string here.
    #[test]
    fn samples_compare_as_in_the_java_runtime() {
        let collator = Collator::new();
        let mut cursor = Cursor {
            at: collator.samples,
        };
        let text = |cursor: &mut Cursor| {
            let units: Vec<u16> = (0..cursor.u16()).map(|_| cursor.u16()).collect();
            String::from_utf16(&units).ok()
        };
        let mut compared = 0;
        for _ in 0..cursor.u16() {
            let (first, second) = (text(&mut cursor), text(&mut cursor));
            let expected = [Ordering::Less, Ordering::Equal, Ordering::Greater];
            let expected = expected[usize::from(cursor.u8())];
            if let (Some(first), Some(second)) = (first, second) {
                let ordering = collator.compare(&first, &second);
                assert_eq!(ordering, expected, "{first:?} {second:?}");
                compared += 1;
            }
        }
        assert_eq!(cursor.at, DATA.len());
        assert!(compared > 2000, "{compared}");
    }
}
