//! What the identifier at a position names: the one resolution behind go to
//! definition, hover and find references (`handlers/navigation.rs`).
//!
//! The answer follows from the place of the identifier in the syntax tree,
//! never from the order in which lookups are tried:
//!
//! | Identifier | Names |
//! | --- | --- |
//! | name of a definition that the analysis holds as a symbol | that symbol |
//! | name of an action, guard, signal, state or choice of an analyzed state machine | that member of the state machine |
//! | name of another definition (port instance, command, parameter...) | the definition itself, which has no uses |
//! | port name of `instance.port` in a connection or a topology port | the port instance |
//! | port name in `match a with b` | the port instance of the component |
//! | channel name of `instance.channel` in a telemetry packet | the definition of the channel |
//! | any other identifier | the symbol that the use-def map of the analysis (inside a state machine: of the state machine) holds for the name that ends at it |
//!
//! In `A.B.C` the name that ends at `A` is `A`, at `B` is `A.B` and at `C` is
//! `A.B.C`, so each part names its own symbol. A position that is on no
//! identifier (a keyword, a brace, a blank) names nothing.

use super::*;
use crate::global_state::GlobalState;
use fpp_analysis::semantics::state_machine::{StateMachine, StateMachineSymbol};
use fpp_analysis::semantics::{PortInstance, Symbol, SymbolInterface};
use fpp_ast::{AstNode, ExprKind, MoveWalkable, Name, Node, Visitor};
use fpp_core::{BytePos, SourceFile};
use lsp_types::{Location, Uri};
use std::ops::ControlFlow;
use std::sync::Arc;

/// What an identifier names
pub(crate) enum Named<'a> {
    /// A symbol of the analysis
    Symbol(Symbol),
    /// A member of a state machine
    Member(&'a StateMachine, StateMachineSymbol),
    /// A port instance, at a use of it
    Port(PortInstance),
    /// A definition that is no symbol, at its own name or at a use of it
    Definition(&'a Name, Node<'a>),
}

/// The identifier at a position and what it names
pub(crate) struct Target<'a> {
    /// The node of the identifier alone: its range is the range of the token
    pub at: Node<'a>,
    pub named: Named<'a>,
}

/// Finds the identifier at a position, with the nodes around it
struct IdentifierPath<'a> {
    file: SourceFile,
    offset: BytePos,
    state: &'a GlobalState,
}

impl<'ast> Visitor<'ast> for IdentifierPath<'ast> {
    type Break = ();
    /// The nodes from the translation unit down to the node visited
    type State = Vec<Node<'ast>>;

    fn super_visit(&self, path: &mut Self::State, node: Node<'ast>) -> ControlFlow<()> {
        path.push(node);
        // The whole tree is walked: the span of a node need not cover the
        // spans of its children (a binary expression is located at its
        // operator, the qualifier `A.B` of `A.B.C` at `B`)
        // The length of the identifier that the node is, at the end of its
        // span (before it an absolute name has its dot)
        let identifier = match node {
            Node::Ident(_) | Node::Name(_) => Some(None),
            Node::Expr(e) => match &e.kind {
                ExprKind::Ident { value, .. } => Some(Some(value.len() as BytePos)),
                _ => None,
            },
            _ => None,
        };
        if let Some(length) = identifier {
            let span = self
                .state
                .context
                .span_get(&self.state.context.node_get_span(&node.id()));
            let end = span.start + span.length;
            let start = match length {
                Some(length) if length < span.length => {
                    span.file.upgrade().map_or(span.start, |file| {
                        identifier_start(&file.content, end, length)
                    })
                }
                _ => span.start,
            };
            if span.length > 0
                && start <= self.offset
                && self.offset <= end
                && span
                    .file
                    .upgrade()
                    .is_some_and(|file| SourceFile::from(file.as_ref()) == self.file)
            {
                return ControlFlow::Break(());
            }
        }
        node.walk(path, self)?;
        path.pop();
        ControlFlow::Continue(())
    }
}

/// The identifier at `offset` first, then each node around it up to the
/// translation unit; `None` when the position is on no identifier
fn identifier_path<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Option<Vec<Node<'a>>> {
    state.files.get(document.as_str())?.iter().find_map(|file| {
        let cache = state.cache.get(&state.parent_file(*file)?)?;
        let visitor = IdentifierPath {
            file: *file,
            offset,
            state,
        };
        let mut path = vec![];
        visitor
            .visit_trans_unit(&mut path, &cache.ast)
            .is_break()
            .then(|| {
                path.reverse();
                path
            })
    })
}

