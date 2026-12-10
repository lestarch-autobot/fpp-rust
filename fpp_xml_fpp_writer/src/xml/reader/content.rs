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

//! The content of the root element: markup, character data, comments,
//! CDATA sections and processing instructions (`scanContent`,
//! `scanComment`, `scanCDATASection`, `scanPIData` of
//! `XMLDocumentFragmentScannerImpl` and `XMLScanner`).

use super::*;
use crate::xml::node::ProcInstr;

impl Document<'_> {
    /// `FragmentContentDriver.next`, from the name of the root element to
    /// its end. Elements nest without recursion, so that the depth of a
    /// document is not bounded by the stack.
    pub(super) fn content(&mut self) -> Scan<()> {
        let mut state = State::RootElement;
        let mut empty = false;
        loop {
            if state == State::Content {
                state = match self.scanner.peek_char()? {
                    c if c == unit('<') => {
                        self.scanner.scan_char()?;
                        State::StartOfMarkup
                    }
                    c if c == unit('&') => {
                        self.scanner.scan_char()?;
                        State::Reference
                    }
                    _ => State::CharacterData,
                };
            }
            if state == State::StartOfMarkup {
                state = self.start_of_markup()?;
            }
            state = match state {
                State::RootElement | State::StartElementTag => {
                    empty = self.start_element_tag()?;
                    if empty && self.open.len() == 1 {
                        // the root element: `scanRootElementHook`
                        return self.end_element();
                    }
                    if empty {
                        State::EndElementTag
                    } else {
                        State::Content
                    }
                }
                State::EndElementTag => {
                    if std::mem::take(&mut empty) {
                        self.end_element()?;
                    } else if self.end_element_tag()? == 0 {
                        return Ok(());
                    }
                    State::Content
                }
                State::CharacterData => self.character_data()?,
                State::Comment => {
                    let comment = self.comment()?;
                    self.push_node(Node::Comment(comment.into()));
                    State::Content
                }
                State::ProcessingInstruction => {
                    let (target, data) = self.processing_instruction()?;
                    self.push_node(Node::ProcInstr(Box::new(ProcInstr {
                        target: target.into(),
                        data: data.into(),
                    })));
                    State::Content
                }
                State::CData => {
                    let section = self.cdata()?;
                    // scala.xml drops an empty section, which still
                    // separates the text around it
                    self.flush_text();
                    if !section.is_empty() {
                        self.push_node(Node::PcData(section.into()));
                    }
                    State::Content
                }
                State::Reference => {
                    self.scanner.markup_depth += 1;
                    let mut buffer = Vec::new();
                    if self.scanner.skip_char(b'#')? {
                        self.character_reference(&mut buffer)?;
                    } else {
                        let c = self.entity_reference(false)?;
                        buffer.push(unit(c));
                    }
                    self.scanner.markup_depth -= 1;
                    self.text.push_str(&text(&buffer));
                    State::Content
                }
                State::Content | State::StartOfMarkup => state,
            };
        }
    }

    /// `startOfMarkup`: decide what the markup after a `<` is.
    pub(super) fn start_of_markup(&mut self) -> Scan<State> {
        const MARKUP: &str =
            "The content of elements must consist of well-formed character data or markup.";
        self.scanner.markup_depth += 1;
        let c = self.scanner.peek_char()?;
        if self.is_name_start(c) {
            return Ok(State::StartElementTag);
        }
        match u8::try_from(c) {
            Ok(b'?') => {
                self.scanner.skip_char(b'?')?;
                Ok(State::ProcessingInstruction)
            }
            Ok(b'!') => {
                self.scanner.skip_char(b'!')?;
                if self.scanner.skip_char(b'-')? {
                    if !self.scanner.skip_char(b'-')? {
                        return self.scanner.fail(COMMENT_START);
                    }
                    Ok(State::Comment)
                } else if self.scanner.skip_string("[CDATA[")? {
                    Ok(State::CData)
                } else if self.scanner.skip_string("DOCTYPE")? {
                    Err(ReadError::DoctypeInContent.into())
                } else {
                    self.scanner.fail(MARKUP)
                }
            }
            Ok(b'/') => {
                self.scanner.skip_char(b'/')?;
                Ok(State::EndElementTag)
            }
            _ => self.scanner.fail(MARKUP),
        }
    }

    /// The state `SCANNER_STATE_CHARACTER_DATA`: scan character data and
    /// decide what follows it.
    pub(super) fn character_data(&mut self) -> Scan<State> {
        let c = self.scanner.scan_content()?;
        self.text.push_str(&text(self.scanner.content()));
        if self.scanner.skip_char(b'<')? {
            if self.scanner.skip_char(b'/')? {
                self.scanner.markup_depth += 1;
                return Ok(State::EndElementTag);
            }
            // the names of XML 1.0, whatever the version of the document
            if chars::is_name_start_unit(self.scanner.peek_char()?, false) {
                self.scanner.markup_depth += 1;
                return Ok(State::StartElementTag);
            }
            return Ok(State::StartOfMarkup);
        }
        let c = self.brackets(c)?;
        match c {
            Some(c) if c == unit('<') => {
                self.scanner.scan_char()?;
                Ok(State::StartOfMarkup)
            }
            Some(c) if c == unit('&') => {
                self.scanner.scan_char()?;
                Ok(State::Reference)
            }
            Some(c) if self.is_invalid_literal(c) => {
                if chars::is_high_surrogate(c) {
                    let mut pair = Vec::new();
                    self.surrogates(&mut pair)?;
                    self.text.push_str(&text(&pair));
                    return Ok(State::Content);
                }
                self.scanner.fail(format!(
                    "An invalid XML character (Unicode: 0x{c:x}) was found in the element content of the document."
                ))
            }
            _ => {
                // `scanContent` of the document scanner
                let c = self.scanner.scan_content()?;
                self.text.push_str(&text(self.scanner.content()));
                self.brackets(c)?;
                Ok(State::Content)
            }
        }
    }

    /// After character data that a `]` ends: scan the run of `]`, which
    /// may not end with `>`. Returns `c`, or `None` after such a run.
    pub(super) fn brackets(&mut self, c: Option<u16>) -> Scan<Option<u16>> {
        if c != Some(unit(']')) {
            return Ok(c);
        }
        self.scanner.scan_char()?;
        self.text.push(']');
        if self.scanner.skip_char(b']')? {
            self.text.push(']');
            while self.scanner.skip_char(b']')? {
                self.text.push(']');
            }
            if self.scanner.skip_char(b'>')? {
                return self.scanner.fail("The character sequence \"]]>\" must not appear in content unless used to mark the end of a CDATA section.");
            }
        }
        Ok(None)
    }

    /// `scanSurrogates`: scan a surrogate pair, at its high surrogate.
    pub(in crate::xml) fn surrogates(&mut self, buffer: &mut Vec<u16>) -> Scan<()> {
        let high = self.scanner.scan_char()?;
        let low = self.scanner.peek_char()?;
        if !chars::is_low_surrogate(low) {
            return self.scanner.fail(format!(
                "An invalid XML character (Unicode: 0x{high:x}) was found in the element content of the document."
            ));
        }
        self.scanner.scan_char()?;
        buffer.extend([high, low]);
        Ok(())
    }

    /// Scan text up to `delimiter` (`scanData` and the loop around it):
    /// `place` names the construct in the message for an invalid character.
    pub(super) fn delimited(
        &mut self,
        delimiter: &str,
        place: &str,
        buffer: &mut Vec<u16>,
    ) -> Scan<()> {
        let delimiter: Vec<u16> = delimiter.encode_utf16().collect();
        while self.scanner.scan_data(&delimiter, buffer)? {
            let c = self.scanner.peek_char()?;
            if chars::is_high_surrogate(c) {
                self.surrogates(buffer)?;
            } else if self.is_invalid_literal(c) {
                return self.scanner.fail(format!(
                    "An invalid XML character (Unicode: 0x{c:x}) was found in the {place}."
                ));
            }
        }
        Ok(())
    }

    /// `scanComment`: scan a comment, after its `<!--`.
    pub(super) fn comment(&mut self) -> Scan<String> {
        let mut buffer = Vec::new();
        self.delimited("--", "comment", &mut buffer)?;
        if !self.scanner.skip_char(b'>')? {
            return self
                .scanner
                .fail("The string \"--\" is not permitted within comments.");
        }
        self.scanner.markup_depth -= 1;
        Ok(text(&buffer))
    }

    /// `scanCDATASection`: scan a CDATA section, after its `<![CDATA[`.
    pub(super) fn cdata(&mut self) -> Scan<String> {
        let mut buffer = Vec::new();
        self.delimited("]]>", "CDATA section", &mut buffer)?;
        self.scanner.markup_depth -= 1;
        Ok(text(&buffer))
    }

    /// `scanPI`: scan a processing instruction, after its `<?`. Returns
    /// the target and the data.
    pub(super) fn processing_instruction(&mut self) -> Scan<(String, String)> {
        let Some(target) = self.scanner.scan_name()? else {
            return self
                .scanner
                .fail("The processing instruction must begin with the name of the target.");
        };
        if target.eq_ignore_ascii_case("xml") {
            return self.scanner.fail(
                "The processing instruction target matching \"[xX][mM][lL]\" is not allowed.",
            );
        }
        let mut buffer = Vec::new();
        if !self.scanner.skip_spaces()? {
            if !self.scanner.skip_string("?>")? {
                return self.scanner.fail(
                    "White space is required between the processing instruction target and data.",
                );
            }
        } else {
            self.delimited("?>", "processing instruction", &mut buffer)?;
        }
        self.scanner.markup_depth -= 1;
        Ok((target, text(&buffer)))
    }
}
