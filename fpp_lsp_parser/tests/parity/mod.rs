//! What the two parsers make of a text, in a form that can be compared: whether
//! they accept it, and the shape of the expression trees they build.
//!
//! Accepting the same language does not show that both parsers group the
//! tokens alike: a parser with a wrong precedence or associativity accepts the
//! same text. The shape of an expression tree is the kind of every expression
//! node with the range of its source text: `a - b - c` has a binary node over
//! `a - b` in one grouping and over `b - c` in the other.

use std::ops::ControlFlow;

use fpp_ast::{Expr, ExprKind, MoveWalkable, Node, Visitor};
use fpp_core::Spanned;
use fpp_lsp_parser::{SyntaxKind, SyntaxNode, TopEntryPoint, parse};

/// The tokens that are not part of the text of an expression.
const TRIVIA: [SyntaxKind; 3] = [SyntaxKind::WHITESPACE, SyntaxKind::EOL, SyntaxKind::COMMENT];

/// An expression node: its kind and the byte range of its text.
pub type Shape = (&'static str, usize, usize);

/// Ignores the diagnostics of `fpp_parser`.
struct Ignore;

impl fpp_core::DiagnosticEmitter for Ignore {
    fn emit(&mut self, _: fpp_core::DiagnosticData) {}
}

/// Collects the shape of every expression of an AST.
struct Expressions;

impl<'ast> Visitor<'ast> for Expressions {
    type Break = ();
    type State = Vec<Shape>;

    fn super_visit(&self, a: &mut Self::State, node: Node<'ast>) -> ControlFlow<Self::Break> {
        node.walk(a, self)
    }

    fn visit_expr(&self, a: &mut Self::State, node: &'ast Expr) -> ControlFlow<Self::Break> {
        let kind = match &node.kind {
            ExprKind::Array(_) => "array",
            ExprKind::ArraySubscript { .. } => "subscript",
            ExprKind::Binop { .. } => "binary",
            ExprKind::Dot { .. } => "member",
            ExprKind::Ident { .. } => "identifier",
            ExprKind::LiteralBool(_)
            | ExprKind::LiteralInt(_)
            | ExprKind::LiteralFloat(_)
            | ExprKind::LiteralString(_) => "literal",
            ExprKind::Paren(_) => "parenthesized",
            ExprKind::SizeOf(_) => "sizeof",
            ExprKind::Struct(_) => "struct",
            ExprKind::Unop { .. } => "unary",
        };
        let span = node.node_id.span();
        a.push((kind, start(node), span.start().pos() as usize + span.len()));
        self.super_visit(a, Node::Expr(node))
    }
}

/// Where the text of an expression starts. The location of a binary
/// operation is that of its operator, as in the reference, so its text starts
/// where its left operand does.
fn start(expr: &Expr) -> usize {
    match &expr.kind {
        ExprKind::Binop { left, .. } => start(left),
        _ => expr.node_id.span().start().pos() as usize,
    }
}

/// The expression shapes of the compiler AST of `text`.
pub fn compiler_shapes(text: &str) -> Vec<Shape> {
    let mut ctx = fpp_core::CompilerContext::new(Ignore);
    let mut shapes = fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        let unit = fpp_parser::parse(src, |p| p.trans_unit(), None);
        let mut shapes = Vec::new();
        let _ = Expressions.visit_trans_unit(&mut shapes, &unit);
        shapes
    });
    shapes.sort();
    shapes
}

/// The expression shapes of the lossless tree of `text`.
pub fn lossless_shapes(text: &str) -> Vec<Shape> {
    let tree = parse(text, TopEntryPoint::Module).syntax_node();
    let mut shapes: Vec<Shape> = tree.descendants().filter_map(|n| shape(&n)).collect();
    shapes.sort();
    shapes
}

