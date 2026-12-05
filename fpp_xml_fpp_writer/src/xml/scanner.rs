//! The characters of a document as the scanner of Xerces
//! (`XMLEntityScanner`) reads them: the position of each, the line ends, the
//! names, and the text up to a delimiter.
//!
//! Xerces reads a document into a buffer in blocks, and where a block ends
//! shows in the line and column of some errors; the rules for that are here.

use super::chars;
use super::decode::{self, Decoded, Encoding};
use super::reader::{ReadError, Result};

/// Where the scanner of content finds a character
pub(super) const CONTENT: &str = "the element content of the document";
pub(super) const NOT_BALANCED: &str =
    "XML document structures must start and end within the same entity.";

/// The number of characters that Xerces reads first.
const FIRST_CHUNK: usize = 32;

/// The limit of the JDK on the length of a name (`jdk.xml.maxXMLNameLimit`).
pub(super) const MAX_NAME_LENGTH: usize = 1000;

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

/// The number of code units that Xerces reads first from a document with a
/// byte order mark of `bom` bytes: what the first [`FIRST_CHUNK`] bytes
/// hold, or the XML declaration if that is longer.
fn first_chunk(bytes: &[u8], bom: usize, encoding: Encoding) -> usize {
    let width = match encoding {
        Encoding::Utf16 { .. } => 2,
        _ => 1,
    };
    // The declaration is in characters of US-ASCII: look at every byte of
    // UTF-8 and at every other byte of UTF-16
    let skip = match encoding {
        Encoding::Utf16 { big_endian: true } => 1,
        _ => 0,
    };
    let text: Vec<u8> = bytes[bom..]
        .iter()
        .skip(skip)
        .step_by(width)
        .copied()
        .collect();
    let declaration = if text.starts_with(b"<?xml") {
        text.windows(2).position(|pair| pair == b"?>")
    } else {
        None
    };
    let first = match encoding {
        Encoding::Utf16 { .. } => (FIRST_CHUNK - bom) / width,
        _ => FIRST_CHUNK,
    };
    declaration.map_or(first, |end| first.max(end + 2))
}

pub(super) fn is_space(c: char) -> bool {
    matches!(c, ' ' | '\t' | '\n' | '\r')
}

/// Whether `c` is a character of XML 1.0.
pub(super) fn is_valid(c: char) -> bool {
    matches!(c, '\t' | '\n' | '\r' | ' '..='\u{D7FF}' | '\u{E000}'..='\u{FFFD}' | '\u{10000}'..)
}

/// Whether a character reference of XML 1.1 may name `c`.
pub(super) fn is_valid_11(c: char) -> bool {
    matches!(c, '\u{1}'..='\u{D7FF}' | '\u{E000}'..='\u{FFFD}' | '\u{10000}'..)
}

/// Whether `c` may appear literally in a document of XML 1.1.
pub(super) fn is_literal_11(c: char) -> bool {
    is_valid(c) && !matches!(c, '\u{7F}'..='\u{84}' | '\u{86}'..='\u{9F}')
}

/// The state of the scanner.
pub(super) struct Reader<'a> {
    /// The bytes of the document
    pub(super) bytes: &'a [u8],
    /// The offset in `bytes` of the first character of `input`
    pub(super) offset: usize,
    pub(super) encoding: Encoding,
    pub(super) input: Decoded,
    /// The index in `input.chars` of the next character
    pub(super) pos: usize,
    pub(super) line: u32,
    pub(super) column: i32,
    /// Whether the scanner is between the constructs of the prolog or of the
    /// trailing section, where the document may end
    pub(super) top_level: bool,
    /// Whether the document declares XML 1.1
    pub(super) xml11: bool,
    /// Whether the scanner is in the XML declaration, before the end of the
    /// version: there, the end of the document is an error without a location
    pub(super) detecting_version: bool,
    /// The carriage returns that no line feed follows in the run of line
    /// ends just read in content: Xerces counts each as two line ends, so
    /// the column after the run is that much too small
    pub(super) lone_returns: u32,
    /// The number of characters that Xerces reads first.
    pub(super) first_chunk: usize,
    /// The references to predefined entities read so far
    pub(super) entity_references: usize,
}

