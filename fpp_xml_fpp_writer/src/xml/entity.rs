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

//! The scanner of the characters of a document: a port of
//! `XMLEntityScanner` of Xerces, with the buffer of the document entity
//! (`Entity.ScannedEntity`) and the detection of the encoding
//! (`XMLEntityManager.setupCurrentEntity`).
//!
//! Xerces reads a document into a buffer of 8192 UTF-16 code units, block by
//! block. Each method here does what its original does with that buffer,
//! including the moments at which it reads the next block: a malformed byte
//! sequence is reported with the line and column that the scanner has when
//! it reads the block that holds the sequence, and some methods count
//! columns wrongly near the end of a block. The reference tool prints these
//! positions, so the port keeps them; do not simplify a method without
//! comparing against the original.
//!
//! The methods for a document of XML 1.1 (`XML11EntityScanner`) are in
//! `entity_11.rs`.

use super::chars;
use super::decode::Encoding;
use super::reader::ReadError;
use super::readers::{CharReader, UcsReader};
use super::stream::RewindableInputStream;

/// The size of the buffer (`XMLEntityManager.DEFAULT_BUFFER_SIZE`).
const BUFFER_SIZE: usize = 8192;

/// The number of code units that a read may return before the XML
/// declaration is scanned (`XMLEntityManager.DEFAULT_XMLDECL_BUFFER_SIZE`).
const XMLDECL_BUFFER_SIZE: usize = 64;

/// The limit of the JDK on the length of a name (`jdk.xml.maxXMLNameLimit`).
pub(super) const MAX_NAME_LENGTH: usize = 1000;

pub(super) const NEWLINE: u16 = 0xA;
pub(super) const RETURN: u16 = 0xD;
/// The line ends that XML 1.1 adds: NEL and LINE SEPARATOR
pub(super) const NEL: u16 = 0x85;
pub(super) const LINE_SEPARATOR: u16 = 0x2028;

/// Why the scanner stops.
#[derive(Debug)]
pub(super) enum Stop {
    /// A fatal error
    Error(ReadError),
    /// The end of the document (the `EOFException` of Xerces), which the
    /// caller turns into an error or into the end of the scan
    Eof,
}

impl From<ReadError> for Stop {
    fn from(error: ReadError) -> Stop {
        Stop::Error(error)
    }
}

pub(super) type Scan<T> = std::result::Result<T, Stop>;

/// `number` with a comma between groups of three digits, as Java formats it.
pub(super) fn grouped(number: usize) -> String {
    let digits = number.to_string();
    let mut result = String::new();
    for (i, digit) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i).is_multiple_of(3) {
            result.push(',');
        }
        result.push(digit);
    }
    result
}

/// The characters of `units`, which hold no unpaired surrogate when the
/// scanner has accepted them.
pub(super) fn text(units: &[u16]) -> String {
    String::from_utf16_lossy(units)
}

/// The scanner and the document entity that it reads.
pub(super) struct Scanner<'a> {
    pub(super) stream: RewindableInputStream<'a>,
    reader: CharReader,
    /// The name of the encoding (`ScannedEntity.encoding`): the detected
    /// one, then the declared one
    pub(super) encoding: String,
    /// The buffer (`ScannedEntity.ch`)
    pub(super) ch: Vec<u16>,
    /// `ScannedEntity.fBufferSize`: the size that a buffer filled by a name
    /// doubles
    buffer_size: usize,
    /// The next code unit of `ch` to scan
    pub(super) position: usize,
    /// The number of code units in `ch`
    pub(super) count: usize,
    pub(super) line: u32,
    /// The column, from 1; some methods of Xerces miscount it, down to
    /// negative values
    pub(super) column: i32,
    /// Whether the document declares XML 1.1, as far as the first look at
    /// it tells (`XMLVersionDetector`): the methods of `XML11EntityScanner`
    /// apply
    pub(super) xml11: bool,
    /// Whether the scanner looks for the version of the document: the end
    /// of the document is then reported without a location
    pub(super) detecting_version: bool,
    /// The number of markup constructs that are open (`fMarkupDepth` of the
    /// document scanner): the document may only end at depth 0
    pub(super) markup_depth: i32,
    /// The start of the text that the method in progress scans (`offset`)
    pub(super) offset: usize,
    /// The line ends that `normalize_newlines` counted (`newlines`)
    pub(super) newlines: usize,
    /// The places in `ch` of the tabs and line ends of the literal scanned
    /// last (`whiteSpaceLookup`)
    pub(super) white_space: Vec<usize>,
    /// The text that `scan_content` or `scan_literal` returned: its start
    /// in `ch` and its length
    pub(super) content: (usize, usize),
}

