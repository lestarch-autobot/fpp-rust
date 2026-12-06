//! The character readers that the Java runtime puts between Xerces and the
//! bytes of a document, for the encodings that Xerces does not decode
//! itself: `java.io.InputStreamReader` ([`StreamDecoder`]), alone or in a
//! `java.io.BufferedReader` ([`BufferedReader`]).
//!
//! How many characters a read returns decides where the character buffer of
//! the scanner of Xerces ends, and with it the line and column of some
//! errors, so the readers here return what those of the runtime return, read
//! by read.
//!
//! Provenance: this module is written from the documented contract of the
//! two classes (their Javadoc) and from what a running JVM does, observed
//! through its public API by `scripts/jdk-probe/ReaderProbe.java`. The
//! observations that the module models:
//!
//! - The reader asks the stream for as many bytes as an 8192-byte buffer has
//!   room for, which is all of it less the bytes of an incomplete character.
//! - A read returns as soon as its characters are all there. Short of that,
//!   and out of bytes, it reads the stream if it has no character yet, and
//!   otherwise only if the stream says that bytes are available.
//! - At the end of the stream, the bytes of an incomplete character become
//!   one U+FFFD.
//! - A read that has room for one character decodes into room for two, and
//!   keeps the second for the next read, which goes on after it only if
//!   bytes are at hand.
//! - The buffered reader has 8192 characters. A read that finds them used up
//!   fills them with one read of the reader below it, or passes a request
//!   for 8192 characters or more straight on; then, while characters are
//!   missing and the reader below is ready, it does so again.
//!
//! The tests of `probe.rs` replay recorded runs of the probe, and
//! `scripts/check-jdk-probes.sh` records them again and compares.

/// The number of bytes that the reader of the runtime keeps from the stream.
const BYTES: usize = 8192;

/// The number of characters that the buffered reader of the runtime keeps.
const CHARACTERS: usize = 8192;

/// A stream of bytes below a reader.
pub(crate) trait ByteStream {
    /// Read into `buffer`, and return the number of bytes read, `None` at
    /// the end of the stream.
    fn read(&mut self, buffer: &mut [u8]) -> Option<usize>;

    /// Whether a read would return bytes without waiting.
    fn is_available(&mut self) -> bool;
}

/// What a decoder makes of the bytes at the start of its input.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum Step {
    /// The input ends before the character does
    Underflow,
    /// So many bytes are malformed or have no character: the readers put
    /// U+FFFD in their place
    Replace(usize),
    /// So many bytes are malformed where the decoder had made room for a
    /// surrogate pair: U+FFFD takes their place once there is room for two
    ReplaceWide(usize),
    /// So many bytes stand for no character (a byte order mark, a shift)
    Skip(usize),
    /// `consumed` bytes stand for the first `count` of `units`
    Output {
        consumed: usize,
        units: [u16; 2],
        count: usize,
    },
}

impl Step {
    /// `consumed` bytes that stand for one code unit.
    pub(crate) fn unit(consumed: usize, unit: u16) -> Step {
        Step::Output {
            consumed,
            units: [unit, 0],
            count: 1,
        }
    }

    /// `consumed` bytes that stand for a code point: one code unit, or a
    /// surrogate pair. A surrogate or a number above U+10FFFF is replaced.
    pub(crate) fn code_point(consumed: usize, code: u32) -> Step {
        match char::from_u32(code) {
            None => Step::Replace(consumed),
            Some(character) => {
                let mut units = [0; 2];
                let count = character.encode_utf16(&mut units).len();
                Step::Output {
                    consumed,
                    units,
                    count,
                }
            }
        }
    }
}

/// A decoder of a character set, one character at a time.
pub(crate) trait Decoder {
    /// Decode the character at the start of `input`. The decoder is only
    /// asked again once the bytes of the step are taken off the input.
    fn step(&mut self, input: &[u8]) -> Step;
}

/// Decode all of `input`, an incomplete character at its end as U+FFFD.
#[cfg(test)]
pub(crate) fn decode_all(decoder: &mut dyn Decoder, mut input: &[u8]) -> Vec<u16> {
    let mut units = Vec::new();
    while !input.is_empty() {
        let consumed = match decoder.step(input) {
            Step::Underflow => {
                units.push(0xFFFD);
                break;
            }
            Step::Skip(consumed) => consumed,
            Step::Replace(consumed) | Step::ReplaceWide(consumed) => {
                units.push(0xFFFD);
                consumed
            }
            Step::Output {
                consumed,
                units: pair,
                count,
            } => {
                units.extend_from_slice(&pair[..count]);
                consumed
            }
        };
        input = &input[consumed..];
    }
    units
}

/// `java.io.InputStreamReader`: a decoder on a stream of bytes.
pub(crate) struct StreamDecoder {
    decoder: Box<dyn Decoder>,
    /// The bytes read from the stream; those from `start` on are not decoded
    bytes: Vec<u8>,
    start: usize,
    /// The second character of a read of one character
    kept: Option<u16>,
    /// A character that was decoded when there was no room for it
    waiting: Option<([u16; 2], usize)>,
}