/// The member of a state machine that a node defines
fn member_defined(node: &Node) -> Option<StateMachineSymbol> {
    Some(match node {
        Node::DefAction(def) => StateMachineSymbol::Action(Arc::new((*def).clone())),
        Node::DefGuard(def) => StateMachineSymbol::Guard(Arc::new((*def).clone())),
        Node::DefSignal(def) => StateMachineSymbol::Signal(Arc::new((*def).clone())),
        Node::DefState(def) => StateMachineSymbol::State(Arc::new((*def).clone())),
        Node::DefChoice(def) => StateMachineSymbol::Choice(Arc::new((*def).clone())),
        _ => return None,
    })
}

/// What the identifier at `offset` of `document` names (see the module)
pub(crate) fn target_at<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Option<Target<'a>> {
    let path = identifier_path(state, document, offset)?;
    let at = path[0];
    let around = &path[1..];
    let machine = || enclosing_state_machine(state, around);

    let named = match (at, around.first()) {
        // The name of a definition
        (Node::Name(name), Some(def)) => {
            if let Some(symbol) = state.analysis.symbol_map.get(&def.id()) {
                Named::Symbol(symbol.clone())
            } else if let (Some(member), Some(machine)) = (member_defined(def), machine()) {
                Named::Member(machine, member)
            } else {
                // Also a member of a state machine that was not analyzed
                // (it is in the body of a template, or the model is wrong)
                Named::Definition(name, *def)
            }
        }
        // The port of `instance.port`
        (Node::Ident(ident), Some(Node::PortInstanceIdentifier(pii)))
            if pii.port_name.id() == ident.id() =>
        {
            Named::Port(port_of_identifier(state, pii)?)
        }
        // A port of `match a with b`
        (Node::Ident(ident), Some(Node::SpecPortMatching(_))) => Named::Port(
            enclosing_component(state, around)?
                .port_map()
                .get(&ident.data)?
                .clone(),
        ),
        // The channel of `instance.channel` in a telemetry packet
        (Node::Ident(ident), Some(Node::TlmChannelIdentifier(channel)))
            if channel.channel_name.id() == ident.id() =>
        {
            let analysis = &state.analysis;
            let instance = analysis.use_def_map.get(&channel.component_instance.id())?;
            let component = &analysis
                .component_instance_map
                .get(instance)?
                .component_symbol;
            let channel = analysis
                .component_map
                .get(component)?
                .tlm_channel_name_map
                .get(&ident.data)?;
            Named::Definition(&channel.node.name, Node::SpecTlmChannel(&channel.node))
        }
        // A use: the name that ends at this identifier
        _ => {
            let mut names = vec![at.id()];
            let mut last = at.id();
            for node in around {
                let ends_here = match node {
                    Node::QualIdent(_) => true,
                    Node::Qualified(qualified) => qualified.name.id() == last,
                    Node::Expr(e) => match &e.kind {
                        ExprKind::Dot { id, .. } => id.id() == last,
                        _ => false,
                    },
                    _ => false,
                };
                if !ends_here {
                    break;
                }
                names.push(node.id());
                last = node.id();
            }
            // A node is a use in one map at most: the state machine holds
            // the uses of its members, the analysis every other use
            let member = machine().and_then(|machine| {
                let symbol = names.iter().find_map(|n| machine.sma.use_def_map.get(n))?;
                Some(Named::Member(machine, symbol.clone()))
            });
            let symbol = names
                .iter()
                .find_map(|n| state.analysis.use_def_map.get(n))
                .map(|symbol| Named::Symbol(symbol.clone()));
            member.or(symbol)?
        }
    };
    Some(Target { at, named })
}

/// The symbol that the identifier at `position` names, at a use of it or at
/// the name of its definition
pub(crate) fn symbol_at_position(
    state: &GlobalState,
    document: &Uri,
    position: BytePos,
) -> Option<Symbol> {
    match target_at(state, document, position)?.named {
        Named::Symbol(symbol) => Some(symbol),
        _ => None,
    }
}

/// The name of the definition of a port instance
fn port_name(port: &PortInstance) -> fpp_core::Node {
    match port {
        PortInstance::General(port) => port.node.name.id(),
        PortInstance::Special(port) => port.node.name.id(),
        PortInstance::Internal(port) => port.node.name.id(),
        PortInstance::Topology(port) => port.node.name.id(),
    }
}

