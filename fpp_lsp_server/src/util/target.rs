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
//! | name of a port in the component, interface or topology that has it | the port instance |
//! | name of another definition (command, parameter...) | the definition itself, which has no uses |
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
    /// A port instance, at its own name or at a use of it
    Port(PortInstance),
    /// A definition that is no symbol, at its own name or at a use of it
    Definition(&'a Name, Node<'a>),
}

/// The identifier at a position and what it names
pub(crate) struct Target<'a> {
    /// The node of the identifier alone: its range is the range of the token
    pub at: Node<'a>,
    /// What the identifier names: the hover shows this
    pub named: Named<'a>,
    /// What the identifier names in the other inclusions of the file and
    /// the other expansions of the template that it is written in
    pub others: Vec<Named<'a>>,
}

/// Where a name is written, in the text: the same for a name in the body
/// of a template and for its copy in each expansion, and for a name in a
/// file that is included at several places and each inclusion of it (the
/// inclusions are source files of their own: the first of the document
/// stands for all)
type Written = (Result<SourceFile, usize>, BytePos, BytePos);

fn written(state: &GlobalState, node: fpp_core::Node) -> Written {
    let span = state.context.span_get(&state.context.node_get_span(&node));
    let document = (span.file.upgrade())
        .and_then(|file| state.files.get(file.uri.as_str())?.first().copied())
        .ok_or(span.file.as_ptr() as usize);
    (document, span.start, span.length)
}

/// The file, start and end of the identifier that a node is, or `None` for
/// a node that is no identifier or is written nowhere
fn identifier_token(
    state: &GlobalState,
    node: Node,
) -> Option<(Arc<fpp_core::SourceFileData>, BytePos, BytePos)> {
    // The length of the identifier, at the end of the span of the node
    // (before it an absolute name has its dot)
    let length = match node {
        Node::Ident(_) | Node::Name(_) => None,
        Node::Expr(e) => match &e.kind {
            ExprKind::Ident { value, .. } => Some(value.len() as BytePos),
            _ => return None,
        },
        _ => return None,
    };
    let span = state
        .context
        .span_get(&state.context.node_get_span(&node.id()));
    let file = span.file.upgrade()?;
    let end = span.start + span.length;
    let start = match length {
        Some(length) if length < span.length => identifier_start(&file.content, end, length),
        _ => span.start,
    };
    (span.length > 0).then_some((file, start, end))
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
        if let Some((file, start, end)) = identifier_token(self.state, node)
            && start <= self.offset
            && self.offset <= end
            && SourceFile::from(file.as_ref()) == self.file
        {
            return ControlFlow::Break(());
        }
        node.walk(path, self)?;
        path.pop();
        ControlFlow::Continue(())
    }
}

/// For each inclusion of `document` in the model: the identifier at `offset`
/// first, then each node around it up to the translation unit, and the file
/// that the identifier is in. Empty when the position is on no identifier.
///
/// A file that is included n times is n source files of one text, each with
/// its own syntax tree: what is written at a position is defined (or used)
/// once in each of them.
fn identifier_paths<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
) -> Vec<(SourceFile, Vec<Node<'a>>)> {
    let files = state.files.get(document.as_str());
    (files.into_iter().flatten())
        .filter_map(|file| {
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
                    (*file, path)
                })
        })
        .collect()
}

/// The paths of the copies of the identifier at `offset` of `file`, one for
/// each expansion of the template `template` that the analysis entered, in
/// the order of the expansions. A copy has the place in the text of what it
/// copies.
fn paths_in_expansions<'a>(
    state: &'a GlobalState,
    template: &fpp_ast::DefModuleTemplate,
    file: SourceFile,
    offset: BytePos,
) -> Vec<Vec<Node<'a>>> {
    let visitor = IdentifierPath {
        file,
        offset,
        state,
    };
    let expansions = state.analysis.template_expansion_map.values();
    expansions
        .filter(|expansion| expansion.def_node.id() == template.id())
        .filter_map(|expansion| {
            let mut path = vec![];
            visitor
                .super_visit(&mut path, Node::SpecTemplateExpand(&expansion.expansion))
                .is_break()
                .then(|| {
                    path.reverse();
                    path
                })
        })
        .collect()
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
    let paths = identifier_paths(state, document, offset);
    let at = paths.first()?.1[0];
    let mut named: Vec<Named<'a>> = vec![];
    // One thing is named once: the copies of a use name one definition
    // more often than not
    let add = |named: &mut Vec<Named<'a>>, found: Named<'a>| {
        let (place, key) = (found.place(state), found.key());
        if !(named.iter()).any(|other| other.place(state) == place && other.key() == key) {
            named.push(found);
        }
    };
    for (file, path) in &paths {
        // The body of a template is analyzed in its expansions only: an
        // identifier there names what its copy names in each of them
        let template = path.iter().find_map(|node| match node {
            Node::DefModuleTemplate(template) => Some(*template),
            _ => None,
        });
        let before = named.len();
        for copy in template
            .map(|template| paths_in_expansions(state, template, *file, offset))
            .unwrap_or_default()
        {
            if let Some(found) = named_by(state, &copy) {
                add(&mut named, found);
            }
        }
        // Not in an expansion: outside a template, in its parameters, or in
        // a template that is expanded nowhere
        if named.len() == before
            && let Some(found) = named_by(state, path)
        {
            add(&mut named, found);
        }
    }
    let mut named = named.into_iter();
    Some(Target {
        at,
        named: named.next()?,
        others: named.collect(),
    })
}

