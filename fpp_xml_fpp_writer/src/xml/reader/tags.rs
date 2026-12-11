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

//! The tags of an element, its attributes and the references in their
//! values and in text (`scanStartElement`, `scanAttribute`,
//! `scanAttributeValue`, `scanEntityReference`, `scanCharReferenceValue`,
//! `scanEndElement`).

use super::*;

impl Document<'_> {
    /// `scanStartElement`: scan a start tag, at its name. Returns whether
    /// the element is empty (`/>`).
    pub(super) fn start_element_tag(&mut self) -> Scan<bool> {
        let name = self.scanner.scan_name()?.unwrap_or_default();
        let depth = self.open.len() + 1;
        if depth > MAX_ELEMENT_DEPTH {
            return self.scanner.fail(format!("JAXP00010006: The element \"{name}\" has a depth of \"{depth}\" that exceeds the limit \"{MAX_ELEMENT_DEPTH}\" set by \"jdk.xml.maxElementDepth\"."));
        }
        let (prefix, label) = split_name(&name);
        let mut elem = Elem {
            prefix,
            label,
            ..Elem::default()
        };
        let mut names: Vec<String> = Vec::new();
        let mut empty = false;
        while !self.seek_close_of_start_tag(&name, &mut empty)? {
            let (attribute, value) = self.attribute(&name)?;
            if names.contains(&attribute) {
                return self.scanner.fail(format!(
                    "Attribute \"{attribute}\" was already specified for element \"{name}\"."
                ));
            }
            let (prefix, key) = split_name(&attribute);
            if attribute == "xmlns" {
                elem.namespaces.push(Namespace {
                    prefix: None,
                    uri: value,
                });
            } else if prefix.as_deref() == Some("xmlns") {
                elem.namespaces.push(Namespace {
                    prefix: Some(key.into()),
                    uri: value,
                });
            } else {
                elem.attributes.push(Attribute {
                    prefix,
                    key,
                    value: value.into(),
                });
            }
            names.push(attribute);
            if names.len() > MAX_ATTRIBUTES {
                return self.scanner.fail(format!("JAXP00010002:  Element \"{name}\" has more than \"{MAX_ATTRIBUTES}\" attributes, \"{MAX_ATTRIBUTES}\" is the limit set by \"jdk.xml.elementAttributeLimit\"."));
            }
        }
        self.start_element(name, elem);
        if empty {
            self.scanner.markup_depth -= 1;
        }
        Ok(empty)
    }

    /// `seekCloseOfStartTag`: returns whether the start tag ends here.
    fn seek_close_of_start_tag(&mut self, name: &str, empty: &mut bool) -> Scan<bool> {
        let unterminated = || {
            format!(
                "Element type \"{name}\" must be followed by either attribute specifications, \">\" or \"/>\"."
            )
        };
        let saw_space = self.scanner.skip_spaces()?;
        let c = self.scanner.peek_char()?;
        if c == unit('>') {
            self.scanner.scan_char()?;
            return Ok(true);
        }
        if c == unit('/') {
            self.scanner.scan_char()?;
            if !self.scanner.skip_char(b'>')? {
                return self.scanner.fail(unterminated());
            }
            *empty = true;
            return Ok(true);
        }
        if !self.is_name_start(c) || !saw_space {
            return self.scanner.fail(unterminated());
        }
        Ok(false)
    }

    /// `scanAttribute`: scan `name = "value"` in the start tag of `elem`.
    fn attribute(&mut self, elem: &str) -> Scan<(String, String)> {
        let attribute = self.scanner.scan_name()?.unwrap_or_default();
        self.scanner.skip_spaces()?;
        if !self.scanner.skip_char(b'=')? {
            return self.scanner.fail(format!("Attribute name \"{attribute}\" associated with an element type \"{elem}\" must be followed by the ' = ' character."));
        }
        self.scanner.skip_spaces()?;
        let value = self.attribute_value(elem, &attribute)?;
        Ok((attribute, value))
    }

    /// `normalizeWhitespace`, called if the entity scanner has recorded the
    /// place of a tab or line end: make spaces of them in the literal just
    /// scanned. The scanner of XML 1.0 records the places anew for every
    /// literal. The one of XML 1.1 records only the line ends at which a
    /// run of a literal starts (never those of content) and never forgets
    /// them, and its `normalizeWhitespace` looks at the literal instead. So
    /// a line end in a value is always a space, and a tab stays a tab until
    /// a value of the document has had a line end, and is a space after it.
    fn normalize_white_space(&mut self) {
        let (start, length) = self.scanner.content;
        let end = start + length;
        if self.scanner.xml11 {
            if !self.scanner.white_space.is_empty() {
                for c in &mut self.scanner.ch[start..end] {
                    if chars::is_space(*c) {
                        *c = unit(' ');
                    }
                }
            }
            return;
        }
        for index in 0..self.scanner.white_space.len() {
            let place = self.scanner.white_space[index];
            if place < end {
                self.scanner.ch[place] = unit(' ');
            }
        }
    }

    /// `scanAttributeValue`: scan a quoted attribute value.
    fn attribute_value(&mut self, elem: &str, attribute: &str) -> Scan<String> {
        let quote = self.scanner.peek_char()?;
        if quote != unit('\'') && quote != unit('"') {
            return self.scanner.fail(format!("Open quote is expected for attribute \"{attribute}\" associated with an  element type  \"{elem}\"."));
        }
        self.scanner.scan_char()?;
        let mut c = self.scanner.scan_literal(quote)?;
        self.normalize_white_space();
        let mut value = self.scanner.content().to_vec();
        while c != Some(quote) {
            match c {
                Some(c) if c == unit('&') => {
                    self.scanner.skip_char(b'&')?;
                    if self.scanner.skip_char(b'#')? {
                        self.character_reference(&mut value)?;
                    } else {
                        value.push(unit(self.entity_reference(true)?));
                    }
                }
                Some(c) if c == unit('<') => {
                    return self.scanner.fail(format!("The value of attribute \"{attribute}\" associated with an element type \"{elem}\" must not contain the '<' character."));
                }
                Some(c) if c == unit('%') || c == unit(']') => {
                    self.scanner.scan_char()?;
                    value.push(c);
                }
                Some(c) if chars::is_high_surrogate(c) => self.surrogates(&mut value)?,
                Some(c) if self.is_invalid_literal(c) => {
                    return self.scanner.fail(format!(
                        "An invalid XML character (Unicode: 0x{c:x}) was found in the value of attribute \"{attribute}\" and element is \"{elem}\"."
                    ));
                }
                _ => {}
            }
            c = self.scanner.scan_literal(quote)?;
            self.normalize_white_space();
            value.extend_from_slice(self.scanner.content());
        }
        if self.scanner.scan_char()? != quote {
            return self.scanner.fail(format!("Close quote is expected for attribute \"{attribute}\" associated with an element type \"{elem}\"."));
        }
        Ok(text(&value))
    }

    /// Scan a reference to an entity, after its `&`, and return the
    /// character it names (`scanEntityReference`, and the same in
    /// `scanAttributeValue`).
    pub(super) fn entity_reference(&mut self, in_attribute: bool) -> Scan<char> {
        let Some(name) = self.scanner.scan_name()? else {
            return self
                .scanner
                .fail("The entity name must immediately follow the '&' in the entity reference.");
        };
        if !self.scanner.skip_char(b';')? {
            return self.scanner.fail(format!(
                "The reference to entity \"{name}\" must end with the ';' delimiter."
            ));
        }
        let c = match name.as_str() {
            "amp" => '&',
            "lt" => '<',
            "gt" => '>',
            "quot" => '"',
            "apos" => '\'',
            _ => {
                return self.scanner.fail(format!(
                    "The entity \"{name}\" was referenced, but not declared."
                ));
            }
        };
        // the JDK counts `&gt;` and `&quot;` in an attribute value twice, and
        // checks the limit each time
        let twice = in_attribute && matches!(c, '>' | '"');
        let counted = self.entity_references + 1 + usize::from(twice);
        self.entity_references = counted.min(MAX_ENTITY_REFERENCES + 1);
        if self.entity_references > MAX_ENTITY_REFERENCES {
            return self.scanner.fail(format!(
                "JAXP00010003: The length of entity \"[xml]\" is \"{}\" that exceeds the \"{}\" limit set by \"jdk.xml.maxGeneralEntitySizeLimit\".",
                grouped(self.entity_references),
                grouped(MAX_ENTITY_REFERENCES)
            ));
        }
        Ok(c)
    }

    /// `scanCharReferenceValue`: scan a character reference, after its
    /// `&#`, and append its character to `buffer`.
    pub(super) fn character_reference(&mut self, buffer: &mut Vec<u16>) -> Scan<()> {
        let hex = self.scanner.skip_char(b'x')?;
        let radix = if hex { 16 } else { 10 };
        let mut digits = String::new();
        loop {
            let c = self.scanner.peek_char()?;
            match char::from_u32(u32::from(c)).filter(|c| c.is_ascii() && c.is_digit(radix)) {
                Some(digit) => {
                    self.scanner.scan_char()?;
                    digits.push(digit);
                }
                None => break,
            }
        }
        if digits.is_empty() {
            return self.scanner.fail(if hex {
                "A hexadecimal representation must immediately follow the \"&#x\" in a character reference."
            } else {
                "A decimal representation must immediately follow the \"&#\" in a character reference."
            });
        }
        if !self.scanner.skip_char(b';')? {
            return self
                .scanner
                .fail("The character reference must end with the ';' delimiter.");
        }
        let valid = |code: u32| match u16::try_from(code) {
            Ok(c) if self.scanner.xml11 => chars::is_valid_11(c),
            Ok(c) => chars::is_valid(c),
            Err(_) => code <= 0x10FFFF,
        };
        // Java parses the digits as an `int`
        let c = i32::from_str_radix(&digits, radix)
            .ok()
            .and_then(|code| u32::try_from(code).ok())
            .filter(|&code| valid(code))
            .and_then(char::from_u32);
        let Some(c) = c else {
            let x = if hex { "x" } else { "" };
            return self.scanner.fail(format!(
                "Character reference \"&#{x}{digits}\" is an invalid XML character."
            ));
        };
        buffer.extend_from_slice(c.encode_utf16(&mut [0; 2]));
        Ok(())
    }

    /// `scanEndElement`: scan the end tag of the innermost element, after
    /// its `</`. Returns the markup depth after it.
    pub(super) fn end_element_tag(&mut self) -> Scan<i32> {
        let name = self
            .open
            .last()
            .map(|(name, _)| name.clone())
            .unwrap_or_default();
        if !self.scanner.skip_string(&name)? {
            return self.scanner.fail(format!("The element type \"{name}\" must be terminated by the matching end-tag \"</{name}>\"."));
        }
        self.scanner.skip_spaces()?;
        if !self.scanner.skip_char(b'>')? {
            return self.scanner.fail(format!(
                "The end-tag for element type \"{name}\" must end with a '>' delimiter."
            ));
        }
        self.scanner.markup_depth -= 2;
        self.end_element()?;
        Ok(self.scanner.markup_depth)
    }
}
