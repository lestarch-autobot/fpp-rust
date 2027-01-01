//! Expressions (`Parser.scala`: `exprNode`).

use super::super::{Commit, ParseResult, Parser, alt};
use crate::SyntaxKind::*;
use fpp_ast::*;
use fpp_lexer::KeywordKind::*;
use fpp_lexer::TokenKind::{self, *};

use super::P;

impl<'a> Parser<'a> {
    /// `shiftOperand ~ rep((lshift | rshift) ~! shiftOperand)`
    pub(in crate::parser) fn expr_node(&mut self) -> ParseResult<Expr> {
        self.syntax_scope(EXPR, |p| {
            /// `addSubOperand ~ rep((plus | minus) ~! addSubOperand)`
            fn shift_operand(p: &mut P) -> ParseResult<Expr> {
                p.left_assoc(add_sub_operand, &[(Plus, Binop::Add), (Minus, Binop::Sub)])
            }

            /// `mulDivOperand ~ rep((star | slash) ~! mulDivOperand)`
            fn add_sub_operand(p: &mut P) -> ParseResult<Expr> {
                p.left_assoc(mul_div_operand, &[(Star, Binop::Mul), (Slash, Binop::Div)])
            }

            /// `unaryMinus | postFixExpr`
            fn mul_div_operand(p: &mut P) -> ParseResult<Expr> {
                alt!(p, unary_minus(p), p.post_fix_expr())
            }

            /// `minus ~>! postFixExpr`
            fn unary_minus(p: &mut P) -> ParseResult<Expr> {
                p.syntax(EXPR_UNARY, |p| {
                    let start = p.pos;
                    p.accept(Minus)?;
                    let e = p.post_fix_expr().commit(p)?;
                    Ok(Expr {
                        node_id: p.node(start),
                        kind: ExprKind::Unop {
                            op: Unop::Minus,
                            e: Box::new(e),
                        },
                    })
                })
            }

            p.nested(|p| {
                p.left_assoc(
                    shift_operand,
                    &[(ShiftLeft, Binop::LShift), (ShiftRight, Binop::RShift)],
                )
            })
        })
    }

    /// `operand ~ rep(operator ~! operand)`, combined left-associatively.
    /// Each binary expression is located at its operator.
    pub(super) fn left_assoc(
        &mut self,
        operand: fn(&mut Self) -> ParseResult<Expr>,
        operators: &[(TokenKind, Binop)],
    ) -> ParseResult<Expr> {
        self.scope(|p| {
            let (mark, start) = (p.syntax_mark(), p.pos);
            let mut left = operand(p)?;
            // The Scala parser creates the nodes of the binary expressions
            // after it parsed all the operands
            let mut binops = vec![];
            loop {
                let operator = p.pos;
                let Some((_, op)) = operators.iter().find(|(kind, _)| *kind == p.peek()) else {
                    binops.iter().for_each(fpp_core::Node::number);
                    return Ok(left);
                };
                p.syntax(BINARY_OP, |p| p.accept(p.peek()))?;
                let right = operand(p).commit(p)?;
                p.syntax_wrap(EXPR_BINARY, mark, start);
                let node_id = p.plain_node(operator);
                binops.push(node_id);
                // The tree is as deep as the chain is long
                fpp_core::stack::chain(binops.len());
                left = Expr {
                    node_id,
                    kind: ExprKind::Binop {
                        left: Box::new(left),
                        op: op.clone(),
                        right: Box::new(right),
                    },
                };
            }
        })
    }

