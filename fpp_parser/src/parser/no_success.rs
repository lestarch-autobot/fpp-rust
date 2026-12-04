//! The outcome of a production that does not succeed.

use fpp_core::{Diagnostic, Level, Span};
use fpp_lexer::TokenKind;

/// A production that did not succeed (`NoSuccess` in the Scala parser
/// combinators)
#[derive(Clone, Copy, Debug)]
pub(super) struct NoSuccess {
    /// What went wrong
    pub(super) msg: Message,
    /// The index of the token at which it went wrong
    pub(super) at: usize,
    /// Whether this is an error, which ends the parse, and not a failure,
    /// after which the parser tries the alternatives
    pub(super) error: bool,
}

/// The message of a [`NoSuccess`]
#[derive(Clone, Copy, Debug)]
pub(super) enum Message {
    /// A token of this kind is expected
    Expected(TokenKind),
    /// A message of the grammar
    Text(&'static str),
}

impl NoSuccess {
    /// The diagnostic for this at the location `span`, with the message of
    /// the Scala parser
    pub(super) fn diagnostic(&self, span: Span) -> Diagnostic {
        let message = match self.msg {
            Message::Expected(kind) => format!("{} expected", name(kind)),
            Message::Text(text) => text.to_string(),
        };
        Diagnostic::new(span, Level::Error, message)
    }
}

/// The name of a kind of token in the messages of the Scala parser
fn name(kind: TokenKind) -> String {
    match kind {
        TokenKind::LiteralFloat => "floating-point literal".to_string(),
        TokenKind::LiteralInt => "integer literal".to_string(),
        TokenKind::LiteralString | TokenKind::LiteralMultilineString { .. } => {
            "string literal".to_string()
        }
        TokenKind::PostAnnotation => "post annotation".to_string(),
        TokenKind::PreAnnotation => "pre annotation".to_string(),
        kind => kind.to_string(),
    }
}
