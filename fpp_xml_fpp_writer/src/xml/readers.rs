// This file is derived from Apache Xerces-J as distributed with the JDK
// (package com.sun.org.apache.xerces.internal of the module java.xml).
//
// Copyright (c) The Apache Software Foundation.
// Copyright (c) Oracle and/or its affiliates. All rights reserved.
//
// Licensed to the Apache Software Foundation (ASF) under one or more
// contributor license agreements. See the NOTICE file distributed with this
// work for additional information regarding copyright ownership. The ASF
// licenses this file to You under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in compliance with the
// License. You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
// WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
// License for the specific language governing permissions and limitations
// under the License.
//
// Modifications: ported from Java to Rust by the fpp-rust contributors.

//! The readers that turn the bytes of a document into the UTF-16 code units
//! of the scanner's buffer: ports of `UTF8Reader`, `ASCIIReader`,
//! `UTF16Reader` and `UCSReader` of Xerces (package `impl.io`), and the
//! reader of the Java runtime for every other encoding ([`StreamDecoder`]).
//!
//! The ports keep what the originals do at the end of a block of bytes,
//! because that decides where a malformed sequence is reported.

use super::jvm_reader::{BufferedReader, StreamDecoder};
use super::stream::RewindableInputStream;

/// The size of the byte buffer of a reader (`XMLEntityManager.DEFAULT_BUFFER_SIZE`).
const BUFFER_SIZE: usize = 8192;

/// What a read returns: the number of code units read, `None` at the end of
/// the document, or the message of a `MalformedByteSequenceException`.
pub(super) type ReadResult = std::result::Result<Option<usize>, String>;

/// A reader of the characters of a document.
pub(super) enum CharReader {
    Utf8(Utf8Reader),
    Ascii(Box<[u8; BUFFER_SIZE]>),
    Utf16 {
        big_endian: bool,
        buffer: Box<[u8; BUFFER_SIZE]>,
    },
    Ucs(UcsReader),
    Java(StreamDecoder),
    BufferedJava(BufferedReader),
}

impl CharReader {
    pub(super) fn utf8() -> CharReader {
        CharReader::Utf8(Utf8Reader::new())
    }

    pub(super) fn ascii() -> CharReader {
        CharReader::Ascii(Box::new([0; BUFFER_SIZE]))
    }

    pub(super) fn utf16(big_endian: bool) -> CharReader {
        CharReader::Utf16 {
            big_endian,
            buffer: Box::new([0; BUFFER_SIZE]),
        }
    }

    /// `Reader.read(ch, offset, length)`: `ch` is the whole buffer of the
    /// scanner.
    pub(super) fn read(
        &mut self,
        stream: &mut RewindableInputStream,
        ch: &mut [u16],
        offset: usize,
        length: usize,
    ) -> ReadResult {
        match self {
            CharReader::Utf8(reader) => reader.read(stream, ch, offset, length),
            CharReader::Ascii(buffer) => {
                read_ascii(stream, buffer.as_mut_slice(), ch, offset, length)
            }
            CharReader::Utf16 { big_endian, buffer } => read_utf16(
                stream,
                buffer.as_mut_slice(),
                *big_endian,
                ch,
                offset,
                length,
            ),
            CharReader::Ucs(reader) => Ok(reader.read(stream, ch, offset, length)),
            CharReader::Java(reader) => Ok(reader.read(stream, &mut ch[offset..offset + length])),
            CharReader::BufferedJava(reader) => {
                Ok(reader.read(stream, &mut ch[offset..offset + length]))
            }
        }
    }
}

fn expected_byte(position: u8, count: u8) -> String {
    format!("Expected byte {position} of {count}-byte UTF-8 sequence.")
}

fn invalid_byte(position: u8, count: u8) -> String {
    format!("Invalid byte {position} of {count}-byte UTF-8 sequence.")
}

/// `ASCIIReader.read`.
fn read_ascii(
    stream: &mut RewindableInputStream,
    buffer: &mut [u8],
    ch: &mut [u16],
    offset: usize,
    length: usize,
) -> ReadResult {
    let length = length.min(buffer.len());
    let Some(count) = stream.read(&mut buffer[..length]) else {
        return Ok(None);
    };
    for (i, &byte) in buffer[..count].iter().enumerate() {
        if byte >= 0x80 {
            return Err(format!(
                "Byte \"{byte}\" is not a member of the (7-bit) ASCII character set."
            ));
        }
        ch[offset + i] = u16::from(byte);
    }
    Ok(Some(count))
}

