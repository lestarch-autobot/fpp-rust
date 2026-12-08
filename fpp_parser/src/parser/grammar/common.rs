//! The productions that the others share: identifiers, names, string
//! literals and the clauses of a specifier (`Parser.scala`: `ident`,
//! `qualIdent`, `literalString`, `index`, and the `~>` and `opt` idioms).

use super::super::{Commit, ParseResult, Parser};
use crate::SyntaxKind::{self, *};
use crate::token::Token;
use fpp_ast::*;
use fpp_core::{BytePos, Span};
use fpp_lexer::KeywordKind::{self};
use fpp_lexer::TokenKind::{self, *};

use super::P;

impl<'a> Parser<'a> {
    /// `lbracket ~>! exprNode <~! rbracket`
    pub(super) fn index(&mut self) -> ParseResult<Expr> {
        self.syntax_scope(INDEX_OR_SIZE, |p| {
            p.enclosed(LeftSquare, RightSquare, P::expr_node)
        })
    }

    /// `opt(dot) ~ qualIdentNodeList`. The node of an absolute identifier
    /// starts at its leading `.`.
    pub(super) fn qual_ident(&mut self) -> ParseResult<QualIdent> {
        self.syntax_scope(QUAL_IDENT, |p| {
            let dot = p.opt(|p| p.accept(Dot))?;
            let (first, rest) = p.qual_ident_node_list()?;
            p.dangling_dot();
            Ok(match dot {
                Some(dot) => QualIdent::from_node_list_at(dot.span, first, rest, true),
                None => QualIdent::from_node_list(first, rest, false),
            })
        })
    }

    /// For the lossless syntax tree, a dot that no name follows is part of
    /// the qualified identifier or expression that it ends: the developer
    /// tools complete the name there. The dot is not consumed, so the error
    /// that follows is the one of the compiler tools.
    pub(super) fn dangling_dot(&mut self) {
        if self.is_recording_syntax() && self.peek() == Dot {
            self.claim_next();
        }
    }

    /// `rep1sep(node(ident), dot)`: the first identifier and the ones after it
    pub(super) fn qual_ident_node_list(&mut self) -> ParseResult<(Ident, Vec<Ident>)> {
        self.scope(|p| Ok((p.ident()?, p.rep(P::dot_ident)?)))
    }

    /// `first ~> second`
    pub(super) fn keywords(
        &mut self,
        first: KeywordKind,
        second: KeywordKind,
    ) -> ParseResult<&'a Token> {
        self.scope(|p| {
            p.keyword(first)?;
            p.keyword(second)
        })
    }

    /// `first ~>! p`
    pub(super) fn after<T>(
        &mut self,
        first: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.accept(first)?;
        self.scope(p).commit(self)
    }

    /// `first ~>! p`, for a keyword
    pub(super) fn after_keyword<T>(
        &mut self,
        first: KeywordKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.after(Keyword(first), p)
    }

    /// `opt(first ~>! p)`
    pub(super) fn opt_after<T>(
        &mut self,
        first: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Option<T>> {
        self.opt(|parser| parser.after(first, p))
    }

    /// `opt(first ~>! p)`, for a keyword
    pub(super) fn opt_after_keyword<T>(
        &mut self,
        first: KeywordKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Option<T>> {
        self.opt_after(Keyword(first), p)
    }

    /// `opt(first ~>! p)`, for a keyword: a node of the lossless syntax tree
    pub(super) fn opt_clause<T>(
        &mut self,
        kind: SyntaxKind,
        first: KeywordKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Option<T>> {
        self.opt(|parser| parser.syntax(kind, |parser| parser.after(Keyword(first), p)))
    }

    /// [`Parser::enclosed`]: a node of the lossless syntax tree
    pub(super) fn list<T>(
        &mut self,
        kind: SyntaxKind,
        open: TokenKind,
        close: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.syntax(kind, |parser| parser.enclosed(open, close, p))
    }

    /// `first ~>! ident`: the name of a definition after its keyword
    pub(super) fn name_after(&mut self, first: KeywordKind) -> ParseResult<Name> {
        self.scope(|p| p.after_keyword(first, P::name))
    }

    /// `dot ~> node(ident)`
    pub(super) fn dot_ident(&mut self) -> ParseResult<Ident> {
        self.scope(|p| {
            p.accept(Dot)?;
            p.ident()
        })
    }

    /// `node(ident)`
    pub(super) fn ident(&mut self) -> ParseResult<Ident> {
        self.scope(|p| {
            let start = p.pos;
            let data = p.accept(Identifier)?.str().to_string();
            Ok(Ident {
                node_id: p.node(start),
                data,
            })
        })
    }

    /// `ident`, as the name of a definition
    pub(super) fn name(&mut self) -> ParseResult<Name> {
        self.syntax_scope(NAME, |p| {
            let start = p.pos;
            let data = p.accept(Identifier)?.str().to_string();
            Ok(Name {
                node_id: p.plain_node(start),
                data,
            })
        })
    }

    /// Accept a string literal, on one line or several
    pub(super) fn literal_string_token(&mut self) -> ParseResult<&'a Token> {
        self.scope(|p| match p.peek() {
            kind @ LiteralMultilineString { .. } => p.accept(kind),
            _ => p.accept(LiteralString),
        })
    }

    /// `node(literalString)`. The `inner_span` of the literal covers the
    /// source text between the quotes, before any escape or indent is removed
    /// from it.
    pub(super) fn literal_string(&mut self) -> ParseResult<LitString> {
        self.scope(|p| {
            let literal = p.literal_string_plain()?;
            fpp_core::Node::number(&literal.node_id);
            Ok(literal)
        })
    }

    /// `literalString`: a string that is not a node in the Scala parser
    pub(super) fn literal_string_plain(&mut self) -> ParseResult<LitString> {
        self.scope(|p| {
            let start = p.pos;
            let token = p.literal_string_token()?;
            let quote: BytePos = match token.kind {
                LiteralMultilineString { .. } => 3,
                _ => 1,
            };
            let inner_span = Span::new(
                token.span.file(),
                token.start + quote,
                (token.span.len() as BytePos).saturating_sub(2 * quote),
                token.span.including_span(),
            );
            Ok(LitString {
                node_id: p.plain_node(start),
                inner_span,
                data: token.str().to_string(),
            })
        })
    }
}
