//! The members of a state machine at a position, and their completion items

use super::*;
use crate::global_state::GlobalState;
use fpp_analysis::semantics::SymbolInterface;
use fpp_analysis::semantics::state_machine::{
    StateMachine, StateMachineNameGroup, StateMachineScope, StateMachineSymbol,
};
use fpp_ast::Node;
use fpp_core::{BytePos, SourceFile};
use lsp_types::{
    CompletionItem, CompletionItemKind, Documentation, MarkupContent, MarkupKind, Uri,
};

/// The resolved state machine enclosing the cursor, if any, given the AST nodes
/// covering the cursor position (innermost first).
pub(super) fn enclosing_state_machine<'a>(
    state: &'a GlobalState,
    nodes: &[Node<'_>],
) -> Option<&'a StateMachine> {
    let sm_node = nodes.iter().find_map(|n| match n {
        Node::DefStateMachine(def) => Some(*def),
        _ => None,
    })?;
    if let Some(machine) = (state.analysis.symbol_map.get(&sm_node.node_id))
        .and_then(|symbol| state.analysis.state_machine_map.get(symbol))
    {
        return Some(machine);
    }
    // In the body of a template the state machine is analyzed in the
    // expansions only: its copy in the first of them, which has the place
    // in the text of what it copies
    let place = |node: &fpp_core::Node| {
        let span = state.context.span_get(&state.context.node_get_span(node));
        let file = span.file.upgrade()?;
        Some((SourceFile::from(file.as_ref()), span.start, span.length))
    };
    let written = place(&sm_node.node_id)?;
    (state.analysis.state_machine_map.values())
        .filter(|machine| place(&machine.node.node_id) == Some(written))
        .min_by_key(|machine| machine.node.node_id)
}

/// A state machine completion target, selecting which kind of definitions to
/// offer at the cursor.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum SmCompletionKind {
    /// Action names, as in `do { <here> }`.
    Action,
    /// Guard names, as in `if <here>`.
    Guard,
    /// Signal names, as in `on <here>`.
    Signal,
    /// State and choice names, as in `enter <here>`.
    StateOrChoice,
}

