//! An XML reader that accepts and rejects documents as the parser behind
//! `scala.xml.XML.loadFile` does: the Xerces of the JDK, not namespace aware,
//! with document type declarations disallowed.
//!
//! The reference tool prints the exception of the parser, so the messages and
//! the line and column of each error follow the scanner of Xerces
//! (`XMLDocumentFragmentScannerImpl`, `XMLDocumentScannerImpl`, `XMLScanner`).

use super::chars;
use super::decode::{Decoded, Encoding};
use super::node::{Attribute, Elem, Namespace, Node, split_name};

/// Why a document could not be read.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ReadError {
    /// A `SAXParseException`: the document is not well formed
    Parse {
        /// The line of the error, from 1
        line: u32,
        /// The column of the error, from 1
        column: u32,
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
            } => format!(
                "org.xml.sax.SAXParseException; systemId: {system_id}; lineNumber: {line}; columnNumber: {column}; {message}"
            ),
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

type Result<T> = std::result::Result<T, ReadError>;

/// Where the scanner of content finds a character
const CONTENT: &str = "the element content of the document";
const NOT_BALANCED: &str = "XML document structures must start and end within the same entity.";
const COMMENT_START: &str = "Comment must start with \"<!--\".";
const DOCTYPE_DISALLOWED: &str = "DOCTYPE is disallowed when the feature \
    \"http://apache.org/xml/features/disallow-doctype-decl\" set to true.";

/// The number of characters that Xerces reads first.
const FIRST_CHUNK: usize = 32;

/// The number of characters of a version that Xerces reads when it looks for
/// the version of the document.
const DETECTED_VERSION_LENGTH: usize = 3;

/// The limit of the JDK on the depth of elements (`jdk.xml.maxElementDepth`).
const MAX_ELEMENT_DEPTH: usize = 100;

/// The limit of the JDK on the length of a name (`jdk.xml.maxXMLNameLimit`).
const MAX_NAME_LENGTH: usize = 1000;

/// The limit of the JDK on the number of attributes of an element
/// (`jdk.xml.elementAttributeLimit`).
const MAX_ATTRIBUTES: usize = 200;

/// `number` with a comma between groups of three digits, as Java formats it.
fn grouped(number: usize) -> String {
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

/// Checks an element at its end tag, where `scala.xml` constructs it.
fn finish(elem: &Elem) -> Result<()> {
    match elem.prefix.as_deref() {
        Some("") => Err(ReadError::EmptyPrefix),
        _ => Ok(()),
    }
}

/// Read the document in `bytes` and return its root element.
pub fn read(bytes: &[u8]) -> Result<Elem> {
    let (encoding, bom) = Encoding::detect(bytes);
    let mut reader = Reader {
        bytes,
        offset: bom,
        encoding,
        input: encoding.decode(&bytes[bom..], first_chunk(&bytes[bom..])),
        pos: 0,
        line: 1,
        column: 1,
        top_level: true,
        xml11: false,
        detecting_version: false,
        after_lone_return: false,
    };
    if reader.input.error.is_some() && reader.input.chars.len() < "<?xml".len() {
        // Xerces fails when it looks for an XML declaration
        reader.input.chars.clear();
    }
    reader.document()
}

/// The number of characters that Xerces reads first: [`FIRST_CHUNK`], or
/// the XML declaration if that is longer.
fn first_chunk(bytes: &[u8]) -> usize {
    let declaration = if bytes.starts_with(b"<?xml") {
        bytes.windows(2).position(|pair| pair == b"?>")
    } else {
        None
    };
    declaration.map_or(FIRST_CHUNK, |end| FIRST_CHUNK.max(end + 2))
}

fn is_space(c: char) -> bool {
    matches!(c, ' ' | '\t' | '\n' | '\r')
}

/// Whether `c` is a character of XML 1.0.
fn is_valid(c: char) -> bool {
    matches!(c, '\t' | '\n' | '\r' | ' '..='\u{D7FF}' | '\u{E000}'..='\u{FFFD}' | '\u{10000}'..)
}

/// Whether a character reference of XML 1.1 may name `c`.
fn is_valid_11(c: char) -> bool {
    matches!(c, '\u{1}'..='\u{D7FF}' | '\u{E000}'..='\u{FFFD}' | '\u{10000}'..)
}

/// Whether `c` may appear literally in a document of XML 1.1.
fn is_literal_11(c: char) -> bool {
    is_valid(c) && !matches!(c, '\u{7F}'..='\u{84}' | '\u{86}'..='\u{9F}')
}

/// The state of the scanner.
struct Reader<'a> {
    /// The bytes of the document
    bytes: &'a [u8],
    /// The offset in `bytes` of the first character of `input`
    offset: usize,
    encoding: Encoding,
    input: Decoded,
    /// The index in `input.chars` of the next character
    pos: usize,
    line: u32,
    column: u32,
    /// Whether the scanner is between the constructs of the prolog or of the
    /// trailing section, where the document may end
    top_level: bool,
    /// Whether the document declares XML 1.1
    xml11: bool,
    /// Whether the scanner is in the XML declaration, before the end of the
    /// version: there, the end of the document is an error without a location
    detecting_version: bool,
    /// Whether the last character was a carriage return in content that no
    /// line feed follows: Xerces does not count the column of the character
    /// after it
    after_lone_return: bool,
}

