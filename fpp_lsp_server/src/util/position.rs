//! From a position of the client to the nodes, symbols and scopes of the
//! analysis there, and from a node back to a location for the client

use crate::diagnostics::LspDiagnosticsEmitter;
use crate::global_state::GlobalState;
use fpp_analysis::semantics::Symbol;
use fpp_ast::{AstNode, Expr, ExprKind, MoveWalkable, Node, Visitor};
use fpp_core::{BytePos, CompilerContext, SourceFile};
use lsp_types::{Location, Position, Range, Uri};
use std::ops::ControlFlow;
use std::str::FromStr;
use std::sync::Arc;

pub(crate) struct FindPositionVisitor<'a> {
    source_file: SourceFile,
    looking_for: BytePos,
    context: &'a CompilerContext<LspDiagnosticsEmitter>,
}

impl<'ast> Visitor<'ast> for FindPositionVisitor<'ast> {
    type Break = ();
    type State = Vec<Node<'ast>>;

    /// The default node visiting before.
    /// By default, this will just continue without visiting the children of `node`
    fn super_visit(&self, a: &mut Self::State, node: Node<'ast>) -> ControlFlow<Self::Break> {
        let span = self
            .context
            .span_get(&self.context.node_get_span(&node.id()));

        // A file that has left the compiler context holds no position
        let Some(file) = span.file.upgrade() else {
            return ControlFlow::Continue(());
        };
        let src_file: SourceFile = file.as_ref().into();

        if src_file == self.source_file {
            // Check if this node spans the range we are looking for
            if span.start <= self.looking_for && span.start + span.length >= self.looking_for {
                // Depth first
                let out = node.walk(a, self);

                a.push(node);
                out
            } else if let Node::Expr(Expr {
                kind: ExprKind::Binop { .. },
                ..
            }) = node
            {
                // A binary expression is located at its operator, so its left
                // operand lies before its span
                node.walk(a, self)
            } else {
                // This node does not span the range
                // We don't need to walk it since it's children won't span it either
                ControlFlow::Continue(())
            }
        } else {
            // The files don't match
            // We could be looking for something inside an include
            // Keep recursing
            match node {
                Node::DefAction(_) => node.walk(a, self),
                Node::DefComponent(_) => node.walk(a, self),
                Node::DefModule(_) => node.walk(a, self),
                Node::DefModuleTemplate(_) => node.walk(a, self),
                Node::DefState(_) => node.walk(a, self),
                Node::DefStateMachine(_) => node.walk(a, self),
                Node::DefTopology(_) => node.walk(a, self),
                Node::SpecInclude(_) => node.walk(a, self),
                _ => ControlFlow::Continue(()),
            }
        }
    }
}

pub fn nodes_at_offset<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Option<Vec<Node<'a>>> {
    let files = state.files.get(document.as_str())?;

    Some(
        files
            .iter()
            .flat_map(|file| {
                let Some(cache) = state
                    .parent_file(*file)
                    .and_then(|parent| state.cache.get(&parent))
                else {
                    return vec![];
                };

                let visitor = FindPositionVisitor {
                    source_file: *file,
                    looking_for: offset,
                    context: &state.context,
                };

                let mut out = vec![];
                let _ = visitor.visit_trans_unit(&mut out, &cache.ast);
                out
            })
            .collect(),
    )
}

/// The byte offset of `position` in `document`, or `None` if the document is
/// not open or the line is outside of it (a client may send a position of a
/// text it has since replaced). The column is in the encoding negotiated with
/// the client; a column past the end of the line is the end of the line.
pub fn position_to_offset(
    state: &GlobalState,
    document: &Uri,
    position: &Position,
) -> Option<BytePos> {
    let lines = state.vfs.get_lines(document.as_str()).ok()?;
    let encoding = state.capabilities.negotiated_encoding();
    let offset = crate::lsp::utils::offset(&lines, encoding, *position).ok()?;
    Some(offset.into())
}

pub(crate) fn symbol_at_position<'a>(
    state: &'a GlobalState,
    document: &Uri,
    position: BytePos,
) -> Option<(Node<'a>, Symbol)> {
    let nodes = nodes_at_offset(state, document, position)?;

    nodes.iter().find_map(|node| {
        state
            .analysis
            .use_def_map
            .get(&node.id())
            .map(|def| (*node, def.clone()))
    })
}

