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
    /// A bracket that is open: what closes it, its offset, and whether it
    /// encloses expressions, and no members or types
    struct Open {
        closer: TokenKind,
        at: usize,
        values: bool,
    }
    let mut paired = HashSet::new();
    let mut open: Vec<Open> = vec![];
    // Whether an expression can start at the next token
    let mut starts = false;
    // The number of the tokens of `KEYWORD NAME =` before the next token: what
    // such a definition has after it is a type, except for a constant
    let mut definition = 0;
    let mut previous = Eol;
    let mut pos = 0;
    for token in tokens {
        let at = pos;
        pos += token.len;
        let kind = token.kind;
        let mut enclose = |closer, values| open.push(Open { closer, at, values });
        match kind {
            Whitespace => continue,
            Unknown => open.clear(),
            LeftAngle if starts => enclose(RightAngle, true),
            // (a range has its bounds in it; the other ones after a token that
            // no expression follows are of parameters, or of `sizeof`)
            LeftParen => enclose(RightParen, starts || previous == Keyword(KeywordKind::In)),
            LeftSquare => enclose(RightSquare, true),
            LeftCurly => enclose(RightCurly, false),
            RightAngle | RightParen | RightSquare | RightCurly => match open.pop() {
                Some(bracket) if bracket.closer == kind => {
                    if kind == RightAngle {
                        paired.extend([bracket.at, at]);
                    }
                }
                _ => open.clear(),
            },
            _ => {}
        }
        let in_values = open.last().is_some_and(|bracket| bracket.values);
        let in_parens = open.last().is_some_and(|b| b.closer == RightParen);
        let type_follows = definition == 2;
        if !(matches!(kind, Eol | Comment) && starts) {
            definition = match (kind, definition) {
                (Keyword(KeywordKind::Constant), _) => 0,
                (Keyword(_), _) => 1,
                (Identifier, 1) => 2,
                _ => 0,
            };
        }
        starts = match kind {
            Equals => !type_follows,
            Comma => in_values,
            // It ends an element of a list, and a line that goes on does not
            // end at it
            Eol | Comment => starts || in_values,
            LeftParen => in_values,
            LeftSquare | LeftAngle | Plus | Minus | Star | Slash | ShiftLeft | ShiftRight => true,
            // (an argument of a template)
            Keyword(KeywordKind::Constant) => in_parens,
            Keyword(
                KeywordKind::Cpu
                | KeywordKind::Default
                | KeywordKind::Every
                | KeywordKind::Group
                | KeywordKind::Id
                | KeywordKind::Opcode
                | KeywordKind::Orange
                | KeywordKind::Phase
                | KeywordKind::Priority
                | KeywordKind::Red
                | KeywordKind::Size
                | KeywordKind::Throttle
                | KeywordKind::Yellow,
            ) => true,
            _ => false,
        };
        previous = kind;
    }
    paired
}
