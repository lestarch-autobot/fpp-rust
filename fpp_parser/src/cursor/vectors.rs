//! The tokens of vector types, which the pinned reference does not have
//! (docs/V4.md): `<`, `>` and the word `vector`.
//!
//! The pinned reference reports a lone `<` or `>` as an invalid token and
//! reads `vector` as a name. Both stay so, except where the text can only be
//! vector syntax.

use fpp_lexer::{KeywordKind, LexerError, Token, TokenKind};
use std::collections::{HashSet, VecDeque};

/// Make the word `vector` of each vector definition (`vector NAME =`) a
/// keyword, and return the errors without those of the `<` and `>` of vector
/// syntax: each pair that encloses a vector, and all of a text that has a
/// vector definition, where the parser reports what is wrong with them. The
/// other ones are invalid tokens, which the parser does not see.
pub(super) fn read(
    tokens: &mut VecDeque<Token>,
    content: &str,
    errors: Vec<LexerError>,
) -> Vec<LexerError> {
    if mark_definitions(tokens, content) {
        return (errors.into_iter())
            .filter(|LexerError::InvalidToken { angle, .. }| !angle)
            .collect();
    }
    if errors.is_empty() {
        return errors;
    }
    let paired = pairs(tokens);
    let mut pos = 0;
    for token in tokens {
        if matches!(token.kind, TokenKind::LeftAngle | TokenKind::RightAngle)
            && !paired.contains(&pos)
        {
            token.kind = TokenKind::Unknown;
        }
        pos += token.len;
    }
    (errors.into_iter())
        .filter(|LexerError::InvalidToken { pos, angle, .. }| !angle || !paired.contains(pos))
        .collect()
}

/// Whether there is a vector definition
fn mark_definitions(tokens: &mut VecDeque<Token>, content: &str) -> bool {
    use TokenKind::*;
    // The index of the word `vector` and the number of the tokens after it
    // that go on as a definition does
    let mut word: Option<(usize, usize)> = None;
    let mut pos = 0;
    let mut found = vec![];
    for (i, token) in tokens.iter().enumerate() {
        let text = &content[pos..pos + token.len];
        pos += token.len;
        word = match (token.kind, word) {
            (Whitespace, word) => word,
            (Identifier, Some((at, 0))) => Some((at, 1)),
            (Equals, Some((at, 1))) => {
                found.push(at);
                None
            }
            (Identifier, _) if text == "vector" => Some((i, 0)),
            _ => None,
        };
    }
    for &at in &found {
        tokens[at].kind = Keyword(KeywordKind::Vector);
    }
    !found.is_empty()
}

/// The offsets of each `<` that is where an expression starts and of the `>`
/// that closes it
fn pairs(tokens: &VecDeque<Token>) -> HashSet<usize> {
    use TokenKind::*;
    let mut paired = HashSet::new();
    let mut open: Vec<(TokenKind, usize)> = vec![];
    // Whether no expression can start at the next token
    let mut operand = true;
    // The number of the tokens of `KEYWORD NAME =` before the next token: what
    // such a definition has after it is a type, except for a constant
    let mut definition = 0;
    let mut pos = 0;
    for token in tokens {
        let at = pos;
        pos += token.len;
        match token.kind {
            Whitespace => continue,
            // It ends an element of a list, and nothing outside one
            Eol | Comment if !matches!(open.last(), Some((close, _)) if *close != RightCurly) => {
                continue;
            }
            Unknown => open.clear(),
            LeftAngle if !operand => open.push((RightAngle, at)),
            LeftParen => open.push((RightParen, at)),
            LeftSquare => open.push((RightSquare, at)),
            LeftCurly => open.push((RightCurly, at)),
            RightAngle | RightParen | RightSquare | RightCurly => match open.pop() {
                Some((close, start)) if close == token.kind => {
                    if close == RightAngle {
                        paired.extend([start, at]);
                    }
                }
                _ => open.clear(),
            },
            _ => {}
        }
        definition = match (token.kind, definition) {
            (Keyword(KeywordKind::Constant), _) => 0,
            (Keyword(_), _) => 1,
            (Identifier, 1) => 2,
            (Equals, 2) => 3,
            _ => 0,
        };
        // Whether the next token is in a list of values, not of members
        let in_list = matches!(open.last(), Some((close, _)) if *close != RightCurly);
        operand = definition == 3
            || (matches!(token.kind, Comma | Semi) && !in_list)
            || matches!(
                token.kind,
                Unknown
                    | Colon
                    | LeftCurly
                    | RightArrow
                    | Keyword(KeywordKind::In)
                    | Identifier
                    | LiteralInt
                    | LiteralFloat
                    | LiteralString
                    | LiteralMultilineString { .. }
                    | RightAngle
                    | RightParen
                    | RightSquare
                    | RightCurly
                    | Keyword(KeywordKind::True | KeywordKind::False)
            );
    }
    paired
}