impl Reader<'_> {
    fn error<T>(&self, message: impl Into<String>) -> Result<T> {
        Err(ReadError::Parse {
            line: self.line,
            column: self.column,
            message: message.into(),
        })
    }

    /// The error for `c`, the next character, which is not a character of
    /// XML, found in `place`. Xerces reads an unpaired high surrogate of a
    /// UTF-16 document before it looks for the low one, and then reports it
    /// as found in content, whatever it was scanning.
    fn invalid_character<T>(&mut self, c: char, place: &str) -> Result<T> {
        let code = self.input.code(self.pos, c);
        let place = if (0xD800..0xDC00).contains(&code) {
            self.pos += 1;
            self.column += 1;
            self.peek_inside()?;
            CONTENT
        } else {
            place
        };
        self.error(format!(
            "An invalid XML character (Unicode: 0x{code:x}) was found in {place}."
        ))
    }

    /// The next character, `None` at the end of the document. Reading past
    /// the last well-formed byte sequence is the error of the decoder.
    fn peek(&self) -> Result<Option<char>> {
        match (self.input.chars.get(self.pos), &self.input.error) {
            (Some(&c), _) => Ok(Some(c)),
            (None, Some(message)) => self.error(message.clone()),
            (None, None) if self.detecting_version => Err(ReadError::PrematureEnd),
            (None, None) if self.top_level => Ok(None),
            (None, None) => self.error(NOT_BALANCED),
        }
    }

    /// The next character inside markup or content, where the end of the
    /// document is an error.
    fn peek_inside(&self) -> Result<char> {
        match self.peek()? {
            Some(c) => Ok(c),
            None => self.error(NOT_BALANCED),
        }
    }

    fn is_name_start(&self, c: char) -> bool {
        chars::is_name_start(c, self.xml11)
    }

    /// The next character, `None` at the end of the document, which is not
    /// an error here.
    fn peek_or_end(&self) -> Result<Option<char>> {
        match self.peek() {
            Err(ReadError::Parse { .. }) if self.at_end() => Ok(None),
            result => result,
        }
    }

    /// Whether the document ends here, without an error of the decoder.
    fn at_end(&self) -> bool {
        self.pos == self.input.chars.len() && self.input.error.is_none()
    }

    /// The error of the decoder, if the scanner has reached it: Xerces
    /// reads ahead before it reports some errors.
    fn decoder_error(&self) -> Result<()> {
        match &self.input.error {
            Some(message) if self.pos == self.input.chars.len() => self.error(message.clone()),
            _ => Ok(()),
        }
    }

    /// Reports the error of the decoder if one character is left before it
    /// and `run_start` holds: Xerces, when it starts to scan a run of
    /// character data with one character in its buffer, reads on before it
    /// counts the column of that character.
    fn lone_character_error(&self, run_start: bool) -> Result<()> {
        match &self.input.error {
            Some(message) if run_start && self.pos + 1 == self.input.chars.len() => {
                self.error(message.clone())
            }
            _ => Ok(()),
        }
    }

    /// Whether `c` ends a line.
    fn is_line_end(&self, c: char) -> bool {
        c == '\n' || c == '\r' || (self.xml11 && (c == '\u{85}' || c == '\u{2028}'))
    }

    /// Whether `c` may appear literally in the document.
    fn is_literal(&self, c: char) -> bool {
        if self.xml11 {
            is_literal_11(c)
        } else {
            is_valid(c)
        }
    }

    /// Consume the next character. A line end (`\n`, `\r\n`, `\r`) is one
    /// character, returned as `\n`.
    fn bump(&mut self) -> Result<Option<char>> {
        let Some(c) = self.peek()? else {
            return Ok(None);
        };
        self.pos += 1;
        if self.is_line_end(c) {
            if c == '\r' {
                let next = self.input.chars.get(self.pos).copied();
                if next == Some('\n') || (self.xml11 && next == Some('\u{85}')) {
                    self.pos += 1;
                }
            }
            self.line += 1;
            self.column = 1;
            self.after_lone_return = false;
            return Ok(Some('\n'));
        }
        if self.after_lone_return {
            self.after_lone_return = false;
        } else {
            self.column += u32::try_from(c.len_utf16()).unwrap_or(1);
        }
        Ok(Some(c))
    }

    /// Consume the next character of character data. Xerces reads ahead at a
    /// line end, so an error of the decoder after a line end comes before it.
    fn bump_data(&mut self) -> Result<Option<char>> {
        if self.pos + 1 == self.input.chars.len()
            && self.peek()?.is_some_and(|c| self.is_line_end(c))
            && let Some(message) = &self.input.error
        {
            return self.error(message.clone());
        }
        self.bump()
    }

    fn skip_char(&mut self, expected: char) -> Result<bool> {
        if self.peek()? == Some(expected) {
            self.bump()?;
            return Ok(true);
        }
        Ok(false)
    }

    /// Whether the input continues with `text`, which has no line end.
    fn looking_at(&self, text: &str) -> bool {
        let rest = &self.input.chars[self.pos..];
        text.chars().count() <= rest.len() && text.chars().zip(rest).all(|(a, &b)| a == b)
    }

    fn skip_string(&mut self, text: &str) -> Result<bool> {
        if !self.looking_at(text) {
            if let Some(message) = &self.input.error
                && self.input.chars.len() - self.pos < text.chars().count()
            {
                // Xerces reads ahead as far as the text is long
                return self.error(message.clone());
            }
            return Ok(false);
        }
        for _ in text.chars() {
            self.bump()?;
        }
        Ok(true)
    }

    fn skip_spaces(&mut self) -> Result<bool> {
        let mut skipped = false;
        while let Some(c) = self.peek()?.filter(|&c| is_space(c) || self.is_line_end(c)) {
            if self.detecting_version && self.is_line_end(c) {
                // Xerces looks for the version before it counts lines
                self.pos += 1;
                self.column += 1;
            } else {
                self.bump()?;
            }
            skipped = true;
        }
        Ok(skipped)
    }

    /// Scan a name; `None` if the input does not start with one.
    fn name(&mut self) -> Result<Option<String>> {
        if !self.peek()?.is_some_and(|c| self.is_name_start(c)) {
            return Ok(None);
        }
        let mut name = String::new();
        while let Some(c) = self
            .peek_or_end()?
            .filter(|&c| chars::is_name(c, self.xml11))
        {
            name.push(c);
            self.bump()?;
        }
        let length = name.chars().count();
        if length > MAX_NAME_LENGTH {
            return self.error(format!("JAXP00010005: The length of entity \"[xml]\" is \"{}\" that exceeds the \"{}\" limit set by \"jaxp.properties\".", grouped(length), grouped(MAX_NAME_LENGTH)));
        }
        Ok(Some(name))
    }

    fn document(&mut self) -> Result<Elem> {
        self.xml_declaration()?;
        let root = self.prolog()?;
        self.trailing_misc()?;
        Ok(root)
    }

    /// Scan the XML declaration, if the document starts with one.
    fn xml_declaration(&mut self) -> Result<()> {
        if !self.skip_string("<?xml")? {
            return Ok(());
        }
        self.top_level = false;
        self.detecting_version = true;
        if !self.peek()?.is_some_and(is_space) {
            self.detecting_version = false;
            // Xerces scans the text again as a processing instruction and
            // keeps the column it has reached
            self.pos = 0;
            return Ok(());
        }
        let mut state = DeclState::Version;
        let mut saw_space = self.skip_spaces()?;
        let mut encoding = None;
        let mut seen_any = false;
        while self.peek_inside()? != '?' {
            seen_any = true;
            let (name, value) = self.pseudo_attribute()?;
            self.detecting_version = false;
            match (state, name.as_str()) {
                (DeclState::Version, "version") => {
                    if !saw_space {
                        return self.error("White space is required before the version pseudo attribute in the XML declaration.");
                    }
                    self.xml11 = value == "1.1";
                    if value != "1.0" && !self.xml11 {
                        return self.error(format!(
                            "XML version \"{value}\" is not supported, only XML 1.0 is supported."
                        ));
                    }
                    state = DeclState::Encoding;
                }
                (DeclState::Version, _) => {
                    return self.error("The version is required in the XML declaration.");
                }
                (DeclState::Encoding, "encoding") => {
                    if !saw_space {
                        return self.error("White space is required before the encoding pseudo attribute in the XML declaration.");
                    }
                    encoding = Some(value);
                    state = DeclState::Standalone;
                }
                (DeclState::Encoding | DeclState::Standalone, "standalone") => {
                    if !saw_space {
                        return self.error("White space is required before the encoding pseudo attribute in the XML declaration.");
                    }
                    if value != "yes" && value != "no" {
                        return self.error(format!("The standalone document declaration value must be \"yes\" or \"no\", not \"{value}\"."));
                    }
                    state = DeclState::Done;
                }
                (DeclState::Encoding, _) => {
                    return self
                        .error("The encoding declaration is required in the text declaration.");
                }
                (DeclState::Standalone, _) => {
                    return self.error("The standalone name in XML declaration may be misspelled.");
                }
                (DeclState::Done, _) => {
                    return self.error("No more pseudo attributes are allowed.");
                }
            }
            saw_space = self.skip_spaces()?;
        }
        self.detecting_version = false;
        if !seen_any {
            return self.error("The version is required in the XML declaration.");
        }
        if !self.skip_char('?')? || !self.skip_char('>')? {
            return self.error("The XML declaration must end with \"?>\".");
        }
        match encoding {
            Some(name) => self.set_encoding(&name),
            None => Ok(()),
        }
    }

    /// Scan `name = "value"` in the XML declaration.
    fn pseudo_attribute(&mut self) -> Result<(String, String)> {
        let mut name = "";
        if self.detecting_version && self.skip_string("version")? {
            name = "version";
        }
        for known in ["version", "encoding", "standalone"] {
            if name.is_empty() && self.peek()? == known.chars().next() && self.skip_string(known)? {
                name = known;
            }
        }
        if name.is_empty() {
            return self.error("A pseudo attribute name is expected.");
        }
        let name = name.to_string();
        self.skip_spaces()?;
        if !self.skip_char('=')? {
            return self.error(format!(
                "The ' = ' character must follow \"{name}\" in the XML declaration."
            ));
        }
        self.skip_spaces()?;
        let quote = self.peek_inside()?;
        if quote != '\'' && quote != '"' {
            if self.detecting_version {
                // Xerces scans the start of the declaration again, in the
                // canonical form `<?xml version=`
                self.column = 15;
            }
            return self.error(format!(
                "The value following \"{name}\" in the XML declaration must be a quoted string."
            ));
        }
        self.bump()?;
        let mut value = String::new();
        loop {
            if self.detecting_version {
                let length = value.chars().count();
                self.xml11 = length == DETECTED_VERSION_LENGTH && value == "1.1";
                self.detecting_version = length <= DETECTED_VERSION_LENGTH;
            }
            let c = self.peek_inside()?;
            if c == quote {
                self.bump()?;
                if self.detecting_version {
                    self.decoder_error()?;
                }
                return Ok((name, value));
            }
            if !self.is_literal(c) {
                return self.invalid_character(c, "the XML declaration");
            }
            value.extend(self.bump()?);
        }
    }

    /// Switch to the encoding named in the XML declaration for the rest of
    /// the document.
    fn set_encoding(&mut self, name: &str) -> Result<()> {
        if matches!(self.encoding, Encoding::Utf16 { .. }) {
            return Ok(());
        }
        let valid_name = name.chars().next().is_some_and(|c| c.is_ascii_alphabetic())
            && name
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || matches!(c, '.' | '_' | '-'));
        if !valid_name {
            return self.error(format!("Invalid encoding name \"{name}\"."));
        }
        let Some(encoding) = Encoding::from_name(name) else {
            return Err(ReadError::UnsupportedEncoding(name.to_string()));
        };
        let consumed = &self.input.chars[..self.pos];
        self.offset += consumed.iter().map(|c| c.len_utf8()).sum::<usize>();
        let mut rest = &self.bytes[self.offset..];
        let mut encoding = encoding;
        if matches!(encoding, Encoding::Utf16 { .. }) && !name.to_ascii_uppercase().ends_with('E') {
            // The Java runtime looks for a byte order mark
            let (detected, bom) = Encoding::detect(rest);
            if bom == 2 {
                encoding = detected;
                rest = &rest[bom..];
            }
        }
        self.pos = 0;
        self.encoding = encoding;
        self.input = encoding.decode(rest, 0);
        Ok(())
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
                    value.push(self.reference()?);
                    run_start = true;
                }
                c if is_space(c) || self.is_line_end(c) => {
                    let lone_return =
                        c == '\r' && self.input.chars.get(self.pos + 1) != Some(&'\n');
                    self.lone_character_error(at_run_start)?;
                    run_start = self.is_line_end(c);
                    self.bump_data()?;
                    self.after_lone_return = lone_return;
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
    fn reference(&mut self) -> Result<char> {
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
        match name.as_str() {
            "amp" => Ok('&'),
            "lt" => Ok('<'),
            "gt" => Ok('>'),
            "quot" => Ok('"'),
            "apos" => Ok('\''),
            _ => self.error(format!(
                "The entity \"{name}\" was referenced, but not declared."
            )),
        }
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
                    text.push(self.reference()?);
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
                    text.extend(self.bump_data()?);
                    self.after_lone_return = true;
                }
                c => {
                    self.lone_character_error(at_run_start)?;
                    run_start = c == ']' || self.is_line_end(c);
                    text.extend(self.bump_data()?);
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

    /// Scan text up to `end`, which is consumed. `kind` names the construct
    /// in the message for an invalid character.
    fn until(&mut self, end: &str, kind: &str) -> Result<String> {
        let mut text = String::new();
        let mut first = true;
        loop {
            if self.skip_string(end)? {
                return Ok(text);
            }
            let c = self.peek_inside()?;
            if !self.is_literal(c) {
                return self.invalid_character(c, &format!("the {kind}"));
            }
            // Xerces scans in runs of line ends and of other characters. At
            // the start of a run, if fewer characters than `end` has are
            // left, it counts them as columns and reports the end of the
            // document.
            let rest = self.input.chars.len() - self.pos;
            let previous = match self.pos.checked_sub(1) {
                Some(previous) if !first => Some(self.is_line_end(self.input.chars[previous])),
                _ => None,
            };
            let run_start = previous != Some(self.is_line_end(c)) || rest == 1;
            if run_start
                && rest < end.chars().count()
                && self.input.error.is_none()
                && !self.after_carriage_return()
            {
                self.pos += rest;
                self.column += rest as u32;
                continue;
            }
            first = false;
            text.extend(self.bump_data()?);
        }
    }

    /// Whether the next character is the `\n` of a `\r\n`.
    fn after_carriage_return(&self) -> bool {
        self.pos > 0
            && self.input.chars[self.pos - 1] == '\r'
            && self.input.chars.get(self.pos) == Some(&'\n')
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

/// The pseudo attribute that the XML declaration expects next.
#[derive(Clone, Copy)]
enum DeclState {
    Version,
    Encoding,
    Standalone,
    Done,
}
