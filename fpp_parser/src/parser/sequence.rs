//! The element sequences of the grammar: `annotatedElementSequence` and
//! `elementSequence` in the Scala parser.
//!
//! When the parser is recovering (see [`Parser::recover`]), a sequence does
//! not end at an element that does not parse: it reports the error, skips to
//! the next element, and goes on.

use super::no_success::Message;
use super::no_success::NoSuccess;
use super::syntax_log::Recorded;
use super::{Commit, ParseResult, Parsed, Parser, alt};
use fpp_ast::AstNode;
use fpp_lexer::TokenKind::{self, *};
use std::ops::Range;

/// The parses of the element of an annotated element sequence. The Scala
/// parser parses an element up to three times: as a terminated element in two
/// ways, and as an unterminated one. Here the element is parsed once at each
/// position, and its result is replayed, so that nested sequences take linear
/// time. A replay gives the nodes of the parse the identifiers that parsing
/// again would have given them ([`fpp_core::Node::reference_id`]).
struct ElementMemo<T> {
    parses: Vec<ElementParse<T>>,
}

/// The result of parsing an element at a position
struct ElementParse<T> {
    /// The index of the token where the element starts
    start: usize,
    /// The index of the token after the element
    end: usize,
    /// The element, until the sequence takes it
    element: Option<T>,
    /// The failure or error, if the element did not parse
    no_success: Option<NoSuccess>,
    /// The last failure of the parse
    last_failure: Option<NoSuccess>,
    /// The reference identifiers of the nodes that the parse created
    node_ids: Range<usize>,
    /// The nodes of the lossless syntax tree in the element, if the parse
    /// records them
    syntax: Option<Recorded>,
}

/// A terminated or unterminated element: its pre-annotations, the index of
/// the token where it starts, and its post-annotations
type AnnotatedElement = (Vec<String>, usize, Vec<String>);

impl<T> ElementMemo<T> {
    /// Forget the parses before the token `start`
    fn begin_element(&mut self, start: usize) {
        self.parses.retain(|parse| parse.start >= start);
    }

    /// Take the element that starts at the token `start`
    fn take(&mut self, start: usize) -> T {
        self.parses
            .iter_mut()
            .find(|parse| parse.start == start)
            .and_then(|parse| parse.element.take())
            .expect("the element was parsed")
    }
}

impl<'a> Parser<'a> {
    /// Parse a sequence of elements with optional annotations, each
    /// terminated by `punct`, an end of line or a post-annotation, except
    /// that the last one need not be. The sequence may start with ends of
    /// line.
    ///
    /// In the Scala parser this is
    ///
    /// ```text
    /// prefix = elt | rep1(preAnnotation) ~! elt
    /// punctTerminatedElt = (prefix <~ (punct | eol)) ~ rep(postAnnotation)
    /// annotationTerminatedElt = prefix ~ rep1(postAnnotation)
    /// terminatedElt = punctTerminatedElt | annotationTerminatedElt
    /// unterminatedElt = rep(preAnnotation) ~ elt
    /// rep(eol) ~> rep(terminatedElt) ~ opt(unterminatedElt)
    /// ```
    pub(super) fn annotated_element_sequence<T: AstNode>(
        &mut self,
        elt: impl Fn(&mut Self) -> ParseResult<T>,
        punct: TokenKind,
    ) -> ParseResult<Vec<T>> {
        if self.recovery.is_some() {
            return self.recovering_annotated_element_sequence(elt, punct);
        }
        self.scope(|p| {
            p.rep(|p| p.accept(Eol))?;
            let mut memo = ElementMemo { parses: Vec::new() };
            let mut elts = Vec::new();
            let terminated = p.rep(|p| {
                memo.begin_element(p.pos);
                alt!(
                    p,
                    p.punct_terminated_elt(&elt, punct, &mut memo),
                    p.annotation_terminated_elt(&elt, &mut memo),
                )
                .map(|element| elts.push(annotated(element, &mut memo)))
            });
            terminated?;
            let unterminated = p.opt(|p| {
                p.scope(|p| {
                    let pre_annotation = p.annotations(PreAnnotation)?;
                    let start = p.memoized(&elt, &mut memo)?;
                    Ok((pre_annotation, start, vec![]))
                })
            })?;
            elts.extend(unterminated.map(|element| annotated(element, &mut memo)));
            Ok(elts)
        })
    }

