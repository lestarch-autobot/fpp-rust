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

//! An XML reader that accepts and rejects documents as the parser behind
//! `scala.xml.XML.loadFile` does: the Xerces of the JDK, not namespace aware,
//! with document type declarations disallowed.
//!
//! The reference tool prints the exception of the parser, so the messages and
//! the line and column of each error follow the scanner of Xerces
//! (`XMLDocumentFragmentScannerImpl`, `XMLDocumentScannerImpl`, `XMLScanner`).

use super::chars;
use super::entity::{Scan, Scanner, Stop, grouped, text};
use super::node::{Attribute, Elem, Namespace, Node, split_name};

mod content;
mod tags;

/// Why a document could not be read.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ReadError {
    /// A `SAXParseException`: the document is not well formed
    Parse {
        /// The line of the error, from 1
        line: u32,
        /// The column of the error, from 1 unless Xerces miscounts it
        column: i32,
        /// The message of Xerces
        message: String,
    },
    /// A `SAXParseException` without a location: an error while Xerces
    /// looks for the version of the document, before it has a locator
    Unlocated(String),
    /// The `SAXException` of Xerces for a document type declaration inside
    /// an element
    DoctypeInContent,
    /// The encoding declaration names an encoding that is not supported
    UnsupportedEncoding(String),
    /// The `IllegalArgumentException` of `scala.xml` for an element whose
    /// name starts with `:`
    EmptyPrefix,
}

impl ReadError {
    /// The text of the exception that the reference prints: `system_id`
    /// identifies the document, e.g. `file:/dir/a.xml`.
    pub fn exception(&self, system_id: &str) -> String {
        match self {
            ReadError::Parse {
                line,
                column,
                message,
            } => {
                // Java leaves out a column of -1, its value for "unknown"
                let column = match column {
                    -1 => String::new(),
                    column => format!(" columnNumber: {column};"),
                };
                format!(
                    "org.xml.sax.SAXParseException; systemId: {system_id}; lineNumber: {line};{column} {message}"
                )
            }
            ReadError::Unlocated(message) => {
                format!("org.xml.sax.SAXParseException; {message}")
            }
            ReadError::DoctypeInContent => {
                "org.xml.sax.SAXException: Scanner State 24 not Recognized ".to_string()
            }
            ReadError::UnsupportedEncoding(name) => {
                format!("java.io.UnsupportedEncodingException: {name}")
            }
            ReadError::EmptyPrefix => {
                "java.lang.IllegalArgumentException: prefix of zero length, use null instead"
                    .to_string()
            }
        }
    }
}

pub(super) type Result<T> = std::result::Result<T, ReadError>;

pub(super) const PREMATURE_EOF: &str = "Premature end of file.";

const COMMENT_START: &str = "Comment must start with \"<!--\".";
const DOCTYPE_DISALLOWED: &str = "DOCTYPE is disallowed when the feature \
    \"http://apache.org/xml/features/disallow-doctype-decl\" set to true.";

// The limits below are the defaults of JDK 24 and later (the reference is
// built with JDK 25; JDK 21 has larger ones): they move with the JDK of the
// reference.

/// The limit of the JDK on the depth of elements (`jdk.xml.maxElementDepth`).
const MAX_ELEMENT_DEPTH: usize = 100;

/// The limit of the JDK on the number of attributes of an element
/// (`jdk.xml.elementAttributeLimit`).
const MAX_ATTRIBUTES: usize = 200;

/// The references to predefined entities that the Java runtime accepts in a
/// document (`jdk.xml.maxGeneralEntitySizeLimit`: each expands to one
/// character)
const MAX_ENTITY_REFERENCES: usize = 100_000;

/// Read the document in `bytes` and return its root element.
pub fn read(bytes: &[u8]) -> Result<Elem> {
    let mut document = match Scanner::new(bytes) {
        Ok(scanner) => Document::new(scanner),
        Err(Stop::Error(error)) => return Err(error),
        Err(Stop::Eof) => return Err(ReadError::Unlocated(PREMATURE_EOF.to_string())),
    };
    document.determine_version()?;
    // `XMLDeclDriver`, `PrologDriver` and `ContentDriver` report the end of
    // the document as an error where the scanner is
    let scanned = (|| {
        document.xml_declaration()?;
        document.prolog()?;
        document.content()
    })();
    match scanned {
        Ok(()) => {}
        Err(Stop::Error(error)) => return Err(error),
        Err(Stop::Eof) => return Err(document.scanner.error(PREMATURE_EOF)),
    }
    // `TrailingMiscDriver`: the end of the document ends the scan
    match document.trailing_misc() {
        Err(Stop::Error(error)) => return Err(error),
        Err(Stop::Eof) if document.scanner.markup_depth != 0 => {
            return Err(document.scanner.error(PREMATURE_EOF));
        }
        Ok(()) | Err(Stop::Eof) => {}
    }
    document
        .root
        .ok_or_else(|| document.scanner.error(PREMATURE_EOF))
}

/// The state of the scanner of content (`SCANNER_STATE_*`).
#[derive(Clone, Copy, PartialEq, Eq)]
enum State {
    Content,
    StartOfMarkup,
    StartElementTag,
    CharacterData,
    EndElementTag,
    Comment,
    ProcessingInstruction,
    CData,
    Reference,
    RootElement,
}

