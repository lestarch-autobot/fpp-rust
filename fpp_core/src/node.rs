use crate::Span;
use crate::interface::with;
use std::fmt::{Debug, Formatter};

/// A value with a location in the source
pub trait Spanned {
    /// Get the location
    fn span(&self) -> Span;
}

/// A value with the annotations of an AST node
pub trait Annotated {
    /// Get the pre-annotation lines, the `@` comments before the node
    fn pre_annotation(&self) -> Vec<String>;
    /// Get the post-annotation lines, the `@<` comments after the node
    fn post_annotation(&self) -> Vec<String>;
}

/// A node identifier
///
/// Nodes are ordered by allocation order, which is deterministic for a given
/// model. The order carries no meaning of its own; it is a stable tiebreak for
/// comparisons that would otherwise be ambiguous.
#[derive(Eq, Hash, PartialEq, Ord, PartialOrd, Copy, Clone)]
pub struct Node {
    pub(crate) handle: usize,
}

impl Node {
    /// Create a new node with a fresh identifier, located at `span`. It
    /// takes the next reference identifier: call this exactly where the
    /// reference implementation calls `AstNode.create`.
    pub fn new(span: Span) -> Node {
        with(|w| w.node_add(&span, true))
    }

    /// Create a node for a part of the syntax that is not an `AstNode` in the
    /// reference implementation, such as the name of a definition
    pub fn new_unnumbered(span: Span) -> Node {
        with(|w| w.node_add(&span, false))
    }

    /// Give the next reference identifier to `node`, which has none: the
    /// reference implementation creates its node only now
    pub fn number(node: &Node) {
        with(|w| w.node_number(node))
    }

    /// Move `node` to `span`: for a node that takes its reference identifier
    /// before the end of its syntax is parsed
    pub fn relocate(node: &Node, span: Span) {
        with(|w| w.node_set_span(node, &span))
    }

    /// The identifier of the node in the reference implementation
    /// (`AstNode.id`): the number of nodes its parser and transformations
    /// created before this one, abandoned parses included. The hash codes of
    /// the reference, and so the order of its hash collections, depend on it.
    pub fn reference_id(&self) -> Option<usize> {
        with(|w| w.node_reference_id(self))
    }

    /// Record the pre and post annotations of a node
    pub fn annotate(node: &Node, pre: Vec<String>, post: Vec<String>) {
        with(|w| w.node_add_annotation(node, pre, post))
    }
}

impl Spanned for Node {
    /// Get the span of an AST node. Panics if the node is not in the context.
    fn span(&self) -> Span {
        with(|w| w.node_span(self))
    }
}

impl Debug for Node {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        self.span().fmt(f)
    }
}

impl Annotated for Node {
    fn pre_annotation(&self) -> Vec<String> {
        with(|w| w.node_pre_annotation(self))
    }

    fn post_annotation(&self) -> Vec<String> {
        with(|w| w.node_post_annotation(self))
    }
}
