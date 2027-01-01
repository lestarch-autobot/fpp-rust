use crate::chars::{CR, FF, LF, SU, digit2int, is_identifier_part};
use crate::token::TokenKind::*;
use crate::token::{KeywordKind, Token, TokenKind};
use std::str::Chars;

/// A lexer error
#[derive(Debug, Clone)]
pub enum LexerError {
    /// Invalid token
    InvalidToken {
        /// The byte offset where the error starts
        pos: usize,
        /// The number of bytes the error covers
        len: usize,
        /// The error message
        msg: String,
        /// Notes that follow the message
        notes: Vec<String>,
        /// The uncaught Java exception (class and message) that the lexer of
        /// the reference ends with on this input, if it does not report an
        /// error
        reference_exception: Option<String>,
        /// Whether the lexer of the reference reports the error: it stops
        /// reading the text at some errors (see `Lexer::error_without_token`)
        reference_reports: bool,
        /// Whether the character is a lone `<` or `>`. The lexer has a token
        /// for it too ([`TokenKind::LeftAngle`], [`TokenKind::RightAngle`]),
        /// which is no error where it encloses a vector
        angle: bool,
    },
}

/// The scanner of FPP source text.
///
/// Iterating the lexer yields every token of the text, including the
/// whitespace, comments and invalid characters between the tokens of the
/// grammar, and collects the lexer errors in [`Lexer::errors`]. It does not
/// suppress newlines or compute the values of literals; `fpp_parser` does that
/// from the token texts.
///
/// The lexer reads the text one character at a time with `bump`, which
/// reduces a CR LF pair to an LF. [`Lexer::first`], [`Lexer::second`] and
/// [`Lexer::third`] look at the characters that follow without reading them.
pub struct Lexer<'a> {
    /// The byte offset of the next character to read
    pos: usize,
    /// The byte offset of the first character of the current token
    offset: usize,
    /// The initial space indent of the current multi-line string literal
    indent: u32,
    /// The next identifier is forced to not be a keyword
    reserved_word: bool,
    /// The text to scan
    content: &'a str,

    /// The characters that remain to be read
    chars: Chars<'a>,

    /// The errors found so far
    errors: Vec<LexerError>,

    /// Whether the lexer of the reference has a token at this point of the
    /// text: a token of the grammar, a newline or a comment was read
    reference_has_token: bool,
    /// Whether the lexer of the reference stopped reading the text
    reference_stopped: bool,
}

/// The character returned when looking past the end of the input
const EOF_CHAR: char = '\0';

/// Whether `c` may start an identifier
#[inline]
fn is_identifier_first(c: char) -> bool {
    matches!(c, 'A'..='Z' | '_' | 'a'..='z')
}

/// Whether `c` may follow the first character of an identifier
#[inline]
fn is_identifier_rest(c: char) -> bool {
    match c {
        c if is_identifier_first(c) => true,
        '0'..='9' => true,
        _ => false,
    }
}

impl<'a> Iterator for Lexer<'a> {
    type Item = Token;

    fn next(&mut self) -> Option<Self::Item> {
        self.reset_token();

        match self.fetch_token() {
            EOF => None,
            raw_kind => {
                self.reference_has_token |=
                    !matches!(raw_kind, Whitespace | Unknown | LeftAngle | RightAngle);
                let kind = match raw_kind {
                    Identifier => self.finish_ident(),
                    _ => raw_kind,
                };

                Some(Token {
                    kind,
                    len: self.pos - self.offset,
                })
            }
        }
    }
}