/// What the identifier that `path` starts with names, by the nodes around it
fn named_by<'a>(state: &'a GlobalState, path: &[Node<'a>]) -> Option<Named<'a>> {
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
            } else if let Some(port) = port_defined(state, def, around) {
                Named::Port(port.clone())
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
        (Node::Ident(ident), Some(Node::SpecPortMatching(_))) => {
            Named::Port(ports_of_match(state, around)?.get(&ident.data)?.clone())
        }
        // The channel of `instance.channel` in a telemetry packet
        (Node::Ident(ident), Some(Node::TlmChannelIdentifier(channel)))
            if channel.channel_name.id() == ident.id() =>
        {
            let instance = (state.analysis.use_def_map).get(&channel.component_instance.id())?;
            let channel = channels_of_instance(state, instance)?.get(&ident.data)?;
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
    Some(named)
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

/// The name at which a symbol is defined: its own, or for a symbol that is
/// written nowhere (the enumeration `State` that a state machine implies and
/// its constants) the name of the symbol around it
fn symbol_definition(state: &GlobalState, symbol: &Symbol) -> fpp_core::Node {
    let is_written = |name: &Name| written(state, name.id()).2 > 0;
    let mut symbol = symbol;
    while !is_written(symbol.name())
        && let Some(parent) = state.analysis.parent_symbol_map.get(symbol)
    {
        symbol = parent;
    }
    symbol.name().id()
}

impl Named<'_> {
    /// The name in the definition of what is named: for the name of a
    /// definition, that name itself
    ///
    /// The enumeration `State` that a state machine implies and its
    /// constants are written nowhere: their definition is the name of the
    /// state machine.
    fn definition(&self, state: &GlobalState) -> fpp_core::Node {
        match self {
            Named::Symbol(symbol) => symbol_definition(state, symbol),
            Named::Member(_, member) => member.name().id(),
            Named::Port(port) => port_name(port),
            Named::Definition(name, _) => name.id(),
        }
    }

    /// Tells apart what is defined at one place: the symbol of each
    /// expansion of a template (the place tells apart the inclusions of a
    /// file, which are source files of their own)
    fn key(&self) -> Option<&Symbol> {
        match self {
            Named::Symbol(symbol) => Some(symbol),
            _ => None,
        }
    }

    /// Where the definition of what is named is written
    fn place(&self, state: &GlobalState) -> Written {
        written(state, self.definition(state))
    }
}

impl Target<'_> {
    /// The range of the identifier
    pub(crate) fn range(&self, state: &GlobalState) -> Option<lsp_types::Range> {
        let (file, start, end) = identifier_token(state, self.at)?;
        Some(crate::lsp::utils::range(
            &crate::lsp::utils::file_lines(&file),
            state.capabilities.negotiated_encoding(),
            start.into(),
            end.into(),
        ))
    }

    /// Each thing that the identifier names, [`Target::named`] first
    pub(crate) fn all(&self) -> impl Iterator<Item = &Named<'_>> {
        std::iter::once(&self.named).chain(&self.others)
    }

    /// The name in the definition of what is named, for each thing named
    /// (more than one for an identifier in the body of a template that names
    /// another definition in another expansion)
    pub(crate) fn definitions(&self, state: &GlobalState) -> Vec<fpp_core::Node> {
        self.all().map(|named| named.definition(state)).collect()
    }

    /// The uses of what is named, each as the identifier that names it, in
    /// the order of the text. `None` only for a member of a state machine
    /// that was not analyzed.
    ///
    /// A port instance and a telemetry channel are used where [`named_by`]
    /// resolves a name to them: the port of `instance.port` in a connection
    /// or a topology port, a port of `match a with b`, the channel of
    /// `instance.channel` in a packet. Their uses are the identifiers there
    /// that it resolves to the same definition. No construct of the
    /// language names another definition that is no symbol (a command, an
    /// event, a parameter, a record...): it has no uses.
    ///
    /// A definition in the body of a template is one definition in each
    /// expansion: its uses are those of every copy, since all of them are
    /// written at one name. The uses of a parameter of a template are those
    /// of what each expansion binds to it.
    ///
    /// A use that is not written (the port type that a special port instance
    /// implies, the enumeration of the states of a state machine) is not
    /// listed: there is no identifier to show.
    pub(crate) fn references(&self, state: &GlobalState) -> Option<Vec<Location>> {
        let mut uses: Vec<(&str, fpp_core::Node)> = vec![];
        let mut places: Vec<(Written, &str)> = vec![];
        // The definitions that are used by a name that is no symbol
        let mut unsymbolic: Vec<(Written, String)> = vec![];
        let mut unknown = false;
        for named in self.all() {
            match named {
                Named::Symbol(symbol) => {
                    places.push((named.place(state), &symbol.name().data));
                }
                Named::Definition(
                    name,
                    Node::TemplateParamConstant(_)
                    | Node::TemplateParamType(_)
                    | Node::TemplateParamInterface(_),
                ) => places.push((named.place(state), &name.data)),
                Named::Member(machine, member) => uses.extend(
                    (machine.sma.use_def_map.iter())
                        .filter(|(_, other)| other.node() == member.node())
                        .map(|(node, _)| (member.name().data.as_str(), *node)),
                ),
                Named::Port(port) => {
                    unsymbolic.push((named.place(state), port.get_unqualified_name().to_string()))
                }
                // A member of a state machine that was not analyzed: its
                // uses are not known
                Named::Definition(_, def) if member_defined(def).is_some() => unknown = true,
                Named::Definition(name, _) => {
                    unsymbolic.push((named.place(state), name.data.clone()))
                }
            }
        }
        if unknown && places.is_empty() && unsymbolic.is_empty() && uses.is_empty() {
            return None;
        }
        let mut locations: Vec<Location> = vec![];
        if !unsymbolic.is_empty() {
            let visitor = UnsymbolicUses {
                state,
                wanted: &unsymbolic,
            };
            let mut found = (vec![], vec![]);
            for cache in state.cache.values() {
                let _ = visitor.visit_trans_unit(&mut found, &cache.ast);
            }
            for expansion in state.analysis.template_expansion_map.values() {
                let _ =
                    visitor.super_visit(&mut found, Node::SpecTemplateExpand(&expansion.expansion));
            }
            locations.extend(found.1);
        }
        if !places.is_empty() {
            // The place of the name of a symbol, asked once for each symbol
            let mut place_of: rustc_hash::FxHashMap<fpp_core::Node, Written> = Default::default();
            for (node, symbol) in state.analysis.use_def_map.iter() {
                let name = symbol.name().id();
                let place = *place_of
                    .entry(name)
                    .or_insert_with(|| written(state, symbol_definition(state, symbol)));
                if let Some((_, name)) = (places.iter())
                    .find(|(wanted, name)| *wanted == place && *name == symbol.name().data)
                {
                    uses.push((name, *node));
                }
            }
        }
        locations.extend(
            uses.into_iter()
                .filter_map(|(name, node)| identifier_location(state, node, name)),
        );
        // One use is recorded under several nodes that end at the same
        // identifier (a type name, its qualified identifier, the identifier),
        // and a use in the body of a template once for each expansion
        locations.sort_by(|l1, l2| {
            (l1.uri.as_str(), l1.range.start).cmp(&(l2.uri.as_str(), l2.range.start))
        });
        locations.dedup();
        Some(locations)
    }
}