/// The scopes of a state machine around a place, from the scope of the
/// state machine to that of the innermost state: the ones in which the
/// analysis looks a name up there (`check_state_machine_uses`). `nodes` are
/// the nodes that cover the place, innermost first. A state is found by its
/// name, so the scopes of a copy in an expansion are found from the text of
/// the template.
fn scopes_around(
    sm: &StateMachine,
    root: &StateMachineScope,
    nodes: &[Node<'_>],
) -> Vec<StateMachineScope> {
    let mut scopes = vec![root.clone()];
    for node in nodes.iter().rev() {
        let Node::DefState(around) = node else {
            continue;
        };
        let inner = (scopes.last())
            .and_then(|scope| scope.get(StateMachineNameGroup::State, &around.name.data))
            .and_then(|symbol| sm.sma.symbol_scope_map.get(&symbol));
        match inner {
            Some(scope) => scopes.push(scope.clone()),
            None => break,
        }
    }
    scopes
}

/// Build completion items for state machine definitions of the requested kind,
/// resolved against the state machine enclosing `position`: the names of
/// the name group in the scope of the state machine, where the analysis
/// resolves a use of that kind.
pub(crate) fn completion_items_for_sm(
    state: &GlobalState,
    document: &Uri,
    position: BytePos,
    kind: SmCompletionKind,
) -> Option<Vec<CompletionItem>> {
    let group = match kind {
        SmCompletionKind::Action => StateMachineNameGroup::Action,
        SmCompletionKind::Guard => StateMachineNameGroup::Guard,
        SmCompletionKind::Signal => StateMachineNameGroup::Signal,
        SmCompletionKind::StateOrChoice => {
            // Completed level-by-level (see `completion_items_for_sm_state`).
            return completion_items_for_sm_state(state, document, position, &[]);
        }
    };
    let nodes = nodes_at_offset(state, document, position)?;
    let sm = enclosing_state_machine(state, &nodes)?;
    let root = sm.sma.nested_scope.global_scope();
    Some(
        (root.inner_scope().get_group(group).iter())
            .map(|(_, symbol)| sm_symbol_to_completion_item(state, symbol))
            .collect(),
    )
}

/// Complete state/choice names for an `enter` transition target, by the
/// scopes of the analysis of the state machine ([`scopes_around`]).
///
/// `qualifier` is the sequence of state names already typed before the final
/// dot. Two cases:
///
/// * **Empty qualifier** (first, unqualified segment): the names of every
///   scope around the place, the innermost first. A name that an inner
///   scope shadows is offered once, as the analysis resolves it.
/// * **Non-empty qualifier** (after a dot, `enter A.B.`): the first name is
///   looked up as an unqualified one, each next name in the scope of the
///   state before it, and the names of the scope of the last are offered.
pub(crate) fn completion_items_for_sm_state(
    state: &GlobalState,
    document: &Uri,
    position: BytePos,
    qualifier: &[String],
) -> Option<Vec<CompletionItem>> {
    let group = StateMachineNameGroup::State;
    let nodes = nodes_at_offset(state, document, position)?;
    let sm = enclosing_state_machine(state, &nodes)?;
    let root = sm.sma.nested_scope.global_scope();
    let scopes = scopes_around(sm, root.inner_scope(), &nodes);
    let mut items = Vec::new();
    match qualifier.split_first() {
        None => {
            let mut seen = std::collections::HashSet::new();
            for scope in scopes.iter().rev() {
                for (name, symbol) in scope.get_group(group).iter() {
                    if seen.insert(name.clone()) {
                        items.push(sm_symbol_to_completion_item(state, symbol));
                    }
                }
            }
        }
        Some((first, rest)) => {
            let mut symbol = scopes
                .iter()
                .rev()
                .find_map(|scope| scope.get(group, first))?;
            for name in rest {
                symbol = sm.sma.symbol_scope_map.get(&symbol)?.get(group, name)?;
            }
            let scope = sm.sma.symbol_scope_map.get(&symbol)?;
            items.extend(
                (scope.get_group(group).iter())
                    .map(|(_, symbol)| sm_symbol_to_completion_item(state, symbol)),
            );
        }
    }
    items.sort_by(|a, b| a.label.cmp(&b.label));
    Some(items)
}

/// Build a completion item for a state machine symbol, labeled by its
/// unqualified name. Nested states/choices are completed one level at a time, so
/// no qualified path is needed on the label.
pub(super) fn sm_symbol_to_completion_item(
    state: &GlobalState,
    symbol: &StateMachineSymbol,
) -> CompletionItem {
    let (kind, detail) = match symbol {
        StateMachineSymbol::Action(_) => (CompletionItemKind::FUNCTION, "action"),
        StateMachineSymbol::Guard(_) => (CompletionItemKind::VARIABLE, "guard"),
        StateMachineSymbol::Signal(_) => (CompletionItemKind::EVENT, "signal"),
        StateMachineSymbol::State(_) => (CompletionItemKind::VARIABLE, "state"),
        StateMachineSymbol::Choice(_) => (CompletionItemKind::VARIABLE, "choice"),
    };

    let node = state.context.node_get(&symbol.node());
    let documentation = if node.pre_annotation.is_empty() {
        None
    } else {
        Some(Documentation::MarkupContent(MarkupContent {
            kind: MarkupKind::Markdown,
            value: node.pre_annotation.join(" "),
        }))
    };

    CompletionItem {
        label: symbol.get_unqualified_name().to_string(),
        data: place_of_name(state, symbol.name()),
        kind: Some(kind),
        detail: Some(detail.to_string()),
        documentation,
        ..Default::default()
    }
}
