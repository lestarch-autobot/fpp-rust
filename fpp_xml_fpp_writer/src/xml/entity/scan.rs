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

//! What the scanner reads from the buffer: names, content, literals,
//! delimited data, and the characters, spaces and strings that it skips
//! (`scanName`, `scanContent`, `scanLiteral`, `scanData`, `skipChar`,
//! `skipSpaces`, `skipString` of `XMLEntityScanner`).

use super::*;

impl Scanner<'_> {
    /// `scanName`: a name at the position, if there is one.
    pub(in crate::xml) fn scan_name(&mut self) -> Scan<Option<String>> {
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
    pub(in crate::xml) fn finish_name(&mut self, offset: usize) -> Scan<Option<String>> {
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
    pub(in crate::xml) fn scan_content(&mut self) -> Scan<Option<u16>> {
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
    pub(in crate::xml) fn scan_literal(&mut self, quote: u16) -> Scan<Option<u16>> {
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
    pub(in crate::xml) fn load_for_data(
        &mut self,
        needed: usize,
        buffer: &mut Vec<u16>,
    ) -> Scan<()> {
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
    pub(in crate::xml) fn finish_data(&mut self, buffer: &mut Vec<u16>, dropped: usize) {
        let length = self.position.saturating_sub(self.offset);
        self.advance_column(length);
        buffer.extend_from_slice(&self.ch[self.offset..self.offset + length - dropped]);
    }

    /// `scanData`: append the text up to `delimiter` to `buffer`. Returns
    /// true if it stopped before the delimiter, at a code unit that is not
    /// a character; false when it has consumed the delimiter.
    pub(in crate::xml) fn scan_data(
        &mut self,
        delimiter: &[u16],
        buffer: &mut Vec<u16>,
    ) -> Scan<bool> {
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
    pub(in crate::xml) fn skip_char(&mut self, c: u8) -> Scan<bool> {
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
    pub(in crate::xml) fn skip_spaces(&mut self) -> Scan<bool> {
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
    pub(in crate::xml) fn skip_string(&mut self, expected: &str) -> Scan<bool> {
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
    pub(in crate::xml) fn skip_trailing_comment_start(&mut self) -> Scan<bool> {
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
