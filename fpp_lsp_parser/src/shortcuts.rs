//! Shortcuts that span lexer/parser abstraction.
//!
//! The way Rust works, parser doesn't necessary parse text, and you might
//! tokenize text without parsing it further. So, it makes sense to keep
//! abstract token parsing, and string tokenization as completely separate
//! layers.
//!
//! However, often you do parse text into syntax trees and the glue code for
//! that needs to live somewhere. Rather than putting it to lexer or parser, we
//! use a separate shortcuts module for that.

use std::mem;
use std::ops::Range;

use crate::{
    LexedStr, Step,
    SyntaxKind::{self, *},
};

#[derive(Debug)]
pub enum StrStep<'a> {
    Token { kind: SyntaxKind, text: &'a str },
    Enter { kind: SyntaxKind },
    Exit,
}

impl LexedStr<'_> {
    /// NB: only valid to call with Output from Reparser/TopLevelEntry.
    ///
    /// `tokens` says which tokens of the text each token of `output` is, as
    /// a range of indices: the tokens between two ranges are trivia.
    pub(crate) fn intersperse_trivia(
        &self,
        output: &crate::Output,
        tokens: &[Range<usize>],
        sink: &mut dyn FnMut(StrStep<'_>),
    ) -> bool {
        let mut builder = Builder {
            lexed: self,
            tokens,
            next: 0,
            pos: 0,
            state: State::PendingEnter,
            sink,
        };

        for event in output.iter() {
            match event {
                Step::Token { kind, .. } => builder.token(kind),
                Step::Enter { kind } => builder.enter(kind),
                Step::Exit => builder.exit(),
                Step::Cut => {
                    builder.flush_pending_exit();
                    builder.eat_whitespace_outer();
                }
            }
        }

        match mem::replace(&mut builder.state, State::Normal) {
            State::PendingExit => {
                builder.eat_trivias();
                (builder.sink)(StrStep::Exit);
            }
            State::PendingEnter | State::Normal => unreachable!(),
        }

        // is_eof?
        builder.pos == builder.lexed.len()
    }
}

struct Builder<'a, 'b> {
    lexed: &'a LexedStr<'a>,
    /// The tokens of the text that each token of the grammar is
    tokens: &'a [Range<usize>],
    /// The index in `tokens` of the next token of the grammar
    next: usize,
    /// The index of the next token of the text
    pos: usize,
    state: State,
    sink: &'b mut dyn FnMut(StrStep<'_>),
}

enum State {
    PendingEnter,
    Normal,
    PendingExit,
}

impl Builder<'_, '_> {
    /// How many tokens of the text lie before the next token of the grammar
    fn trivia(&self) -> usize {
        let next = self
            .tokens
            .get(self.next)
            .map_or(self.lexed.len(), |token| token.start);
        next.saturating_sub(self.pos)
    }

    /// Emit the next `n` tokens of the text as they were lexed
    fn raw_tokens(&mut self, n: usize) {
        for _ in 0..n {
            let kind = self.lexed.kind(self.pos);
            self.do_token(kind, 1);
        }
    }

    fn token(&mut self, kind: SyntaxKind) {
        match mem::replace(&mut self.state, State::Normal) {
            State::PendingEnter => unreachable!(),
            State::PendingExit => (self.sink)(StrStep::Exit),
            State::Normal => (),
        }

        self.raw_tokens(self.trivia());
        let Some(token) = self.tokens.get(self.next) else {
            return;
        };
        self.next += 1;
        // An end of line is a run of newlines, comments and whitespace; any
        // other token is itself and what it absorbs
        if kind != EOL {
            self.do_token(kind, 1);
        }
        self.raw_tokens(token.end.saturating_sub(self.pos));
    }

    fn enter(&mut self, kind: SyntaxKind) {
        match mem::replace(&mut self.state, State::Normal) {
            State::PendingEnter => {
                (self.sink)(StrStep::Enter { kind });
                // No need to attach trivias to previous node: there is no
                // previous node.
                return;
            }
            State::PendingExit => (self.sink)(StrStep::Exit),
            State::Normal => (),
        }

        self.eat_whitespace_outer();
        (self.sink)(StrStep::Enter { kind });
    }

    /// Finish a node whose exit is pending, so that what follows lies
    /// outside it.
    fn flush_pending_exit(&mut self) {
        if let State::PendingExit = self.state {
            self.state = State::Normal;
            (self.sink)(StrStep::Exit);
        }
    }

    fn exit(&mut self) {
        match mem::replace(&mut self.state, State::PendingExit) {
            State::PendingEnter => unreachable!(),
            State::PendingExit => (self.sink)(StrStep::Exit),
            State::Normal => (),
        }
    }

    fn eat_trivias(&mut self) {
        self.raw_tokens(self.trivia());
    }

    fn eat_whitespace_outer(&mut self) {
        for _ in 0..self.trivia() {
            let kind = self.lexed.kind(self.pos);
            match kind {
                WHITESPACE | COMMENT | UNKNOWN => self.do_token(kind, 1),
                _ => break,
            }
        }
    }

    fn do_token(&mut self, kind: SyntaxKind, n_tokens: usize) {
        let text = &self.lexed.range_text(self.pos..self.pos + n_tokens);
        self.pos += n_tokens;
        (self.sink)(StrStep::Token { kind, text });
    }
}
