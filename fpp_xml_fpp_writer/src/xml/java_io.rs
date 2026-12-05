//! The readers of the Java runtime that Xerces uses for an encoding it has
//! no reader of its own for: `java.io.InputStreamReader` (its
//! `sun.nio.cs.StreamDecoder`) and `java.io.BufferedReader`, with a decoder
//! that replaces malformed input with U+FFFD.
//!
//! These never fail. They are ported, rather than replaced by decoding the
//! whole document, because the number of characters that each read returns
//! decides where the buffer of the scanner ends.

use super::stream::RewindableInputStream;

/// The size of the byte buffer of `StreamDecoder` and of the character
/// buffer of `BufferedReader`.
const BUFFER_SIZE: usize = 8192;

const REPLACEMENT: u16 = 0xFFFD;

/// What a decoder finds at the start of its input.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum Step {
    /// A character: the bytes it takes, and its one or two code units
    Output {
        consumed: usize,
        units: [u16; 2],
        count: usize,
    },
    /// Bytes that produce no character (a byte order mark, an escape
    /// sequence)
    Skip(usize),
    /// A malformed or unmappable sequence of this many bytes, which the
    /// reader replaces with U+FFFD
    Replace(usize),
    /// Too few bytes to decide
    Underflow,
}

impl Step {
    /// One code unit from `consumed` bytes.
    pub(super) fn unit(consumed: usize, unit: u16) -> Step {
        Step::Output {
            consumed,
            units: [unit, 0],
            count: 1,
        }
    }

    /// The code units of the code point `code` from `consumed` bytes.
    pub(super) fn code_point(consumed: usize, code: u32) -> Step {
        match char::from_u32(code) {
            Some(c) => {
                let mut units = [0; 2];
                let count = c.encode_utf16(&mut units).len();
                Step::Output {
                    consumed,
                    units,
                    count,
                }
            }
            None => Step::Replace(consumed),
        }
    }
}

/// A `java.nio.charset.CharsetDecoder`: its `decodeLoop`, one character at
/// a time.
pub(super) trait Decoder {
    /// Decode the first character of `input`. Empty input is an underflow.
    fn step(&mut self, input: &[u8]) -> Step;

    /// Undo the last step: there was no room for what it returned.
    fn revert(&mut self) {}

    /// Forget the state (`implReset`).
    fn reset(&mut self) {}
}

/// Whether a call of [`decode`] stopped for lack of input or of room.
#[derive(PartialEq, Eq)]
enum CoderResult {
    Underflow,
    Overflow,
}

/// `CharsetDecoder.decode(in, out, endOfInput)` with the action `REPLACE`.
/// Returns the bytes consumed and the code units written.
fn decode(
    decoder: &mut dyn Decoder,
    input: &[u8],
    out: &mut [u16],
    end_of_input: bool,
) -> (usize, usize, CoderResult) {
    let (mut consumed, mut produced) = (0, 0);
    loop {
        let step = match decoder.step(&input[consumed..]) {
            // what is left at the end of the input is one malformed sequence
            Step::Underflow if end_of_input && consumed < input.len() => {
                Step::Replace(input.len() - consumed)
            }
            step => step,
        };
        match step {
            Step::Underflow => return (consumed, produced, CoderResult::Underflow),
            Step::Skip(length) => consumed += length,
            Step::Output {
                consumed: length,
                units,
                count,
            } => {
                if out.len() - produced < count {
                    decoder.revert();
                    return (consumed, produced, CoderResult::Overflow);
                }
                out[produced..produced + count].copy_from_slice(&units[..count]);
                produced += count;
                consumed += length;
            }
            Step::Replace(length) => {
                if out.len() == produced {
                    decoder.revert();
                    return (consumed, produced, CoderResult::Overflow);
                }
                out[produced] = REPLACEMENT;
                produced += 1;
                consumed += length;
            }
        }
    }
}

/// What `new String(bytes, charset)` makes of `input`.
#[cfg(test)]
pub(super) fn decode_all(decoder: &mut dyn Decoder, input: &[u8]) -> Vec<u16> {
    let mut out = vec![0; 2 * input.len() + 2];
    let (consumed, produced, result) = decode(decoder, input, &mut out, true);
    assert!(consumed == input.len() && result == CoderResult::Underflow);
    out.truncate(produced);
    out
}

/// `sun.nio.cs.StreamDecoder`, the implementation of `InputStreamReader`.
pub(super) struct StreamDecoder {
    decoder: Box<dyn Decoder>,
    /// The byte buffer `bb`: the bytes not decoded yet are `position..limit`
    bytes: Box<[u8; BUFFER_SIZE]>,
    position: usize,
    limit: usize,
    /// The second code unit of a pair that a read of one unit left over
    leftover: Option<u16>,
}

