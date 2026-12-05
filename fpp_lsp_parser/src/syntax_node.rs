//! This module defines Concrete Syntax Tree (CST), used by rust-analyzer.
//!
//! The CST includes comments and whitespace, provides a single node type,
//! `SyntaxNode`, and a basic traversal API (parent, children, siblings).
//!
//! The *real* implementation is in the (language-agnostic) `rowan` crate, this
//! module just wraps its API.

use std::collections::HashMap;

use rowan::{GreenToken, Language, NodeOrToken};

use crate::{Parse, SyntaxError, SyntaxKind, TextRange, TextSize};

pub(crate) use rowan::GreenNode;

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum FppLanguage {}
impl Language for FppLanguage {
    type Kind = SyntaxKind;

    fn kind_from_raw(raw: rowan::SyntaxKind) -> SyntaxKind {
        SyntaxKind::from(raw.0)
    }

    fn kind_to_raw(kind: SyntaxKind) -> rowan::SyntaxKind {
        kind.into()
    }
}

pub type SyntaxNode = rowan::SyntaxNode<FppLanguage>;
pub type SyntaxToken = rowan::SyntaxToken<FppLanguage>;
pub type SyntaxElement = rowan::SyntaxElement<FppLanguage>;
pub type SyntaxNodeChildren = rowan::SyntaxNodeChildren<FppLanguage>;
pub type SyntaxElementChildren = rowan::SyntaxElementChildren<FppLanguage>;
pub type PreorderWithTokens = rowan::api::PreorderWithTokens<FppLanguage>;

/// Builds the green tree from the events of the parser.
///
/// `rowan::GreenNodeBuilder` is not used: its cache of nodes hashes a node by
/// walking the whole subtree whenever the cache grows, which is quadratic in
/// the depth of the tree (seconds on an expression nested a few thousand
/// deep). This builder shares equal tokens and no nodes.
#[derive(Default)]
pub struct SyntaxTreeBuilder {
    errors: Vec<SyntaxError>,
    /// The kind of each open node and where its children start in `children`
    open: Vec<(rowan::SyntaxKind, usize)>,
    /// The children of the open nodes, innermost last
    children: Vec<NodeOrToken<GreenNode, GreenToken>>,
    /// The tokens built so far, by kind and text
    tokens: HashMap<(rowan::SyntaxKind, Box<str>), GreenToken>,
}

impl SyntaxTreeBuilder {
    /// The tree and the errors. Panics unless exactly one node was started
    /// and finished at the top, as `rowan::GreenNodeBuilder` does.
    pub(crate) fn finish_raw(mut self) -> (GreenNode, Vec<SyntaxError>) {
        assert!(self.open.is_empty(), "a node is still open");
        assert_eq!(self.children.len(), 1, "the tree has one root");
        match self.children.pop() {
            Some(NodeOrToken::Node(green)) => (green, self.errors),
            _ => panic!("the root is a node"),
        }
    }

    pub fn finish(self) -> Parse {
        let (green, errors) = self.finish_raw();
        Parse::new(green, errors)
    }

    pub fn token(&mut self, kind: SyntaxKind, text: &str) {
        let kind = FppLanguage::kind_to_raw(kind);
        let token = match self.tokens.get(&(kind, text.into())) {
            Some(token) => token.clone(),
            None => {
                let token = GreenToken::new(kind, text);
                self.tokens.insert((kind, text.into()), token.clone());
                token
            }
        };
        self.children.push(NodeOrToken::Token(token));
    }

    pub fn start_node(&mut self, kind: SyntaxKind) {
        let kind = FppLanguage::kind_to_raw(kind);
        self.open.push((kind, self.children.len()));
    }

    pub fn finish_node(&mut self) {
        let (kind, first_child) = self.open.pop().expect("a node is open");
        let node = GreenNode::new(kind, self.children.drain(first_child..));
        self.children.push(NodeOrToken::Node(node));
    }

    pub fn error(&mut self, error: String, text_pos: TextSize) {
        self.errors
            .push(SyntaxError::new_at_offset(error, text_pos));
    }

    pub fn expected(&mut self, expected: SyntaxKind, range: TextRange) {
        self.errors.push(SyntaxError::new_with_expected(
            format!("{} expected", expected.display_name()),
            range,
            expected,
        ));
    }
}
