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

//! The start of a document: the first look for its version
//! (`XMLVersionDetector`), the XML declaration
//! (`XMLScanner.scanXMLDeclOrTextDecl`) and the change of encoding that it
//! asks for (`XMLEntityScanner.setEncoding`).

use super::chars;
use super::charsets::{MISSING, XERCES_NAMES};
use super::decode::Encoding;
use super::entity::{Scan, Stop, text};
use super::reader::{Document, PREMATURE_EOF, ReadError, Result};
use super::readers::{CharReader, UcsReader};

/// The start of a declaration as the version detector puts it back into
/// the buffer (`fExpectedVersionString`), up to the quote of the version.
const EXPECTED_VERSION: &str = "<?xml version=";

/// The pseudo attribute that the XML declaration expects next.
#[derive(Clone, Copy, PartialEq, Eq)]
enum DeclState {
    Version,
    Encoding,
    Standalone,
    Done,
}

const fn unit(c: char) -> u16 {
    c as u16
}

impl Document<'_> {
    /// `XMLVersionDetector.determineDocVersion`: look at the start of the
    /// document for `version="1.1"`, then put what was read back into the
    /// buffer, in a canonical form. The end of the document here has no
    /// location: Xerces has no locator yet.
    pub(super) fn determine_version(&mut self) -> Result<()> {
        self.scanner.detecting_version = true;
        let detected = self.detect_version();
        self.scanner.detecting_version = false;
        match detected {
            Ok(xml11) => {
                self.scanner.xml11 = xml11;
                Ok(())
            }
            Err(Stop::Eof) => Err(ReadError::Unlocated(PREMATURE_EOF.to_string())),
            Err(Stop::Error(error)) => Err(error),
        }
    }

    fn detect_version(&mut self) -> Scan<bool> {
        let mut expected: Vec<u16> = EXPECTED_VERSION.encode_utf16().collect();
        expected.resize(19, unit(' '));
        if !self.scanner.skip_string("<?xml")? {
            return Ok(false);
        }
        if !self.scanner.skip_spaces()? {
            self.fixup(&expected[..5]);
            return Ok(false);
        }
        if !self.scanner.skip_string("version")? {
            self.fixup(&expected[..6]);
            return Ok(false);
        }
        self.scanner.skip_spaces()?;
        if self.scanner.peek_char()? != unit('=') {
            self.fixup(&expected[..13]);
            return Ok(false);
        }
        self.scanner.scan_char()?;
        self.scanner.skip_spaces()?;
        for place in &mut expected[14..19] {
            *place = self.scanner.scan_char()?;
        }
        self.fixup(&expected);
        Ok(expected[15..18] == [unit('1'), unit('.'), unit('1')])
    }

    /// `fixupCurrentEntity`: put `scanned` back at the start of the buffer,
    /// before what is left to scan, and start again at line 1, column 1.
    fn fixup(&mut self, scanned: &[u16]) {
        let scanner = &mut self.scanner;
        let length = scanned.len();
        let rest = scanner.count - scanner.position;
        if rest + length > scanner.ch.len() {
            scanner.ch.resize(length + rest + 1, 0);
        }
        if scanner.position < length {
            scanner
                .ch
                .copy_within(scanner.position..scanner.count, length);
            scanner.count += length - scanner.position;
        } else {
            scanner.ch[length..scanner.position].fill(unit(' '));
        }
        scanner.ch[..length].copy_from_slice(scanned);
        scanner.position = 0;
        scanner.line = 1;
        scanner.column = 1;
    }

    /// `XMLDeclDriver`: scan the XML declaration, if the document starts
    /// with one. From here on the document is read in blocks.
    pub(super) fn xml_declaration(&mut self) -> Scan<()> {
        if self.scanner.skip_string("<?xml")? {
            if chars::is_space(self.scanner.peek_char()?) {
                self.scanner.markup_depth += 1;
                let encoding = self.scan_xml_declaration()?;
                self.scanner.markup_depth -= 1;
                if let Some(name) = encoding {
                    self.set_encoding(&name)?;
                }
            } else {
                // scanned again as a processing instruction, with the
                // column that the scanner has reached
                self.scanner.position = 0;
            }
        }
        self.scanner.stream.may_read_chunks = true;
        Ok(())
    }

    /// `scanXMLDeclOrTextDecl`, after `<?xml`. Returns the declared
    /// encoding.
    fn scan_xml_declaration(&mut self) -> Scan<Option<String>> {
        const SPACE_BEFORE_ENCODING: &str =
            "White space is required before the encoding pseudo attribute in the XML declaration.";
        let mut state = DeclState::Version;
        let mut encoding = None;
        let mut seen_any = false;
        let mut saw_space = self.scanner.skip_spaces()?;
        while self.scanner.peek_char()? != unit('?') {
            seen_any = true;
            let (name, value) = self.pseudo_attribute()?;
            match (state, name) {
                (DeclState::Version, "version") => {
                    if !saw_space {
                        return self.scanner.fail("White space is required before the version pseudo attribute in the XML declaration.");
                    }
                    state = DeclState::Encoding;
                    if value != "1.0" && value != "1.1" {
                        return self.scanner.fail(format!(
                            "XML version \"{value}\" is not supported, only XML 1.0 is supported."
                        ));
                    }
                }
                (DeclState::Version, _) => {
                    return self
                        .scanner
                        .fail("The version is required in the XML declaration.");
                }
                (DeclState::Encoding, "encoding") => {
                    if !saw_space {
                        return self.scanner.fail(SPACE_BEFORE_ENCODING);
                    }
                    encoding = Some(value);
                    state = DeclState::Standalone;
                }
                (DeclState::Encoding | DeclState::Standalone, "standalone") => {
                    if !saw_space {
                        return self.scanner.fail(SPACE_BEFORE_ENCODING);
                    }
                    state = DeclState::Done;
                    if value != "yes" && value != "no" {
                        return self.scanner.fail(format!("The standalone document declaration value must be \"yes\" or \"no\", not \"{value}\"."));
                    }
                }
                (DeclState::Encoding, _) => {
                    return self
                        .scanner
                        .fail("The encoding declaration is required in the text declaration.");
                }
                (DeclState::Standalone, _) => {
                    return self
                        .scanner
                        .fail("The standalone name in XML declaration may be misspelled.");
                }
                (DeclState::Done, _) => {
                    return self.scanner.fail("No more pseudo attributes are allowed.");
                }
            }
            saw_space = self.scanner.skip_spaces()?;
        }
        if !seen_any {
            return self
                .scanner
                .fail("The version is required in the XML declaration.");
        }
        if !self.scanner.skip_char(b'?')? || !self.scanner.skip_char(b'>')? {
            return self
                .scanner
                .fail("The XML declaration must end with \"?>\".");
        }
        Ok(encoding)
    }

    /// `scanPseudoAttribute`: scan `name = "value"` in the XML declaration.
    fn pseudo_attribute(&mut self) -> Scan<(&'static str, String)> {
        let first = self.scanner.peek_char()?;
        let mut name = None;
        for known in ["version", "encoding", "standalone"] {
            if first == u16::from(known.as_bytes()[0]) && self.scanner.skip_string(known)? {
                name = Some(known);
            }
        }
        let Some(name) = name else {
            return self.scanner.fail("A pseudo attribute name is expected.");
        };
        self.scanner.skip_spaces()?;
        if !self.scanner.skip_char(b'=')? {
            return self.scanner.fail(format!(
                "The ' = ' character must follow \"{name}\" in the XML declaration."
            ));
        }
        self.scanner.skip_spaces()?;
        let quote = self.scanner.peek_char()?;
        if quote != unit('\'') && quote != unit('"') {
            return self.scanner.fail(format!(
                "The value following \"{name}\" in the XML declaration must be a quoted string."
            ));
        }
        self.scanner.scan_char()?;
        let mut c = self.scanner.scan_literal(quote)?;
        let mut value = self.scanner.content().to_vec();
        while c != Some(quote) {
            match c {
                Some(c) if [unit('&'), unit('%'), unit('<'), unit(']')].contains(&c) => {
                    value.push(self.scanner.scan_char()?);
                }
                Some(c) if chars::is_high_surrogate(c) => self.surrogates(&mut value)?,
                Some(c) if self.is_invalid_literal(c) => {
                    return self.scanner.fail(format!(
                        "An invalid XML character (Unicode: 0x{c:x}) was found in the XML declaration."
                    ));
                }
                _ => {}
            }
            c = self.scanner.scan_literal(quote)?;
            value.extend_from_slice(self.scanner.content());
        }
        self.scanner
            .skip_char(if quote == unit('"') { b'"' } else { b'\'' })?;
        Ok((name, text(&value)))
    }

    /// `setEncoding`: switch to the reader of the encoding named in the XML
    /// declaration, unless it is the name of the encoding in use.
    fn set_encoding(&mut self, name: &str) -> Scan<()> {
        if self.scanner.encoding == name {
            return Ok(());
        }
        let upper = name.to_ascii_uppercase();
        if self.scanner.encoding.starts_with("UTF-16") {
            // Xerces keeps the byte order that it detected
            let big_endian = self.scanner.encoding == "UTF-16BE";
            let wide = match upper.as_str() {
                "UTF-16" => return Ok(()),
                "ISO-10646-UCS-4" => Some(true),
                "ISO-10646-UCS-2" => Some(false),
                _ => None,
            };
            if let Some(wide) = wide {
                // the name of the encoding in use stays
                let encoding = self.scanner.encoding.clone();
                let reader = CharReader::Ucs(UcsReader::new(wide, big_endian));
                self.scanner.set_reader(reader, &encoding);
                return Ok(());
            }
        }
        let reader = self.create_reader(name, &upper)?;
        self.scanner.set_reader(reader, name);
        Ok(())
    }

    /// `XMLEntityScanner.createReader` for a declared encoding.
    fn create_reader(&mut self, name: &str, upper: &str) -> Scan<CharReader> {
        if matches!(upper, "ISO-10646-UCS-2" | "ISO-10646-UCS-4") {
            return self.scanner.fail(format!(
                "Given byte order for encoding \"{name}\" is not supported."
            ));
        }
        let valid_name = name.chars().next().is_some_and(|c| c.is_ascii_alphabetic())
            && name
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || matches!(c, '.' | '_' | '-'));
        if !valid_name {
            return self
                .scanner
                .fail(format!("Invalid encoding name \"{name}\"."));
        }
        // The scanner of XML 1.1 does not allow the names of Java
        // (`fAllowJavaEncodings`); that of XML 1.0 does.
        if self.scanner.xml11 && XERCES_NAMES.binary_search(&upper).is_err() {
            return self
                .scanner
                .fail(format!("Invalid encoding name \"{name}\"."));
        }
        match Encoding::from_name(name) {
            Some(encoding) => Ok(encoding.reader()),
            None => {
                // the Java runtime reports the name that Xerces asks it for
                let name = MISSING
                    .iter()
                    .find(|(mapped, _)| *mapped == upper)
                    .map_or(name, |(_, java)| java);
                Err(ReadError::UnsupportedEncoding(name.to_string()).into())
            }
        }
    }
}

