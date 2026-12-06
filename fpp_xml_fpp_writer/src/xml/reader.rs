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
        let text = std::mem::take(&mut self.text);
        if let Some((_, elem)) = self.open.last_mut() {
            elem.children.push(Node::Text(text));
        }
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
        self.open.push((name, elem));
    }

    /// The end of the innermost element, where `scala.xml` constructs it.
    fn end_element(&mut self) -> Scan<()> {
        self.flush_text();
        let Some((_, elem)) = self.open.pop() else {
            return Ok(());
        };
        if elem.prefix.as_deref() == Some("") {
            return Err(ReadError::EmptyPrefix.into());
        }
        match self.open.last_mut() {
            Some((_, parent)) => parent.children.push(Node::Elem(elem)),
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
                if !self.scanner.skip_string("--")? {
                    return self.scanner.fail(COMMENT_START);
                }
                self.comment()?;
            } else {
                self.scanner.skip_char(b'/')?;
                return self.scanner.fail(MARKUP);
            }
        }
    }

    /// `FragmentContentDriver.next`, from the name of the root element to
    /// its end. Elements nest without recursion, so that the depth of a
    /// document is not bounded by the stack.
    fn content(&mut self) -> Scan<()> {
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
                    self.push_node(Node::Comment(comment));
                    State::Content
                }
                State::ProcessingInstruction => {
                    let (target, data) = self.processing_instruction()?;
                    self.push_node(Node::ProcInstr { target, data });
                    State::Content
                }
                State::CData => {
                    let section = self.cdata()?;
                    // scala.xml drops an empty section, which still
                    // separates the text around it
                    self.flush_text();
                    if !section.is_empty() {
                        self.push_node(Node::PcData(section));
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
    fn start_of_markup(&mut self) -> Scan<State> {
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
    fn character_data(&mut self) -> Scan<State> {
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
    fn brackets(&mut self, c: Option<u16>) -> Scan<Option<u16>> {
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
    pub(super) fn surrogates(&mut self, buffer: &mut Vec<u16>) -> Scan<()> {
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

    /// `scanStartElement`: scan a start tag, at its name. Returns whether
    /// the element is empty (`/>`).
    fn start_element_tag(&mut self) -> Scan<bool> {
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
                    prefix: Some(key),
                    uri: value,
                });
            } else {
                elem.attributes.push(Attribute { prefix, key, value });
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
    /// literal. The one of XML 1.1 records only the line ends that start a
    /// literal and never forgets them, and its `normalizeWhitespace` looks
    /// at the literal instead: tabs stay until the first such line end of
    /// the document, and become spaces after it.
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
    fn entity_reference(&mut self, in_attribute: bool) -> Scan<char> {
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
    fn character_reference(&mut self, buffer: &mut Vec<u16>) -> Scan<()> {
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
    fn end_element_tag(&mut self) -> Scan<i32> {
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

    /// Scan text up to `delimiter` (`scanData` and the loop around it):
    /// `place` names the construct in the message for an invalid character.
    fn delimited(&mut self, delimiter: &str, place: &str, buffer: &mut Vec<u16>) -> Scan<()> {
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
    fn comment(&mut self) -> Scan<String> {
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
    fn cdata(&mut self) -> Scan<String> {
        let mut buffer = Vec::new();
        self.delimited("]]>", "CDATA section", &mut buffer)?;
        self.scanner.markup_depth -= 1;
        Ok(text(&buffer))
    }

    /// `scanPI`: scan a processing instruction, after its `<?`. Returns
    /// the target and the data.
    fn processing_instruction(&mut self) -> Scan<(String, String)> {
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

/// The expected values are the ones that the reference prints.
#[cfg(test)]
mod tests {
    use super::super::entity::MAX_NAME_LENGTH;
    use super::*;

    /// The location and message of the error for `bytes`.
    fn error(bytes: &[u8]) -> String {
        let exception = read(bytes).unwrap_err().exception("a.xml");
        let (_, location) = exception.split_once("a.xml; ").unwrap();
        location.to_string()
    }

    fn utf16(text: &str, big_endian: bool) -> Vec<u8> {
        let bytes = |unit: u16| {
            if big_endian {
                unit.to_be_bytes()
            } else {
                unit.to_le_bytes()
            }
        };
        std::iter::once(0xFEFF)
            .chain(text.encode_utf16())
            .flat_map(bytes)
            .collect()
    }

    #[test]
    fn malformed_input_in_delimited_text() {
        let cases: [(&[u8], i32); 8] = [
            (b"<a><!--xy\xff--></a>", 10),
            (b"<a><!--x\xff--></a>", 8),
            (b"<a><?p xy\xff?></a>", 10),
            (b"<!--xy\xff--><a/>", 7),
            (b"<a><![CDATA[xy\xff]]></a>", 13),
            (b"<a><![CDATA[xy]\xff]]></a>", 15),
            (b"<a><![CDATA[xyz\n\nab\xff]]></a>", 3),
            (b"<!--\na\xffcd\n-->\n<a/>", 1),
        ];
        for (bytes, column) in cases {
            let expected = format!("columnNumber: {column}; Invalid byte 1 of 1-byte");
            assert!(error(bytes).contains(&expected), "{}", error(bytes));
        }
    }

    #[test]
    fn carriage_returns_and_the_first_characters_read() {
        let content = [b"<enum name=\"E\">".as_slice(), &[b'\r'; 17], b"&bogus;"].concat();
        assert!(error(&content).starts_with("lineNumber: 18; columnNumber: 7; The entity"));
        let value = b"<enum name=\"E\"><item name=\"A\" comment=\"\r<\"/></enum>";
        assert!(error(value).starts_with("lineNumber: 2; columnNumber: 0; The value"));
    }

    #[test]
    fn a_name_that_fills_the_buffer() {
        let document = [b"<enum name=\"E\"><".as_slice(), &[b'a'; 9000]].concat();
        assert!(error(&document).starts_with(
            "lineNumber: 1; columnNumber: 17; JAXP00010005: The length of entity \"[xml]\" is \"8,192\""
        ));
    }

    #[test]
    fn references_in_attribute_values_count_twice() {
        let document = |count: usize| format!("<a b=\"{}\"/>", "&gt;".repeat(count)).into_bytes();
        assert!(read(&document(50_000)).is_ok());
        assert!(error(&document(50_001)).contains("is \"100,001\" that exceeds"));
    }

    #[test]
    fn ebcdic_is_detected() {
        // `<?xml version="1.0" encoding="IBM037"?><a/>` in IBM037
        let bytes = b"\x4C\x6F\xA7\x94\x93\x40\xA5\x85\x99\xA2\x89\x96\x95\x7E\x7F\xF1\x4B\xF0\x7F\x40\x85\x95\x83\x96\x84\x89\x95\x87\x7E\x7F\xC9\xC2\xD4\xF0\xF3\xF7\x7F\x6F\x6E\x4C\x81\x61\x6E";
        assert_eq!(read(bytes).unwrap().label, "a");
    }

    #[test]
    fn lone_carriage_returns_shift_the_column() {
        let cases: [(&[u8], &str); 5] = [
            (
                b"<enum name=\"E\">\r<item name=\"A\"/>\r\r  <item name=\"B\" </enum>",
                "lineNumber: 4; columnNumber: 16; Element type \"item\"",
            ),
            (
                b"<enum>\r\r\r\r\r<a b</enum>",
                "lineNumber: 6; columnNumber: 0; Attribute name \"b\"",
            ),
            (
                b"<enum>\r\r\r\r\r\r<a b</enum>",
                "lineNumber: 7; Attribute name \"b\"",
            ),
            (
                b"<enum>\r\r\r\r\r\r\r<a b</enum>",
                "lineNumber: 8; columnNumber: -2; Attribute name \"b\"",
            ),
            (
                b"<enum>\r\n\n<a b</enum>",
                "lineNumber: 3; columnNumber: 5; Attribute name \"b\"",
            ),
        ];
        for (document, expected) in cases {
            let error = error(document);
            assert!(error.starts_with(expected), "{error}");
        }
    }

    #[test]
    fn entity_references_are_limited() {
        let document = |references: &str| {
            format!("<enum name=\"E\"><comment>{references}</comment></enum>").into_bytes()
        };
        assert!(read(&document(&"&amp;".repeat(MAX_ENTITY_REFERENCES))).is_ok());
        let character_references = "&amp;".repeat(MAX_ENTITY_REFERENCES) + "&#65;";
        assert!(read(&document(&character_references)).is_ok());
        assert_eq!(
            error(&document(&"&amp;".repeat(MAX_ENTITY_REFERENCES + 1))),
            "lineNumber: 1; columnNumber: 500030; JAXP00010003: The length of entity \"[xml]\" \
             is \"100,001\" that exceeds the \"100,000\" limit set by \
             \"jdk.xml.maxGeneralEntitySizeLimit\"."
        );
        let attribute = format!(
            "<enum c=\"{}\">&gt;</enum>",
            "&lt;".repeat(MAX_ENTITY_REFERENCES)
        );
        assert!(error(attribute.as_bytes()).contains("JAXP00010003"));
    }

    #[test]
    fn jdk_limits() {
        let nested = "<a>".repeat(MAX_ELEMENT_DEPTH + 1);
        assert!(error(nested.as_bytes()).contains("JAXP00010006"));
        let name = format!("<{}/>", "a".repeat(MAX_NAME_LENGTH + 1));
        assert!(error(name.as_bytes()).contains("JAXP00010005"));
        let attributes: String = (0..=MAX_ATTRIBUTES)
            .map(|i| format!(" a{i}=\"\""))
            .collect();
        assert!(error(format!("<a{attributes}/>").as_bytes()).contains("JAXP00010002"));
    }

    #[test]
    fn cdata_sections_alone_in_an_element_get_spaces() {
        let cases = [
            (
                "<enum><![CDATA[a]]><![CDATA[b]]></enum>",
                "<enum><![CDATA[a]]> <![CDATA[b]]></enum>",
            ),
            (
                "<enum><![CDATA[a]]><![CDATA[]]><![CDATA[b]]></enum>",
                "<enum><![CDATA[a]]> <![CDATA[b]]></enum>",
            ),
            (
                "<enum><![CDATA[]]]]><![CDATA[>]]></enum>",
                "<enum><![CDATA[]]]]> <![CDATA[>]]></enum>",
            ),
            (
                "<enum><![CDATA[a]]><![CDATA[]]>x<![CDATA[b]]></enum>",
                "<enum><![CDATA[a]]>x<![CDATA[b]]></enum>",
            ),
            (
                "<enum><![CDATA[a]]><![CDATA[b]]>x</enum>",
                "<enum><![CDATA[a]]><![CDATA[b]]>x</enum>",
            ),
            (
                "<enum><![CDATA[a]]><!--c--><![CDATA[b]]></enum>",
                "<enum><![CDATA[a]]><!--c--><![CDATA[b]]></enum>",
            ),
            ("<enum>x<![CDATA[]]>y</enum>", "<enum>xy</enum>"),
        ];
        for (document, expected) in cases {
            let elem = read(document.as_bytes()).unwrap();
            assert_eq!(Node::Elem(elem).to_string(), expected);
        }
    }

    #[test]
    fn utf16_byte_order_mark_and_declaration() {
        let declared = |encoding: &str| {
            format!("<?xml version=\"1.0\" encoding=\"{encoding}\"?><enum name=\"E\"/>")
        };
        assert!(read(&utf16(&declared("UTF-16"), false)).is_ok());
        assert_eq!(
            error(&utf16(&declared("UTF-8"), false)),
            "lineNumber: 1; columnNumber: 40; The markup in the document preceding the root \
             element must be well-formed."
        );
        assert_eq!(
            error(&utf16(&declared("ISO-8859-1"), true)),
            "lineNumber: 1; columnNumber: 44; Content is not allowed in prolog."
        );
        let mut odd = utf16("<enum name=\"E\"/>", false);
        odd.push(b'\n');
        assert_eq!(
            error(&odd),
            "lineNumber: 1; columnNumber: 16; Expected byte 2 of 2-byte UTF-8 sequence."
        );
    }
}
