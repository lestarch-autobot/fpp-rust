//! The parser of `syntax/Parser.scala`.
//!
//! The Scala parser is built from backtracking parser combinators, and the
//! syntax error it reports for an input, and where, follows from how the
//! combinators behave. This parser is the same grammar with the same
//! behavior, so that it reports the same error:
//!
//! - A production returns its value or a [`NoSuccess`]: a *failure*, which
//!   lets the caller try something else, or an *error*, which ends the parse.
//! - `p ~! q` in Scala commits to `q`: a failure of `q` becomes an error. Here
//!   that is [`Commit::commit`] on the result of `q`.
//! - `p | q` is [`alt!`], which keeps the failure that got furthest.
//! - `opt` and `rep` are [`Parser::opt`] and [`Parser::rep`], which stop at a
//!   failure and pass on an error.
//!
//! The productions are in [`grammar`], one method per Scala production, with
//! the Scala names. The element sequences are in [`sequence`].
//!
//! Unlike the Scala parser, this one can go on after the first error, for
//! the language server: see [`Parser::recover`].

pub mod coverage;
mod grammar;
mod no_success;
mod sequence;
mod syntax_log;

use crate::SyntaxKind;
use crate::cursor::{Cursor, GrammarToken};
use crate::token::Token;
use fpp_ast::*;
use fpp_core::{BytePos, SourceFile, Span};
use fpp_lexer::{KeywordKind, TokenKind};
use no_success::{Message, NoSuccess};

/// The result of a production
type ParseResult<T> = Result<T, NoSuccess>;

/// Parse a file with the entry point `entry`, which must consume all of it.
///
/// The errors are reported as diagnostics: the lexer errors of the file, then
/// its first syntax error, which is the one the Scala parser reports. `entry`
/// returns what it could parse.
pub fn parse<T>(
    source_file: SourceFile,
    entry: impl FnOnce(&mut Parser) -> T,
    include_span: Option<Span>,
) -> T {
    // The tokens borrow the source text
    let content = source_file.read().as_ref().to_string();
    let mut cursor = Cursor::new(source_file, &content, include_span);
    let has_lexer_errors = cursor.emit_errors();
    let tokens = cursor.tokens();
    let mut parser = Parser::new(&tokens, source_file, include_span, content.len());
    if has_lexer_errors {
        // The Scala parser stops at lexer errors. Parse what is left for the
        // language server.
        parser.recovery = Some(Recovery::default());
    }
    entry(&mut parser)
}

/// The name of the identifier that [`parse_with_missing_name`] reads where
/// one is missing. No identifier of a text is spelled so.
pub const MISSING_NAME: &str = "<missing>";

/// The most syntax errors of a text at which [`parse_with_missing_name`]
/// tries a name: each costs a few parses of the text
pub const MISSING_NAMES_TRIED: usize = 16;

/// The most tokens that [`parse_with_missing_name`] reads again before it
/// tries the next error: a large text that is broken all over (thousands of
/// lines `vector Z = <(1`) costs each of them some forty parses. Counted in
/// tokens, not in seconds, so that the result does not depend on the machine.
const TOKENS_READ_AGAIN: usize = 2_000_000;

/// The most enclosures that [`parse_with_missing_name`] closes at one place
const ENCLOSURES_CLOSED: usize = 3;

/// What [`parse_with_missing_name`] did not read of a text as it is written
#[derive(Debug, Default, Clone)]
pub struct TextNotRead {
    /// From the start of each to the end of the text, what the result
    /// defines may be in another definition than in the finished text, or
    /// missing, or there twice: an enclosure that the text leaves open is
    /// closed where the parser could go on, not where the writer will
    /// close it
    pub from: Vec<Span>,
    /// The bracket of each enclosure that is closed where the parser could
    /// go on and that holds no definition (`(` and `[`): the element of
    /// the bracket lacks what the text will say there, and the definitions
    /// after it are in the definitions that the finished text has them in
    pub elements: Vec<Span>,
    /// An error is left that no name and no closed enclosure repairs (or
    /// a character that is no token): the element of the error is not in
    /// the result, so what the text defines is not all there
    pub error_left: bool,
    /// The parser read a name or a closing token that is missing at the
    /// end of the text: the text goes on there, and what it defines then
    /// is not read
    pub goes_on: bool,
    /// Where each such error is: the element around the place lacks what
    /// the text says there
    pub errors: Vec<Span>,
}