    pub(super) fn primary_expr(&mut self) -> ParseResult<Expr> {
        self.scope(|p| {
            /// `lbracket ~>! elementSequence(exprNode, comma) <~! rbracket`
            fn array_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_ARRAY, |p| {
                    p.list(EXPR_ARRAY_MEMBER_LIST, LeftSquare, RightSquare, |p| {
                        p.element_sequence(P::expr_node, Comma)
                    })
                })
                .map(ExprKind::Array)
            }

            /// `langle ~>! elementSequence(exprNode, comma) <~! rangle`
            fn vector_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_VECTOR, |p| {
                    p.list(EXPR_VECTOR_MEMBER_LIST, LeftAngle, RightAngle, |p| {
                        p.element_sequence(P::expr_node, Comma)
                    })
                })
                .map(ExprKind::Vector)
            }

            /// `opt(dot) ~ ident`
            fn ident_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_IDENT, |p| {
                    let dot = p.opt(|p| p.accept(Dot))?;
                    let value = p.accept(Identifier)?.str().to_string();
                    Ok(ExprKind::Ident {
                        value,
                        is_absolute: dot.is_some(),
                    })
                })
            }

            /// `lparen ~> exprNode <~ rparen`
            fn paren_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR, |p| {
                    p.accept(LeftParen)?;
                    let inner = p.expr_node()?;
                    p.accept(RightParen)?;
                    Ok(ExprKind::Paren(Box::new(inner)))
                })
            }

            /// `sizeOf ~> lparen ~> node(typeName) <~ rparen`
            fn sizeof_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_SIZEOF, |p| {
                    p.keyword(Sizeof)?;
                    p.accept(LeftParen)?;
                    let type_name = p.type_name()?;
                    p.accept(RightParen)?;
                    Ok(ExprKind::SizeOf(Box::new(type_name)))
                })
            }

            /// `ident ~! (equals ~>! exprNode)`
            fn struct_member(p: &mut P) -> ParseResult<StructExprMember> {
                p.syntax(EXPR_STRUCT_MEMBER, |p| {
                    let start = p.pos;
                    let name = p.name()?;
                    let value = p.after(Equals, P::expr_node).commit(p)?;
                    Ok(StructExprMember {
                        node_id: p.node(start),
                        name,
                        value,
                    })
                })
            }

            /// `lbrace ~>! elementSequence(node(structMember), comma) <~! rbrace`
            fn struct_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_STRUCT, |p| {
                    p.list(EXPR_STRUCT_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                        p.element_sequence(struct_member, Comma)
                    })
                })
                .map(ExprKind::Struct)
            }

            fn literal(p: &mut P, kind: TokenKind) -> ParseResult<String> {
                p.syntax(EXPR_LITERAL, |p| Ok(p.accept(kind)?.str().to_string()))
            }

            let start = p.pos;
            let kind = alt!(
                p,
                array_expr(p),
                p.syntax(EXPR_LITERAL, |p| p.keyword(False))
                    .map(|_| ExprKind::LiteralBool(false)),
                literal(p, LiteralFloat).map(ExprKind::LiteralFloat),
                ident_expr(p),
                literal(p, LiteralInt).map(ExprKind::LiteralInt),
                paren_expr(p),
                sizeof_expr(p),
                p.syntax(EXPR_LITERAL, P::literal_string_token)
                    .map(|token| ExprKind::LiteralString(token.str().to_string())),
                struct_expr(p),
                p.syntax(EXPR_LITERAL, |p| p.keyword(True))
                    .map(|_| ExprKind::LiteralBool(true)),
                vector_expr(p),
                p.failure("expression expected"),
            )?;
            Ok(Expr {
                node_id: p.node(start),
                kind,
            })
        })
    }

    /// `primaryExpr ~ rep(dot ~> node(ident) | (lbracket ~> exprNode <~! rbracket))`.
    /// Each member selection and array subscript is located at the primary
    /// expression.
    pub(super) fn post_fix_expr(&mut self) -> ParseResult<Expr> {
        self.scope(|p| {
            enum Selector {
                Member(Ident),
                Subscript(Expr),
            }

            fn subscript(p: &mut P) -> ParseResult<Expr> {
                p.syntax(INDEX_OR_SIZE, |p| {
                    p.accept(LeftSquare)?;
                    let e = p.expr_node()?;
                    p.accept(RightSquare).commit(p)?;
                    Ok(e)
                })
            }

            let (mark, start) = (p.syntax_mark(), p.pos);
            let mut e = p.primary_expr()?;
            // The Scala parser creates the nodes of the postfix expressions
            // after it parsed all the selectors
            let mut postfixes = vec![];
            loop {
                let selector = p.opt(|p| {
                    alt!(
                        p,
                        p.dot_ident().map(Selector::Member),
                        subscript(p).map(Selector::Subscript),
                    )
                })?;
                let kind = match selector {
                    Some(Selector::Member(id)) => {
                        p.syntax_wrap(EXPR_MEMBER, mark, start);
                        ExprKind::Dot { e: Box::new(e), id }
                    }
                    Some(Selector::Subscript(e2)) => {
                        p.syntax_wrap(EXPR_SUBSCRIPT, mark, start);
                        ExprKind::ArraySubscript {
                            e1: Box::new(e),
                            e2: Box::new(e2),
                        }
                    }
                    None => {
                        // As for a qualified identifier, a dot that no name
                        // follows is part of the lossless syntax tree
                        let dot = p.is_recording_syntax() && p.peek() == Dot;
                        p.dangling_dot();
                        if dot || !postfixes.is_empty() {
                            p.syntax_wrap(EXPR_POSTFIX, mark, start);
                        }
                        postfixes.iter().for_each(fpp_core::Node::number);
                        return Ok(e);
                    }
                };
                // The tree is as deep as the chain is long
                fpp_core::stack::chain(postfixes.len() + 1);
                let node_id = p.plain_node(start);
                postfixes.push(node_id);
                e = Expr { node_id, kind };
            }
        })
    }
}