impl Target<'_> {
    /// The name in the definition of what is named: for the name of a
    /// definition, that name itself
    ///
    /// The enumeration `State` that a state machine implies and its
    /// constants are written nowhere: their definition is the name of the
    /// state machine.
    pub(crate) fn definition(&self, state: &GlobalState) -> fpp_core::Node {
        let is_written = |name: &Name| {
            let span = state
                .context
                .span_get(&state.context.node_get_span(&name.id()));
            span.length > 0
        };
        match &self.named {
            Named::Symbol(symbol) => {
                let mut symbol = symbol;
                while !is_written(symbol.name())
                    && let Some(parent) = state.analysis.parent_symbol_map.get(symbol)
                {
                    symbol = parent;
                }
                symbol.name().id()
            }
            Named::Member(_, member) => member.name().id(),
            Named::Port(port) => port_name(port),
            Named::Definition(name, _) => name.id(),
        }
    }

    /// The uses of what is named, each as the identifier that names it, in
    /// the order of the text. `None` for what has no uses in the analysis (a
    /// port instance, a definition that is no symbol).
    ///
    /// A use that is not written (the port type that a special port instance
    /// implies, the enumeration of the states of a state machine) is not
    /// listed: there is no identifier to show.
    pub(crate) fn references(&self, state: &GlobalState) -> Option<Vec<Location>> {
        let (name, uses): (&str, Vec<fpp_core::Node>) = match &self.named {
            Named::Symbol(symbol) => (
                &symbol.name().data,
                state
                    .analysis
                    .use_def_map
                    .iter()
                    .filter(|(_, other)| other.node() == symbol.node())
                    .map(|(node, _)| *node)
                    .collect(),
            ),
            Named::Member(machine, member) => (
                &member.name().data,
                machine
                    .sma
                    .use_def_map
                    .iter()
                    .filter(|(_, other)| other.node() == member.node())
                    .map(|(node, _)| *node)
                    .collect(),
            ),
            Named::Port(_) | Named::Definition(..) => return None,
        };
        let mut locations: Vec<Location> = uses
            .into_iter()
            .filter_map(|node| identifier_location(state, node, name))
            .collect();
        // One use is recorded under several nodes that end at the same
        // identifier (a type name, its qualified identifier, the identifier)
        locations.sort_by(|l1, l2| {
            (l1.uri.as_str(), l1.range.start).cmp(&(l2.uri.as_str(), l2.range.start))
        });
        locations.dedup();
        Some(locations)
    }
}

/// The start of the identifier of `length` bytes that ends at `end`: the
/// `$` of an identifier that is spelled like a keyword is part of it
fn identifier_start(text: &str, end: BytePos, length: BytePos) -> BytePos {
    let start = end.saturating_sub(length);
    match start.checked_sub(1) {
        Some(before) if text.as_bytes().get(before as usize) == Some(&b'$') => before,
        _ => start,
    }
}

/// The location of the identifier `name` at the end of the use `node`, or
/// `None` when the use does not end with it (a use that is not written) or
/// its file is gone
fn identifier_location(state: &GlobalState, node: fpp_core::Node, name: &str) -> Option<Location> {
    let span = state.context.span_get(&state.context.node_get_span(&node));
    let file = span.file.upgrade()?;
    let end = span.start + span.length;
    let plain = end.checked_sub(name.len() as BytePos)?;
    if plain < span.start || file.content.get(plain as usize..end as usize) != Some(name) {
        return None;
    }
    let start = identifier_start(&file.content, end, name.len() as BytePos).max(span.start);
    // A written use is a name, `A.B.C`. A definition that implies a use
    // (`event port Log`, of the port type `Fw.Log`) may end with an
    // identifier spelled like the symbol used: that is its own name
    let written = file.content.get(span.start as usize..end as usize)?;
    let is_name = written.split('.').enumerate().all(|(index, part)| {
        let part = part.trim();
        let part = part.strip_prefix('$').unwrap_or(part);
        (index == 0 && part.is_empty() && written.contains('.'))
            || (!part.is_empty() && part.chars().all(|c| c.is_alphanumeric() || c == '_'))
    });
    if !is_name {
        return None;
    }
    let range = crate::lsp::utils::range(
        &crate::lsp::utils::file_lines(&file),
        state.capabilities.negotiated_encoding(),
        start.into(),
        end.into(),
    );
    let uri = std::str::FromStr::from_str(&file.uri).ok()?;
    Some(Location { uri, range })
}
