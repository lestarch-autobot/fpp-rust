#![cfg_attr(not(test), deny(clippy::print_stdout, clippy::print_stderr))]
mod lexed_str;
mod output;
mod shared;
mod shortcuts;
mod syntax_error;
mod syntax_node;
mod visitor;

pub use fpp_parser::SyntaxKind;
pub use fpp_parser::string_literal_value;
pub use lexed_str::*;
pub use output::*;
pub use shortcuts::*;
use std::sync::Arc;
pub use visitor::*;

pub use crate::{
    syntax_error::SyntaxError,
    syntax_node::{
        FppLanguage, PreorderWithTokens, SyntaxElement, SyntaxElementChildren, SyntaxNode,
        SyntaxNodeChildren, SyntaxToken, SyntaxTreeBuilder,
    },
};

/// Parse the whole of the input as a given syntactic construct.
///
/// This covers two main use-cases:
///
///   * Parsing an FPP file.
///   * Parsing an `.fppi` file.
///
/// Normal `.fpp` files have `Module` entrypoint. The other entry-points
/// come from `include` specifiers: a fragment is parsed with the members of
/// the construct that includes it.
///
///
/// [`TopEntryPoint::parse`] makes a guarantee that
///   * all input is consumed
///   * the result is a valid tree (there's one root node)
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TopEntryPoint {
    Module,
    Component,
    Topology,
    TlmPacket,
    TlmPacketSet,
    StateMachine,
    State,
}

impl TopEntryPoint {
    /// Parse an entrypoint from its CLI name. Accepts kebab-case, snake_case,
    /// and camelCase spellings (e.g. `tlm-packet-set`, `tlm_packet_set`,
    /// `tlmPacketSet`).
    pub fn from_name(name: &str) -> Option<Self> {
        match name {
            "module" => Some(TopEntryPoint::Module),
            "component" => Some(TopEntryPoint::Component),
            "topology" => Some(TopEntryPoint::Topology),
            "tlm-packet" | "tlm_packet" | "tlmPacket" => Some(TopEntryPoint::TlmPacket),
            "tlm-packet-set" | "tlm_packet_set" | "tlmPacketSet" => {
                Some(TopEntryPoint::TlmPacketSet)
            }
            "state-machine" | "state_machine" | "stateMachine" => Some(TopEntryPoint::StateMachine),
            "state" => Some(TopEntryPoint::State),
            _ => None,
        }
    }
}

pub use rowan::{
    Direction, GreenNode, NodeOrToken, SyntaxText, TextRange, TextSize, TokenAtOffset, WalkEvent,
    api::Preorder,
};

/// The tree of `lexed` with the nodes of `parser_output`
pub(crate) fn build_tree(
    lexed: LexedStr<'_>,
    parser_output: Output,
    tokens: &[std::ops::Range<usize>],
) -> GreenNode {
    let mut builder = SyntaxTreeBuilder::default();
    lexed.intersperse_trivia(&parser_output, tokens, &mut |step| match step {
        StrStep::Token { kind, text } => builder.token(kind, text),
        StrStep::Enter { kind } => builder.start_node(kind),
        StrStep::Exit => builder.finish_node(),
    });
    builder.finish()
}

/// `Parse` is the result of the parsing: a syntax tree and a collection of
/// errors.
///
/// Note that we always produce a syntax tree, even for completely invalid
/// files.
#[derive(Debug, PartialEq, Eq)]
pub struct Parse {
    green: GreenNode,
    errors: Option<Arc<[SyntaxError]>>,
}

/// Rowan drops a tree by recursion, as deep as the tree: a long chain of
/// operators would overflow a small stack. Holding every node while the
/// root goes makes each node free itself only.
impl Drop for Parse {
    fn drop(&mut self) {
        let mut nodes = vec![self.green.clone()];
        let mut next = 0;
        while let Some(node) = nodes.get(next).cloned() {
            nodes.extend(
                node.children()
                    .filter_map(|child| child.into_node().map(ToOwned::to_owned)),
            );
            next += 1;
        }
        self.green = GreenNode::new(rowan::SyntaxKind(0), []);
        // Parents before children: a node is freed after its parent
        drop(nodes);
    }
}

impl Parse {
    fn new(green: GreenNode, errors: Vec<SyntaxError>) -> Parse {
        Parse {
            green,
            errors: if errors.is_empty() {
                None
            } else {
                Some(errors.into())
            },
        }
    }

    pub fn syntax_node(&self) -> SyntaxNode {
        SyntaxNode::new_root(self.green.clone())
    }

    pub fn errors(&self) -> Vec<SyntaxError> {
        if let Some(e) = self.errors.as_deref() {
            e.to_vec()
        } else {
            vec![]
        }
    }
}

impl Parse {
    /// The tree, one node or token per line, followed by the errors.
    pub fn debug_dump(&self) -> String {
        let mut dump = Vec::new();
        // Writing to a vector cannot fail
        let _ = self.write_debug_dump(&mut dump);
        String::from_utf8_lossy(&dump).into_owned()
    }

    /// Write [`Parse::debug_dump`] to `out` without building it in memory.
    pub fn write_debug_dump(&self, out: &mut impl std::io::Write) -> std::io::Result<()> {
        write!(out, "{:#?}", self.syntax_node())?;
        for err in self.errors() {
            writeln!(out, "error {:?}: {}", err.range(), err)?;
        }
        Ok(())
    }
}

/// Parse `text` with the parser of the compiler tools, [`fpp_parser`], and
/// make the lossless syntax tree of what it parsed.
pub fn parse(text: &str, entry: TopEntryPoint) -> Parse {
    let (green, errors) = shared::parse_text(text, entry);
    Parse::new(green, errors)
}