impl StreamDecoder {
    pub(crate) fn new(decoder: Box<dyn Decoder>) -> StreamDecoder {
        StreamDecoder {
            decoder,
            bytes: Vec::with_capacity(BYTES),
            start: 0,
            kept: None,
            waiting: None,
        }
    }

    /// Read characters into `out`, and return their number, `None` at the
    /// end of the stream.
    pub(crate) fn read(&mut self, stream: &mut impl ByteStream, out: &mut [u16]) -> Option<usize> {
        if out.is_empty() {
            return Some(0);
        }
        let mut count = 0;
        if let Some(unit) = self.kept.take() {
            out[0] = unit;
            count = 1;
            if out.len() == 1 || !self.is_ready(stream) {
                return Some(1);
            }
        }
        let more = if out.len() - count == 1 {
            let mut pair = [0; 2];
            let decoded = self.decode(stream, &mut pair);
            out[count] = pair[0];
            self.kept = (decoded == Some(2)).then_some(pair[1]);
            decoded.map(|_| 1)
        } else {
            self.decode(stream, &mut out[count..])
        };
        match more {
            Some(more) => Some(count + more),
            None => (count > 0).then_some(count),
        }
    }

    /// Whether a read would return a character without waiting for the
    /// stream, as far as the reader can tell.
    fn is_ready(&mut self, stream: &mut impl ByteStream) -> bool {
        self.waiting.is_some() || self.start < self.bytes.len() || stream.is_available()
    }

    /// Decode into `out` until it is full or the stream has no bytes at
    /// hand. Return the number of characters, `None` if there are none at
    /// the end of the stream.
    fn decode(&mut self, stream: &mut impl ByteStream, out: &mut [u16]) -> Option<usize> {
        let mut count = 0;
        if let Some((units, length)) = self.waiting.take_if(|waiting| waiting.1 <= out.len()) {
            out[..length].copy_from_slice(&units[..length]);
            count = length;
        }
        loop {
            // bytes that stand for no character are taken even if `out` is full
            while self.waiting.is_none() {
                let (consumed, units, length, room) =
                    match self.decoder.step(&self.bytes[self.start..]) {
                        Step::Underflow => break,
                        Step::Skip(consumed) => (consumed, [0; 2], 0, 0),
                        Step::Replace(consumed) => (consumed, [0xFFFD, 0], 1, 1),
                        Step::ReplaceWide(consumed) => (consumed, [0xFFFD, 0], 1, 2),
                        Step::Output {
                            consumed,
                            units,
                            count,
                        } => (consumed, units, count, count),
                    };
                self.start += consumed;
                if room > out.len() - count {
                    self.waiting = Some((units, length));
                } else {
                    out[count..count + length].copy_from_slice(&units[..length]);
                    count += length;
                }
            }
            if self.waiting.is_some() || count == out.len() || (count > 0 && !stream.is_available())
            {
                return Some(count);
            }
            if !self.fill(stream) {
                if self.start < self.bytes.len() {
                    self.start = self.bytes.len();
                    out[count] = 0xFFFD;
                    count += 1;
                }
                return (count > 0).then_some(count);
            }
        }
    }

    /// Read the stream once, into the room that the bytes not yet decoded
    /// leave. Return whether the stream had bytes.
    fn fill(&mut self, stream: &mut impl ByteStream) -> bool {
        self.bytes.drain(..self.start);
        self.start = 0;
        let kept = self.bytes.len();
        self.bytes.resize(BYTES, 0);
        let read = stream.read(&mut self.bytes[kept..]);
        self.bytes.truncate(kept + read.unwrap_or(0));
        read.is_some()
    }
}

/// `java.io.BufferedReader` on a [`StreamDecoder`].
pub(crate) struct BufferedReader {
    reader: StreamDecoder,
    /// The characters read from `reader`; those from `start` on are not
    /// handed out
    characters: Vec<u16>,
    start: usize,
}

impl BufferedReader {
    pub(crate) fn new(reader: StreamDecoder) -> BufferedReader {
        BufferedReader {
            reader,
            characters: Vec::new(),
            start: 0,
        }
    }

    /// Read characters into `out`, and return their number, `None` at the
    /// end of the stream.
    pub(crate) fn read(&mut self, stream: &mut impl ByteStream, out: &mut [u16]) -> Option<usize> {
        if out.is_empty() {
            return Some(0);
        }
        let mut count = self.read_once(stream, out)?;
        while count < out.len() && self.reader.is_ready(stream) {
            match self.read_once(stream, &mut out[count..]) {
                None => break,
                Some(more) => count += more,
            }
        }
        Some(count)
    }

    /// Hand out characters that are kept, after at most one read of the
    /// reader below.
    fn read_once(&mut self, stream: &mut impl ByteStream, out: &mut [u16]) -> Option<usize> {
        if self.start == self.characters.len() {
            if out.len() >= CHARACTERS {
                return self.reader.read(stream, out);
            }
            self.characters.resize(CHARACTERS, 0);
            self.start = 0;
            let read = self.reader.read(stream, &mut self.characters);
            self.characters.truncate(read.unwrap_or(0));
            read?;
        }
        let length = out.len().min(self.characters.len() - self.start);
        out[..length].copy_from_slice(&self.characters[self.start..self.start + length]);
        self.start += length;
        Some(length)
    }
}
