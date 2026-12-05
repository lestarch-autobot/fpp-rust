//! An XML reader that accepts and rejects documents as the parser behind
//! `scala.xml.XML.loadFile` does: the Xerces of the JDK, not namespace aware,
//! with document type declarations disallowed.
//!
//! The reference tool prints the exception of the parser, so the messages and
//! the line and column of each error follow the scanner of Xerces
//! (`XMLDocumentFragmentScannerImpl`, `XMLDocumentScannerImpl`, `XMLScanner`).

use super::node::{Attribute, Elem, Namespace, Node, split_name};
use super::scanner::{CONTENT, NOT_BALANCED, Reader, grouped, is_space, is_valid, is_valid_11};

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
    /// A `SAXParseException` without a location: the document ends inside
    /// the start of an XML declaration
    PrematureEnd,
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
            ReadError::PrematureEnd => {
                "org.xml.sax.SAXParseException; Premature end of file.".to_string()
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

/// Checks an element at its end tag, where `scala.xml` constructs it.
fn finish(elem: &Elem) -> Result<()> {
    match elem.prefix.as_deref() {
        Some("") => Err(ReadError::EmptyPrefix),
        _ => Ok(()),
    }
}

/// Read the document in `bytes` and return its root element.
pub fn read(bytes: &[u8]) -> Result<Elem> {
    Reader::new(bytes).document()
}

impl Reader<'_> {
    fn document(&mut self) -> Result<Elem> {
        self.xml_declaration()?;
        let root = self.prolog()?;
        self.trailing_misc()?;
        Ok(root)
    }

    /// Scan the comments and processing instructions before the root element,
    /// then the root element.
    fn prolog(&mut self) -> Result<Elem> {
        loop {
            self.top_level = true;
            self.skip_spaces()?;
            match self.peek()? {
                None => return self.error("Premature end of file."),
                Some('<') => {}
                Some('&') => {
                    self.bump()?;
                    return self.error("Reference is not allowed in prolog.");
                }
                Some(_) => return self.error("Content is not allowed in prolog."),
            }
            self.top_level = false;
            self.bump()?;
            match self.peek_inside()? {
                '?' => {
                    self.bump()?;
                    self.processing_instruction()?;
                }
                '!' => {
                    self.bump()?;
                    if self.skip_char('-')? {
                        self.comment_start()?;
                        self.comment()?;
                    } else if self.skip_string("DOCTYPE")? {
                        return self.error(DOCTYPE_DISALLOWED);
                    } else {
                        return self.error("The markup in the document preceding the root element must be well-formed.");
                    }
                }
                c if self.is_name_start(c) => return self.element(),
                _ => {
                    return self.error("The markup in the document preceding the root element must be well-formed.");
                }
            }
        }
    }

    /// Scan the second `-` of the start of a comment, after `<!-`.
    fn comment_start(&mut self) -> Result<()> {
        if !self.skip_char('-')? {
            return self.error(COMMENT_START);
        }
        Ok(())
    }

    /// Scan the comments and processing instructions after the root element.
    fn trailing_misc(&mut self) -> Result<()> {
        const MARKUP: &str =
            "The markup in the document following the root element must be well-formed.";
        loop {
            self.top_level = true;
            self.skip_spaces()?;
            match self.peek()? {
                None => return Ok(()),
                Some('<') => {}
                Some(_) => return self.error("Content is not allowed in trailing section."),
            }
            self.top_level = false;
            self.bump()?;
            match self.peek_inside()? {
                '?' => {
                    self.bump()?;
                    self.processing_instruction()?;
                }
                '!' => {
                    self.bump()?;
                    if !self.skip_string("--")? {
                        return self.error(COMMENT_START);
                    }
                    self.comment()?;
                }
                '/' => {
                    self.bump()?;
                    return self.error(MARKUP);
                }
                _ => return self.error(MARKUP),
            }
        }
    }

    /// Scan an element, after its `<`. Elements nest without recursion, so
    /// that the depth of a document is not bounded by the stack.
    fn element(&mut self) -> Result<Elem> {
        let mut open: Vec<(String, Elem)> = Vec::new();
        loop {
            // Start tag
            let name = self.name()?.unwrap_or_default();
            let depth = open.len() + 1;
            if depth > MAX_ELEMENT_DEPTH {
                return self.error(format!("JAXP00010006: The element \"{name}\" has a depth of \"{depth}\" that exceeds the limit \"{MAX_ELEMENT_DEPTH}\" set by \"jdk.xml.maxElementDepth\"."));
            }
            let (prefix, label) = split_name(&name);
            let mut elem = Elem {
                prefix,
                label,
                ..Elem::default()
            };
            let is_empty = self.start_tag(&name, &mut elem)?;
            if let Some((_, parent)) = open.last() {
                elem.scope = parent.namespaces.clone();
                elem.scope.extend(parent.scope.iter().cloned());
            }
            elem.normalize_attributes();
            if is_empty {
                finish(&elem)?;
                match open.last_mut() {
                    Some((_, parent)) => parent.children.push(Node::Elem(elem)),
                    None => return Ok(elem),
                }
            } else {
                open.push((name, elem));
            }
            // Content, up to the next start tag
            loop {
                let Some((name, elem)) = open.last_mut() else {
                    return self.error(NOT_BALANCED);
                };
                let name = name.clone();
                match self.content(&name, &mut elem.children)? {
                    Content::StartTag => break,
                    Content::EndTag => {
                        let Some((_, elem)) = open.pop() else {
                            return self.error(NOT_BALANCED);
                        };
                        finish(&elem)?;
                        match open.last_mut() {
                            Some((_, parent)) => parent.children.push(Node::Elem(elem)),
                            None => return Ok(elem),
                        }
                    }
                }
            }
        }
    }

    /// Scan the attributes and the end of a start tag. Returns whether the
    /// element is empty (`/>`).
    fn start_tag(&mut self, name: &str, elem: &mut Elem) -> Result<bool> {
        let unterminated = || {
            format!(
                "Element type \"{name}\" must be followed by either attribute specifications, \">\" or \"/>\"."
            )
        };
        let mut names: Vec<String> = Vec::new();
        loop {
            let saw_space = self.skip_spaces()?;
            match self.peek_inside()? {
                '>' => {
                    self.bump()?;
                    return Ok(false);
                }
                '/' => {
                    self.bump()?;
                    if !self.skip_char('>')? {
                        return self.error(unterminated());
                    }
                    return Ok(true);
                }
                c if !self.is_name_start(c) || !saw_space => return self.error(unterminated()),
                _ => {}
            }
            let attribute = self.name()?.unwrap_or_default();
            self.skip_spaces()?;
            if !self.skip_char('=')? {
                return self.error(format!("Attribute name \"{attribute}\" associated with an element type \"{name}\" must be followed by the ' = ' character."));
            }
            self.skip_spaces()?;
            let value = self.attribute_value(name, &attribute)?;
            if names.contains(&attribute) {
                return self.error(format!(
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
                return self.error(format!("JAXP00010002:  Element \"{name}\" has more than \"{MAX_ATTRIBUTES}\" attributes, \"{MAX_ATTRIBUTES}\" is the limit set by \"jdk.xml.elementAttributeLimit\"."));
            }
        }
    }

    /// Scan a quoted attribute value and normalize its white space.
    fn attribute_value(&mut self, elem: &str, attribute: &str) -> Result<String> {
        let quote = self.peek_inside()?;
        if quote != '\'' && quote != '"' {
            return self.error(format!("Open quote is expected for attribute \"{attribute}\" associated with an  element type  \"{elem}\"."));
        }
        self.bump()?;
        let mut value = String::new();
        let mut run_start = true;
        loop {
            let at_run_start = std::mem::replace(&mut run_start, false);
            match self.peek_inside()? {
                c if c == quote => {
                    self.bump()?;
                    return Ok(value);
                }
                '<' => {
                    return self.error(format!("The value of attribute \"{attribute}\" associated with an element type \"{elem}\" must not contain the '<' character."));
                }
                '&' => {
                    self.bump()?;
                    value.push(self.reference(true)?);
                    run_start = true;
                }
                c if is_space(c) || self.is_line_end(c) => {
                    let lone_return =
                        c == '\r' && self.input.chars.get(self.pos + 1) != Some(&'\n');
                    self.lone_character_error(at_run_start)?;
                    run_start = self.is_line_end(c);
                    let start = self.pos;
                    self.bump_data()?;
                    if run_start {
                        self.count_line_end(start, lone_return);
                    }
                    value.push(' ');
                }
                c if !self.is_literal(c) => {
                    return self.invalid_character(
                        c,
                        &format!(
                            "the value of attribute \"{attribute}\" and element is \"{elem}\""
                        ),
                    );
                }
                c => {
                    self.lone_character_error(at_run_start)?;
                    self.bump()?;
                    value.push(c);
                }
            }
        }
    }

    /// Scan a reference, after its `&`, and return the character it names.
    fn reference(&mut self, in_attribute: bool) -> Result<char> {
        if self.skip_char('#')? {
            return self.character_reference();
        }
        let Some(name) = self.name()? else {
            return self
                .error("The entity name must immediately follow the '&' in the entity reference.");
        };
        if !self.skip_char(';')? {
            return self.error(format!(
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
                return self.error(format!(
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
            return self.error(format!(
                "JAXP00010003: The length of entity \"[xml]\" is \"{}\" that exceeds the \"{}\" limit set by \"jdk.xml.maxGeneralEntitySizeLimit\".",
                grouped(self.entity_references),
                grouped(MAX_ENTITY_REFERENCES)
            ));
        }
        Ok(c)
    }

    /// Scan a character reference, after its `&#`.
    fn character_reference(&mut self) -> Result<char> {
        let hex = self.skip_char('x')?;
        let radix = if hex { 16 } else { 10 };
        let mut digits = String::new();
        while let Some(c) = self.peek()?.filter(|c| c.is_digit(radix)) {
            digits.push(c);
            self.bump()?;
        }
        if digits.is_empty() {
            return self.error(if hex {
                "A hexadecimal representation must immediately follow the \"&#x\" in a character reference."
            } else {
                "A decimal representation must immediately follow the \"&#\" in a character reference."
            });
        }
        if !self.skip_char(';')? {
            return self.error("The character reference must end with the ';' delimiter.");
        }
        let c = u32::from_str_radix(&digits, radix)
            .ok()
            .and_then(char::from_u32)
            .filter(|&c| {
                if self.xml11 {
                    is_valid_11(c)
                } else {
                    is_valid(c)
                }
            });
        match c {
            Some(c) => Ok(c),
            None => {
                let x = if hex { "x" } else { "" };
                self.error(format!(
                    "Character reference \"&#{x}{digits}\" is an invalid XML character."
                ))
            }
        }
    }

    /// Scan the content of the element `name` up to its end tag or the start
    /// of a child element, appending the nodes to `children`.
    fn content(&mut self, name: &str, children: &mut Vec<Node>) -> Result<Content> {
        const MARKUP: &str =
            "The content of elements must consist of well-formed character data or markup.";
        let mut text = String::new();
        let flush = |text: &mut String, children: &mut Vec<Node>| {
            if !text.is_empty() {
                children.push(Node::Text(std::mem::take(text)));
            }
        };
        let mut run_start = true;
        loop {
            let at_run_start = std::mem::replace(&mut run_start, true);
            match self.peek_inside()? {
                '<' => {
                    self.bump()?;
                    match self.peek_inside()? {
                        '/' => {
                            self.bump()?;
                            flush(&mut text, children);
                            self.end_tag(name)?;
                            return Ok(Content::EndTag);
                        }
                        '?' => {
                            self.bump()?;
                            flush(&mut text, children);
                            children.push(self.processing_instruction()?);
                        }
                        '!' => {
                            self.bump()?;
                            if self.skip_char('-')? {
                                flush(&mut text, children);
                                self.comment_start()?;
                                children.push(self.comment()?);
                            } else if self.skip_string("[CDATA[")? {
                                // scala.xml drops an empty section, which still
                                // separates the text around it
                                flush(&mut text, children);
                                let section = self.cdata()?;
                                if section != Node::PcData(String::new()) {
                                    children.push(section);
                                }
                            } else if self.skip_string("DOCTYPE")? {
                                return Err(ReadError::DoctypeInContent);
                            } else {
                                return self.error(MARKUP);
                            }
                        }
                        c if self.is_name_start(c) => {
                            flush(&mut text, children);
                            return Ok(Content::StartTag);
                        }
                        _ => return self.error(MARKUP),
                    }
                }
                '&' => {
                    self.bump()?;
                    text.push(self.reference(false)?);
                }
                ']' if self.looking_at("]]>") => {
                    self.skip_string("]]>")?;
                    return self.error("The character sequence \"]]>\" must not appear in content unless used to mark the end of a CDATA section.");
                }
                c if !self.is_literal(c) => {
                    return self.invalid_character(c, CONTENT);
                }
                '\r' if self.input.chars.get(self.pos + 1) != Some(&'\n') => {
                    self.lone_character_error(at_run_start)?;
                    let start = self.pos;
                    text.extend(self.bump_data()?);
                    self.count_line_end(start, true);
                }
                c => {
                    self.lone_character_error(at_run_start)?;
                    run_start = c == ']' || self.is_line_end(c);
                    let start = self.pos;
                    text.extend(self.bump_data()?);
                    if self.is_line_end(c) {
                        self.count_line_end(start, false);
                    }
                }
            }
        }
    }

    /// Scan the end tag of the element `name`, after its `</`.
    fn end_tag(&mut self, name: &str) -> Result<()> {
        if !self.skip_string(name)? {
            return self.error(format!("The element type \"{name}\" must be terminated by the matching end-tag \"</{name}>\"."));
        }
        self.skip_spaces()?;
        if !self.skip_char('>')? {
            return self.error(format!(
                "The end-tag for element type \"{name}\" must end with a '>' delimiter."
            ));
        }
        Ok(())
    }

    /// Scan a comment, after its `<!--`.
    fn comment(&mut self) -> Result<Node> {
        let text = self.until("--", "comment")?;
        if !self.skip_char('>')? {
            return self.error("The string \"--\" is not permitted within comments.");
        }
        Ok(Node::Comment(text))
    }

    /// Scan a CDATA section, after its `<![CDATA[`.
    fn cdata(&mut self) -> Result<Node> {
        Ok(Node::PcData(self.until("]]>", "CDATA section")?))
    }

    /// Scan a processing instruction, after its `<?`.
    fn processing_instruction(&mut self) -> Result<Node> {
        let Some(target) = self.name()? else {
            return self
                .error("The processing instruction must begin with the name of the target.");
        };
        if target.eq_ignore_ascii_case("xml") {
            return self.error(
                "The processing instruction target matching \"[xX][mM][lL]\" is not allowed.",
            );
        }
        if !self.skip_spaces()? {
            if self.skip_string("?>")? {
                let data = String::new();
                return Ok(Node::ProcInstr { target, data });
            }
            return self.error(
                "White space is required between the processing instruction target and data.",
            );
        }
        let data = self.until("?>", "processing instruction")?;
        Ok(Node::ProcInstr { target, data })
    }
}

/// What ended a run of element content.
enum Content {
    /// The `<` of a child element, which is consumed
    StartTag,
    /// The end tag of the element, which is consumed
    EndTag,
}

/// The expected values are the ones that the reference prints.
#[cfg(test)]
mod tests {
    use super::super::scanner::MAX_NAME_LENGTH;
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