/// The file a node is in and the range of the node in that file, or `None`
/// if the file is no longer in the compiler context (it was removed while
/// the request was waiting).
pub fn node_to_file_range(
    state: &GlobalState,
    node: fpp_core::Node,
) -> Option<(Arc<fpp_core::SourceFileData>, Range)> {
    let span = state.context.span_get(&state.context.node_get_span(&node));
    let file = span.file.upgrade()?;
    let end = span.start + span.length;
    let range = crate::lsp::utils::range(
        &crate::lsp::utils::file_lines(&file),
        state.capabilities.negotiated_encoding(),
        span.start.into(),
        end.into(),
    );
    Some((file, range))
}

pub(super) fn node_to_range(state: &GlobalState, node: fpp_core::Node) -> Option<Range> {
    node_to_file_range(state, node).map(|(_, range)| range)
}

/// The location of a node, for an answer to the client.
///
/// An error, never a panic, if the node has no location that the client can
/// open: its file is gone, or the name of its file is not a URI.
pub fn node_to_location(state: &GlobalState, node: fpp_core::Node) -> anyhow::Result<Location> {
    let (file, range) = node_to_file_range(state, node)
        .ok_or_else(|| anyhow::format_err!("the file of this location is no longer loaded"))?;
    location_in(&file.uri, range)
}

/// The location `range` of the file named `file_uri`, or an error if that
/// name is not a URI.
pub(super) fn location_in(file_uri: &str, range: Range) -> anyhow::Result<Location> {
    let uri = Uri::from_str(file_uri)
        .map_err(|e| anyhow::format_err!("the file name `{file_uri}` is not a URI: {e}"))?;
    Ok(Location { uri, range })
}

pub(crate) struct GetScopeVisitor<'a> {
    source_file: SourceFile,
    looking_for: BytePos,
    context: &'a CompilerContext<LspDiagnosticsEmitter>,
}

impl<'ast> Visitor<'ast> for GetScopeVisitor<'ast> {
    type Break = Vec<Node<'ast>>;
    type State = ();

    /// The default node visiting before.
    /// By default, this will just continue without visiting the children of `node`
    fn super_visit(&self, a: &mut Self::State, node: Node<'ast>) -> ControlFlow<Self::Break> {
        let span = self
            .context
            .span_get(&self.context.node_get_span(&node.id()));

        // A file that has left the compiler context holds no position
        let Some(file) = span.file.upgrade() else {
            return ControlFlow::Continue(());
        };
        let src_file: SourceFile = file.as_ref().into();

        match node {
            // Build up scopes for nodes that can have scopes
            Node::DefStateMachine(_)
            | Node::DefModule(_)
            | Node::DefComponent(_)
            | Node::DefEnum(_) => match node.walk(a, self) {
                ControlFlow::Continue(_) => {
                    if src_file == self.source_file
                        && span.start <= self.looking_for
                        && span.start + span.length >= self.looking_for
                    {
                        ControlFlow::Break(vec![node])
                    } else {
                        ControlFlow::Continue(())
                    }
                }
                ControlFlow::Break(mut sub) => {
                    sub.push(node);
                    ControlFlow::Break(sub)
                }
            },
            _ => {
                if src_file == self.source_file {
                    // Check if this node spans the range we are looking for
                    if span.start <= self.looking_for
                        && span.start + span.length >= self.looking_for
                    {
                        // We have reached a part of the AST that surrounds the position
                        // We are the deepest we can be in the scope list
                        ControlFlow::Break(vec![])
                    } else {
                        // This node does not span the range
                        // We don't need to walk it since it's children won't span it either
                        ControlFlow::Continue(())
                    }
                } else {
                    // The files don't match
                    // We could be looking for something inside an include
                    // Keep recursing
                    node.walk(a, self)
                }
            }
        }
    }
}

pub fn scope_at_offset<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Option<Vec<Node<'a>>> {
    let files = state.files.get(document.as_str())?;

    files.first().and_then(|file| {
        let cache = state.cache.get(&state.parent_file(*file)?)?;

        let visitor = GetScopeVisitor {
            source_file: *file,
            looking_for: offset,
            context: &state.context,
        };

        visitor.visit_trans_unit(&mut (), &cache.ast).break_value()
    })
}

#[cfg(test)]
mod location_tests {
    use super::*;

    #[test]
    fn a_file_name_that_is_not_a_uri_is_an_error() {
        for name in [
            "not a uri",
            "file:///a b/x.fpp",
            "file:///a/[x^|].fpp",
            "file:///a/%zz.fpp",
            "http://[::1/x.fpp",
            "%",
        ] {
            let error = location_in(name, Range::default()).unwrap_err().to_string();
            assert!(error.contains("is not a URI"), "{name}: {error}");
            assert!(error.contains(name), "{name}: {error}");
        }
        let location = location_in("file:///a%20b/x.fpp", Range::default()).unwrap();
        assert_eq!(location.uri.as_str(), "file:///a%20b/x.fpp");
    }
}