/// [`parse`] for a text that is being written: where the text has a syntax
/// error and reads without that error (and with no more errors) with a name at its place (or at the
/// end of the line before it), the result is what is read so, with an
/// identifier of no length named [`MISSING_NAME`] there. So the definition
/// around a name that is not written yet is read, and what it defines is
/// known. Where an enclosure is open at the place (`struct S { z:`), the
/// tokens that close it and the ones around it are read there as well, of
/// no length. A keyword at an error that no name written around it repairs
/// is read as the name itself: a name is a keyword while it is typed
/// (`typeDemo` when `type` is written). The other errors of the text (lexer errors, elements that do not
/// parse with a name either) are skipped as [`parse`] skips them, but an
/// identifier next to a character of a lexer error is read as [`MISSING_NAME`]; a name is
/// tried at the first [`MISSING_NAMES_TRIED`] errors, and at fewer in a large
/// text where that takes more than a fixed amount of work. The diagnostics are
/// those of [`parse`]. The places of the names are returned with the result,
/// and then the text that is not read as it is written: from the bracket
/// of each enclosure that is closed here and not in the text, or that is
/// open at the end of a text with an error that is left when every name
/// is tried, to the end of the text ([`TextNotRead`]).
pub fn parse_with_missing_name<T>(
    source_file: SourceFile,
    entry: impl Fn(&mut Parser) -> T,
    include_span: Option<Span>,
) -> (T, Vec<Span>, TextNotRead) {
    let content = source_file.read().as_ref().to_string();
    let mut cursor = Cursor::new(source_file, &content, include_span);
    let has_lexer_errors = cursor.emit_errors();
    let mut tokens = cursor.tokens();
    if has_lexer_errors {
        // A name next to a character that is no token (`Ünï`, read as the
        // identifier `n`) is not the name that is written: what it would
        // define is defined without a name
        let other = |at: BytePos| {
            content
                .as_bytes()
                .get(at as usize)
                .is_some_and(|b| *b >= 0x80)
        };
        for token in &mut tokens {
            if token.kind == TokenKind::Identifier
                && (other(token.end) || token.start.checked_sub(1).is_some_and(other))
            {
                token.str = Some(MISSING_NAME.to_string());
            }
        }
    }
    let mut parser = Parser::new(&tokens, source_file, include_span, content.len());
    if has_lexer_errors {
        parser.recovery = Some(Recovery::default());
    }
    let mut result = entry(&mut parser);
    let mut names = Vec::new();
    // Where the text that is not read as written starts
    let mut unread: Option<BytePos> = None;
    let mut goes_on = false;
    // The brackets of the enclosures closed here that hold no definition
    let elements: std::cell::RefCell<Vec<BytePos>> = Default::default();
    let to_the_end = |from: Option<BytePos>, errors: Vec<BytePos>, goes_on: bool| {
        let end = content.len() as BytePos;
        let error_left = !errors.is_empty();
        TextNotRead {
            goes_on,
            elements: (elements.borrow().iter())
                .filter(|at| from.is_none_or(|from| **at < from))
                .map(|at| Span::new(source_file, (*at).min(end), 0, include_span))
                .collect(),
            errors: (errors.into_iter())
                .map(|at| Span::new(source_file, at.min(end), 0, include_span))
                .collect(),
            from: (from.into_iter())
                .map(|from| Span::new(source_file, from, end - from.min(end), include_span))
                .collect(),
            error_left: error_left || has_lexer_errors,
        }
    };
    if parser.errors_at.is_empty() {
        return (result, names, to_the_end(unread, Vec::new(), goes_on));
    }
    // The errors of the text, in the way they are counted below
    let tokens_read = std::cell::Cell::new(0);
    let silent = |tokens: &[Token]| {
        tokens_read.set(tokens_read.get() + tokens.len());
        let mut parser = Parser::new(tokens, source_file, include_span, content.len());
        parser.silent = true;
        parser.recovery = Some(Recovery::default());
        let result = entry(&mut parser);
        (result, parser.errors_at)
    };
    let first = parser.errors_at.first().copied();
    let mut errors = silent(&tokens).1;
    // An enclosure that the text ends in (`module M { struct S { z:` and no
    // more): the error is reported where the element around it starts, not
    // where the name and the closing tokens are missing. They are tried at
    // the end of the text first, and kept when errors go and none comes.
    if !errors.is_empty() {
        let mut place = tokens.len();
        while place > 0 && tokens[place - 1].kind == TokenKind::Eol {
            place -= 1;
        }
        let start = match place.checked_sub(1).map(|last| &tokens[last]) {
            Some(last) => {
                let rest = &content[last.end as usize..];
                let blanks = rest.len() - rest.trim_start_matches([' ', '\t']).len();
                last.end + blanks as BytePos
            }
            None => 0,
        };
        let token = |kind, str| Token::new(kind, str, source_file, start, 0, include_span);
        let open = open_enclosures(&tokens[..place]);
        // Of the ways to close it, the one that leaves the fewest errors
        let mut best: Option<Closed<T>> = None;
        for closed in 1..=open.len().min(ENCLOSURES_CLOSED) {
            let closers = || {
                open.iter()
                    .rev()
                    .take(closed)
                    .map(|(kind, _)| token(*kind, None))
            };
            let name = token(TokenKind::Identifier, Some(MISSING_NAME.to_string()));
            let attempts: [(bool, Vec<Token>); 2] = [
                (true, [name].into_iter().chain(closers()).collect()),
                (false, closers().collect()),
            ];
            for (named, attempt) in attempts {
                let count = attempt.len();
                tokens.splice(place..place, attempt);
                let (with_closers, left) = silent(&tokens);
                let attempt: Vec<Token> = tokens.drain(place..place + count).collect();
                let before = |errors: &[usize]| errors.iter().filter(|at| **at < place).count();
                let fewest = best.as_ref().map_or(errors.len(), |best| best.left.len());
                if left.len() < fewest && before(&left) <= before(&errors) {
                    let from = open[open.len() - closed].1;
                    best = Some(Closed {
                        attempt,
                        named,
                        result: with_closers,
                        left,
                        from,
                    });
                }
            }
        }
        if let Some(Closed {
            attempt,
            named,
            result: with_closers,
            left,
            from,
        }) = best
        {
            goes_on = true;
            unread = Some(unread.map_or(from, |first| first.min(from)));
            tokens.splice(place..place, attempt);
            if named {
                names.push(tokens[place].span);
            }
            (result, errors) = (with_closers, left);
        }
    }
    if errors.is_empty() {
        return (result, names, to_the_end(unread, Vec::new(), goes_on));
    }
    // An error at the end of the text is hidden in the count by the ones
    // of the elements that are read again from the start (`constant a =`)
    // Such an error is gone when fewer errors are left than were counted.
    let mut hidden = false;
    if let Some(first) = first
        && errors.first() != Some(&first)
    {
        errors.insert(0, first);
        hidden = true;
    }
    let mut nth = 0;
    for tried in 0..MISSING_NAMES_TRIED {
        if tried > 0 && tokens_read.get() > TOKENS_READ_AGAIN {
            break;
        }
        let Some(at) = errors.get(nth) else {
            break;
        };
        // The name is tried after the token before the error (at the end
        // of its line), before the token of the error, and after it
        // (`type T =` is in error at `=`, after the type `T` without a
        // definition).
        let at = (*at).min(tokens.len());
        let mut before = at;
        while before > 0 && tokens[before - 1].kind == TokenKind::Eol {
            before -= 1;
        }
        let mut places = vec![(before, true)];
        if at < tokens.len() {
            if at != before {
                places.push((at, false));
            }
            places.push((at + 1, true));
        }
        let mut found = false;
        'places: for (place, after_last) in places {
            let (last, next) = (place.checked_sub(1).map(|i| &tokens[i]), tokens.get(place));
            let start = match (last, next) {
                // After the blanks of the line: where the name is written
                (Some(last), _) if after_last => {
                    let rest = &content[last.end as usize..];
                    let blanks = rest.len() - rest.trim_start_matches([' ', '\t']).len();
                    last.end + blanks as BytePos
                }
                (_, Some(next)) => next.start,
                (_, None) => content.len() as BytePos,
            };
            let token = |kind, str| Token::new(kind, str, source_file, start, 0, include_span);
            let name = || token(TokenKind::Identifier, Some(MISSING_NAME.to_string()));
            // The lexer drops the end of a line after a token that cannot
            // end an element (`=`): there the name ends the line
            let line_ends = match (last, next) {
                (Some(last), Some(next)) if after_last && next.kind != TokenKind::Eol => {
                    content[last.end as usize..next.start as usize].contains('\n')
                }
                _ => false,
            };
            // (with the bracket of the outermost enclosure that it closes)
            let mut attempts = vec![(true, None, vec![name()])];
            if line_ends {
                attempts.insert(0, (true, None, vec![name(), token(TokenKind::Eol, None)]));
            }
            // An enclosure that is not closed yet (`struct S { z:`,
            // `port P(a:`): the tokens that close the innermost ones are
            // read there too, after the name or without one (`z: T`)
            // (not the ones that the text closes itself: the token that does
            // would then close another one)
            let open = open_enclosures(&tokens[..place]);
            let closed_by_text = closed_later(&tokens, place, &content);
            let to_close = (open.iter().rev())
                .take_while(|(_, from)| !closed_by_text.contains(from))
                .take(ENCLOSURES_CLOSED)
                .count();
            for closed in 1..=to_close {
                let closers = || {
                    open.iter()
                        .rev()
                        .take(closed)
                        .map(|(kind, _)| token(*kind, None))
                };
                let eol = || line_ends.then(|| token(TokenKind::Eol, None));
                // (only an enclosure in braces holds definitions)
                let holds = (open.iter().rev().take(closed))
                    .any(|(kind, _)| *kind == TokenKind::RightCurly);
                let from = Some((open[open.len() - closed].1, holds));
                attempts.push((
                    true,
                    from,
                    [name()].into_iter().chain(closers()).chain(eol()).collect(),
                ));
                attempts.push((false, from, closers().chain(eol()).collect()));
                // (`array A = [` and `port p: [`: the size, then the type)
                if closed <= 2 {
                    let both = [name()].into_iter().chain(closers()).chain([name()]);
                    attempts.push((true, from, both.chain(eol()).collect()));
                    // (`port p: [2`: the size is written, the type is not)
                    let after = closers().chain([name()]);
                    attempts.push((true, from, after.chain(eol()).collect()));
                    // (`U8 in [` and `U8 in [1`: a range without the bounds
                    // that are not written)
                    let bound = || {
                        [TokenKind::Comma, TokenKind::MinusMinus]
                            .into_iter()
                            .map(|kind| token(kind, None))
                            .chain(closers())
                            .chain(eol())
                    };
                    attempts.push((true, from, [name()].into_iter().chain(bound()).collect()));
                    attempts.push((false, from, bound().collect()));
                    // (`array A = [(` and `vector V = <2: U8 in [`)
                    if closed == 2 {
                        let typed = [name(), token(TokenKind::Comma, None)]
                            .into_iter()
                            .chain([token(TokenKind::MinusMinus, None)])
                            .chain(closers())
                            .chain([name()]);
                        attempts.push((true, from, typed.chain(eol()).collect()));
                    }
                }
            }
            for (named, closed_from, attempt) in attempts {
                let count = attempt.len();
                tokens.splice(place..place, attempt);
                let (with_name, left) = silent(&tokens);
                // The error is no more: the errors before it are the
                // same, there are no more errors than before, and the next
                // one is after the place
                let gone = left.len() + 2 * usize::from(hidden) <= errors.len()
                    && left[..nth.min(left.len())] == errors[..nth]
                    && left.get(nth).is_none_or(|next| *next > at + count);
                if gone {
                    // (What is missing at the end of the text: the text
                    // goes on there, with definitions that are not read)
                    goes_on |=
                        (tokens[place + count..].iter()).all(|token| token.kind == TokenKind::Eol);
                    match closed_from {
                        Some((from, true)) => {
                            unread = Some(unread.map_or(from, |first| first.min(from)));
                        }
                        Some((from, false)) => elements.borrow_mut().push(from),
                        None => {}
                    }
                    if named {
                        names.push(tokens[place].span);
                    }
                    (result, errors, found, hidden) = (with_name, left, true, false);
                    break 'places;
                }
                tokens.drain(place..place + count);
            }
        }
        // A name that is a keyword so far (`typeDemo` when `type` is
        // written): the keyword of the error is read as the name. Not in
        // a text with a lexer error, whose tokens are not the ones written
        if !found
            && !has_lexer_errors
            && let Some(keyword) = tokens.get(at)
            && matches!(keyword.kind, TokenKind::Keyword(_))
        {
            let name = Token::new(
                TokenKind::Identifier,
                Some(MISSING_NAME.to_string()),
                source_file,
                keyword.start,
                0,
                include_span,
            );
            let written = std::mem::replace(&mut tokens[at], name);
            let (with_name, left) = silent(&tokens);
            let gone = left.len() + 2 * usize::from(hidden) <= errors.len()
                && left[..nth.min(left.len())] == errors[..nth]
                && left.get(nth).is_none_or(|next| *next > at);
            if gone {
                names.push(tokens[at].span);
                (result, errors, found, hidden) = (with_name, left, true, false);
            } else {
                tokens[at] = written;
            }
        }
        if hidden {
            errors.remove(0);
            hidden = false;
        } else if !found {
            nth += 1;
        }
    }
    // The errors that are left, counted once more: one that is hidden
    // above is not in `errors`
    let left: Vec<BytePos> = (silent(&tokens).1.into_iter())
        .map(|at| {
            tokens
                .get(at)
                .map_or(content.len() as BytePos, |token| token.start)
        })
        .collect();
    let error_left = !left.is_empty();
    // The parser goes on after the element of an error that is left, and
    // reads what follows as it is written when the brackets of the text
    // match. An enclosure that the text leaves open takes in every
    // definition after its bracket, whichever one it is of
    if let (true, Some((_, from))) = (error_left, open_enclosures(&tokens).first()) {
        unread = Some(unread.map_or(*from, |first| first.min(*from)));
    }
    (result, names, to_the_end(unread, left, goes_on))
}