impl<'a> Reader<'a> {
    /// A scanner at the start of the document in `bytes`.
    pub(super) fn new(bytes: &'a [u8]) -> Reader<'a> {
        let (encoding, bom) = Encoding::detect(bytes);
        let first_chunk = first_chunk(bytes, bom, encoding);
        let mut reader = Reader {
            bytes,
            offset: bom,
            encoding,
            input: encoding.decode(&bytes[bom..], first_chunk),
            first_chunk,
            pos: 0,
            line: 1,
            column: 1,
            top_level: true,
            xml11: false,
            detecting_version: false,
            lone_returns: 0,
            entity_references: 0,
        };
        if reader.input.error.is_some() && reader.input.chars.len() < "<?xml".len() {
            // Xerces fails when it looks for an XML declaration
            reader.input.chars.clear();
        }
        reader
    }
}

impl Reader<'_> {
    pub(super) fn error<T>(&self, message: impl Into<String>) -> Result<T> {
        Err(ReadError::Parse {
            line: self.line,
            column: self.column - i32::try_from(self.lone_returns).unwrap_or(0),
            message: message.into(),
        })
    }

    /// Count the line end that was consumed at `start`, in an attribute value
    /// or in content, for the column. `XMLEntityScanner.normalizeNewlines`
    /// subtracts the lone carriage returns of a run of line ends from the
    /// column (it counts each twice), except those before a line end that
    /// ends the characters that Xerces reads first: there it starts again.
    pub(super) fn count_line_end(&mut self, start: usize, lone_return: bool) {
        if start + 1 == self.first_chunk {
            self.lone_returns = 0;
        }
        self.lone_returns += u32::from(lone_return);
    }