/// The shape of a node of the lossless tree, if it is an expression.
fn shape(node: &SyntaxNode) -> Option<Shape> {
    let kind = match node.kind() {
        SyntaxKind::EXPR_ARRAY => "array",
        SyntaxKind::EXPR_SUBSCRIPT => "subscript",
        SyntaxKind::EXPR_BINARY => "binary",
        SyntaxKind::EXPR_MEMBER => "member",
        SyntaxKind::EXPR_IDENT => "identifier",
        SyntaxKind::EXPR_LITERAL => "literal",
        // An expression node without parentheses only wraps another one
        SyntaxKind::EXPR => node
            .children_with_tokens()
            .any(|child| child.kind() == SyntaxKind::LEFT_PAREN)
            .then_some("parenthesized")?,
        SyntaxKind::EXPR_SIZEOF => "sizeof",
        SyntaxKind::EXPR_STRUCT => "struct",
        SyntaxKind::EXPR_UNARY => "unary",
        _ => return None,
    };
    // The text of a node, without the comments and white space at its ends
    let significant = |t: &fpp_lsp_parser::SyntaxToken| !TRIVIA.contains(&t.kind());
    let range = node.text_range();
    let inside = |t: &fpp_lsp_parser::SyntaxToken| range.contains_range(t.text_range());
    let first = std::iter::successors(node.first_token(), |t| t.next_token())
        .take_while(inside)
        .find(significant)?;
    let last = std::iter::successors(node.last_token(), |t| t.prev_token())
        .take_while(inside)
        .find(significant)?;
    Some((
        kind,
        first.text_range().start().into(),
        last.text_range().end().into(),
    ))
}

/// Counts the diagnostics that `fpp_parser` reports.
struct CountingEmitter<'a>(&'a mut usize);

impl fpp_core::DiagnosticEmitter for CountingEmitter<'_> {
    fn emit(&mut self, _: fpp_core::DiagnosticData) {
        *self.0 += 1;
    }
}

/// Whether `fpp_parser` parses `text` as a translation unit without error.
pub fn compiler_parser_accepts(text: &str) -> bool {
    let mut errors = 0;
    let mut ctx = fpp_core::CompilerContext::new(CountingEmitter(&mut errors));
    fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        fpp_parser::parse(src, |p| p.trans_unit(), None);
    });
    drop(ctx);
    errors == 0
}

/// Whether `fpp_lsp_parser` parses `text` as a translation unit without error.
pub fn lossless_parser_accepts(text: &str) -> bool {
    parse(text, TopEntryPoint::Module).errors().is_empty()
}

/// Whether `fpp_lsp_parser` rejects `text` only because an operator chain is
/// longer than its bound (`MAX_CHAIN` of `parser.rs`). `fpp_parser` and the
/// reference have no such bound, so on such a text the parsers differ by
/// design (`tests/supplemental/fpp-syntax/long_operator_chain`).
fn over_lossless_chain_bound(text: &str) -> bool {
    let errors = parse(text, TopEntryPoint::Module).errors();
    !errors.is_empty()
        && errors
            .iter()
            .all(|error| error.to_string() == "expression too long")
}

/// How the parsers disagree on `text`, if they do: on whether it has a syntax
/// error or, when it has none, on its expression trees.
pub fn disagreement(text: &str) -> Option<String> {
    let compiler = compiler_parser_accepts(text);
    if compiler && over_lossless_chain_bound(text) {
        return None;
    }
    if compiler != lossless_parser_accepts(text) {
        let (compiler, lossless) = if compiler {
            ("accepts", "rejects")
        } else {
            ("rejects", "accepts")
        };
        return Some(format!("fpp_parser {compiler}, fpp_lsp_parser {lossless}"));
    }
    if !compiler {
        // After a syntax error each parser recovers in its own way
        return None;
    }
    let (compiler, lossless) = (compiler_shapes(text), lossless_shapes(text));
    (compiler != lossless).then(|| {
        let only = |a: &[Shape], b: &[Shape]| -> Vec<Shape> {
            a.iter().filter(|s| !b.contains(s)).copied().collect()
        };
        format!(
            "expressions of fpp_parser only {:?}, of fpp_lsp_parser only {:?}",
            only(&compiler, &lossless),
            only(&lossless, &compiler)
        )
    })
}