/// A way to close the enclosures that a text ends in: the tokens read at
/// its end (with a name first or not), what is parsed with them, the
/// errors that are left, and the place of the bracket of the outermost
/// enclosure that they close
struct Closed<T> {
    attempt: Vec<Token>,
    named: bool,
    result: T,
    left: Vec<usize>,
    from: BytePos,
}

/// The places of the brackets before the token `place` that the text closes
/// after it: each `[` and `(`, which has its closing token in the definition
/// that it is in, and each `{` with its `}` on the line of `place`. Another `}`
/// may be that of a definition around it (`module M { struct S { a:`).
///
/// Not a bracket closed by the other kind of closing token (which is right in
/// a range) when one around it is never closed (`U8 in [lo, (5]`): the token
/// is that of the one around it.
fn closed_later(tokens: &[Token], place: usize, content: &str) -> Vec<BytePos> {
    let mut open: Vec<usize> = Vec::new();
    let mut closed = Vec::new();
    // The brackets closed by the other kind of token
    let mut mixed: Vec<usize> = Vec::new();
    // The ones of these around which a bracket is never closed
    let mut of_another: Vec<BytePos> = Vec::new();
    let mut leave_open = |outer: usize, mixed: &mut Vec<usize>| {
        while let Some(opener) = mixed.pop_if(|opener| *opener > outer) {
            of_another.push(tokens[opener].start);
        }
    };
    let line = (place.checked_sub(1).map_or(0, |last| tokens[last].end)) as usize;
    for (i, token) in tokens.iter().enumerate() {
        let is_curly = |opener: &mut usize| tokens[*opener].kind == TokenKind::LeftCurly;
        let is_angle = |opener: &mut usize| tokens[*opener].kind == TokenKind::LeftAngle;
        let opener = match token.kind {
            TokenKind::LeftCurly
            | TokenKind::LeftParen
            | TokenKind::LeftSquare
            | TokenKind::LeftAngle => {
                open.push(i);
                None
            }
            TokenKind::RightAngle => open.pop_if(|opener| is_angle(opener)),
            TokenKind::RightParen | TokenKind::RightSquare => {
                while open.pop_if(|opener| is_angle(opener)).is_some() {}
                let opener = open.pop_if(|opener| !is_curly(opener));
                mixed.extend(opener.filter(|opener| {
                    (tokens[*opener].kind == TokenKind::LeftParen)
                        != (token.kind == TokenKind::RightParen)
                }));
                opener
            }
            TokenKind::RightCurly => {
                while let Some(outer) = open.pop_if(|opener| !is_curly(opener)) {
                    if tokens[outer].kind != TokenKind::LeftAngle {
                        leave_open(outer, &mut mixed);
                    }
                }
                (open.pop()).filter(|_| {
                    !content
                        .get(line..token.start as usize)
                        .is_some_and(|between| between.contains('\n'))
                })
            }
            _ => None,
        };
        if let Some(opener) = opener
            && opener < place
            && i >= place
        {
            closed.push(tokens[opener].start);
        }
    }
    for outer in open {
        if matches!(
            tokens[outer].kind,
            TokenKind::LeftParen | TokenKind::LeftSquare
        ) {
            leave_open(outer, &mut mixed);
        }
    }
    closed.retain(|opener| !of_another.contains(opener));
    closed
}