impl<'a> Scanner<'a> {
    /// `XMLEntityManager.setupCurrentEntity`: detect the encoding from the
    /// first four bytes and make its reader.
    pub(super) fn new(bytes: &'a [u8]) -> Scan<Scanner<'a>> {
        let mut stream = RewindableInputStream::new(bytes);
        // a byte that the document does not have is read as 0xFF
        let b4: [u8; 4] = std::array::from_fn(|_| stream.read_and_buffer().unwrap_or(0xFF));
        stream.reset();
        let utf16 = |big_endian: bool| (CharReader::utf16(big_endian), "UTF-16");
        let ucs4 = |big_endian: bool| {
            (
                CharReader::Ucs(UcsReader::new(true, big_endian)),
                "ISO-10646-UCS-4",
            )
        };
        let mut unsupported = false;
        let (reader, encoding) = match b4 {
            [0xFE, 0xFF, ..] => {
                stream.skip(2);
                (CharReader::utf16(true), "UTF-16BE")
            }
            [0xFF, 0xFE, ..] => {
                stream.skip(2);
                (CharReader::utf16(false), "UTF-16LE")
            }
            [0xEF, 0xBB, 0xBF, _] => {
                stream.skip(3);
                (CharReader::utf8(), "UTF-8")
            }
            [0x00, 0x00, 0x00, 0x3C] => ucs4(true),
            [0x3C, 0x00, 0x00, 0x00] => ucs4(false),
            [0x00, 0x00, 0x3C, 0x00] | [0x00, 0x3C, 0x00, 0x00] => {
                unsupported = true;
                ucs4(true)
            }
            [0x00, 0x3C, 0x00, 0x3F] => (utf16(true).0, "UTF-16BE"),
            [0x3C, 0x00, 0x3F, 0x00] => (utf16(false).0, "UTF-16LE"),
            // `<?xm` in EBCDIC
            [0x4C, 0x6F, 0xA7, 0x94] => match Encoding::from_name("CP037") {
                Some(encoding) => (encoding.buffered_reader(), "CP037"),
                None => (CharReader::utf8(), "UTF-8"),
            },
            _ => (CharReader::utf8(), "UTF-8"),
        };
        let scanner = Scanner {
            stream,
            reader,
            encoding: encoding.to_string(),
            ch: vec![0; BUFFER_SIZE],
            buffer_size: BUFFER_SIZE,
            position: 0,
            count: 0,
            line: 1,
            column: 1,
            xml11: false,
            detecting_version: false,
            markup_depth: 0,
            offset: 0,
            newlines: 0,
            white_space: Vec::new(),
            content: (0, 0),
        };
        if unsupported {
            return Err(scanner
                .error("Given byte order for encoding \"ISO-10646-UCS-4\" is not supported.")
                .into());
        }
        Ok(scanner)
    }

    /// A fatal error at the place where the scanner is.
    pub(super) fn error(&self, message: impl Into<String>) -> ReadError {
        ReadError::Parse {
            line: self.line,
            column: self.column,
            message: message.into(),
        }
    }

    /// `Err` with a fatal error at the place where the scanner is.
    pub(super) fn fail<T>(&self, message: impl Into<String>) -> Scan<T> {
        Err(self.error(message).into())
    }

    /// Replace the reader (`setEncoding`, `createReader`).
    pub(super) fn set_reader(&mut self, reader: CharReader, encoding: &str) {
        self.reader = reader;
        self.encoding = encoding.to_string();
    }

    /// The code unit at `index` of the buffer. Xerces reads past the code
    /// units that it loaded in a few places; what the buffer held is there.
    pub(super) fn at(&self, index: usize) -> u16 {
        self.ch.get(index).copied().unwrap_or(0)
    }

    /// The text that `scan_content` or `scan_literal` returned.
    pub(super) fn content(&self) -> &[u16] {
        &self.ch[self.content.0..self.content.0 + self.content.1]
    }

    /// `load(offset, changeEntity, _)`: read the next block into the buffer
    /// from `offset` on. Returns whether the document has ended; with
    /// `change_entity`, the end of the document stops the scan instead.
    pub(super) fn load(&mut self, offset: usize, change_entity: bool) -> Scan<bool> {
        let mut length = self.ch.len() - offset;
        if !self.stream.may_read_chunks && length > XMLDECL_BUFFER_SIZE {
            length = XMLDECL_BUFFER_SIZE;
        }
        let read = self
            .reader
            .read(&mut self.stream, &mut self.ch, offset, length);
        match read {
            Err(message) => self.fail(message),
            Ok(Some(0)) => Ok(false),
            Ok(Some(count)) => {
                self.count = count + offset;
                self.position = offset;
                Ok(false)
            }
            Ok(None) => {
                self.count = offset;
                self.position = offset;
                if change_entity {
                    return Err(self.end_entity());
                }
                Ok(true)
            }
        }
    }

    /// The end of the document entity (`endEntity` of the entity manager
    /// and of the document scanner).
    fn end_entity(&self) -> Stop {
        if !self.detecting_version && self.markup_depth != 0 {
            return Stop::Error(
                self.error("XML document structures must start and end within the same entity."),
            );
        }
        Stop::Eof
    }

    /// Record a line end.
    pub(super) fn next_line(&mut self) {
        self.line += 1;
        self.column = 1;
    }

    /// Add `length` code units, `newlines` of them counted as line ends, to
    /// the column.
    fn advance_column(&mut self, length: usize) {
        let columns =
            i64::try_from(length).unwrap_or(0) - i64::try_from(self.newlines).unwrap_or(0);
        self.column = self.column.wrapping_add(columns as i32);
    }

    /// `checkLimit(Limit.MAX_NAME_LIMIT, ...)`.
    pub(super) fn check_name_limit(&self, length: usize) -> Scan<()> {
        if length > MAX_NAME_LENGTH {
            return self.fail(format!(
                "JAXP00010005: The length of entity \"[xml]\" is \"{}\" that exceeds the \"{}\" limit set by \"jaxp.properties\".",
                grouped(length),
                grouped(MAX_NAME_LENGTH)
            ));
        }
        Ok(())
    }

    /// `checkBeforeLoad`: advance over a code unit of a name that starts at
    /// `offset`; if that was the last one loaded, move the name to the
    /// start of the buffer (which doubles if the name fills it) and return
    /// its length, else 0.
    pub(super) fn check_before_load(&mut self, offset: usize) -> Scan<usize> {
        self.position += 1;
        if self.position != self.count {
            return Ok(0);
        }
        let length = self.position - offset;
        self.check_name_limit(length)?;
        if length == self.ch.len() {
            let mut larger = vec![0; self.buffer_size * 2];
            larger[..length].copy_from_slice(&self.ch[offset..offset + length]);
            self.ch = larger;
            self.buffer_size *= 2;
        } else {
            self.ch.copy_within(offset..offset + length, 0);
        }
        Ok(length)
    }

    /// `arrangeCapacity(length)`: make `length` code units available at the
    /// position, if the document has them.
    fn arrange_capacity(&mut self, length: usize) -> Scan<bool> {
        while self.count - self.position < length {
            if self.ch.len() - self.position < length {
                self.ch.copy_within(self.position..self.count, 0);
                self.count -= self.position;
                self.position = 0;
            }
            if self.count - self.position < length {
                let position = self.position;
                let ended = self.load(self.count, false)?;
                self.position = position;
                if ended {
                    break;
                }
            }
        }
        Ok(self.count - self.position >= length)
    }

    /// `normalizeNewlines`: scan the line ends at the position, replace
    /// them with `\n` in the buffer and count them. Returns whether they
    /// are all that the buffer holds but one code unit; the line ends are
    /// then appended to `buffer` or, without one, are the content.
    ///
    /// A carriage return without a line feed is counted as two line ends,
    /// so the column after it is one too small.
    pub(super) fn normalize_newlines(
        &mut self,
        xml11: bool,
        store_white_space: bool,
        buffer: Option<&mut Vec<u16>>,
    ) -> Scan<bool> {
        self.offset = self.position;
        self.newlines = 0;
        let is_line_end =
            |c: u16| c == NEWLINE || c == RETURN || (xml11 && (c == NEL || c == LINE_SEPARATOR));
        if !is_line_end(self.at(self.offset)) {
            return Ok(false);
        }
        loop {
            let c = self.at(self.position);
            self.position += 1;
            if !is_line_end(c) {
                self.position -= 1;
                break;
            }
            self.newlines += 1;
            self.next_line();
            if self.position == self.count {
                self.offset = 0;
                self.position = self.newlines;
                if self.load(self.newlines, false)? {
                    break;
                }
            }
            if c == RETURN {
                let next = self.at(self.position);
                if next == NEWLINE || (xml11 && next == NEL) {
                    self.position += 1;
                    self.offset += 1;
                } else {
                    self.newlines += 1;
                }
            }
            if self.position + 1 >= self.count {
                break;
            }
        }
        for index in self.offset..self.position {
            self.ch[index] = NEWLINE;
            if store_white_space {
                self.white_space.push(index);
            }
        }
        let length = self.position.saturating_sub(self.offset);
        if self.position + 1 == self.count {
            match buffer {
                Some(buffer) => {
                    buffer.extend_from_slice(&self.ch[self.offset..self.offset + length])
                }
                None => self.content = (self.offset, length),
            }
            return Ok(true);
        }
        Ok(false)
    }

    /// The start of `scanContent` and `scanLiteral`: load a block if none
    /// or one code unit is left.
    pub(super) fn load_for_run(&mut self) -> Scan<()> {
        if self.position == self.count {
            self.load(0, true)?;
        } else if self.position + 1 == self.count {
            self.ch[0] = self.ch[self.count - 1];
            self.load(1, false)?;
            self.position = 0;
        }
        Ok(())
    }

    /// The end of `scanContent` and `scanLiteral`: count the columns and
    /// record the content, which starts at `offset`.
    pub(super) fn finish_run(&mut self) {
        let length = self.position.saturating_sub(self.offset);
        self.advance_column(length);
        self.content = (self.offset, length);
    }

    /// `peekChar`: the next code unit, a carriage return as `\n`.
    pub(super) fn peek_char(&mut self) -> Scan<u16> {
        if self.xml11 {
            return self.peek_char_11();
        }
        if self.position == self.count {
            self.load(0, true)?;
        }
        let c = self.at(self.position);
        Ok(if c == RETURN { NEWLINE } else { c })
    }

    /// `scanChar`: consume the next code unit; a line end is `\n`. The
    /// column after a line end is 2.
    pub(super) fn scan_char(&mut self) -> Scan<u16> {
        if self.xml11 {
            return self.scan_char_11();
        }
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut c = self.at(self.position);
        self.position += 1;
        if c == NEWLINE || c == RETURN {
            self.next_line();
            if self.position == self.count {
                self.ch[0] = c;
                self.load(1, true)?;
            }
            if c == RETURN && self.position < self.count {
                if self.ch[self.position] == NEWLINE {
                    self.position += 1;
                }
                c = NEWLINE;
            }
        }
        self.column += 1;
        Ok(c)
    }

    /// `scanName`: a name at the position, if there is one.
    pub(super) fn scan_name(&mut self) -> Scan<Option<String>> {
        if self.xml11 {
            return self.scan_name_11();
        }
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut offset = self.position;
        if chars::is_name_start_unit(self.at(offset), false) {
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = self.ch[offset];
                offset = 0;
                if self.load(1, false)? {
                    self.column += 1;
                    return Ok(Some(text(&self.ch[..1])));
                }
            }
            while chars::is_name_unit(self.at(self.position), false) {
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        break;
                    }
                }
            }
        }
        self.finish_name(offset)
    }

    /// The end of `scanName`: count the columns of the name that starts at
    /// `offset` and check its length.
    pub(super) fn finish_name(&mut self, offset: usize) -> Scan<Option<String>> {
        let length = self.position - offset;
        self.column += i32::try_from(length).unwrap_or(0);
        if length == 0 {
            return Ok(None);
        }
        self.check_name_limit(length)?;
        Ok(Some(text(&self.ch[offset..offset + length])))
    }

    /// `scanContent`: scan character data up to a code unit that needs a
    /// look (a line end after the first run of them, `<`, `&`, `]`, or one
    /// that is not a character). Returns that code unit, `None` if the
    /// buffer ended first; the data is [`Scanner::content`].
    pub(super) fn scan_content(&mut self) -> Scan<Option<u16>> {
        if self.xml11 {
            return self.scan_content_11();
        }
        self.load_for_run()?;
        if self.normalize_newlines(false, false, None)? {
            return Ok(None);
        }
        while self.position < self.count && chars::is_content(self.ch[self.position]) {
            self.position += 1;
        }
        self.finish_run();
        if self.position == self.count {
            return Ok(None);
        }
        let c = self.ch[self.position];
        Ok(Some(if c == RETURN { NEWLINE } else { c }))
    }

    /// `scanLiteral`: scan a quoted value up to the quote or a code unit
    /// that needs a look, as `scan_content` does; a `%` needs one too. The
    /// places of its tabs and line ends are in `white_space`.
    pub(super) fn scan_literal(&mut self, quote: u16) -> Scan<Option<u16>> {
        if self.xml11 {
            return self.scan_literal_11(quote);
        }
        self.load_for_run()?;
        self.white_space.clear();
        if self.normalize_newlines(false, true, None)? {
            return Ok(None);
        }
        while self.position < self.count {
            let c = self.ch[self.position];
            if c == quote || c == u16::from(b'%') || !chars::is_content(c) {
                break;
            }
            if c == u16::from(b'\t') {
                self.white_space.push(self.position);
            }
            self.position += 1;
        }
        self.finish_run();
        Ok((self.position != self.count).then(|| self.ch[self.position]))
    }

    /// The start of a round of `scanData`: make as many code units
    /// available as the delimiter has. Returns false at the end of the
    /// document, which stops the scan (the column is miscounted first).
    pub(super) fn load_for_data(&mut self, needed: usize, buffer: &mut Vec<u16>) -> Scan<()> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut ended = false;
        while self.position + needed > self.count && !ended {
            self.ch.copy_within(self.position..self.count, 0);
            ended = self.load(self.count - self.position, false)?;
            self.position = 0;
        }
        if self.position + needed > self.count {
            buffer.extend_from_slice(&self.ch[self.position..self.count]);
            self.column = self
                .column
                .wrapping_add(i32::try_from(self.count).unwrap_or(0));
            self.position = self.count;
            self.load(0, true)?;
        }
        Ok(())
    }

    /// The end of a round of `scanData`: count the columns and append the
    /// text scanned, without the last `dropped` code units, to `buffer`.
    pub(super) fn finish_data(&mut self, buffer: &mut Vec<u16>, dropped: usize) {
        let length = self.position.saturating_sub(self.offset);
        self.advance_column(length);
        buffer.extend_from_slice(&self.ch[self.offset..self.offset + length - dropped]);
    }

    /// `scanData`: append the text up to `delimiter` to `buffer`. Returns
    /// true if it stopped before the delimiter, at a code unit that is not
    /// a character; false when it has consumed the delimiter.
    pub(super) fn scan_data(&mut self, delimiter: &[u16], buffer: &mut Vec<u16>) -> Scan<bool> {
        if self.xml11 {
            return self.scan_data_11(delimiter, buffer);
        }
        loop {
            self.load_for_data(delimiter.len(), buffer)?;
            if self.normalize_newlines(false, false, Some(buffer))? {
                return Ok(true);
            }
            let mut done = false;
            'scan: while self.position < self.count {
                let c = self.ch[self.position];
                self.position += 1;
                if c == delimiter[0] {
                    let start = self.position - 1;
                    for (i, &expected) in delimiter.iter().enumerate().skip(1) {
                        if self.position == self.count {
                            self.position -= i;
                            break 'scan;
                        }
                        self.position += 1;
                        if self.ch[self.position - 1] != expected {
                            self.position -= i;
                            break;
                        }
                    }
                    if self.position == start + delimiter.len() {
                        done = true;
                        break;
                    }
                } else if c == NEWLINE || c == RETURN {
                    self.position -= 1;
                    break;
                } else if !chars::is_valid(c) {
                    self.position -= 1;
                    self.finish_data(buffer, 0);
                    return Ok(true);
                }
            }
            self.finish_data(buffer, if done { delimiter.len() } else { 0 });
            if done {
                return Ok(false);
            }
        }
    }

    /// `skipChar`: consume the next code unit if it is `c`.
    pub(super) fn skip_char(&mut self, c: u8) -> Scan<bool> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let next = self.at(self.position);
        if next != u16::from(c) {
            return Ok(false);
        }
        self.position += 1;
        self.column += 1;
        Ok(true)
    }

    /// `skipSpaces` (and `skipDeclSpaces`): consume white space. Returns
    /// whether there was any.
    pub(super) fn skip_spaces(&mut self) -> Scan<bool> {
        if self.xml11 {
            return self.skip_spaces_11();
        }
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut c = self.at(self.position);
        if !chars::is_space(c) {
            return Ok(false);
        }
        while chars::is_space(c) {
            if c == NEWLINE || c == RETURN {
                self.next_line();
                if self.position + 1 == self.count {
                    self.ch[0] = c;
                    self.load(1, true)?;
                    self.position = 0;
                }
                if c == RETURN && self.at(self.position + 1) == NEWLINE {
                    self.position += 1;
                }
            } else {
                self.column += 1;
            }
            self.position += 1;
            if self.position == self.count {
                self.load(0, true)?;
            }
            c = self.at(self.position);
        }
        Ok(true)
    }

    /// `skipString`: consume `expected` if the document continues with it.
    pub(super) fn skip_string(&mut self, expected: &str) -> Scan<bool> {
        if self.xml11 {
            return self.skip_string_11(expected, true);
        }
        self.skip_string_10(expected)
    }

    /// `skipString("--")` after `<!` behind the root element. The parser of
    /// the JDK reports a comment that does not start there even if the
    /// document ends at this place, in XML 1.1 too, where `skip_string`
    /// would report the end of the document (observed on the reference;
    /// tests `rv4_eof_*`).
    pub(super) fn skip_trailing_comment_start(&mut self) -> Scan<bool> {
        if self.xml11 {
            return self.skip_string_11("--", false);
        }
        self.skip_string_10("--")
    }

    fn skip_string_10(&mut self, expected: &str) -> Scan<bool> {
        let length = expected.encode_utf16().count();
        if !self.arrange_capacity(length)? {
            return Ok(false);
        }
        let found = &self.ch[self.position..self.position + length];
        if !found.iter().copied().eq(expected.encode_utf16()) {
            return Ok(false);
        }
        self.position += length;
        self.column += i32::try_from(length).unwrap_or(0);
        Ok(true)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn scanner(text: &str) -> Scanner<'_> {
        Scanner::new(text.as_bytes()).unwrap()
    }

    #[test]
    fn skip_string_leaves_a_string_that_differs() {
        let mut scanner = scanner("<!-x");
        assert!(!scanner.skip_string("<!--").unwrap());
        assert_eq!(scanner.position, 0);
        assert!(scanner.skip_string("<!").unwrap());
        assert_eq!((scanner.position, scanner.column), (2, 3));
    }

    #[test]
    fn skip_string_does_not_find_a_string_that_the_document_ends_in() {
        let mut scanner = scanner("<!");
        assert!(scanner.skip_string("<!").unwrap());
        assert!(!scanner.skip_string("--").unwrap());
        assert!(!scanner.skip_trailing_comment_start().unwrap());
    }

    #[test]
    fn names_stop_at_the_first_character_that_is_not_of_a_name() {
        let mut scanner = scanner("a:b-c.d e");
        assert_eq!(scanner.scan_name().unwrap().as_deref(), Some("a:b-c.d"));
        assert_eq!(scanner.scan_name().unwrap(), None);
        assert!(scanner.skip_spaces().unwrap());
        assert_eq!(scanner.scan_name().unwrap().as_deref(), Some("e"));
    }

    #[test]
    fn a_carriage_return_and_line_feed_are_one_line_end() {
        let mut scanner = scanner("\r\na\rb");
        assert_eq!(scanner.scan_char().unwrap(), NEWLINE);
        // the column is one too far after a line end, as in Xerces
        assert_eq!((scanner.line, scanner.column), (2, 2));
        assert_eq!(scanner.scan_char().unwrap(), u16::from(b'a'));
        assert_eq!(scanner.scan_char().unwrap(), NEWLINE);
        assert_eq!((scanner.line, scanner.column), (3, 2));
    }

    #[test]
    fn the_end_of_the_document_is_an_error_inside_markup_only() {
        let mut scanner = scanner("");
        assert!(matches!(scanner.scan_char(), Err(Stop::Eof)));
        scanner.markup_depth = 1;
        let Err(Stop::Error(error)) = scanner.scan_char() else {
            panic!("no error")
        };
        assert!(
            error
                .exception("a.xml")
                .ends_with("XML document structures must start and end within the same entity.")
        );
    }

    #[test]
    fn numbers_are_grouped_as_java_formats_them() {
        assert_eq!(grouped(999), "999");
        assert_eq!(grouped(100_000), "100,000");
    }
}