    /// The error for `c`, the next character, which is not a character of
    /// XML, found in `place`. Xerces reads an unpaired high surrogate of a
    /// UTF-16 document before it looks for the low one, and then reports it
    /// as found in content, whatever it was scanning.
    pub(super) fn invalid_character<T>(&mut self, c: char, place: &str) -> Result<T> {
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
    pub(super) fn peek(&self) -> Result<Option<char>> {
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
    pub(super) fn peek_inside(&self) -> Result<char> {
        match self.peek()? {
            Some(c) => Ok(c),
            None => self.error(NOT_BALANCED),
        }
    }

    pub(super) fn is_name_start(&self, c: char) -> bool {
        chars::is_name_start(c, self.xml11)
    }

    /// The next character, `None` at the end of the document, which is not
    /// an error here.
    pub(super) fn peek_or_end(&self) -> Result<Option<char>> {
        match self.peek() {
            Err(ReadError::Parse { .. }) if self.at_end() => Ok(None),
            result => result,
        }
    }

    /// Whether the document ends here, without an error of the decoder.
    pub(super) fn at_end(&self) -> bool {
        self.pos == self.input.chars.len() && self.input.error.is_none()
    }

    /// The error of the decoder, if the scanner has reached it: Xerces
    /// reads ahead before it reports some errors.
    pub(super) fn decoder_error(&self) -> Result<()> {
        match &self.input.error {
            Some(message) if self.pos == self.input.chars.len() => self.error(message.clone()),
            _ => Ok(()),
        }
    }

    /// Reports the error of the decoder if one character is left before it
    /// and `run_start` holds: Xerces, when it starts to scan a run of
    /// character data with one character in its buffer, reads on before it
    /// counts the column of that character.
    pub(super) fn lone_character_error(&self, run_start: bool) -> Result<()> {
        match &self.input.error {
            Some(message) if run_start && self.pos + 1 == self.input.chars.len() => {
                self.error(message.clone())
            }
            _ => Ok(()),
        }
    }

    /// Whether `c` ends a line.
    pub(super) fn is_line_end(&self, c: char) -> bool {
        c == '\n' || c == '\r' || (self.xml11 && (c == '\u{85}' || c == '\u{2028}'))
    }

    /// Whether `c` may appear literally in the document.
    pub(super) fn is_literal(&self, c: char) -> bool {
        if self.xml11 {
            is_literal_11(c)
        } else {
            is_valid(c)
        }
    }

    /// Consume the next character. A line end (`\n`, `\r\n`, `\r`) is one
    /// character, returned as `\n`.
    pub(super) fn bump(&mut self) -> Result<Option<char>> {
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
            return Ok(Some('\n'));
        }
        let width = i32::try_from(c.len_utf16()).unwrap_or(1);
        let lone_returns = std::mem::take(&mut self.lone_returns);
        self.column += width - i32::try_from(lone_returns).unwrap_or(0);
        Ok(Some(c))
    }

    /// Consume the next character of character data. Xerces reads ahead at a
    /// line end, so an error of the decoder after a line end comes before it.
    pub(super) fn bump_data(&mut self) -> Result<Option<char>> {
        if self.pos + 1 == self.input.chars.len()
            && self.peek()?.is_some_and(|c| self.is_line_end(c))
            && let Some(message) = &self.input.error
        {
            return self.error(message.clone());
        }
        self.bump()
    }

    pub(super) fn skip_char(&mut self, expected: char) -> Result<bool> {
        if self.peek()? == Some(expected) {
            self.bump()?;
            return Ok(true);
        }
        Ok(false)
    }

    /// Whether the input continues with `text`, which has no line end.
    pub(super) fn looking_at(&self, text: &str) -> bool {
        let rest = &self.input.chars[self.pos..];
        text.chars().count() <= rest.len() && text.chars().zip(rest).all(|(a, &b)| a == b)
    }

    pub(super) fn skip_string(&mut self, text: &str) -> Result<bool> {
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

    pub(super) fn skip_spaces(&mut self) -> Result<bool> {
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
    pub(super) fn name(&mut self) -> Result<Option<String>> {
        if !self.peek()?.is_some_and(|c| self.is_name_start(c)) {
            return Ok(None);
        }
        let mut name = String::new();
        let mut length = 0;
        let start = self.column;
        loop {
            // Xerces advances the column once it has the whole name
            let next = self.peek_or_end().map_err(|error| match error {
                ReadError::Parse { line, message, .. } => ReadError::Parse {
                    line,
                    column: start,
                    message,
                },
                error => error,
            })?;
            let Some(c) = next.filter(|&c| chars::is_name(c, self.xml11)) else {
                break;
            };
            name.push(c);
            length += c.len_utf16();
            self.bump()?;
            if length == decode::CHUNK {
                // Xerces (`XMLEntityScanner.checkBeforeLoad`) checks the
                // part of a name that fills its buffer, before it advances
                // the column
                self.column = start;
                break;
            }
        }
        if length > MAX_NAME_LENGTH {
            return self.error(format!("JAXP00010005: The length of entity \"[xml]\" is \"{}\" that exceeds the \"{}\" limit set by \"jaxp.properties\".", grouped(length), grouped(MAX_NAME_LENGTH)));
        }
        Ok(Some(name))
    }

    /// Report the malformed sequence after the decoded characters if Xerces
    /// (`XMLEntityScanner.scanData`) reads it before it scans `c` in text
    /// that `end` ends: it reads as far ahead as `end` is long when it is
    /// called, and where `end` may start.
    pub(super) fn read_ahead(&self, c: char, end: &str, first: bool) -> Result<()> {
        let Some(message) = &self.input.error else {
            return Ok(());
        };
        // a call of `scanData` scans line ends, then other characters
        // and returns after line ends that leave a single character
        let rest = self.input.chars.len() - self.pos;
        let call_start = first
            || self.is_line_end(c) != self.is_line_end(self.input.chars[self.pos - 1])
                && (self.is_line_end(c) || rest == 1);
        if (call_start || end.starts_with(c)) && rest < end.chars().count() {
            return self.error(message.clone());
        }
        Ok(())
    }

    /// in the message for an invalid character.
    pub(super) fn until(&mut self, end: &str, kind: &str) -> Result<String> {
        let mut text = String::new();
        let mut first = true;
        loop {
            if self.looking_at(end) {
                self.skip_string(end)?;
                return Ok(text);
            }
            let c = self.peek_inside()?;
            self.read_ahead(c, end, first)?;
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
                self.column += rest as i32;
                continue;
            }
            first = false;
            text.extend(self.bump_data()?);
        }
    }

    /// Whether the next character is the `\n` of a `\r\n`.
    pub(super) fn after_carriage_return(&self) -> bool {
        self.pos > 0
            && self.input.chars[self.pos - 1] == '\r'
            && self.input.chars.get(self.pos) == Some(&'\n')
    }
}