/// The tokens that close the enclosures that are open after `tokens`,
/// innermost last, each with the place of the bracket that opens it
fn open_enclosures(tokens: &[Token]) -> Vec<(TokenKind, BytePos)> {
    let mut open = Vec::new();
    for token in tokens {
        match token.kind {
            TokenKind::LeftCurly => open.push((TokenKind::RightCurly, token.start)),
            TokenKind::LeftParen => open.push((TokenKind::RightParen, token.start)),
            TokenKind::LeftSquare => open.push((TokenKind::RightSquare, token.start)),
            TokenKind::LeftAngle => open.push((TokenKind::RightAngle, token.start)),
            TokenKind::RightAngle => {
                open.pop_if(|(closer, _)| *closer == TokenKind::RightAngle);
            }
            TokenKind::RightCurly => {
                while (open.pop()).is_some_and(|(closer, _)| closer != TokenKind::RightCurly) {}
            }
            // (a range has one of each)
            TokenKind::RightParen | TokenKind::RightSquare => {
                while (open.pop_if(|(closer, _)| *closer == TokenKind::RightAngle)).is_some() {}
                open.pop_if(|(closer, _)| *closer != TokenKind::RightCurly);
            }
            _ => {}
        }
    }
    open
}

/// The parser of a file
pub struct Parser<'a> {
    /// The tokens of the file
    tokens: &'a [Token],
    /// The index of the next token
    pos: usize,
    /// The file being parsed
    file: SourceFile,
    /// The location of the `include` that brought in the file
    including_loc: Option<Span>,
    /// The offset of the end of the file
    end: BytePos,
    /// The first failure past a commit point. The Scala parser reports it if
    /// the parse succeeds otherwise, which happens when an alternative that
    /// fails at the end of the input hides it (see [`Parser::or_else`]).
    first_error: Option<NoSuccess>,
    /// The failure that got furthest among the ones the sequence in progress
    /// went on after (`lastFailure` in the Scala parser)
    last_failure: Option<NoSuccess>,
    /// Whether the parser goes on after errors, and what it has reported
    recovery: Option<Recovery>,
    /// The nodes of the lossless syntax tree, if the parse records them (see
    /// [`parse_syntax`]). The compiler tools do not.
    syntax: Option<syntax_log::SyntaxLog>,
    /// While the lossless syntax tree is recorded: what a production that
    /// failed at its first token would have parsed, with the offset of that
    /// token. The developer tools complete a text from it.
    expected: Vec<(BytePos, SyntaxKind)>,
    /// The token that [`Parser::claim_next`] claimed
    claimed: Option<usize>,
    /// For each token that opens an enclosure, the index of the token that
    /// closes it, or the number of tokens when none does; made at the first
    /// element that is skipped (see `Parser::skip_element`)
    closers: Option<Vec<u32>>,
    /// The indices of the tokens of the syntax errors, in order
    errors_at: Vec<usize>,
    /// Whether the parse reports nothing
    /// (see [`parse_with_missing_name`])
    silent: bool,
}

