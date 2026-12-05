//! The multi-byte character sets of the Java runtime (Shift_JIS, EUC-JP, GBK,
//! GB18030, Big5, ISO-2022-JP, ...).
//!
//! `multibyte.bin` holds, for each, the states of its decoder (one, unless
//! escape sequences or shifts change what bytes mean) and, for each state, a
//! trie over the bytes of a character,
//! generated from the runtime of the reference by `tools/Multibyte.java`
//! (`scripts/check-charsets.sh`), which describes the format.

use super::java_io::{Decoder, Step};

/// The generated tries.
static TABLES: &[u8] = include_bytes!("multibyte.bin");

/// What a range of bytes of a node means.
#[derive(Debug, Clone, Copy)]
enum Kind {
    /// The code point of the first byte less the base of the node; each next
    /// byte has the next code point
    Chars(u32),
    /// Malformed input of this many bytes
    Malformed(usize),
    /// Unmappable input of this many bytes
    Unmappable(usize),
    /// The node of the next byte, its base less the base of this node for
    /// the first byte, and what each next byte adds to it
    Child { node: usize, base: i32, stride: i32 },
    /// Two code units
    Pair([u16; 2]),
    /// The place in the pool of the code unit of the first byte, less the
    /// base of the node
    Table(usize),
    /// No character (an escape sequence, a shift): the state from here on
    Switch(usize),
}

/// The bytes `first..=last` of a node.
#[derive(Debug, Clone, Copy)]
struct Range {
    first: u8,
    last: u8,
    kind: Kind,
}

/// A reader of the little-endian integers of the tables.
struct Cursor {
    at: usize,
}

impl Cursor {
    fn bytes(&mut self, length: usize) -> &'static [u8] {
        let bytes = &TABLES[self.at..self.at + length];
        self.at += length;
        bytes
    }

    fn u8(&mut self) -> u8 {
        self.bytes(1)[0]
    }

    fn u16(&mut self) -> u16 {
        let bytes = self.bytes(2);
        u16::from_le_bytes([bytes[0], bytes[1]])
    }

    fn u32(&mut self) -> u32 {
        let bytes = self.bytes(4);
        u32::from_le_bytes([bytes[0], bytes[1], bytes[2], bytes[3]])
    }

    fn i32(&mut self) -> i32 {
        self.u32().cast_signed()
    }

    fn length(&mut self) -> usize {
        self.u32() as usize
    }

    fn range(&mut self) -> Range {
        let (first, last, kind, value) = (self.u8(), self.u8(), self.u8(), self.u32());
        let kind = match kind {
            0 => Kind::Chars(value),
            1 => Kind::Malformed(value as usize),
            2 => Kind::Unmappable(value as usize),
            3 => Kind::Child {
                node: value as usize,
                base: self.i32(),
                stride: self.i32(),
            },
            4 => Kind::Pair([value as u16, (value >> 16) as u16]),
            5 => Kind::Table(value as usize),
            6 => Kind::Switch(value as usize),
            kind => unreachable!("range kind {kind} in the generated tables"),
        };
        Range { first, last, kind }
    }
}