    /// `(prefix <~ (punct | eol)) ~ rep(postAnnotation)`
    fn punct_terminated_elt<T>(
        &mut self,
        elt: &impl Fn(&mut Self) -> ParseResult<T>,
        punct: TokenKind,
        memo: &mut ElementMemo<T>,
    ) -> ParseResult<AnnotatedElement> {
        self.scope(|p| {
            let (pre_annotation, start) = p.prefix(elt, memo)?;
            p.separator(punct)?;
            let post_annotation = p.annotations(PostAnnotation)?;
            Ok((pre_annotation, start, post_annotation))
        })
    }

    /// `prefix ~ rep1(postAnnotation)`
    fn annotation_terminated_elt<T>(
        &mut self,
        elt: &impl Fn(&mut Self) -> ParseResult<T>,
        memo: &mut ElementMemo<T>,
    ) -> ParseResult<AnnotatedElement> {
        self.scope(|p| {
            let (pre_annotation, start) = p.prefix(elt, memo)?;
            let post_annotation = p.annotations1(PostAnnotation)?;
            Ok((pre_annotation, start, post_annotation))
        })
    }

    /// `elt | rep1(preAnnotation) ~! elt`: an element with its
    /// pre-annotations, which commit to the element
    fn prefix<T>(
        &mut self,
        elt: &impl Fn(&mut Self) -> ParseResult<T>,
        memo: &mut ElementMemo<T>,
    ) -> ParseResult<(Vec<String>, usize)> {
        self.scope(|p| {
            alt!(
                p,
                p.memoized(elt, memo).map(|start| (vec![], start)),
                p.scope(|p| {
                    let pre_annotation = p.annotations1(PreAnnotation)?;
                    let start = p.memoized(elt, memo).commit(p)?;
                    Ok((pre_annotation, start))
                }),
            )
        })
    }

    /// Parse an element, or replay its parse at this position. Returns the
    /// index of the token where the element starts, which gives the element.
    fn memoized<T>(
        &mut self,
        elt: &impl Fn(&mut Self) -> ParseResult<T>,
        memo: &mut ElementMemo<T>,
    ) -> ParseResult<usize> {
        let start = self.pos;
        let parse = match memo.parses.iter_mut().find(|parse| parse.start == start) {
            Some(parse) => {
                let first = fpp_core::reference_id_count();
                fpp_core::reference_ids_renew(parse.node_ids.clone());
                parse.node_ids = first..fpp_core::reference_id_count();
                if let (Some(events), Some(recorded)) = (&mut self.syntax, &parse.syntax) {
                    events.replay(recorded);
                }
                &*parse
            }
            None => {
                let first = fpp_core::reference_id_count();
                let syntax = self.syntax_mark();
                let scope = self.enter();
                let result = elt(self);
                let parsed = self.leave_alternative(scope, result);
                let (element, no_success) = match parsed.result {
                    Ok(element) => (Some(element), None),
                    Err(no_success) => (None, Some(no_success)),
                };
                memo.parses.push(ElementParse {
                    start,
                    end: self.pos,
                    element,
                    no_success,
                    last_failure: parsed.last_failure,
                    node_ids: first..fpp_core::reference_id_count(),
                    syntax: self.syntax.as_ref().map(|events| events.recorded(syntax)),
                });
                memo.parses.last().expect("a parse was added")
            }
        };
        self.pos = parse.end;
        self.finish(Parsed {
            result: match parse.no_success {
                Some(no_success) => Err(no_success),
                None => Ok(start),
            },
            last_failure: parse.last_failure,
        })
    }

    /// `rep(annotation)`, for the annotations of the kind `kind`
    fn annotations(&mut self, kind: TokenKind) -> ParseResult<Vec<String>> {
        self.rep(|p| p.accept(kind).map(|token| token.str().to_string()))
    }

    /// `rep1(annotation)`, for the annotations of the kind `kind`
    fn annotations1(&mut self, kind: TokenKind) -> ParseResult<Vec<String>> {
        self.scope(|p| {
            let first = p.accept(kind)?;
            let mut annotations = vec![first.str().to_string()];
            annotations.extend(p.annotations(kind)?);
            Ok(annotations)
        })
    }

    /// `sep | eol`
    fn separator(&mut self, sep: TokenKind) -> ParseResult<()> {
        alt!(self, self.accept(sep), self.accept(Eol)).map(|_| ())
    }

