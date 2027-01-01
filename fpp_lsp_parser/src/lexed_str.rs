//! Lexing `&str` into a sequence of FPP LSP tokens.
//!
//! Note that these tokens, unlike the tokens we feed into the parser, do
//! include info about comments and whitespace.

use crate::SyntaxKind::{self, *};
use std::ops;

pub struct LexedStr<'a> {
    text: &'a str,
    kind: Vec<SyntaxKind>,
    start: Vec<u32>,
    error: Vec<LexError>,
}

struct LexError {
    msg: String,
    token: u32,
}

impl<'a> LexedStr<'a> {
    pub fn new(text: &'a str) -> LexedStr<'a> {
        let mut conv = Converter::new(text);

        let mut lexer = fpp_lexer::Lexer::new(text);
        for token in lexer.by_ref() {
            conv.push(token.kind.into(), token.len);
        }

        let mut res = conv.finalize_with_eof();
        for err in lexer.errors() {
            let fpp_lexer::LexerError::InvalidToken {
                pos,
                len,
                msg,
                notes,
                ..
            } = err;
            let token = res.token_at_error(*pos, *len);
            let mut msg = format!("invalid token: {}", msg);
            if !notes.is_empty() {
                msg.push_str("\nnote: ");
                msg.push_str(&notes.join("\n"));
            }
            res.error.push(LexError {
                msg,
                token: token as u32,
            });
        }
        res.error.sort_by_key(|e| e.token);
        res
    }

    /// The index of the token that was being lexed when the lexer reported an
    /// error at byte offset `pos` covering `len` bytes. A zero-length error
    /// sits at the end of the token that reported it.
    fn token_at_error(&self, pos: usize, len: usize) -> usize {
        let n = self.len();
        let after = if len == 0 {
            self.start[..n].partition_point(|&s| (s as usize) < pos)
        } else {
            self.start[..n].partition_point(|&s| (s as usize) <= pos)
        };
        after.saturating_sub(1).min(n.saturating_sub(1))
    }

    pub fn len(&self) -> usize {
        self.kind.len() - 1
    }

    pub fn is_empty(&self) -> bool {
        self.len() == 0
    }

    pub fn kind(&self, i: usize) -> SyntaxKind {
        assert!(i < self.len());
        self.kind[i]
    }

    pub fn text(&self, i: usize) -> &str {
        self.range_text(i..i + 1)
    }

    pub fn range_text(&self, r: ops::Range<usize>) -> &str {
        assert!(r.start < r.end && r.end <= self.len());
        let lo = self.start[r.start] as usize;
        let hi = self.start[r.end] as usize;
        &self.text[lo..hi]
    }

    pub fn text_start(&self, i: usize) -> usize {
        assert!(i <= self.len());
        self.start[i] as usize
    }

    /// The index of the token that starts at the byte `offset`
    pub(crate) fn token_at(&self, offset: usize) -> usize {
        self.start[..self.len()].partition_point(|&start| (start as usize) < offset)
    }

    pub fn errors(&self) -> impl Iterator<Item = (usize, &str)> + '_ {
        self.error
            .iter()
            .map(|it| (it.token as usize, it.msg.as_str()))
    }

    fn push(&mut self, kind: SyntaxKind, offset: usize) {
        self.kind.push(kind);
        self.start.push(offset as u32);
    }
}

struct Converter<'a> {
    res: LexedStr<'a>,
    offset: usize,
}

impl<'a> Converter<'a> {
    fn new(text: &'a str) -> Self {
        Self {
            res: LexedStr {
                text,
                kind: Vec::new(),
                start: Vec::new(),
                error: Vec::new(),
            },
            offset: 0,
        }
    }

    fn finalize_with_eof(mut self) -> LexedStr<'a> {
        self.res.push(EOF, self.offset);
        self.res
    }

    fn push(&mut self, kind: SyntaxKind, len: usize) {
        self.res.push(kind, self.offset);
        self.offset += len;
    }
}

#[cfg(test)]
mod tests {
    use super::LexedStr;
    use crate::SyntaxKind::{LEFT_ANGLE, RIGHT_ANGLE, UNKNOWN};

    /// Each error of the lexer is reported once, on the token it was reported
    /// for, including the characters that cannot begin a token
    #[test]
    fn each_lexer_error_is_reported_once() {
        let text = "\t $ \u{2122}\u{2122} < > % 1.5x \"abc\n";
        let mut lexer = fpp_lexer::Lexer::new(text);
        lexer.by_ref().for_each(drop);
        // Each error of this input starts where the token it is reported on
        // starts
        let expected: Vec<(usize, String)> = lexer
            .errors()
            .map(|e| {
                let fpp_lexer::LexerError::InvalidToken {
                    pos, msg, notes, ..
                } = e;
                let mut msg = format!("invalid token: {}", msg);
                if !notes.is_empty() {
                    msg.push_str("\nnote: ");
                    msg.push_str(&notes.join("\n"));
                }
                (*pos, msg)
            })
            .collect();

        let lexed = LexedStr::new(text);
        assert!(!lexed.is_empty());
        assert!(LexedStr::new("").is_empty());
        let errors: Vec<(usize, String)> = lexed
            .errors()
            .map(|(token, msg)| (lexed.text_start(token), msg.to_string()))
            .collect();
        assert_eq!(errors, expected);

        // `<` and `>` are tokens of vector types too
        let unknown: Vec<usize> = (0..lexed.len())
            .filter(|&i| matches!(lexed.kind(i), UNKNOWN | LEFT_ANGLE | RIGHT_ANGLE))
            .collect();
        assert_eq!(unknown.len(), 7);
        for i in unknown {
            assert_eq!(
                lexed.errors().filter(|&(token, _)| token == i).count(),
                1,
                "{:?}",
                lexed.text(i)
            );
        }
    }
}
