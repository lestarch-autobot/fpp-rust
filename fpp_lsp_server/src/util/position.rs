//! From a position of the client to the nodes, symbols and scopes of the
//! analysis there, and from a node back to a location for the client

use crate::diagnostics::LspDiagnosticsEmitter;
use crate::global_state::GlobalState;
use fpp_ast::{AstNode, MoveWalkable, Node, Visitor};
use fpp_core::{BytePos, CompilerContext, SourceFile};
use lsp_types::{Location, Position, Range, Uri};
use std::ops::ControlFlow;
use std::str::FromStr;
use std::sync::Arc;

/// Finds the nodes around a position of a file, through the files that
/// include it
struct AroundPosition<'a> {
    source_file: SourceFile,
    looking_for: BytePos,
    context: &'a CompilerContext<LspDiagnosticsEmitter>,
}

/// What [`AroundPosition`] has found
#[derive(Default)]
struct Around<'ast> {
    /// The nodes from the translation unit down to the node visited
    path: Vec<Node<'ast>>,
    /// The longest path to a node of the file that spans the position
    spanning: Vec<Node<'ast>>,
    /// The path to the first node of the file: where the file is included
    first: Option<Vec<Node<'ast>>>,
}

impl<'ast> Visitor<'ast> for AroundPosition<'ast> {
    type Break = ();
    type State = Around<'ast>;

    fn super_visit(&self, found: &mut Self::State, node: Node<'ast>) -> ControlFlow<Self::Break> {
        let span = self
            .context
            .span_get(&self.context.node_get_span(&node.id()));
        // A file that has left the compiler context holds no position
        let in_file = (span.file.upgrade())
            .is_some_and(|file| SourceFile::from(file.as_ref()) == self.source_file);
        found.path.push(node);
        if in_file && found.first.is_none() {
            found.first = Some(found.path.clone());
        }
        // The whole tree is walked: a node of another file may hold the
        // file (it includes it), and the span of a node need not cover its
        // children (a binary expression is located at its operator)
        let walked = node.walk(found, self);
        // After its children: the deepest node that spans the position is
        // the first to be kept, so a path is copied once and not once for
        // each level of the nesting
        if in_file
            && span.start <= self.looking_for
            && self.looking_for <= span.start + span.length
            && found.path.len() > found.spanning.len()
        {
            found.spanning = found.path.clone();
        }
        found.path.pop();
        walked
    }
}

/// The nodes around `offset` of one source file of a document, innermost
/// first, up to the translation unit that holds the file: its own or, for
/// an included file, that of the file that includes it. So the nodes around
/// a position of an included file go on with those around the place where
/// it is included (a template, a component...). Where no node of the file
/// spans the position (between two members of an included file) they are
/// the nodes around the first node of the file, which is in the same place.
fn path_at_offset<'a>(state: &'a GlobalState, file: SourceFile, offset: BytePos) -> Vec<Node<'a>> {
    let Some(cache) = state
        .parent_file(file)
        .and_then(|parent| state.cache.get(&parent))
    else {
        return vec![];
    };
    let visitor = AroundPosition {
        source_file: file,
        looking_for: offset,
        context: &state.context,
    };
    let mut found = Around::default();
    let _ = visitor.visit_trans_unit(&mut found, &cache.ast);
    let mut path = if found.spanning.is_empty() {
        let mut around = found.first.unwrap_or_default();
        // Not the first node itself: the position is outside it
        around.pop();
        around
    } else {
        found.spanning
    };
    path.reverse();
    // The body of a template is analyzed in its expansions only: the nodes
    // inside it are those of its copy in the first expansion, which have
    // the symbols and the place in the text of what they copy. So what is
    // looked up around a position (the component of a `match`, a state
    // machine) is found as go to definition finds it (`target_at`). A
    // template that is expanded nowhere has the nodes as written.
    let template = path
        .iter()
        .rposition(|node| matches!(node, Node::DefModuleTemplate(_)));
    if let Some(at) = template
        && let Node::DefModuleTemplate(template) = path[at]
        && let Some(expansion) = (state.analysis.template_expansion_map.values())
            .filter(|expansion| expansion.def_node.id() == template.id())
            .min_by_key(|expansion| expansion.expansion.id())
    {
        let mut copy = Around::default();
        let _ = visitor.super_visit(&mut copy, Node::SpecTemplateExpand(&expansion.expansion));
        // Without the expansion itself, which is written elsewhere
        let inside = copy.spanning.into_iter().skip(1).rev();
        if inside.len() > 0 {
            path.splice(..at, inside);
        }
    }
    path
}

/// The nodes around `offset` of a document, innermost first (see
/// [`path_at_offset`]); for a file that is included in several places, in
/// each of them
pub fn nodes_at_offset<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Option<Vec<Node<'a>>> {
    let files = state.files.get(document.as_str())?;
    Some(
        files
            .iter()
            .flat_map(|file| path_at_offset(state, *file, offset))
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

/// The definitions around `offset` that have a scope (module, template,
/// expansion of a template, component, enumeration, state machine), innermost first: those of
/// [`path_at_offset`], so an included file has the scopes of the place where
/// it is included (the first such place)
pub fn scope_at_offset<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Option<Vec<Node<'a>>> {
    let file = state.files.get(document.as_str())?.first()?;
    let path = path_at_offset(state, *file, offset);
    let scoped = |at: usize| match path[at] {
        Node::DefStateMachine(_)
        | Node::DefModule(_)
        | Node::DefModuleTemplate(_)
        | Node::DefComponent(_)
        | Node::DefEnum(_) => true,
        // In the members that the expansion is written with, not in the
        // name of the template nor in its arguments
        Node::SpecTemplateExpand(_) => !matches!(
            at.checked_sub(1).map(|inner| path[inner]),
            None | Some(
                Node::TemplateArg(_) | Node::QualIdent(_) | Node::Qualified(_) | Node::Ident(_)
            )
        ),
        _ => false,
    };
    Some(
        (0..path.len())
            .filter(|at| scoped(*at))
            .map(|at| path[at])
            .collect(),
    )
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
