use crate::token::Token;
use fpp_core::{BytePos, Diagnostic, Level, SourceFile, Span};
use fpp_lexer::{Lexer, LexerError, TokenKind};
use std::collections::VecDeque;

mod vectors;

pub use fpp_core::INVALID_TOKEN_PREFIX;

/// The cursor over the tokens of a file.
///
/// The cursor pulls the tokens of `fpp_lexer` through the rules for newlines:
/// it drops whitespace and comments, folds a run of newlines into one
/// end-of-line token, drops the newlines after a token that eats them and
/// before a closing token, and gives each token its string value.
pub struct Cursor<'a> {
    /// The tokens the lexer produced for the whole file that have not been
    /// pulled through the cursor
    tokens: VecDeque<fpp_lexer::Token>,

    /// The lexer errors that have not been emitted
    errors: Vec<LexerError>,

    /// The lexer only tells us the length of the next tokens
    /// We need to track the current position in the file
    pos: usize,

    /// File contents
    content: &'a str,

    /// The source file we are parsing
    file: SourceFile,

    /// The span of the `include` that brought in this file
    include_span: Option<Span>,

    /// Lexing lookahead which still needs to be pulled through the cursor
    lookahead: Option<fpp_lexer::Token>,

    /// Whether the last token pulled has a newline at its end
    after_newline: bool,

    /// Where the text of the last token pulled begins
    first: usize,
}

/// A token of the grammar among the text of its file: what the cursor read
/// to make it. The text between two tokens is skipped by the grammar.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct GrammarToken {
    /// The kind of the token
    pub kind: TokenKind,
    /// The offset of the token, as the parser reports it
    pub start: BytePos,
    /// Where the text of the token begins. It differs from `start` for an
    /// end of line that is a carriage return and a line feed.
    pub first: BytePos,
    /// Where the text of the token ends: after the token itself and the
    /// newlines, comments and whitespace that it absorbs
    pub end: BytePos,
}

impl<'a> Cursor<'a> {
    /// Lex the whole file
    pub(crate) fn new(
        source_file: SourceFile,
        content: &'a str,
        include_span: Option<Span>,
    ) -> Cursor<'a> {
        let mut lexer = Lexer::new(content);
        let mut tokens: VecDeque<_> = lexer.by_ref().collect();
        let errors = lexer.errors().cloned().collect();
        let errors = vectors::read(&mut tokens, content, errors);