/// A step in the lossless syntax tree of a file: where a node begins and
/// ends among the tokens that the grammar consumes. A node contains the
/// tokens and nodes between its two events.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SyntaxEvent {
    /// A node of the given kind begins before the token that starts at the
    /// given offset
    Open(SyntaxKind, BytePos),
    /// The innermost open node ends with the token that ends at the given
    /// offset
    Close(BytePos),
    /// The innermost open node ends before the token that starts at the
    /// given offset, where an error stopped its production
    Cut(BytePos),
    /// A node of the given kind contains the given number of events before
    /// this one. It begins before the token that starts at
    /// the first offset and ends with the token that ends at the second.
    Wrap(SyntaxKind, usize, BytePos, BytePos),
}

/// What [`parse_syntax`] records of a file
pub struct Syntax {
    /// The tokens of the grammar, in the order of the text
    pub tokens: Vec<GrammarToken>,
    /// The nodes of the lossless syntax tree among the tokens
    pub events: Vec<SyntaxEvent>,
    /// What a production that failed at its first token would have parsed,
    /// with the offset of that token
    pub expected: Vec<(BytePos, SyntaxKind)>,
}

/// Parse `source_file` as [`parse`] does, and record the nodes of its
/// lossless syntax tree: the tree the developer tools read.
pub fn parse_syntax<T>(source_file: SourceFile, entry: impl FnOnce(&mut Parser) -> T) -> Syntax {
    let content = source_file.read().as_ref().to_string();
    let mut cursor = Cursor::new(source_file, &content, None);
    let has_lexer_errors = cursor.emit_errors();
    let (tokens, in_text) = cursor.tokens_in_text();
    let mut parser = Parser {
        tokens: &tokens,
        pos: 0,
        file: source_file,
        including_loc: None,
        end: content.len() as BytePos,
        first_error: None,
        last_failure: None,
        recovery: has_lexer_errors.then(Recovery::default),
        syntax: Some(syntax_log::SyntaxLog::default()),
        expected: Vec::new(),
        claimed: None,
        closers: None,
        errors_at: Vec::new(),
        silent: false,
    };
    entry(&mut parser);
    Syntax {
        tokens: in_text,
        events: parser.syntax.take().unwrap_or_default().into_events(),
        expected: parser.expected,
    }
}

/// The state of a parse that goes on after errors
#[derive(Default)]
struct Recovery {
    /// The index of the token of the last error reported, if any
    reported: Option<usize>,
}

/// A parser that is run as a part of a sequence. The Scala parser keeps the
/// last failure of each success: the failure that got furthest among the ones
/// the parser went on after, such as an alternative that was not taken or the
/// end of a repetition. When a later part of the sequence fails less far, the
/// last failure is reported instead.
struct Scope {
    /// The last failure of the sequence that the parser is a part of
    outer: Option<NoSuccess>,
}

/// The result of a parser and its last failure
struct Parsed<T> {
    result: ParseResult<T>,
    last_failure: Option<NoSuccess>,
}

impl<T> Parsed<T> {
    /// The failure, if the parser failed without an error
    fn failure(&self) -> Option<NoSuccess> {
        match &self.result {
            Err(no_success) if !no_success.error => Some(*no_success),
            _ => None,
        }
    }
}

/// Committing to a production (`~!` in the Scala parser)
trait Commit: Sized {
    /// Make a failure an error, and record it if it is the first one
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn commit(self, parser: &mut Parser) -> Self {
        self.commit_at(coverage::here(), parser)
    }

    /// [`Commit::commit`] on behalf of the call at `site` in the grammar
    fn commit_at(self, site: coverage::Site, parser: &mut Parser) -> Self;
}

impl<T> Commit for ParseResult<T> {
    fn commit_at(self, site: coverage::Site, parser: &mut Parser) -> Self {
        match self {
            Ok(value) => {
                coverage::succeeded(site);
                Ok(value)
            }
            Err(no_success) if !no_success.error && coverage::failed(site) => Err(no_success),
            Err(mut no_success) => {
                no_success.error = true;
                parser.first_error.get_or_insert(no_success);
                Err(no_success)
            }
        }
    }
}

/// The alternatives `$first | $rest | ...` of the Scala parser: the first one
/// that succeeds or is an error. If all of them fail, the failure is the one
/// that got furthest, the last of them among equals. Each alternative is a
/// [`Scope`].
macro_rules! alt {
    ($parser:expr, $first:expr $(, $rest:expr)* $(,)?) => {{
        let start = $parser.pos;
        let syntax = $parser.syntax_mark();
        let scope = $parser.enter();
        let result = $crate::parser::alternative(|| $first);
        let mut alternatives = $parser.leave_alternative(scope, result);
        $(
            if let Some(failure) = alternatives.failure() {
                $parser.pos = start;
                $parser.syntax_reset(syntax);
                let scope = $parser.enter();
                let alternative = $crate::parser::alternative(|| $rest);
                alternatives = $parser.or_else(failure, scope, alternative);
            }
        )*
        $parser.finish(alternatives)
    }};
}
use alt;