impl StreamDecoder {
    pub(super) fn new(decoder: Box<dyn Decoder>) -> StreamDecoder {
        StreamDecoder {
            decoder,
            bytes: Box::new([0; BUFFER_SIZE]),
            position: 0,
            limit: 0,
            leftover: None,
        }
    }

    /// `read(cbuf, offset, length)`: the code units read, `None` at the end.
    pub(super) fn read(
        &mut self,
        stream: &mut RewindableInputStream,
        cbuf: &mut [u16],
    ) -> Option<usize> {
        if cbuf.is_empty() {
            return Some(0);
        }
        let mut read = 0;
        if let Some(unit) = self.leftover.take() {
            cbuf[0] = unit;
            read = 1;
            if cbuf.len() == 1 || !self.impl_ready(stream) {
                return Some(read);
            }
        }
        if cbuf.len() - read == 1 {
            // a read of one code unit is done as a read of two
            let mut pair = [0; 2];
            return match self.impl_read(stream, &mut pair) {
                None => (read > 0).then_some(read),
                Some(count) => {
                    if count == 2 {
                        self.leftover = Some(pair[1]);
                    }
                    cbuf[read] = pair[0];
                    Some(read + 1)
                }
            };
        }
        match self.impl_read(stream, &mut cbuf[read..]) {
            None => (read > 0).then_some(read),
            Some(count) => Some(read + count),
        }
    }

    /// `ready()`: whether a read returns without waiting.
    fn ready(&self, stream: &RewindableInputStream) -> bool {
        self.leftover.is_some() || self.impl_ready(stream)
    }

    fn impl_ready(&self, stream: &RewindableInputStream) -> bool {
        self.position < self.limit || stream.is_available()
    }

    fn impl_read(&mut self, stream: &mut RewindableInputStream, cb: &mut [u16]) -> Option<usize> {
        let mut written = 0;
        let mut eof = false;
        loop {
            let input = &self.bytes[self.position..self.limit];
            let (consumed, produced, result) =
                decode(self.decoder.as_mut(), input, &mut cb[written..], eof);
            self.position += consumed;
            written += produced;
            if result == CoderResult::Overflow || eof || written == cb.len() {
                break;
            }
            // block at most once
            if written > 0 && !stream.is_available() {
                break;
            }
            if self.read_bytes(stream).is_none() {
                eof = true;
                if written == 0 && self.position == self.limit {
                    break;
                }
            }
        }
        if eof {
            self.decoder.reset();
        }
        if written == 0 && eof {
            return None;
        }
        Some(written)
    }

    /// `readBytes`: move what is left to the start of the buffer and fill
    /// the rest of it from the stream.
    fn read_bytes(&mut self, stream: &mut RewindableInputStream) -> Option<usize> {
        self.bytes.copy_within(self.position..self.limit, 0);
        self.limit -= self.position;
        self.position = 0;
        let count = stream.read(&mut self.bytes[self.limit..])?;
        self.limit += count;
        Some(count)
    }
}

/// `java.io.BufferedReader` around an `InputStreamReader`: what the entity
/// manager of Xerces makes for an encoding that it detects and has no reader
/// for (EBCDIC).
pub(super) struct BufferedReader {
    reader: StreamDecoder,
    chars: Box<[u16; BUFFER_SIZE]>,
    /// The number of code units in `chars` (`nChars`)
    count: usize,
    /// The next code unit of `chars` to hand out (`nextChar`)
    next: usize,
}

impl BufferedReader {
    pub(super) fn new(reader: StreamDecoder) -> BufferedReader {
        BufferedReader {
            reader,
            chars: Box::new([0; BUFFER_SIZE]),
            count: 0,
            next: 0,
        }
    }

    /// `read(cbuf, offset, length)`.
    pub(super) fn read(
        &mut self,
        stream: &mut RewindableInputStream,
        cbuf: &mut [u16],
    ) -> Option<usize> {
        if cbuf.is_empty() {
            return Some(0);
        }
        let mut read = self.read1(stream, cbuf)?;
        while read > 0 && read < cbuf.len() && self.reader.ready(stream) {
            match self.read1(stream, &mut cbuf[read..]) {
                None | Some(0) => break,
                Some(count) => read += count,
            }
        }
        Some(read)
    }

    fn read1(&mut self, stream: &mut RewindableInputStream, cbuf: &mut [u16]) -> Option<usize> {
        if self.next >= self.count {
            if cbuf.len() >= BUFFER_SIZE {
                return self.reader.read(stream, cbuf);
            }
            // `fill`
            let count = loop {
                match self.reader.read(stream, self.chars.as_mut_slice()) {
                    Some(0) => {}
                    count => break count,
                }
            };
            if let Some(count) = count {
                self.count = count;
                self.next = 0;
            }
        }
        if self.next >= self.count {
            return None;
        }
        let length = cbuf.len().min(self.count - self.next);
        cbuf[..length].copy_from_slice(&self.chars[self.next..self.next + length]);
        self.next += length;
        Some(length)
    }
}