    /// Parse a sequence of elements separated by `sep` or an end of line. A
    /// separator may follow the last element, or stand alone in an empty
    /// sequence. In the Scala parser this is
    /// `repsep(elt, sep | eol) <~ opt(sep | eol)`.
    pub(super) fn element_sequence<T>(
        &mut self,
        elt: impl Fn(&mut Self) -> ParseResult<T>,
        sep: TokenKind,
    ) -> ParseResult<Vec<T>> {
        if self.recovery.is_some() {
            return self.recovering_element_sequence(elt, sep);
        }
        self.scope(|p| {
            let elts = alt!(
                p,
                p.scope(|p| {
                    let mut elts = vec![p.scope(&elt)?];
                    let rest = p.rep(|p| {
                        p.scope(|p| {
                            p.separator(sep)?;
                            p.scope(&elt)
                        })
                    })?;
                    elts.extend(rest);
                    Ok(elts)
                }),
                Ok(vec![]),
            )?;
            p.opt(|p| p.separator(sep))?;
            Ok(elts)
        })
    }

    /// [`Parser::annotated_element_sequence`] when recovering
    fn recovering_annotated_element_sequence<T: AstNode>(
        &mut self,
        elt: impl Fn(&mut Self) -> ParseResult<T>,
        punct: TokenKind,
    ) -> ParseResult<Vec<T>> {
        while self.peek() == Eol {
            self.pos += 1;
        }
        let mut elts = Vec::new();
        loop {
            let start = self.pos;
            let syntax = self.syntax_mark();
            let pre_annotation = self.recovering_annotations(PreAnnotation);
            let element = match elt(self) {
                Ok(element) => element,
                Err(no_success) => {
                    let is_error = no_success.error || !pre_annotation.is_empty();
                    self.pos = start;
                    if !no_success.error {
                        self.syntax_reset(syntax);
                    }
                    if (is_error || !self.at_sequence_end()) && {
                        self.report_recovered_element(no_success, start);
                        self.skip_element(punct)
                    } {
                        continue;
                    }
                    return Ok(elts);
                }
            };
            let has_terminator = self.skip_separator(punct);
            let post_annotation = self.recovering_annotations(PostAnnotation);
            let is_terminated = has_terminator || !post_annotation.is_empty();
            fpp_core::Node::annotate(&element.id(), pre_annotation, post_annotation);
            elts.push(element);
            if !is_terminated && !self.skip_unexpected(punct) {
                // The unterminated element is the last one
                return Ok(elts);
            }
        }
    }

    /// The annotations of the kind `kind` that come next
    fn recovering_annotations(&mut self, kind: TokenKind) -> Vec<String> {
        let mut annotations = Vec::new();
        while let Ok(token) = self.accept(kind) {
            annotations.push(token.str().to_string());
        }
        annotations
    }

    /// [`Parser::element_sequence`] when recovering
    fn recovering_element_sequence<T>(
        &mut self,
        elt: impl Fn(&mut Self) -> ParseResult<T>,
        sep: TokenKind,
    ) -> ParseResult<Vec<T>> {
        let mut elts = Vec::new();
        loop {
            let start = self.pos;
            let syntax = self.syntax_mark();
            match elt(self) {
                Ok(element) => elts.push(element),
                Err(no_success) => {
                    self.pos = start;
                    if !no_success.error {
                        self.syntax_reset(syntax);
                    }
                    if (no_success.error || !self.at_plain_sequence_end()) && {
                        self.report_recovered_element(no_success, start);
                        self.skip_element(sep)
                    } {
                        continue;
                    }
                    return Ok(elts);
                }
            }
            if !self.skip_separator(sep) && !self.skip_unexpected(sep) {
                break;
            }
        }
        self.skip_separator(sep);
        Ok(elts)
    }

    /// Accept `sep` or an end of line, if one of them is next
    fn skip_separator(&mut self, sep: TokenKind) -> bool {
        let kind = self.peek();
        let is_separator = kind == sep || kind == Eol;
        if is_separator {
            self.pos += 1;
        }
        is_separator
    }

    /// Whether the next token ends any sequence: a closing token or the end
    /// of the input
    fn at_sequence_end(&mut self) -> bool {
        match self.peek() {
            EOF | RightCurly => true,
            RightParen | RightSquare | RightAngle => self.is_paired(),
            _ => false,
        }
    }

    /// Whether the next token, `<` or a closing token other than `}`, has the
    /// other one. One that has not is no bracket: a text without vectors may
    /// have `1 < 2`, and a `]` that nothing opens does not end a module.
    fn is_paired(&mut self) -> bool {
        let pos = self.pos;
        self.closers()[pos] as usize != self.tokens.len()
    }

    /// Whether the next token ends a sequence of elements without
    /// annotations. Such a sequence may have nothing around it (`implements
    /// A, B {`): it ends where the members of the definition begin, so that
    /// these are read.
    fn at_plain_sequence_end(&mut self) -> bool {
        self.at_sequence_end() || self.peek() == LeftCurly
    }