/// Finds the names that are no use of a symbol and name one of the
/// definitions `wanted` (each with its name): ports and channels
struct UnsymbolicUses<'a> {
    state: &'a GlobalState,
    wanted: &'a [(Written, String)],
}

impl<'ast> Visitor<'ast> for UnsymbolicUses<'ast> {
    type Break = ();
    /// The nodes from the translation unit down to the node visited, and
    /// the uses found
    type State = (Vec<Node<'ast>>, Vec<Location>);

    fn super_visit(&self, found: &mut Self::State, node: Node<'ast>) -> ControlFlow<()> {
        let is_use = match (node, found.0.last()) {
            (Node::Ident(ident), Some(around)) => {
                matches!(
                    around,
                    Node::PortInstanceIdentifier(_)
                        | Node::SpecPortMatching(_)
                        | Node::TlmChannelIdentifier(_)
                ) && self.wanted.iter().any(|(_, name)| *name == ident.data)
            }
            _ => false,
        };
        found.0.push(node);
        if is_use {
            let path: Vec<Node<'ast>> = found.0.iter().rev().copied().collect();
            let named = named_by(self.state, &path)
                .filter(|named| !matches!(named, Named::Symbol(_) | Named::Member(..)));
            if let Some(named) = named
                && let place = named.place(self.state)
                && self.wanted.iter().any(|(wanted, _)| *wanted == place)
                && let Some((file, start, end)) = identifier_token(self.state, node)
                && let Ok(uri) = std::str::FromStr::from_str(&file.uri)
            {
                let range = crate::lsp::utils::range(
                    &crate::lsp::utils::file_lines(&file),
                    self.state.capabilities.negotiated_encoding(),
                    start.into(),
                    end.into(),
                );
                found.1.push(Location { uri, range });
            }
        }
        node.walk(found, self)?;
        found.0.pop();
        ControlFlow::Continue(())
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
