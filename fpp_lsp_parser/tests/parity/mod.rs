//! What the two parsers make of a text, in a form that can be compared: whether
//! they accept it, and the shape of the expression trees they build.
//!
//! Accepting the same language does not show that both parsers group the
//! tokens alike: a parser with a wrong precedence or associativity accepts the
//! same text. The shape of an expression tree is the kind of every expression
//! node with the range of its source text: `a - b - c` has a binary node over
//! `a - b` in one grouping and over `b - c` in the other.

use std::collections::HashMap;
use std::ops::ControlFlow;

use fpp_ast::{Expr, ExprKind, MoveWalkable, Node, Visitor};
use fpp_core::Spanned;
use fpp_lsp_parser::{SyntaxKind, TopEntryPoint, parse};
use rowan::{NodeOrToken, WalkEvent};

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

/// The shapes collected so far, and where the text of the binary operations
/// below the current expression starts.
#[derive(Default)]
struct Collected {
    shapes: Vec<Shape>,
    /// By the address of the operation: a chain of operators is as deep as it
    /// is long, so the start of each is found once for the whole chain
    binary_starts: HashMap<*const Expr, usize>,
}

impl Collected {
    /// Where the text of an expression starts. The location of a binary
    /// operation is that of its operator, as in the reference, so its text
    /// starts where its left operand does.
    fn start(&mut self, expr: &Expr) -> usize {
        if let Some(start) = self.binary_starts.get(&std::ptr::from_ref(expr)) {
            return *start;
        }
        let mut leftmost = expr;
        let mut chain = vec![];
        while let ExprKind::Binop { left, .. } = &leftmost.kind {
            chain.push(std::ptr::from_ref(leftmost));
            leftmost = left;
        }
        let start = leftmost.node_id.span().start().pos() as usize;
        self.binary_starts
            .extend(chain.into_iter().map(|binary| (binary, start)));
        start
    }
}

impl<'ast> Visitor<'ast> for Expressions {
    type Break = ();
    type State = Collected;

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
        let start = a.start(node);
        a.shapes
            .push((kind, start, span.start().pos() as usize + span.len()));
        self.super_visit(a, Node::Expr(node))
    }
}

/// The expression shapes of the compiler AST of `text`.
pub fn compiler_shapes(text: &str) -> Vec<Shape> {
    let mut ctx = fpp_core::CompilerContext::new(Ignore);
    let mut shapes = fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        let unit = fpp_parser::parse(src, |p| p.trans_unit(), None);
        let mut collected = Collected::default();
        let _ = Expressions.visit_trans_unit(&mut collected, &unit);
        collected.shapes
    });
    shapes.sort();
    shapes
}

/// A node of the lossless tree that the walk over the tree is inside of.
struct Open {
    kind: SyntaxKind,
    /// Where its first token that is not trivia starts, once one was seen
    start: Option<usize>,
    /// Whether one of its own tokens is a left parenthesis
    parenthesized: bool,
}

/// The expression shapes of the lossless tree of `text`: the text of a node
/// without the comments and white space at its ends. One walk over the tree,
/// since a chain of operators is as deep as it is long.
pub fn lossless_shapes(text: &str) -> Vec<Shape> {
    let tree = parse(text, TopEntryPoint::Module).syntax_node();
    let mut shapes = vec![];
    let mut open: Vec<Open> = vec![];
    // Where the last token that was not trivia ends
    let mut end = 0;
    for event in tree.preorder_with_tokens() {
        match event {
            WalkEvent::Enter(NodeOrToken::Node(node)) => open.push(Open {
                kind: node.kind(),
                start: None,
                parenthesized: false,
            }),
            WalkEvent::Enter(NodeOrToken::Token(token)) => {
                if TRIVIA.contains(&token.kind()) {
                    continue;
                }
                if token.kind() == SyntaxKind::LEFT_PAREN
                    && let Some(parent) = open.last_mut()
                {
                    parent.parenthesized = true;
                }
                // The nodes that have no start yet are the innermost ones
                let start = token.text_range().start().into();
                for node in open
                    .iter_mut()
                    .rev()
                    .take_while(|node| node.start.is_none())
                {
                    node.start = Some(start);
                }
                end = token.text_range().end().into();
            }
            WalkEvent::Leave(NodeOrToken::Node(_)) => {
                let node = open.pop().expect("the node was entered");
                if let (Some(kind), Some(start)) = (shape_kind(&node), node.start) {
                    shapes.push((kind, start, end));
                }
            }
            WalkEvent::Leave(NodeOrToken::Token(_)) => {}
        }
    }
    shapes.sort();
    shapes
}

/// The kind of shape of a node of the lossless tree, if it is an expression.
fn shape_kind(node: &Open) -> Option<&'static str> {
    Some(match node.kind {
        SyntaxKind::EXPR_ARRAY => "array",
        SyntaxKind::EXPR_SUBSCRIPT => "subscript",
        SyntaxKind::EXPR_BINARY => "binary",
        SyntaxKind::EXPR_MEMBER => "member",
        SyntaxKind::EXPR_IDENT => "identifier",
        SyntaxKind::EXPR_LITERAL => "literal",
        // An expression node without parentheses only wraps another one
        SyntaxKind::EXPR => node.parenthesized.then_some("parenthesized")?,
        SyntaxKind::EXPR_SIZEOF => "sizeof",
        SyntaxKind::EXPR_STRUCT => "struct",
        SyntaxKind::EXPR_UNARY => "unary",
        _ => return None,
    })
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

/// How the parsers disagree on `text`, if they do: on whether it has a syntax
/// error or, when it has none, on its expression trees.
pub fn disagreement(text: &str) -> Option<String> {
    let compiler = compiler_parser_accepts(text);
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
        // Both lists are sorted
        let only = |a: &[Shape], b: &[Shape]| -> Vec<Shape> {
            let missing = a.iter().filter(|s| b.binary_search(s).is_err());
            missing.take(20).copied().collect()
        };
        format!(
            "expressions of fpp_parser only {:?}, of fpp_lsp_parser only {:?}",
            only(&compiler, &lossless),
            only(&lossless, &compiler)
        )
    })
}