    /// When recovering, after an element that nothing separates from what
    /// follows: report what follows, unless the sequence ends there, and skip
    /// to the next element. Returns whether the sequence goes on.
    fn skip_unexpected(&mut self, sep: TokenKind) -> bool {
        if self.at_plain_sequence_end() {
            return false;
        }
        let unexpected = self.fail(Message::Text("unexpected token"));
        self.report_recovered(unexpected);
        self.skip_element(sep)
    }

    /// When recovering, skip the rest of an element: past the next `sep` or
    /// end of line outside any enclosed tokens, or up to the token that
    /// closes the sequence. Returns whether the sequence goes on.
    ///
    /// Enclosed tokens are passed in one step: every sequence around an
    /// element that is in error skips it, each from its own start, and
    /// token by token that is quadratic in the depth of the nesting.
    fn skip_element(&mut self, sep: TokenKind) -> bool {
        loop {
            let kind = self.peek();
            match kind {
                EOF | RightCurly => return false,
                RightParen | RightSquare | RightAngle if self.is_paired() => return false,
                LeftAngle if !self.is_paired() => self.pos += 1,
                LeftCurly | LeftParen | LeftSquare | LeftAngle => {
                    let opener = self.pos;
                    let closer = self.closers()[opener] as usize;
                    if closer == self.tokens.len() {
                        self.pos = closer;
                        return false;
                    }
                    match self.tokens[closer].kind {
                        // Not closed: its line is the rest of the element
                        Eol => {
                            self.pos = closer + 1;
                            return true;
                        }
                        RightCurly if kind != LeftCurly => {
                            self.pos = closer;
                            return false;
                        }
                        _ => self.pos = closer + 1,
                    }
                }
                _ => {
                    self.pos += 1;
                    if kind == sep || kind == Eol {
                        return true;
                    }
                }
            }
        }
    }

    /// For each token that opens an enclosure, the index of the token that
    /// closes it, or the number of tokens. `}` closes the innermost `{`, `]`
    /// and `)` the innermost `[` or `(` (a range has one of each) that no `{`
    /// encloses, and `>` closes `<` and nothing else. A `]`, `)` or `>` that
    /// closes has its own index.
    ///
    /// A `[` or `(` that a `}` or the end of the text leaves open is one that
    /// is not written to its end yet: it has the index of the next end of
    /// line outside what it encloses, or of that `}`.
    fn closers(&mut self) -> &[u32] {
        let tokens = self.tokens;
        self.closers.get_or_insert_with(|| {
            let mut closers = vec![tokens.len() as u32; tokens.len()];
            let mut open: Vec<usize> = Vec::new();
            for (i, token) in tokens.iter().enumerate() {
                match token.kind {
                    LeftCurly | LeftParen | LeftSquare | LeftAngle => open.push(i),
                    // (one that has an end of line already, and so have those
                    // around it)
                    Eol => {
                        for &opener in open.iter().rev() {
                            match tokens[opener].kind {
                                LeftCurly => break,
                                LeftAngle => {}
                                _ if closers[opener] as usize != tokens.len() => break,
                                _ => closers[opener] = i as u32,
                            }
                        }
                    }
                    RightAngle => {
                        if let Some(opener) =
                            open.pop_if(|opener| tokens[*opener].kind == LeftAngle)
                        {
                            closers[opener] = i as u32;
                            closers[i] = i as u32;
                        }
                    }
                    RightParen | RightSquare => {
                        while (open.pop_if(|opener| tokens[*opener].kind == LeftAngle)).is_some() {}
                        if let Some(opener) =
                            open.pop_if(|opener| tokens[*opener].kind != LeftCurly)
                        {
                            closers[opener] = i as u32;
                            closers[i] = i as u32;
                        }
                    }
                    RightCurly => {
                        while let Some(opener) = open.pop() {
                            let kind = tokens[opener].kind;
                            if kind == LeftCurly || closers[opener] as usize == tokens.len() {
                                // (`<` is not closed by it)
                                if kind != LeftAngle {
                                    closers[opener] = i as u32;
                                }
                            }
                            if kind == LeftCurly {
                                break;
                            }
                        }
                    }
                    _ => {}
                }
            }
            closers
        })
    }
}

/// Annotate the element `element` of `memo` and return it
fn annotated<T: AstNode>(element: AnnotatedElement, memo: &mut ElementMemo<T>) -> T {
    let (pre_annotation, start, post_annotation) = element;
    let element = memo.take(start);
    fpp_core::Node::annotate(&element.id(), pre_annotation, post_annotation);
    element
}