/// The document scanner (`XMLDocumentScannerImpl` and its base classes) and
/// the tree that `scala.xml` builds from its events.
pub(super) struct Document<'a> {
    pub(super) scanner: Scanner<'a>,
    /// The open elements with their names as written, innermost last
    open: Vec<(String, Elem)>,
    /// The character data since the last node (the buffer of `scala.xml`)
    text: String,
    root: Option<Elem>,
    /// The references to predefined entities read so far
    entity_references: usize,
}

const fn unit(c: char) -> u16 {
    c as u16
}

impl<'a> Document<'a> {
    fn new(scanner: Scanner<'a>) -> Document<'a> {
        Document {
            scanner,
            open: Vec::new(),
            text: String::new(),
            root: None,
            entity_references: 0,
        }
    }

    // The events of the document, as the handler of `scala.xml` takes them

    /// Make a text node of the character data collected so far.
    fn flush_text(&mut self) {
        if self.text.is_empty() {
            return;
        }
        if let Some((_, elem)) = self.open.last_mut() {
            elem.children.push(Node::Text(self.text.as_str().into()));
        }
        self.text.clear();
    }

    fn push_node(&mut self, node: Node) {
        self.flush_text();
        if let Some((_, elem)) = self.open.last_mut() {
            elem.children.push(node);
        }
    }

    fn start_element(&mut self, name: String, mut elem: Elem) {
        self.flush_text();
        if let Some((_, parent)) = self.open.last() {
            elem.scope = parent.namespaces.clone();
            elem.scope.extend(parent.scope.iter().cloned());
        }
        elem.normalize_attributes();
        elem.attributes.shrink_to_fit();
        self.open.push((name, elem));
    }

    /// The end of the innermost element, where `scala.xml` constructs it.
    fn end_element(&mut self) -> Scan<()> {
        self.flush_text();
        let Some((_, mut elem)) = self.open.pop() else {
            return Ok(());
        };
        elem.children.shrink_to_fit();
        if elem.prefix.as_deref() == Some("") {
            return Err(ReadError::EmptyPrefix.into());
        }
        match self.open.last_mut() {
            Some((_, parent)) => parent.children.push(Node::Elem(Box::new(elem))),
            None => self.root = Some(elem),
        }
        Ok(())
    }

    // The scanner

    fn is_name_start(&self, c: u16) -> bool {
        chars::is_name_start_unit(c, self.scanner.xml11)
            || (self.scanner.xml11 && chars::is_name_high_surrogate_11(c))
    }

    /// `isInvalidLiteral`: whether `c` may not appear literally.
    pub(super) fn is_invalid_literal(&self, c: u16) -> bool {
        if self.scanner.xml11 {
            !chars::is_valid_literal_11(c)
        } else {
            !chars::is_valid(c)
        }
    }

    /// `PrologDriver`: scan the comments and processing instructions before
    /// the root element, up to the name of the root element.
    fn prolog(&mut self) -> Scan<()> {
        const MARKUP: &str =
            "The markup in the document preceding the root element must be well-formed.";
        loop {
            self.scanner.skip_spaces()?;
            if !self.scanner.skip_char(b'<')? {
                if self.scanner.skip_char(b'&')? {
                    return self.scanner.fail("Reference is not allowed in prolog.");
                }
                return self.scanner.fail("Content is not allowed in prolog.");
            }
            self.scanner.markup_depth += 1;
            let c = self.scanner.peek_char()?;
            if self.is_name_start(c) {
                return Ok(());
            } else if self.scanner.skip_char(b'!')? {
                if self.scanner.skip_char(b'-')? {
                    if !self.scanner.skip_char(b'-')? {
                        return self.scanner.fail(COMMENT_START);
                    }
                    self.comment()?;
                } else if self.scanner.skip_string("DOCTYPE")? {
                    return self.scanner.fail(DOCTYPE_DISALLOWED);
                } else {
                    return self.scanner.fail(MARKUP);
                }
            } else if self.scanner.skip_char(b'?')? {
                self.processing_instruction()?;
            } else {
                return self.scanner.fail(MARKUP);
            }
        }
    }

    /// `TrailingMiscDriver`: scan the comments and processing instructions
    /// after the root element.
    fn trailing_misc(&mut self) -> Scan<()> {
        const MARKUP: &str =
            "The markup in the document following the root element must be well-formed.";
        loop {
            self.scanner.skip_spaces()?;
            if !self.scanner.skip_char(b'<')? {
                self.scanner.peek_char()?;
                return self
                    .scanner
                    .fail("Content is not allowed in trailing section.");
            }
            self.scanner.markup_depth += 1;
            if self.scanner.skip_char(b'?')? {
                self.processing_instruction()?;
            } else if self.scanner.skip_char(b'!')? {
                if !self.scanner.skip_trailing_comment_start()? {
                    return self.scanner.fail(COMMENT_START);
                }
                self.comment()?;
            } else {
                self.scanner.skip_char(b'/')?;
                return self.scanner.fail(MARKUP);
            }
        }
    }
}

#[cfg(test)]
mod tests;