/// `UTF16Reader.read`.
fn read_utf16(
    stream: &mut RewindableInputStream,
    buffer: &mut [u8],
    big_endian: bool,
    ch: &mut [u16],
    offset: usize,
    length: usize,
) -> ReadResult {
    let byte_length = (length << 1).min(buffer.len());
    let Some(mut byte_count) = stream.read(&mut buffer[..byte_length]) else {
        return Ok(None);
    };
    if byte_count & 1 != 0 {
        let Some(byte) = stream.read_byte() else {
            // The reader shares this message with the reader of UTF-8
            return Err(expected_byte(2, 2));
        };
        buffer[byte_count] = byte;
        byte_count += 1;
    }
    let char_count = byte_count >> 1;
    let (pairs, _) = buffer[..byte_count].as_chunks::<2>();
    for (unit, &pair) in ch[offset..].iter_mut().zip(pairs) {
        *unit = if big_endian {
            u16::from_be_bytes(pair)
        } else {
            u16::from_le_bytes(pair)
        };
    }
    Ok(Some(char_count))
}

/// `UCSReader`: UCS-2 or UCS-4 in either byte order. It keeps the low 16
/// bits of each character.
pub(super) struct UcsReader {
    /// Whether a character has four bytes (UCS-4), else two (UCS-2)
    wide: bool,
    big_endian: bool,
    /// One byte more than the original has: it writes one byte past a full
    /// buffer of UCS-2 with an odd number of bytes, which Java reports
    buffer: Box<[u8; BUFFER_SIZE + 1]>,
}

impl UcsReader {
    pub(super) fn new(wide: bool, big_endian: bool) -> UcsReader {
        UcsReader {
            wide,
            big_endian,
            buffer: Box::new([0; BUFFER_SIZE + 1]),
        }
    }

    fn read(
        &mut self,
        stream: &mut RewindableInputStream,
        ch: &mut [u16],
        offset: usize,
        length: usize,
    ) -> Option<usize> {
        let shift = if self.wide { 2 } else { 1 };
        let byte_length = (length << shift).min(BUFFER_SIZE);
        let mut count = stream.read(&mut self.buffer[..byte_length])?;
        if self.wide {
            let to_read = (4 - (count & 3)) & 3;
            for i in 0..to_read {
                match stream.read_byte() {
                    // the end of the document: pad the character with zeros
                    None => {
                        self.buffer[count + i..count + to_read].fill(0);
                        break;
                    }
                    Some(byte) => self.buffer[count + i] = byte,
                }
            }
            count += to_read;
        } else if count & 1 != 0 {
            // The original stores the byte one place too far, so the low
            // (or high) byte of the character is what the buffer held
            count += 1;
            self.buffer[count] = stream.read_byte().unwrap_or(0);
        }
        let chars = count >> shift;
        let width = 1 << shift;
        for (i, unit) in self.buffer[..count].chunks_exact(width).enumerate() {
            let pair = match (self.wide, self.big_endian) {
                (true, true) => [unit[2], unit[3]],
                (true, false) => [unit[1], unit[0]],
                (false, true) => [unit[0], unit[1]],
                (false, false) => [unit[1], unit[0]],
            };
            ch[offset + i] = u16::from_be_bytes(pair);
        }
        Some(chars)
    }
}

/// `UTF8Reader`: it checks the sequences itself and reports the first
/// malformed one. When it has decoded characters before a malformed
/// sequence, it returns them and keeps the bytes of the sequence, to report
/// it in the next read.
pub(super) struct Utf8Reader {
    buffer: Box<[u8; BUFFER_SIZE]>,
    /// The number of bytes kept at the start of `buffer` (`fOffset`)
    kept: usize,
}

/// What ends the decoding of a block of bytes early.
enum Stop {
    /// Return the characters decoded so far and keep these bytes
    Keep([u8; 4], usize),
    /// A malformed sequence: the message
    Malformed(String),
}

impl Utf8Reader {
    fn new() -> Utf8Reader {
        Utf8Reader {
            buffer: Box::new([0; BUFFER_SIZE]),
            kept: 0,
        }
    }

    fn read(
        &mut self,
        stream: &mut RewindableInputStream,
        ch: &mut [u16],
        offset: usize,
        length: usize,
    ) -> ReadResult {
        let total = if self.kept == 0 {
            let length = length.min(BUFFER_SIZE);
            match stream.read(&mut self.buffer[..length]) {
                Some(count) => count,
                None => return Ok(None),
            }
        } else {
            std::mem::take(&mut self.kept)
        };
        let mut out = offset;
        match self.decode(stream, ch, offset, &mut out, total) {
            Ok(()) => Ok(Some(out - offset)),
            Err(Stop::Keep(bytes, count)) => {
                self.buffer[..count].copy_from_slice(&bytes[..count]);
                self.kept = count;
                Ok(Some(out - offset))
            }
            Err(Stop::Malformed(message)) => Err(message),
        }
    }