impl<'a> Lexer<'a> {
    /// Create a lexer for `content`
    pub fn new(content: &'a str) -> Lexer<'a> {
        let chars = content.chars();
        Lexer {
            pos: 0,
            offset: 0,
            indent: 0,
            content,
            chars,
            reserved_word: false,
            errors: vec![],
            reference_has_token: false,
            reference_stopped: false,
        }
    }

    /// The errors found in the tokens read so far, in the order of the input
    pub fn errors(&self) -> impl Iterator<Item = &LexerError> {
        self.errors.iter()
    }

    /// Generate an error at the current token
    fn error<T: Into<String>>(&mut self, msg: T) {
        self.error_at(self.offset, self.pos - self.offset, msg, vec![])
    }

    /// Generate an error at the current token, where the lexer of the
    /// reference reports the error and sets no token (`Lexer.scala`: a lone
    /// `<` or `>`, a string without its closing quote). Its caller gets the
    /// token before the error again. At the start of the text that is the
    /// end of the input, which ends the list of tokens, so it reports no
    /// later error of the text. After a token, it goes on (and the
    /// repeated token is not seen, since the errors end the tool).
    fn error_without_token<T: Into<String>>(&mut self, msg: T) {
        self.error(msg);
        self.reference_stopped |= !self.reference_has_token;
    }

    /// Generate the error of a lone `<` or `>`
    fn angle_error(&mut self, msg: &str) {
        self.error_without_token(msg);
        if let Some(LexerError::InvalidToken { angle, .. }) = self.errors.last_mut() {
            *angle = true;
        }
    }

    /// Generate an error covering `len` bytes at `pos`
    fn error_at<T: Into<String>>(&mut self, pos: usize, len: usize, msg: T, notes: Vec<String>) {
        self.errors.push(LexerError::InvalidToken {
            pos,
            len,
            msg: msg.into(),
            notes,
            reference_exception: None,
            reference_reports: !self.reference_stopped,
            angle: false,
        })
    }

    /// Record that the lexer of the reference does not report the last
    /// error: it ends with the uncaught Java exception `exception`
    fn reference_exception(&mut self, exception: String) {
        if let Some(LexerError::InvalidToken {
            reference_exception,
            ..
        }) = self.errors.last_mut()
        {
            *reference_exception = Some(exception);
        }
    }

    /// Finish up construction of identifier
    fn finish_ident(&self) -> TokenKind {
        if self.reserved_word {
            Identifier
        } else {
            match KeywordKind::get(&self.content[self.offset..self.pos]) {
                Some(keyword) => Keyword(keyword),
                None => Identifier,
            }
        }
    }

    /// Read the next token and return its kind
    fn fetch_token(&mut self) -> TokenKind {
        let first_char = match self.bump() {
            Some(c) => c,
            None => return EOF,
        };

        match first_char {
            // Skip whitespace
            ' ' => {
                self.eat_while(|c| c == ' ');
                Whitespace
            }

            // A form feed is whitespace that does not join a run of newlines,
            // so it is a token of its own
            FF => Whitespace,

            // The reference implementation reads this character as the end of
            // the input: the rest of the text is not part of the model
            SU => {
                self.eat_while(|_| true);
                Whitespace
            }

            '$' => {
                // Reserved words (identifier that overlaps a keyword)
                if is_identifier_first(self.first()) {
                    self.reserved_word = true;
                    self.fetch_ident_rest()
                } else {
                    self.error("invalid usage of '$', expected identifier");
                    Unknown
                }
            }

            // Identifier or keyword
            'A'..='Z' | 'a'..='z' | '_' => self.fetch_ident_rest(),

            // Numeric literal
            '0' => {
                let base = match self.first() {
                    'x' | 'X' => {
                        self.bump();
                        16
                    }
                    _ => 10,
                };

                if base != 10 && digit2int(self.first(), base).is_none() {
                    // A prefix without digits is not a number: no later
                    // stage sees it
                    self.error("invalid literal number");
                    // The reference goes on to read a number without digits
                    self.reference_has_token = true;
                    return Unknown;
                }

                self.fetch_number(base)
            }

            // More numeric literals
            '1'..='9' => self.fetch_number(10),

            // Escaped newline
            '\\' => {
                // Absorb spaces until newline
                self.eat_while(|c| c == ' ');
                if self.first() != LF {
                    let start = self.pos;
                    self.eat_while(|c| c != LF);
                    if start < self.pos {
                        // Point at the characters that follow the backslash
                        self.error_at(
                            start,
                            self.pos - start,
                            "expected line continuation",
                            vec![],
                        );
                    } else {
                        // The input ends after the backslash
                        self.error("expected line continuation");
                    }
                    if self.is_at_end() {
                        // `CharArrayReader.nextChar` of the reference reads
                        // past the end of the input
                        self.reference_exception(format!(
                            "java.lang.ArrayIndexOutOfBoundsException: \
                             Index -2147483648 out of bounds for length {}",
                            self.content.encode_utf16().count()
                        ));
                    }
                }

                // Skip the newline
                self.bump();
                Whitespace
            }

            // String literals
            '"' => {
                if self.first() == '"' {
                    if self.second() == '"' {
                        self.bump();
                        self.bump();

                        // Skip the initial newline if it exists
                        if self.first() == LF {
                            self.bump();
                        }

                        self.indent = self.fetch_string_lit_multi_indent();
                        self.fetch_string_lit_multi()
                    } else {
                        // Empty string literal
                        self.bump();
                        LiteralString
                    }
                } else {
                    self.fetch_string_lit_single()
                }
            }

            // Fractional floating
            '.' => {
                // Check if this is actually part of a float
                if self.first().is_ascii_digit() {
                    self.fetch_fraction()
                } else {
                    Dot
                }
            }

            // Line comment
            '#' => {
                self.eat_line_comment();
                Comment
            }

            // Newline
            LF => {
                self.eat_while(|c| c == LF);
                Eol
            }

            '@' => {
                let kind = if self.first() == '<' {
                    self.bump();
                    PostAnnotation
                } else {
                    PreAnnotation
                };

                self.fetch_annotation_rest();
                kind
            }

            // Token Symbols
            '*' => Star,

            '-' => {
                if self.first() == '>' {
                    self.bump();
                    RightArrow
                } else if self.first() == '-' {
                    self.bump();
                    MinusMinus
                } else {
                    Minus
                }
            }

            '+' => Plus,
            '/' => Slash,

            '<' => {
                if self.first() == '<' {
                    self.bump();
                    ShiftLeft
                } else {
                    self.angle_error("'<'");
                    LeftAngle
                }
            }

            '>' => {
                if self.first() == '>' {
                    self.bump();
                    ShiftRight
                } else {
                    self.angle_error("'>'");
                    RightAngle
                }
            }

            '=' => Equals,
            ';' => Semi,
            ':' => Colon,
            ',' => Comma,
            '(' => LeftParen,
            '{' => LeftCurly,
            ')' => RightParen,
            '}' => RightCurly,
            '[' => LeftSquare,
            ']' => RightSquare,

            ch => {
                // Generate a special error message for tab characters
                // These are especially tricky and also somewhat common
                let notes = if ch == '\t' {
                    vec![
                        "embedded tab characters are not allowed in FPP source files\n\
                         try configuring your editor to convert tabs to spaces"
                            .to_string(),
                    ]
                } else {
                    vec![]
                };

                // Print out the unicode value, in case the console can't
                // display it as a character. As the reference implementation
                // does, report each UTF-16 code unit of the character.
                for unit in ch.encode_utf16(&mut [0; 2]) {
                    let msg = format!("unicode value {unit}, hex 0x{unit:x}");
                    self.error_at(self.offset, self.pos - self.offset, msg, notes.clone());
                }
                Unknown
            }
        }
    }

    /// Read the rest of a line comment
    fn eat_line_comment(&mut self) {
        self.eat_while(|c| c != LF && c != SU);
    }

    /// Read the rest of an identifier
    fn fetch_ident_rest(&mut self) -> TokenKind {
        // Valid identifier characters
        self.eat_while(is_identifier_rest);
        Identifier
    }

    /// Read the rest of an annotation, up to the end of the line. An
    /// end-of-input character ends the annotation as a newline does and
    /// belongs to it.
    fn fetch_annotation_rest(&mut self) {
        self.eat_while(|c| c != LF && c != SU);
        if self.first() == SU {
            self.bump();
        }
    }

    /// Compute the initial space indent
    fn fetch_string_lit_multi_indent(&mut self) -> u32 {
        let mut indent = 0;
        while self.first() == ' ' {
            self.bump();
            indent += 1;
        }

        indent
    }

    /// Read the rest of a multi-line string literal
    fn fetch_string_lit_multi(&mut self) -> TokenKind {
        loop {
            match self.bump() {
                // Search for the closing triple quote
                Some('"') => {
                    if self.first() == '"' && self.second() == '"' {
                        self.bump();
                        self.bump();
                        return LiteralMultilineString {
                            indent: self.indent,
                        };
                    }
                }

                Some('\\') => {
                    // Skip over escaped character
                    self.bump();
                }

                Some(_) => {}

                None => {
                    // The literal runs to the end of the input; report it at its
                    // opening quotes
                    self.error_at(self.offset, 3, "unclosed multi-line string literal", vec![]);
                    // `CharBuffer.append` of the reference grows without bound
                    self.reference_exception(
                        "java.lang.NegativeArraySizeException: -2147483648".to_string(),
                    );
                    return LiteralMultilineString {
                        indent: self.indent,
                    };
                }
            }
        }
    }

    /// Read the rest of a single-line string literal
    fn fetch_string_lit_single(&mut self) -> TokenKind {
        loop {
            // A single-line string ends at a newline or an end-of-input
            // character, unless a backslash escapes it
            if matches!(self.first(), LF | SU) || self.is_at_end() {
                self.error_without_token("missing string double quote closure");
                // The end-of-input character belongs to the literal it ends
                if self.first() == SU {
                    self.bump();
                }
                return LiteralString;
            }

            match self.bump() {
                // Search for the closing quote
                Some('"') => return LiteralString,

                // Skip over the escaped character, which may be a newline
                Some('\\') => {
                    self.bump();
                }

                _ => {}
            }
        }
    }

    /// Read a number whose base is `base`
    fn fetch_number(&mut self, base: u32) -> TokenKind {
        self.eat_while(|ch| digit2int(ch, base).is_some());

        match self.first() {
            '.' if base == 10 => {
                self.bump();
                self.fetch_fraction()
            }

            // Exponential
            'e' | 'E' if base == 10 => self.fetch_fraction(),

            _ => LiteralInt,
        }
    }

    /// Read the fractional part and exponent of a floating point number if one is
    /// present
    fn fetch_fraction(&mut self) -> TokenKind {
        self.eat_while(|c| c.is_ascii_digit());

        if matches!(self.first(), 'e' | 'E') {
            let lookahead = match self.second() {
                '+' | '-' => self.third(),
                c => c,
            };

            if lookahead.is_ascii_digit() {
                self.bump();
                if matches!(self.first(), '+' | '-') {
                    self.bump();
                }

                self.eat_while(|c| c.is_ascii_digit());
            }
        }

        self.check_no_letter();
        LiteralFloat
    }

    /// Check that no letter follows a floating point number. The message is
    /// capitalized in the Scala lexer, unlike the one of a hexadecimal literal.
    fn check_no_letter(&mut self) {
        let ch = self.first();
        if is_identifier_part(ch) && ch >= ' ' && !self.is_at_end() {
            // Cover the literal and the letter that ends it
            self.error_at(
                self.offset,
                self.pos - self.offset + ch.len_utf8(),
                "Invalid literal number",
                vec![],
            );
        }
    }

    /// The text that remains to be read
    pub fn as_str(&self) -> &'a str {
        self.chars.as_str()
    }