/// The expected values are the ones that the reference prints.
#[cfg(test)]
mod tests {
    use super::super::reader::read;

    /// The message of the error for `document`, without its location.
    fn error(document: &[u8]) -> String {
        let exception = read(document).unwrap_err().exception("a.xml");
        exception.rsplit("; ").next().unwrap().to_string()
    }

    #[test]
    fn the_declaration_is_checked() {
        assert_eq!(
            error(b"<?xml version=\"1.2\"?><a/>"),
            "XML version \"1.2\" is not supported, only XML 1.0 is supported."
        );
        assert_eq!(
            error(b"<?xml encoding=\"UTF-8\"?><a/>"),
            "The version is required in the XML declaration."
        );
        assert_eq!(
            error(b"<?xml version=\"1.0\" encoding=\"1\"?><a/>"),
            "Invalid encoding name \"1\"."
        );
    }

    #[test]
    fn the_declared_encoding_replaces_the_detected_one() {
        let document = b"<?xml version=\"1.0\" encoding=\"ISO-8859-1\"?><a b=\"\xe9\"/>";
        assert!(read(document).is_ok());
        let document = b"<?xml version=\"1.0\" encoding=\"US-ASCII\"?><a b=\"\xe9\"/>";
        assert_eq!(
            error(document),
            "Byte \"233\" is not a member of the (7-bit) ASCII character set."
        );
        // every alias of the Java runtime is a name (finding 3 of the fourth review)
        assert_ne!(
            error(b"<?xml version=\"1.0\" encoding=\"utf16\"?><a/>"),
            "java.io.UnsupportedEncodingException: utf16"
        );
        assert_eq!(
            error(b"<?xml version=\"1.0\" encoding=\"none\"?><a/>"),
            "java.io.UnsupportedEncodingException: none"
        );
    }
}
