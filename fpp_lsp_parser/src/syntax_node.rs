//! This module defines Concrete Syntax Tree (CST), used by rust-analyzer.
//!
//! The CST includes comments and whitespace, provides a single node type,
//! `SyntaxNode`, and a basic traversal API (parent, children, siblings).
//!
//! The *real* implementation is in the (language-agnostic) `rowan` crate, this
//! module just wraps its API.

use rowan::{GreenToken, Language, NodeOrToken};
use std::collections::HashMap;

use crate::SyntaxKind;

pub(crate) use rowan::GreenNode;

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum FppLanguage {}
impl Language for FppLanguage {
    type Kind = SyntaxKind;

    fn kind_from_raw(raw: rowan::SyntaxKind) -> SyntaxKind {
        SyntaxKind::from(raw.0)
    }

    fn kind_to_raw(kind: SyntaxKind) -> rowan::SyntaxKind {
        rowan::SyntaxKind(kind as u16)
    }
}

pub type SyntaxNode = rowan::SyntaxNode<FppLanguage>;
pub type SyntaxToken = rowan::SyntaxToken<FppLanguage>;
pub type SyntaxElement = rowan::SyntaxElement<FppLanguage>;
pub type SyntaxNodeChildren = rowan::SyntaxNodeChildren<FppLanguage>;
pub type SyntaxElementChildren = rowan::SyntaxElementChildren<FppLanguage>;
pub type PreorderWithTokens = rowan::api::PreorderWithTokens<FppLanguage>;

/// Builds a green tree bottom up. Unlike `rowan::GreenNodeBuilder` it shares
/// tokens only: rowan's node cache rehashes a node by walking its whole
/// subtree, which is quadratic in the length of an operator chain.
#[derive(Default)]
pub struct SyntaxTreeBuilder {
    /// The tokens made so far, by kind and text
    tokens: HashMap<(SyntaxKind, Box<str>), GreenToken>,
    /// The kind of each open node and where its children start
    open: Vec<(SyntaxKind, usize)>,
    /// The children of the open nodes, in source order
    children: Vec<NodeOrToken<GreenNode, GreenToken>>,
}

impl SyntaxTreeBuilder {
    /// The root of the tree: the one node that was started first
    pub(crate) fn finish(mut self) -> GreenNode {
        debug_assert!(self.open.is_empty() && self.children.len() == 1);
        match self.children.pop() {
            Some(NodeOrToken::Node(root)) => root,
            _ => GreenNode::new(FppLanguage::kind_to_raw(SyntaxKind::ERROR), []),
        }
    }

    pub fn token(&mut self, kind: SyntaxKind, text: &str) {
        let token = match self.tokens.get(&(kind, Box::from(text))) {
            Some(token) => token.clone(),
            None => {
                let token = GreenToken::new(FppLanguage::kind_to_raw(kind), text);
                self.tokens.insert((kind, text.into()), token.clone());
                token
            }
        };
        self.children.push(NodeOrToken::Token(token));
    }

    pub fn start_node(&mut self, kind: SyntaxKind) {
        self.open.push((kind, self.children.len()));
    }

    pub fn finish_node(&mut self) {
        let Some((kind, first)) = self.open.pop() else {
            return;
        };
        let node = GreenNode::new(FppLanguage::kind_to_raw(kind), self.children.drain(first..));
        self.children.push(NodeOrToken::Node(node));
    }
}