/// A byte string and the code units that the Java runtime decodes it to.
type Sample = (&'static [u8], Vec<u16>);

/// A multi-byte character set.
#[derive(Debug)]
pub(super) struct Charset {
    /// The ranges of each node, in the order of their bytes
    nodes: Vec<Vec<Range>>,
    /// The node of the first byte of a character, in each state of the
    /// decoder; the first is the state at the start
    roots: Vec<usize>,
    /// Where the pool of code units starts in the tables
    pool: usize,
}

/// One character set of the tables: its names, its trie and its samples.
struct Entry {
    names: Vec<&'static [u8]>,
    nodes: Vec<Vec<Range>>,
    roots: Vec<usize>,
    /// What the tests replay
    #[cfg_attr(not(test), allow(dead_code))]
    samples: Vec<Sample>,
}

/// Read the character sets of the tables up to the one that `wanted`
/// accepts: its place among them and what it is, and where reading stopped.
fn read(mut wanted: impl FnMut(usize, &Entry) -> bool) -> (Option<(usize, Entry)>, usize) {
    let mut cursor = Cursor { at: 0 };
    for index in 0..usize::from(cursor.u16()) {
        let names = (0..cursor.u8())
            .map(|_| {
                let length = usize::from(cursor.u8());
                cursor.bytes(length)
            })
            .collect();
        let count = cursor.length();
        let roots = (0..cursor.u16()).map(|_| cursor.length()).collect();
        let nodes = (0..count)
            .map(|_| (0..cursor.u16()).map(|_| cursor.range()).collect())
            .collect();
        let samples = (0..cursor.u16())
            .map(|_| {
                let length = usize::from(cursor.u16());
                let bytes = cursor.bytes(length);
                let units = (0..cursor.u16()).map(|_| cursor.u16()).collect();
                (bytes, units)
            })
            .collect();
        let entry = Entry {
            names,
            nodes,
            roots,
            samples,
        };
        if wanted(index, &entry) {
            return (Some((index, entry)), cursor.at);
        }
    }
    (None, cursor.at)
}

/// The place in the tables of the character set that has `name`, in upper
/// case, among its names (those of the encoding map of Xerces, then the name
/// and the aliases of the Java runtime).
pub(super) fn find(name: &str) -> Option<usize> {
    let (entry, _) = read(|_, entry| entry.names.contains(&name.as_bytes()));
    entry.map(|(index, _)| index)
}

impl Charset {
    /// The character set at a place that `find` returned.
    pub(super) fn at(place: usize) -> Charset {
        let (entry, _) = read(|index, _| index == place);
        let (_, entry) = entry.expect("a place in the generated tables");
        // the pool follows the last character set
        let (_, end) = read(|_, _| false);
        Charset {
            nodes: entry.nodes,
            roots: entry.roots,
            pool: end + 4,
        }
    }

    /// A decoder of the character set.
    pub(super) fn decoder(self) -> impl Decoder {
        MultiByteDecoder {
            charset: self,
            state: 0,
        }
    }

    fn pooled(&self, place: usize) -> u32 {
        let at = self.pool + 2 * place;
        u32::from(u16::from_le_bytes([TABLES[at], TABLES[at + 1]]))
    }
}

/// The decoder of a multi-byte character set: a walk of its trie.
struct MultiByteDecoder {
    charset: Charset,
    /// The state: which of the roots a character starts at
    state: usize,
}

impl Decoder for MultiByteDecoder {
    fn step(&mut self, input: &[u8]) -> Step {
        let (mut node, mut base) = (self.charset.roots[self.state], 0i32);
        for (index, &byte) in input.iter().enumerate() {
            let ranges = &self.charset.nodes[node];
            let range = ranges[ranges.partition_point(|range| range.last < byte)];
            let offset = u32::from(byte - range.first);
            let code_point = |relative: u32| {
                let mut units = [0; 2];
                let point = char::from_u32(relative.wrapping_add_signed(base));
                match point {
                    Some(point) => {
                        let count = point.encode_utf16(&mut units).len();
                        Step::Output {
                            consumed: index + 1,
                            units,
                            count,
                        }
                    }
                    // a surrogate: a code unit by itself
                    None => Step::unit(index + 1, relative.wrapping_add_signed(base) as u16),
                }
            };
            return match range.kind {
                Kind::Chars(first) => code_point(first + offset),
                Kind::Table(place) => code_point(self.charset.pooled(place + offset as usize)),
                Kind::Pair(units) => Step::Output {
                    consumed: index + 1,
                    units,
                    count: 2,
                },
                Kind::Malformed(length) | Kind::Unmappable(length) => Step::Replace(length),
                Kind::Switch(state) => {
                    self.state = state;
                    Step::Skip(index + 1)
                }
                Kind::Child {
                    node: next,
                    base: first,
                    stride,
                } => {
                    node = next;
                    base += first + stride * offset.cast_signed();
                    continue;
                }
            };
        }
        Step::Underflow
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::xml::java_io;

    /// Every character set decodes its samples as the Java runtime does.
    #[test]
    fn samples_decode_as_in_the_java_runtime() {
        let mut sets = Vec::new();
        read(|index, entry| {
            sets.push((index, entry.names[0], entry.samples.clone()));
            false
        });
        assert!(sets.len() > 30);
        for (index, name, samples) in sets {
            let name = std::str::from_utf8(name).unwrap();
            assert!(!samples.is_empty());
            let mut decoder = MultiByteDecoder {
                charset: Charset::at(index),
                state: 0,
            };
            for (bytes, units) in samples {
                decoder.state = 0;
                let decoded = java_io::decode_all(&mut decoder, bytes);
                assert_eq!(decoded, units, "{name}: {bytes:02X?}");
            }
        }
    }

    #[test]
    fn names_are_those_of_xerces_and_the_runtime() {
        for name in [
            "SHIFT_JIS",
            "SJIS",
            "EUC-JP",
            "GBK",
            "GB18030",
            "BIG5",
            "EUC-KR",
        ] {
            assert!(find(name).is_some(), "{name}");
        }
        assert!(find("UTF-8").is_none());
        assert!(find("ISO-2022-JP").is_some());
        // the decoders that the tables cannot describe
        assert!(find("ISO-2022-CN").is_none());
        assert!(find("X-ISCII91").is_none());
    }
}