/// Run one alternative of [`alt!`] in a frame of its own. Inlined, each
/// alternative keeps its result in the frame of the production that tries
/// them, which is one level of the recursion over nested input: the frame of
/// a module member was 12 KB.
#[inline(never)]
pub(crate) fn alternative<T>(production: impl FnOnce() -> T) -> T {
    production()
}

impl<'a> Parser<'a> {
    /// A parser of `tokens` that stops at the first error
    fn new(
        tokens: &'a [Token],
        file: SourceFile,
        including_loc: Option<Span>,
        end: usize,
    ) -> Parser<'a> {
        Parser {
            tokens,
            pos: 0,
            file,
            including_loc,
            end: end as BytePos,
            first_error: None,
            last_failure: None,
            recovery: None,
            syntax: None,
            expected: Vec::new(),
            claimed: None,
            closers: None,
            errors_at: Vec::new(),
            silent: false,
        }
    }

    /// Parse the members of a component
    pub fn component_members(&mut self) -> Vec<ComponentMember> {
        self.parse_all_input(Parser::component_members_production)
    }

    /// Parse the members of a module
    pub fn module_members(&mut self) -> Vec<ModuleMember> {
        self.parse_all_input(Parser::module_members_production)
    }

    /// Parse the members of a state machine
    pub fn state_machine_members(&mut self) -> Vec<StateMachineMember> {
        self.parse_all_input(Parser::state_machine_members_production)
    }

    /// Parse the members of a state
    pub fn state_members(&mut self) -> Vec<StateMember> {
        self.parse_all_input(Parser::state_members_production)
    }

    /// Parse the members of a telemetry packet set
    pub fn tlm_packet_set_members(&mut self) -> Vec<TlmPacketSetMember> {
        self.parse_all_input(Parser::tlm_packet_set_members_production)
    }

    /// Parse the members of a telemetry packet
    pub fn tlm_packet_members(&mut self) -> Vec<TlmPacketMember> {
        self.parse_all_input(Parser::tlm_packet_members_production)
    }

    /// Parse the members of a topology
    pub fn topology_members(&mut self) -> Vec<TopologyMember> {
        self.parse_all_input(Parser::topology_members_production)
    }

    /// Parse a translation unit
    pub fn trans_unit(&mut self) -> TransUnit {
        TransUnit(self.module_members())
    }

    /// Run the production `p` of a list of members, which must consume the
    /// whole input, and report the error if it does not (`parseAllInput` and
    /// `parseTokens` in the Scala parser). Then, or if the file has lexer
    /// errors, [`Parser::recover`] what can be parsed.
    fn parse_all_input<T>(&mut self, p: fn(&mut Self) -> ParseResult<Vec<T>>) -> Vec<T> {
        if self.recovery.is_some() {
            return self.recover(p);
        }
        let no_success = match p(self) {
            Ok(members) => match self.first_error.take() {
                Some(error) => error,
                None if self.at_end() => return members,
                None => self.fail(Message::Text("unexpected token")),
            },
            Err(no_success) => no_success,
        };
        self.errors_at.push(no_success.at);
        self.report(no_success);
        self.recovery = Some(Recovery {
            reported: Some(no_success.at),
        });
        self.pos = 0;
        self.syntax_reset(0);
        self.recover(p)
    }

    /// Parse the whole input with `p` in a way the Scala parser does not: an
    /// element sequence skips an element that does not parse and goes on
    /// (see [`sequence`]), and the errors after the first one are reported
    /// too. Tokens that no production accepts are skipped.
    fn recover<T>(&mut self, p: fn(&mut Self) -> ParseResult<Vec<T>>) -> Vec<T> {
        let mut members = Vec::new();
        loop {
            match p(self) {
                Ok(more) => members.extend(more),
                Err(no_success) => self.report_recovered(no_success),
            }
            if self.at_end() {
                return members;
            }
            let unexpected = self.fail(Message::Text("unexpected token"));
            self.report_recovered(unexpected);
            self.pos += 1;
        }
    }

    /// Report a syntax error
    fn report(&mut self, no_success: NoSuccess) {
        if let (Some(_), Message::Expected(kind)) = (&self.syntax, &no_success.msg) {
            let at = self
                .tokens
                .get(no_success.at)
                .map_or(self.end, |token| token.start);
            self.expected.push((at, SyntaxKind::from(*kind)));
        }
        let span = match self.tokens.get(no_success.at) {
            Some(token) => token.span,
            None => Span::new(self.file, self.end, 0, self.including_loc),
        };
        if !self.silent {
            no_success.diagnostic(span).emit();
        }
    }

    /// Report a syntax error found while recovering, unless it is at or
    /// before one that has been reported
    fn report_recovered(&mut self, no_success: NoSuccess) {
        let Some(recovery) = &mut self.recovery else {
            return;
        };
        if recovery.reported.is_none_or(|at| no_success.at > at) {
            if self.errors_at.last() != Some(&no_success.at) {
                self.errors_at.push(no_success.at);
            }
            if no_success.at < self.tokens.len() {
                recovery.reported = Some(no_success.at);
                self.report(no_success);
            }
        }
    }

    /// Report a syntax error found while recovering in the element that
    /// starts at the token `start`, unless an error has been reported in the
    /// element
    fn report_recovered_element(&mut self, no_success: NoSuccess, start: usize) {
        let is_new = self
            .recovery
            .as_ref()
            .is_some_and(|recovery| recovery.reported.is_none_or(|at| start > at));
        if is_new {
            self.report_recovered(no_success);
        }
    }

    /// Whether all tokens have been consumed
    fn at_end(&self) -> bool {
        self.pos >= self.tokens.len()
    }

    /// The kind of the next token
    fn peek(&self) -> TokenKind {
        self.tokens.get(self.pos).map_or(TokenKind::EOF, |t| t.kind)
    }

    /// A failure at the next token
    fn fail(&self, msg: Message) -> NoSuccess {
        NoSuccess {
            msg,
            at: self.pos,
            error: false,
        }
    }

    /// The production that always fails with `msg` (`failure` in the Scala
    /// parser)
    fn failure<T>(&self, msg: &'static str) -> ParseResult<T> {
        Err(self.fail(Message::Text(msg)))
    }

    /// Accept the next token if it is a `kind`
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn accept(&mut self, kind: TokenKind) -> ParseResult<&'a Token> {
        self.accept_at(coverage::here(), kind)
    }

    /// [`Parser::accept`] on behalf of the call at `site` in the grammar
    fn accept_at(&mut self, site: coverage::Site, kind: TokenKind) -> ParseResult<&'a Token> {
        match self.tokens.get(self.pos) {
            Some(token) if token.kind == kind => {
                coverage::succeeded(site);
                self.pos += 1;
                Ok(token)
            }
            Some(_) => Err(self.fail(Message::Expected(kind))),
            None => Err(self.fail(Message::Text("end of input"))),
        }
    }

    /// Accept the next token if it is the keyword `keyword`
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn keyword(&mut self, keyword: KeywordKind) -> ParseResult<&'a Token> {
        self.accept(TokenKind::Keyword(keyword))
    }

    /// Where a token is, for comparing failures: its offset in the file. The
    /// end of the input is before every token, as in the Scala parser, where
    /// it has no position.
    fn position(&self, at: usize) -> Option<BytePos> {
        self.tokens.get(at).map(|token| token.start)
    }

    /// Begin a [`Scope`]
    fn enter(&mut self) -> Scope {
        Scope {
            outer: self.last_failure.take(),
        }
    }

    /// End `scope`, in which a parser gave `result`. Returns the result and
    /// the last failure of the parser.
    fn leave_alternative<T>(&mut self, scope: Scope, result: ParseResult<T>) -> Parsed<T> {
        let last_failure = std::mem::replace(&mut self.last_failure, scope.outer);
        let result = match result {
            Err(failure) if !failure.error => Err(self.further(failure, last_failure)),
            result => result,
        };
        Parsed {
            result,
            last_failure,
        }
    }

    /// End `scope`, in which the next part of a sequence gave `result`
    /// (`flatMapWithNext` in the Scala parser)
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn leave<T>(&mut self, scope: Scope, result: ParseResult<T>) -> ParseResult<T> {
        let parsed = self.leave_alternative(scope, result);
        self.finish(parsed)
    }

    /// Go on after a part of a sequence: its last failure joins the ones of
    /// the parts before it
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn finish<T>(&mut self, parsed: Parsed<T>) -> ParseResult<T> {
        if parsed.result.is_ok() {
            coverage::succeeded(coverage::here());
            self.last_failure = self.select(self.last_failure, parsed.last_failure);
        }
        parsed.result
    }

    /// The failure that got furthest, the first one among equals
    /// (`selectLastFailure` in the Scala parser)
    fn select(&self, first: Option<NoSuccess>, second: Option<NoSuccess>) -> Option<NoSuccess> {
        match first {
            Some(first) => Some(self.further(first, second)),
            None => second,
        }
    }

    /// `first`, unless `second` got further
    fn further(&self, first: NoSuccess, second: Option<NoSuccess>) -> NoSuccess {
        match second {
            Some(second) if self.position(first.at) < self.position(second.at) => second,
            _ => first,
        }
    }

    /// The result of `failure | alternative` (`Failure.append` in the Scala
    /// parser), where the alternative gave `result` in `scope`. An
    /// alternative that does not succeed counts if it got as far as
    /// `failure`. In particular, an alternative that is an error at the end
    /// of the input gives way to a failure before it.
    fn or_else<T>(
        &mut self,
        failure: NoSuccess,
        scope: Scope,
        result: ParseResult<T>,
    ) -> Parsed<T> {
        let alternative = self.leave_alternative(scope, result);
        match alternative.result {
            Ok(value) => Parsed {
                result: Ok(value),
                last_failure: self.select(Some(failure), alternative.last_failure),
            },
            Err(no_success) if self.position(no_success.at) < self.position(failure.at) => Parsed {
                result: Err(failure),
                last_failure: None,
            },
            result => Parsed {
                result,
                last_failure: None,
            },
        }
    }

    /// Run the production `p` as a part of the sequence in progress
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn scope<T>(&mut self, p: impl FnOnce(&mut Self) -> ParseResult<T>) -> ParseResult<T> {
        let scope = self.enter();
        let result = p(self);
        self.leave(scope, result)
    }

    /// An optional `p` (`opt` in the Scala parser)
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn opt<T>(&mut self, p: impl FnOnce(&mut Self) -> ParseResult<T>) -> ParseResult<Option<T>> {
        let start = self.pos;
        let syntax = self.syntax_mark();
        let scope = self.enter();
        let result = p(self);
        let parsed = self.leave_alternative(scope, result);
        let parsed = match parsed.failure() {
            Some(failure) => {
                self.pos = start;
                self.syntax_reset(syntax);
                Parsed {
                    result: Ok(None),
                    last_failure: Some(failure),
                }
            }
            None => Parsed {
                result: parsed.result.map(Some),
                last_failure: parsed.last_failure,
            },
        };
        self.finish(parsed)
    }

    /// Zero or more `p` (`rep` in the Scala parser)
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn rep<T>(&mut self, mut p: impl FnMut(&mut Self) -> ParseResult<T>) -> ParseResult<Vec<T>> {
        let mut values = Vec::new();
        let mut last_failure = None;
        loop {
            let start = self.pos;
            let syntax = self.syntax_mark();
            let scope = self.enter();
            let result = p(self);
            let parsed = self.leave_alternative(scope, result);
            match parsed.result {
                Ok(value) => {
                    values.push(value);
                    last_failure = self.select(parsed.last_failure, last_failure);
                }
                Err(no_success) if no_success.error => return Err(no_success),
                Err(failure) => {
                    self.pos = start;
                    self.syntax_reset(syntax);
                    last_failure = self.select(last_failure, Some(failure));
                    return self.finish(Parsed {
                        result: Ok(values),
                        last_failure,
                    });
                }
            }
        }
    }

    /// Run a production that can contain itself, one level deeper. The
    /// Scala parser recurses on the stack of its JVM and has no limit of its
    /// own; this one takes more stack when it needs it.
    fn nested<T>(&mut self, p: impl FnOnce(&mut Self) -> ParseResult<T>) -> ParseResult<T> {
        fpp_core::stack::grow(|| p(self))
    }

    /// A parenthesized part of a Scala production, so that it can be
    /// committed to as a whole
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn group<T>(&mut self, p: impl FnOnce(&mut Self) -> ParseResult<T>) -> ParseResult<T> {
        self.scope(p)
    }

    /// `open ~>! p <~! close`
    #[cfg_attr(feature = "production-coverage", track_caller)]
    fn enclosed<T>(
        &mut self,
        open: TokenKind,
        close: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.enclosed_at(coverage::here(), open, close, p)
    }

    /// [`Parser::enclosed`] on behalf of the call at `site` in the grammar
    fn enclosed_at<T>(
        &mut self,
        site: coverage::Site,
        open: TokenKind,
        close: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.accept_at(site, open)?;
        let value = p(self).commit_at(site, self)?;
        self.accept_at(site, close).commit_at(site.second(), self)?;
        Ok(value)
    }

    /// How many syntax events have been recorded
    fn syntax_mark(&self) -> usize {
        self.syntax.as_ref().map_or(0, syntax_log::SyntaxLog::len)
    }

    /// Forget the syntax events after the first `mark`: the parser has gone
    /// back to where it was then
    fn syntax_reset(&mut self, mark: usize) {
        if let Some(events) = &mut self.syntax {
            events.reset(mark);
        }
    }

    /// The offset of the next token, the end of the file if there is none
    fn offset(&self) -> BytePos {
        self.tokens
            .get(self.pos)
            .map_or(self.end, |token| token.start)
    }

    /// Whether the parse records the lossless syntax tree
    fn is_recording_syntax(&self) -> bool {
        self.syntax.is_some()
    }

    /// Where the token `at` starts
    fn offset_of(&self, at: usize) -> BytePos {
        self.tokens.get(at).map_or(self.end, |token| token.start)
    }

    /// Run the production `p`, whose tokens make a node of the lossless
    /// syntax tree if it succeeds
    fn syntax<T>(
        &mut self,
        kind: SyntaxKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        let (mark, start) = (self.syntax_mark(), self.pos);
        let open = SyntaxEvent::Open(kind, self.offset());
        if let Some(events) = &mut self.syntax {
            events.push(open);
        }
        let result = p(self);
        if let (
            Some(_),
            Err(no_success),
            SyntaxKind::QUAL_IDENT | SyntaxKind::TYPE_NAME | SyntaxKind::EXPR,
        ) = (&self.syntax, &result, kind)
            && no_success.at == start
            && self.expected.last() != Some(&(self.offset_of(start), kind))
        {
            self.expected.push((self.offset_of(start), kind));
        }
        // What was parsed of a production that an error ends is a node too:
        // the developer tools complete it
        let close = match &result {
            Ok(_) => Some(SyntaxEvent::Close(self.syntax_end())),
            Err(no_success) if no_success.error && self.recovery.is_some() && self.pos > start => {
                Some(SyntaxEvent::Cut(self.offset()))
            }
            Err(_) => None,
        };
        match (close, &mut self.syntax) {
            (Some(close), Some(events)) => events.push(close),
            _ => self.syntax_reset(mark),
        }
        result
    }

    /// [`Parser::syntax`] for a production that is a scope of its own
    fn syntax_scope<T>(
        &mut self,
        kind: SyntaxKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.syntax(kind, |parser| parser.scope(p))
    }

    /// Make a node of the lossless syntax tree of what has been parsed from
    /// the token `start`, where the syntax events were at `mark`
    fn syntax_wrap(&mut self, kind: SyntaxKind, mark: usize, start: usize) {
        let first = self.tokens.get(start).map_or(self.end, |token| token.start);
        let wrap = SyntaxEvent::Wrap(kind, self.syntax_mark() - mark, first, self.syntax_end());
        if let Some(events) = &mut self.syntax {
            events.push(wrap);
        }
    }

    /// Where the last token consumed ends
    fn last_end(&self) -> BytePos {
        match self.pos.checked_sub(1).and_then(|i| self.tokens.get(i)) {
            Some(token) => token.end,
            None => 0,
        }
    }

    /// Where the nodes of the lossless syntax tree that end here end: after
    /// the last token consumed, or after the next token if it is claimed
    fn syntax_end(&self) -> BytePos {
        match self.tokens.get(self.pos) {
            Some(token) if self.claimed == Some(self.pos) => token.end,
            _ => self.last_end(),
        }
    }

    /// Make the next token, which no production consumes, part of the nodes
    /// of the lossless syntax tree that end before it
    fn claim_next(&mut self) {
        self.claimed = Some(self.pos);
    }

    /// The node of a production that began at the token `start` and ends at
    /// the last token consumed (`node` in the Scala parser)
    fn node(&self, start: usize) -> fpp_core::Node {
        fpp_core::Node::new(self.span_from(start))
    }

    /// The node of a part of the syntax that is not a node in the Scala
    /// parser, which therefore takes none of its identifiers
    fn plain_node(&self, start: usize) -> fpp_core::Node {
        fpp_core::Node::new_unnumbered(self.span_from(start))
    }

    /// The span from the token `start` to the last token consumed
    fn span_from(&self, start: usize) -> Span {
        let first = match self.tokens.get(start) {
            Some(token) => token.start,
            None => self.end,
        };
        let last = match self.pos.checked_sub(1).and_then(|i| self.tokens.get(i)) {
            Some(token) if self.pos > start => token.end,
            _ => first,
        };
        Span::new(self.file, first, last - first, self.including_loc)
    }
}