    /// Peeks the character `n` positions ahead without consuming anything,
    /// replacing CR;LF by LF.
    /// If requested position doesn't exist, `EOF_CHAR` is returned.
    fn peek_char(&self, n: usize) -> char {
        let mut chars = self.chars.clone();
        let mut ch = EOF_CHAR;
        for _ in 0..=n {
            ch = match chars.next() {
                None => return EOF_CHAR,
                Some(CR) if chars.as_str().starts_with(LF) => {
                    chars.next();
                    LF
                }
                Some(c) => c,
            }
        }

        ch
    }

    /// Peeks the next symbol from the input stream without consuming it.
    /// If requested position doesn't exist, `EOF_CHAR` is returned.
    /// However, getting `EOF_CHAR` doesn't always mean actual end of file,
    /// it should be checked with the `is_at_end` method.
    pub fn first(&self) -> char {
        self.peek_char(0)
    }

    /// Peeks the second symbol from the input stream without consuming it.
    pub fn second(&self) -> char {
        self.peek_char(1)
    }

    /// Peeks the third symbol from the input stream without consuming it.
    pub fn third(&self) -> char {
        self.peek_char(2)
    }

    /// Checks if there is nothing more to consume.
    pub fn is_at_end(&self) -> bool {
        self.chars.as_str().is_empty()
    }

    /// Reset the per-token state for the token that starts at the current position
    fn reset_token(&mut self) {
        self.offset = self.pos;
        self.indent = 0;
        self.reserved_word = false;
    }

    /// Advance one character; reducing CR;LF pairs to just LF
    fn bump(&mut self) -> Option<char> {
        let c = self.chars.next()?;
        self.pos += c.len_utf8();

        if c == CR && self.chars.as_str().starts_with(LF) {
            self.chars.next();
            self.pos += LF.len_utf8();
            return Some(LF);
        }

        Some(c)
    }

    /// Eats symbols while predicate returns true or until the end of file is reached.
    fn eat_while(&mut self, mut predicate: impl FnMut(char) -> bool) {
        while predicate(self.first()) && !self.is_at_end() {
            self.bump();
        }
    }
}
