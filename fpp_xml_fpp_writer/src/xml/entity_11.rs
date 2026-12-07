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

//! The methods of the scanner for a document of XML 1.1: a port of
//! `XML11EntityScanner` of Xerces. They differ from those of XML 1.0 in the
//! line ends (NEL and LINE SEPARATOR), in the characters of names, which
//! may be surrogate pairs, and in details of how they use the buffer.

use super::chars;
use super::entity::{LINE_SEPARATOR, NEL, NEWLINE, RETURN, Scan, Scanner, text};

/// Whether `c` ends a line of a document of XML 1.1.
fn is_line_end(c: u16) -> bool {
    matches!(c, NEWLINE | RETURN | NEL | LINE_SEPARATOR)
}

impl Scanner<'_> {
    /// `peekChar`. Differs from `peek_char`: NEL and LINE SEPARATOR are line
    /// ends too, and are returned as a line feed.
    pub(super) fn peek_char_11(&mut self) -> Scan<u16> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let c = self.at(self.position);
        Ok(if is_line_end(c) { NEWLINE } else { c })
    }

    /// `scanChar`. Differs from `scan_char`: NEL and LINE SEPARATOR end a
    /// line, and a carriage return takes a following NEL with it as it
    /// takes a line feed.
    pub(super) fn scan_char_11(&mut self) -> Scan<u16> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut c = self.at(self.position);
        self.position += 1;
        if is_line_end(c) {
            self.next_line();
            if self.position == self.count {
                self.ch[0] = c;
                self.load(1, true)?;
            }
            if c == RETURN && self.position < self.count {
                let next = self.ch[self.position];
                if next == NEWLINE || next == NEL {
                    self.position += 1;
                }
            }
            c = NEWLINE;
        }
        self.column += 1;
        Ok(c)
    }

    /// Advance over the first code unit of a name, or over its first two
    /// if they are a surrogate pair. Returns the new start of the name in
    /// the buffer, or the result of `scanName` if that is decided.
    fn name_start_11(&mut self) -> Scan<std::result::Result<usize, Option<String>>> {
        let mut offset = self.position;
        let c = self.at(offset);
        if chars::is_name_start_unit(c, true) {
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = c;
                offset = 0;
                if self.load(1, false)? {
                    self.column += 1;
                    return Ok(Err(Some(text(&self.ch[..1]))));
                }
            }
        } else if chars::is_name_high_surrogate_11(c) {
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = c;
                offset = 0;
                if self.load(1, false)? {
                    self.position -= 1;
                    return Ok(Err(None));
                }
            }
            let low = self.at(self.position);
            if !chars::is_low_surrogate(low) || !supplemental_is(c, low, chars::is_name_start) {
                self.position -= 1;
                return Ok(Err(None));
            }
            self.position += 1;
            if self.position == self.count {
                self.ch[0] = c;
                self.ch[1] = low;
                offset = 0;
                if self.load(2, false)? {
                    self.column += 2;
                    return Ok(Err(Some(text(&self.ch[..2]))));
                }
            }
        } else {
            return Ok(Err(None));
        }
        Ok(Ok(offset))
    }

    /// `scanName`. Differs from `scan_name`: the name characters are those
    /// of XML 1.1, and a character of a name may be a surrogate pair
    /// (`name_start_11` for the first one), which is not split by a load.
    pub(super) fn scan_name_11(&mut self) -> Scan<Option<String>> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut offset = match self.name_start_11()? {
            Ok(offset) => offset,
            Err(name) => return Ok(name),
        };
        loop {
            let c = self.at(self.position);
            if chars::is_name_unit(c, true) {
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        break;
                    }
                }
            } else if chars::is_name_high_surrogate_11(c) {
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        self.position -= 1;
                        break;
                    }
                }
                let low = self.at(self.position);
                if !chars::is_low_surrogate(low) || !supplemental_is(c, low, chars::is_name) {
                    self.position -= 1;
                    break;
                }
                let length = self.check_before_load(offset)?;
                if length > 0 {
                    offset = 0;
                    if self.load(length, false)? {
                        break;
                    }
                }
            } else {
                break;
            }
        }
        self.finish_name(offset)
    }

    /// `scanContent`. Differs from `scan_content`: the run of text also ends
    /// at NEL and LINE SEPARATOR, which are returned as a line feed, and at
    /// the characters that XML 1.1 restricts (`is_content_11`).
    pub(super) fn scan_content_11(&mut self) -> Scan<Option<u16>> {
        self.load_for_run()?;
        // the places are never cleared: the reader only asks whether one exists
        if self.normalize_newlines(true, true, None)? {
            return Ok(None);
        }
        while self.position < self.count {
            let c = self.ch[self.position];
            if !chars::is_content_11(c) || c == NEL || c == LINE_SEPARATOR {
                break;
            }
            self.position += 1;
        }
        self.finish_run();
        if self.position == self.count {
            return Ok(None);
        }
        let c = self.ch[self.position];
        Ok(Some(if matches!(c, RETURN | NEL | LINE_SEPARATOR) {
            NEWLINE
        } else {
            c
        }))
    }

    /// `scanLiteral`. Differs from `scan_literal` as `scan_content_11` does
    /// from `scan_content`.
    pub(super) fn scan_literal_11(&mut self, quote: u16) -> Scan<Option<u16>> {
        self.load_for_run()?;
        // the places are never cleared: the reader only asks whether one exists
        if self.normalize_newlines(true, true, None)? {
            return Ok(None);
        }
        while self.position < self.count {
            let c = self.ch[self.position];
            if c == quote
                || c == u16::from(b'%')
                || !chars::is_content_11(c)
                || c == NEL
                || c == LINE_SEPARATOR
            {
                break;
            }
            self.position += 1;
        }
        self.finish_run();
        Ok((self.position != self.count).then(|| self.ch[self.position]))
    }

    /// `scanData`. Differs from `scan_data`: it asks for one code unit more
    /// before it loads, the line ends and invalid characters are those of
    /// XML 1.1, and after a delimiter that matches in part it goes on at
    /// the code unit that did not match, not after the first one.
    pub(super) fn scan_data_11(&mut self, delimiter: &[u16], buffer: &mut Vec<u16>) -> Scan<bool> {
        loop {
            // one code unit more than the scanner of XML 1.0 asks for
            self.load_for_data(delimiter.len() + 1, buffer)?;
            if self.normalize_newlines(true, false, Some(buffer))? {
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
                            // not back to the code unit after the first one
                            self.position -= 1;
                            break;
                        }
                    }
                    if self.position == start + delimiter.len() {
                        done = true;
                        break;
                    }
                } else if is_line_end(c) {
                    self.position -= 1;
                    break;
                } else if !chars::is_valid_literal_11(c) {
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

    /// `skipSpaces`. Differs from `skip_spaces`: the spaces are those of
    /// XML 1.1 (NEL and LINE SEPARATOR are line ends), and a carriage
    /// return takes a following NEL with it.
    pub(super) fn skip_spaces_11(&mut self) -> Scan<bool> {
        if self.position == self.count {
            self.load(0, true)?;
        }
        let mut c = self.at(self.position);
        if !chars::is_space_11(c) {
            return Ok(false);
        }
        while chars::is_space_11(c) {
            if is_line_end(c) {
                self.next_line();
                if self.position + 1 == self.count {
                    self.ch[0] = c;
                    self.load(1, true)?;
                    self.position = 0;
                }
                if c == RETURN && matches!(self.at(self.position + 1), NEWLINE | NEL) {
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

    /// `skipString`. Differs from `skip_string_10`: with `stop_at_end`, the
    /// end of the document where the string should start stops the scan
    /// (the end of the entity is reported); without, the string is not
    /// found, as in XML 1.0.
    pub(super) fn skip_string_11(&mut self, expected: &str, stop_at_end: bool) -> Scan<bool> {
        if self.position == self.count && self.load(0, stop_at_end)? {
            return Ok(false);
        }
        let length = expected.encode_utf16().count();
        for (i, unit) in expected.encode_utf16().enumerate() {
            let c = self.at(self.position);
            self.position += 1;
            if c != unit {
                self.position -= i + 1;
                return Ok(false);
            }
            if i + 1 < length && self.position == self.count {
                self.ch.copy_within(self.count - i - 1..self.count, 0);
                if self.load(i + 1, false)? {
                    self.position -= i + 1;
                    return Ok(false);
                }
            }
        }
        self.column += i32::try_from(length).unwrap_or(0);
        Ok(true)
    }
}

/// Whether the character of the surrogate pair is in a class of names of
/// XML 1.1.
fn supplemental_is(high: u16, low: u16, class: fn(char, bool) -> bool) -> bool {
    char::from_u32(chars::supplemental(high, low)).is_some_and(|c| class(c, true))
}

#[cfg(test)]
mod tests {
    use super::super::entity::Stop;
    use super::*;

    fn scanner(text: &str) -> Scanner<'_> {
        let mut scanner = Scanner::new(text.as_bytes()).unwrap();
        scanner.xml11 = true;
        scanner
    }

    #[test]
    fn nel_and_line_separator_end_a_line() {
        let mut scanner = scanner("a\u{85}\u{2028}\r\u{85}b");
        assert_eq!(scanner.scan_char_11().unwrap(), u16::from(b'a'));
        for line in 2..=4 {
            assert_eq!(scanner.peek_char_11().unwrap(), NEWLINE);
            assert_eq!(scanner.scan_char_11().unwrap(), NEWLINE);
            assert_eq!((scanner.line, scanner.column), (line, 2));
        }
        assert_eq!(scanner.scan_char_11().unwrap(), u16::from(b'b'));
    }

    #[test]
    fn spaces_include_the_line_ends_of_xml_11() {
        let mut scanner = scanner(" \u{85}\t\u{2028}x");
        assert!(scanner.skip_spaces_11().unwrap());
        assert_eq!(scanner.line, 3);
        assert!(!scanner.skip_spaces_11().unwrap());
        assert_eq!(scanner.scan_name_11().unwrap().as_deref(), Some("x"));
    }

    #[test]
    fn a_name_may_have_characters_beyond_the_basic_plane() {
        let mut scanner = scanner("a\u{10000}b c");
        assert_eq!(
            scanner.scan_name_11().unwrap().as_deref(),
            Some("a\u{10000}b")
        );
    }

    /// Finding 5 of the fourth review: `<!` at the end of a document.
    #[test]
    fn skip_string_at_the_end_of_the_document() {
        let mut scanner = scanner("<!");
        assert!(scanner.skip_string_11("<!", true).unwrap());
        assert!(!scanner.skip_string_11("--", false).unwrap());
        assert!(matches!(scanner.skip_string_11("--", true), Err(Stop::Eof)));
        scanner.markup_depth = 1;
        assert!(matches!(
            scanner.skip_string_11("--", true),
            Err(Stop::Error(_))
        ));
    }

    #[test]
    fn skip_string_leaves_a_string_that_differs() {
        let mut scanner = scanner("<!-x");
        assert!(!scanner.skip_string_11("<!--", true).unwrap());
        assert_eq!(scanner.position, 0);
        assert!(scanner.skip_string_11("<!-", true).unwrap());
        assert_eq!(scanner.position, 3);
    }
}