    /// Decode the first `total` bytes of the buffer into `ch` from `out` on.
    /// A sequence that the buffer cuts off is completed from the stream.
    fn decode(
        &mut self,
        stream: &mut RewindableInputStream,
        ch: &mut [u16],
        offset: usize,
        out: &mut usize,
        total: usize,
    ) -> std::result::Result<(), Stop> {
        let mut index = 0;
        while index < total {
            let b0 = self.buffer[index];
            if b0 < 0x80 {
                ch[*out] = u16::from(b0);
                *out += 1;
                index += 1;
                continue;
            }
            // The bytes of the sequence read so far
            let mut bytes = [b0, 0, 0, 0];
            let mut have = 1;
            let any_output = *out > offset;
            // The error for the sequence: delayed if characters were decoded
            let fail = |bytes: [u8; 4], have: usize, message: String| {
                if any_output {
                    Stop::Keep(bytes, have)
                } else {
                    Stop::Malformed(message)
                }
            };
            let size: u8 = match b0 {
                _ if b0 & 0xE0 == 0xC0 && b0 & 0x1E != 0 => 2,
                _ if b0 & 0xF0 == 0xE0 => 3,
                _ if b0 & 0xF8 == 0xF0 => 4,
                _ => return Err(fail(bytes, 1, invalid_byte(1, 1))),
            };
            for position in 2..=size {
                index += 1;
                let next = if index < total {
                    Some(self.buffer[index])
                } else {
                    stream.read_byte()
                };
                let Some(byte) = next else {
                    return Err(fail(bytes, have, expected_byte(position, size)));
                };
                bytes[have] = byte;
                have += 1;
                let b1_invalid = position == 2
                    && match size {
                        3 => (b0 == 0xED && byte >= 0xA0) || (b0 & 0x0F == 0 && byte & 0x20 == 0),
                        4 => byte & 0x30 == 0 && b0 & 0x07 == 0,
                        _ => false,
                    };
                if byte & 0xC0 != 0x80 || b1_invalid {
                    return Err(fail(bytes, have, invalid_byte(position, size)));
                }
            }
            index += 1;
            let [b0, b1, b2, b3] = bytes.map(u16::from);
            match size {
                2 => {
                    ch[*out] = ((b0 << 6) & 0x07C0) | (b1 & 0x3F);
                    *out += 1;
                }
                3 => {
                    ch[*out] = ((b0 << 12) & 0xF000) | ((b1 << 6) & 0x0FC0) | (b2 & 0x3F);
                    *out += 1;
                }
                _ => {
                    // a surrogate pair needs two places in the whole buffer
                    if *out + 1 >= ch.len() {
                        return Err(Stop::Keep(bytes, 4));
                    }
                    let uuuuu = ((b0 << 2) & 0x1C) | ((b1 >> 4) & 0x03);
                    if uuuuu > 0x10 {
                        // reported at once: the characters decoded in this
                        // read are lost
                        return Err(Stop::Malformed(format!(
                            "High surrogate bits in UTF-8 sequence must not exceed 0x10 but found 0x{uuuuu:x}."
                        )));
                    }
                    let wwww = uuuuu.wrapping_sub(1);
                    let (zzzz, yyyyyy, xxxxxx) = (b1 & 0x0F, b2 & 0x3F, b3 & 0x3F);
                    ch[*out] = 0xD800 | ((wwww << 6) & 0x03C0) | (zzzz << 2) | (yyyyyy >> 4);
                    ch[*out + 1] = 0xDC00 | ((yyyyyy << 6) & 0x03C0) | xxxxxx;
                    *out += 2;
                }
            }
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// What `reader` reads from `bytes` in one call, as text, or its error.
    fn read(mut reader: CharReader, bytes: &[u8]) -> std::result::Result<String, String> {
        let mut stream = RewindableInputStream::new(bytes);
        stream.may_read_chunks = true;
        let mut ch = [0u16; 64];
        let count = reader.read(&mut stream, &mut ch, 0, 64)?.unwrap_or(0);
        Ok(String::from_utf16_lossy(&ch[..count]))
    }

    #[test]
    fn utf8_is_read_and_a_malformed_byte_reported_with_its_place() {
        assert_eq!(
            read(CharReader::utf8(), "a\u{e9}\u{20ac}\u{1F600}".as_bytes()).unwrap(),
            "a\u{e9}\u{20ac}\u{1F600}"
        );
        assert_eq!(
            read(CharReader::utf8(), b"\xff").unwrap_err(),
            "Invalid byte 1 of 1-byte UTF-8 sequence."
        );
        assert_eq!(
            read(CharReader::utf8(), b"\xc3\x28").unwrap_err(),
            "Invalid byte 2 of 2-byte UTF-8 sequence."
        );
    }

    #[test]
    fn ascii_rejects_a_byte_above_0x7f() {
        assert_eq!(read(CharReader::ascii(), b"ab").unwrap(), "ab");
        assert!(read(CharReader::ascii(), b"a\x80").is_err());
    }

    #[test]
    fn utf16_is_read_in_the_given_byte_order() {
        assert_eq!(
            read(CharReader::utf16(true), b"\0a\x20\xac").unwrap(),
            "a\u{20ac}"
        );
        assert_eq!(
            read(CharReader::utf16(false), b"a\0\xac\x20").unwrap(),
            "a\u{20ac}"
        );
    }
}