        Cursor {
            tokens,
            errors,
            pos: 0,
            content,
            file: source_file,
            include_span,
            lookahead: None,
            after_newline: false,
            first: 0,
        }
    }

    /// The tokens of the file that are left
    pub(crate) fn tokens(&mut self) -> Vec<Token> {
        std::iter::from_fn(|| self.next()).collect()
    }

    /// The tokens of the file that are left, and what the cursor read for
    /// each: the lossless syntax tree puts the rest of the text around them
    pub(crate) fn tokens_in_text(&mut self) -> (Vec<Token>, Vec<GrammarToken>) {
        let mut in_text = Vec::new();
        let tokens = std::iter::from_fn(|| {
            let token = self.next()?;
            in_text.push(GrammarToken {
                kind: token.kind,
                start: token.start,
                first: self.first as BytePos,
                end: self.pos as BytePos,
            });
            Some(token)
        })
        .collect();
        (tokens, in_text)
    }

    /// Emit the lexer errors of the file. Returns whether there are any.
    pub(crate) fn emit_errors(&mut self) -> bool {
        let errors = std::mem::take(&mut self.errors);
        let has_errors = !errors.is_empty();
        for err in errors {
            let LexerError::InvalidToken {
                pos,
                len,
                msg,
                notes,
                reference_exception,
                reference_reports,
                angle: _,
            } = err;
            let diagnostic = Diagnostic::new(
                Span::new(self.file, pos as BytePos, len as BytePos, self.include_span),
                Level::Error,
                format!("{INVALID_TOKEN_PREFIX}{msg}"),
            );

            let diagnostic = notes
                .into_iter()
                .fold(diagnostic, |diagnostic, note| diagnostic.note(note));
            let diagnostic = match reference_exception {
                Some(exception) => diagnostic.reference_exception(exception),
                None => diagnostic,
            };
            if reference_reports {
                diagnostic
            } else {
                diagnostic.unreported_by_reference()
            }
            .emit();
        }
        has_errors
    }

    /// Read through all whitespace, comments, and newlines until another token is reached
    /// This does not update any state of the current token
    /// Return the token we reached (or None if EOF)
    fn eat_newlines(&mut self) -> Option<fpp_lexer::Token> {
        loop {
            let token = self.tokens.pop_front()?;
            match token.kind {
                // Skip whitespace (a line continuation or a form feed is
                // whitespace that ends the run)
                TokenKind::Eol => {
                    self.pos += token.len;
                    self.after_newline = true;
                }
                TokenKind::Whitespace if !self.content[self.pos..].starts_with(['\\', '\x0c']) => {
                    self.pos += token.len;
                }
                // Skip comments
                TokenKind::Comment => {
                    self.pos += token.len;
                    self.after_newline = true;
                }
                _ => return Some(token),
            }
        }
    }

    /// The end-of-line token for the run of newlines and comments that starts at
    /// `start`. It is located where a syntax error at an end of line is
    /// reported: at the comment that starts the run, or else at its first
    /// newline character.
    fn eol_token(&self, start: usize) -> Token {
        let rest = &self.content[start..];
        let (loc, len) = if rest.starts_with('#') {
            (start, 0)
        } else if rest.starts_with("\r\n") {
            (start + 1, 1)
        } else {
            (start, 1)
        };
        Token::new(
            TokenKind::Eol,
            None,
            self.file,
            loc as BytePos,
            len,
            self.include_span,
        )
    }

    fn next_internal(&mut self) -> Option<Token> {
        let after_newline = std::mem::take(&mut self.after_newline);
        let mut after_invalid = false;
        loop {
            let prev = self.pos;
            self.first = prev;
            let tok = match self.lookahead.take() {
                None => self.tokens.pop_front()?,
                Some(lookahead) => lookahead,
            };

            self.pos += tok.len;
            match tok.kind {
                TokenKind::EOF => unreachable!(),
                // The lexer reported the invalid token
                TokenKind::Unknown => after_invalid = true,
                TokenKind::Whitespace => {}
                // The line has invalid tokens only: its end is no second newline
                TokenKind::Eol | TokenKind::Comment if after_newline && after_invalid => {
                    self.lookahead = self.eat_newlines();
                    self.after_newline = false;
                }
                // Newline (or line comment)
                TokenKind::Eol | TokenKind::Comment => {
                    // Check the next token
                    // Some tokens eat newlines and others don't
                    let next = self.eat_newlines();
                    self.after_newline = true;
                    return match next {
                        None => Some(self.eol_token(prev)),
                        Some(lookahead) => {
                            match lookahead.kind {
                                TokenKind::RightParen
                                | TokenKind::RightCurly
                                | TokenKind::RightSquare
                                | TokenKind::RightAngle => {
                                    // Fetch the next token to avoid this newline
                                    self.after_newline = false;
                                    let lookahead_prev = self.pos;
                                    self.first = lookahead_prev;
                                    self.pos += lookahead.len;
                                    Some(Token::new(
                                        lookahead.kind,
                                        None,
                                        self.file,
                                        lookahead_prev as BytePos,
                                        lookahead.len as BytePos,
                                        self.include_span,
                                    ))
                                }
                                _ => {
                                    // Save this other type of token for later
                                    self.lookahead = Some(lookahead);

                                    // This is actually a newline delimiter
                                    Some(self.eol_token(prev))
                                }
                            }
                        }
                    };
                }
                TokenKind::Identifier => {
                    // Check if this identifier is an escaped keyword
                    let start = if self.content.as_bytes()[prev] == b'$' {
                        prev + 1
                    } else {
                        prev
                    };

                    return Some(Token::new(
                        TokenKind::Identifier,
                        Some(self.content[start..self.pos].to_string()),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }
                TokenKind::PostAnnotation => {
                    self.lookahead = self.eat_newlines();
                    return Some(Token::new(
                        tok.kind,
                        Some(java_trim(&self.content[prev + 2..prev + tok.len]).to_string()),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                TokenKind::PreAnnotation => {
                    self.lookahead = self.eat_newlines();
                    return Some(Token::new(
                        tok.kind,
                        Some(java_trim(&self.content[prev + 1..prev + tok.len]).to_string()),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                TokenKind::LiteralString => {
                    let raw = &self.content[prev + 1..prev + tok.len];
                    let raw = raw.strip_suffix('"').unwrap_or(raw);

                    return Some(Token::new(
                        tok.kind,
                        Some(string_lit_single_value(raw)),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                TokenKind::LiteralMultilineString { indent } => {
                    let raw = &self.content[prev + 3..prev + tok.len];
                    let raw = raw.strip_suffix("\"\"\"").unwrap_or(raw);

                    return Some(Token::new(
                        tok.kind,
                        Some(string_lit_multi_value(raw, indent)),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                // Tokens that do not absorb newlines after and have text
                TokenKind::LiteralInt => {
                    let text = &self.content[prev..(prev + tok.len)];
                    let text = match text.strip_prefix("0X") {
                        Some(digits) => format!("0x{digits}"),
                        None => text.to_string(),
                    };

                    return Some(Token::new(
                        tok.kind,
                        Some(text),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                TokenKind::LiteralFloat => {
                    return Some(Token::new(
                        tok.kind,
                        Some(self.content[prev..(prev + tok.len)].to_string()),
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                // Tokens that do not absorb newlines after (and do not have text)
                TokenKind::Keyword(_)
                | TokenKind::Dot
                | TokenKind::RightParen
                | TokenKind::RightCurly
                | TokenKind::MinusMinus
                | TokenKind::RightSquare
                | TokenKind::RightAngle
                | TokenKind::ShiftLeft
                | TokenKind::ShiftRight => {
                    return Some(Token::new(
                        tok.kind,
                        None,
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }

                // Tokens that eat the newlines after them
                TokenKind::Star
                | TokenKind::Slash
                | TokenKind::Minus
                | TokenKind::RightArrow
                | TokenKind::Plus
                | TokenKind::Equals
                | TokenKind::Semi
                | TokenKind::Comma
                | TokenKind::Colon
                | TokenKind::LeftParen
                | TokenKind::LeftCurly
                | TokenKind::LeftSquare
                | TokenKind::LeftAngle => {
                    self.lookahead = self.eat_newlines();
                    return Some(Token::new(
                        tok.kind,
                        None,
                        self.file,
                        prev as BytePos,
                        tok.len as BytePos,
                        self.include_span,
                    ));
                }
            }
        }
    }

    /// The next token, if there is one
    pub(crate) fn next(&mut self) -> Option<Token> {
        self.next_internal()
    }
}

/// Remove the leading and trailing characters at or below the space character,
/// the way Java's `String.trim` does
fn java_trim(s: &str) -> &str {
    s.trim_matches(|c: char| c <= ' ')
}

/// Append the character `ch` that follows a backslash in a string literal
fn put_string_escape_char(out: &mut String, ch: char) {
    match ch {
        '\\' => out.push('\\'),
        '"' => out.push('"'),
        // As in the reference, any other escaped character stands for itself
        _ => out.push(ch),
    }
}

/// The value of the string literal whose text in the source is `text`, as
/// the token of the parser has it. For the tools that have the text of the
/// token alone (the formatter, which follows an include specifier).
pub fn string_literal_value(text: &str) -> String {
    if let Some(raw) = text.strip_prefix("\"\"\"") {
        let raw = raw.strip_suffix("\"\"\"").unwrap_or(raw);
        // The lexer counts the indent after a line feed, or at the start
        let first = raw.strip_prefix('\n').unwrap_or(raw);
        let indent = first.len() - first.trim_start_matches(' ').len();
        return string_lit_multi_value(raw, indent as u32);
    }
    let raw = text.strip_prefix('"').unwrap_or(text);
    string_lit_single_value(raw.strip_suffix('"').unwrap_or(raw))
}

/// The value of a single-line string literal whose text between the quotes
/// is `raw`
fn string_lit_single_value(raw: &str) -> String {
    let mut out = String::with_capacity(raw.len());
    let mut chars = raw.chars();
    while let Some(ch) = chars.next() {
        match ch {
            // The lexer reads an escaped CR LF pair as an escaped newline
            '\\' => match chars.next() {
                Some('\r') if chars.as_str().starts_with('\n') => {
                    chars.next();
                    put_string_escape_char(&mut out, '\n');
                }
                Some(ch) => put_string_escape_char(&mut out, ch),
                None => {}
            },
            _ => out.push(ch),
        }
    }

    out
}

/// The value of a multi-line string literal whose text between the quotes is
/// `raw` and whose first line has an initial space indent of `full_indent`.
/// Each line loses at most `full_indent` leading spaces.
fn string_lit_multi_value(raw: &str, full_indent: u32) -> String {
    // Skip the initial newline if it exists
    let raw = raw
        .strip_prefix("\r\n")
        .or_else(|| raw.strip_prefix('\n'))
        .unwrap_or(raw);

    // Skip the initial space indent
    let raw = raw.get(full_indent as usize..).unwrap_or("");

    let mut out = String::with_capacity(raw.len());
    let mut skip = 0;
    let mut chars = raw.chars().peekable();
    while let Some(ch) = chars.next() {
        match ch {
            ' ' => {
                if skip == 0 {
                    out.push(' ');
                } else {
                    skip -= 1;
                }
            }
            '\r' if chars.peek() == Some(&'\n') => {
                chars.next();
                out.push('\n');
                skip = full_indent;
            }
            // An end-of-input character in the literal reads as a newline
            '\n' | '\u{1a}' => {
                out.push('\n');
                skip = full_indent;
            }
            '\\' => {
                match chars.next() {
                    Some('\r') if chars.peek() == Some(&'\n') => {
                        chars.next();
                        put_string_escape_char(&mut out, '\n');
                    }
                    Some(ch) => put_string_escape_char(&mut out, ch),
                    None => {}
                }
                skip = 0;
            }
            _ => {
                out.push(ch);
                skip = 0;
            }
        }
    }

    out
}

#[cfg(test)]
mod lexer_spec;

#[cfg(test)]
mod test;
