//! Port instances at a position, and their completion items

use super::*;
use crate::global_state::GlobalState;
use fpp_analysis::semantics::{
    Component, Direction, NameGroup, PortInstance, PortInstanceType, PortInterface, Symbol,
};
use fpp_ast::{AstNode, Node, TemplateParam, TemplateParamInterface};
use fpp_core::BytePos;
use fpp_lsp_parser::{SyntaxToken, TextSize};
use lsp_types::{
    CompletionItem, CompletionItemKind, CompletionItemLabelDetails, Documentation, MarkupContent,
    MarkupKind, Uri,
};

/// Resolve an interface-instance symbol to its port interface.
///
/// An interface instance is either a component instance (whose ports come from
/// its component's port interface), an imported (sub)topology (whose ports come
/// from the topology's own port interface), or a bound port interface instance
/// template parameter (whose ports are those of the port interface declared in
/// the parameter — inside an expansion that is the only interface visible). This
/// is the generic lookup shared by connection endpoints and topology port
/// aliases.
pub(super) fn port_interface_for_instance_symbol<'a>(
    state: &'a GlobalState,
    symbol: &Symbol,
) -> Option<&'a PortInterface> {
    match symbol {
        Symbol::ComponentInstance(_) => {
            let instance = state.analysis.component_instance_map.get(symbol)?;
            let component = state
                .analysis
                .component_map
                .get(&instance.component_symbol)?;
            Some(&component.port_interface)
        }
        Symbol::Topology(_) => Some(&state.analysis.topology_map.get(symbol)?.port_interface),
        Symbol::TemplateInterfaceArg { param_def, .. } => {
            interface_declared_by_param(state, param_def)
        }
        _ => None,
    }
}

/// The port interface an instance template parameter declares.
///
/// The parameter list of a template is analyzed where the template is defined,
/// so the interface use is in the use-def map even though the parameter itself
/// binds no symbol until an expansion.
pub(super) fn interface_declared_by_param<'a>(
    state: &'a GlobalState,
    param: &TemplateParamInterface,
) -> Option<&'a PortInterface> {
    let symbol = state.analysis.use_def_map.get(&param.interface.id())?;
    Some(&state.analysis.interface_map.get(symbol)?.port_interface)
}

/// The port interface declared by the instance template parameter named `name`,
/// among those in scope at `offset`.
///
/// Inside the body of a template, an instance parameter is the receiver of a
/// port-instance identifier (`i.someOut`) even though it has no symbol in any
/// enclosing scope, so the ports it offers are resolved from the declaration.
pub(super) fn template_param_port_interface<'a>(
    state: &'a GlobalState,
    document: &Uri,
    offset: BytePos,
    name: &str,
) -> Option<&'a PortInterface> {
    let nodes = nodes_at_offset(state, document, offset)?;
    let param = nodes.iter().find_map(|node| match node {
        Node::DefModuleTemplate(def) => def.params.iter().find_map(|param| match param {
            TemplateParam::Interface(param) if param.name.data == name => Some(param),
            _ => None,
        }),
        _ => None,
    })?;
    interface_declared_by_param(state, param)
}

/// Resolve a port-instance identifier's port name at `position` to its
/// underlying [`PortInstance`].
///
/// Port names in connections (`instance.portName`) resolve to a `PortInstance`,
/// not a `Symbol`, so they are absent from `use_def_map` and are not handled by
/// the generic hover/goto paths. This re-runs the same resolution that
/// [`fpp_analysis::semantics::PortInstanceIdentifier::from_node`] uses: the
/// instance qualifier is already in `use_def_map`, so we resolve it via
/// [`Analysis::get_interface_instance`] and then look up the port by name.
///
/// Returns the port name's AST node (for locating/ranging the hover) together
/// with the resolved port instance. Returns `None` if the cursor is not on a
/// port name, or the instance/port does not resolve.
pub(crate) fn port_instance_at_position<'a>(
    state: &'a GlobalState,
    document: &Uri,
    position: BytePos,
) -> Option<(Node<'a>, PortInstance)> {
    let nodes = nodes_at_offset(state, document, position)?;

    // Find the enclosing port-instance identifier and confirm the cursor is on
    // the port name (not the instance qualifier).
    let pii = nodes.iter().find_map(|n| match n {
        Node::PortInstanceIdentifier(pii) => Some(*pii),
        _ => None,
    })?;

    let name_span = state
        .context
        .span_get(&state.context.node_get_span(&pii.port_name.id()));
    if position < name_span.start || position > name_span.start + name_span.length {
        return None;
    }

    // Resolve the instance qualifier to an interface instance, then look up the
    // port by name. This reuses the analysis resolution helpers, which are
    // usable here because the request runs under `fpp_core::run_ref` (the
    // compiler context is set on this thread).
    let interface_instance = state
        .analysis
        .get_interface_instance(pii.interface_instance.id())
        .ok()??;
    let port_instance = interface_instance
        .lookup_port_instance(&state.analysis, &pii.port_name)
        .ok()?;

    // Look up the port name node among the resolved nodes for ranging.
    let name_node = nodes
        .iter()
        .find(|n| n.id() == pii.port_name.id())
        .copied()
        .unwrap_or(Node::PortInstanceIdentifier(pii));

    Some((name_node, port_instance))
}

/// Resolve a port-match specifier's port name at `position` to its underlying
/// [`PortInstance`].
///
/// Port match specifiers (`match portA with portB`) name their two ports with
/// bare [`fpp_ast::Ident`]s (raw string + span), not symbol references, so they
/// are absent from `use_def_map` and are not handled by the generic hover/goto
/// paths. Resolution mirrors `construct_port_matching` in `fpp_analysis`: look
/// the name up in the enclosing component's `port_interface.port_map`.
///
/// Returns the port name's AST node (for locating/ranging the hover) together
/// with the resolved port instance. Returns `None` if the cursor is not on one
/// of the two port names, or the component/port does not resolve.
pub(crate) fn port_match_at_position<'a>(
    state: &'a GlobalState,
    document: &Uri,
    position: BytePos,
) -> Option<(Node<'a>, PortInstance)> {
    let nodes = nodes_at_offset(state, document, position)?;

    // Find the enclosing port-match specifier and confirm the cursor is on one
    // of its two port names.
    let spec = nodes.iter().find_map(|n| match n {
        Node::SpecPortMatching(spec) => Some(*spec),
        _ => None,
    })?;

    let on_name = |name: &fpp_ast::Ident| -> bool {
        let span = state
            .context
            .span_get(&state.context.node_get_span(&name.id()));
        position >= span.start && position <= span.start + span.length
    };
    let name = if on_name(&spec.port1) {
        &spec.port1
    } else if on_name(&spec.port2) {
        &spec.port2
    } else {
        return None;
    };

    // Resolve the enclosing component and look the port up by name, reusing the
    // same lookup `construct_port_matching` performs. This is usable here
    // because the request runs under `fpp_core::run_ref` (the compiler context
    // is set on this thread).
    let component = enclosing_component(state, &nodes)?;
    let port_instance = component.port_map().get(&name.data)?.clone();

    // Look up the port name node among the resolved nodes for ranging.
    let name_node = nodes
        .iter()
        .find(|n| n.id() == name.id())
        .copied()
        .unwrap_or(Node::SpecPortMatching(spec));

    Some((name_node, port_instance))
}

/// The resolved component enclosing the cursor, if any, given the AST nodes
/// covering the cursor position (innermost first).
pub(super) fn enclosing_component<'a>(
    state: &'a GlobalState,
    nodes: &[Node<'_>],
) -> Option<&'a Component> {
    let component_node = nodes.iter().find_map(|n| match n {
        Node::DefComponent(def) => Some(*def),
        _ => None,
    })?;
    let symbol = state.analysis.symbol_map.get(&component_node.node_id)?;
    state.analysis.component_map.get(symbol)
}

/// Completion items for a port name in a port-match specifier (`match a with b`).
///
/// Both names refer to general port instances of the enclosing component. Per
/// the matched-numbering convention the first name is an output port and the
/// second an input port, so we filter by `direction`. The enclosing component
/// is resolved through the semantic AST (via [`enclosing_component`]), which is
/// robust to the specifier being incomplete in the lossless parse.
pub(crate) fn completion_items_for_port_match(
    state: &GlobalState,
    document: &Uri,
    position: BytePos,
    direction: Direction,
) -> Option<Vec<CompletionItem>> {
    let nodes = nodes_at_offset(state, document, position)?;
    let component = enclosing_component(state, &nodes)?;
    Some(completion_items_for_ports(
        state,
        &component.port_interface,
        Some(direction),
        true,
    ))
}

/// Build completion items for the ports of a port interface.
///
/// The `port_map` holds every port instance (general, special, and internal),
/// which is the set of names valid after `instance.` in a connection endpoint
/// or topology port alias.
///
/// Each item is formatted like a function-call lookup: the label detail carries
/// the port's `(params): ReturnType` signature (from the underlying port
/// definition) alongside its direction and port type, and the port instance's
/// annotation is shown as documentation.
///
/// `direction_filter` restricts the results to ports of a given direction: the
/// `from` side of a connection accepts only outputs and the `to` side only
/// inputs. `None` keeps every port (used for topology port aliases, which may
/// alias either direction). Internal ports have no direction, so any directional
/// filter also (correctly) excludes them — they cannot be connected.
pub(super) fn completion_items_for_ports(
    state: &GlobalState,
    port_interface: &PortInterface,
    direction_filter: Option<Direction>,
    general_only: bool,
) -> Vec<CompletionItem> {
    let mut items: Vec<CompletionItem> = port_interface
        .port_map
        .values()
        .filter(|pi| !general_only || matches!(pi, PortInstance::General(_)))
        .filter(|pi| match direction_filter {
            Some(want) => pi.get_direction() == Some(want),
            None => true,
        })
        .map(|pi| {
            let direction = Direction::show(&pi.get_direction());
            let port_ty = PortInstanceType::show(&state.analysis, &pi.get_type());
            let signature = port_signature(state, pi);

            // The annotation on the port instance definition, if any.
            let annotation = {
                let node = state.context.node_get(&pi.get_node_id());
                if node.pre_annotation.is_empty() {
                    None
                } else {
                    Some(node.pre_annotation.join(" "))
                }
            };

            CompletionItem {
                label: pi.get_unqualified_name().to_string(),
                kind: Some(CompletionItemKind::FUNCTION),
                label_details: Some(CompletionItemLabelDetails {
                    // Function-call-style signature next to the label.
                    detail: signature.clone(),
                    // The port type shown on the right, e.g. `Drv.DataReturn`.
                    description: Some(port_ty.clone()),
                }),
                detail: Some(format!(
                    "{direction} port {port_ty}{}",
                    signature.unwrap_or_default()
                )),
                documentation: annotation.map(|a| {
                    Documentation::MarkupContent(MarkupContent {
                        kind: MarkupKind::Markdown,
                        value: a,
                    })
                }),
                ..Default::default()
            }
        })
        .collect();
    items.sort_by(|a, b| a.label.cmp(&b.label));
    items
}

/// Complete a port-instance identifier (`instance.PortName`) as used in
/// topology connection endpoints and topology port aliases.
///
/// `receiver_tokens` are the `IDENT` tokens of the qualifier before the final
/// dot. `after_dot` indicates whether the cursor follows a `.` (so we complete
/// port names / nested instances) versus sitting on the first bare segment (so
/// we complete interface-instance names). `direction_filter` restricts port
/// results by direction: outputs on the `from` side of `->`, inputs on the `to`
/// side, and `None` (unfiltered) for topology port aliases.
pub fn completion_items_for_port_instance(
    state: &GlobalState,
    receiver_tokens: &[SyntaxToken],
    after_dot: bool,
    direction_filter: Option<Direction>,
    cursor_pos: TextSize,
    uri: &Uri,
) -> Option<Vec<CompletionItem>> {
    if !after_dot {
        // First segment: complete the available interface-instance names. A
        // port-instance identifier never appears in a template parameter list, so
        // the parameters of an enclosing template are in scope here.
        return completion_items_in_name_group(
            state,
            cursor_pos,
            NameGroup::PortInterfaceInstance,
            uri,
            false,
        );
    }

    // After a dot: resolve the receiver through the scope chain. We cannot use
    // `use_def_map` here because an incomplete `instance.` endpoint fails to
    // parse in the semantic parser, so the receiver has no use-def entry.
    let segments: Vec<String> = receiver_tokens
        .iter()
        .map(|t| t.text().to_string())
        .collect();

    // A one-segment receiver may be an instance template parameter of the
    // template whose body encloses the cursor. Such a parameter is not in any of
    // the scopes the chain walks, so resolve it from its declaration first.
    if let [name] = segments.as_slice()
        && let Some(port_interface) =
            template_param_port_interface(state, uri, cursor_pos.into(), name)
    {
        return Some(completion_items_for_ports(
            state,
            port_interface,
            direction_filter,
            false,
        ));
    }

    let symbol = resolve_symbol_in_scope_chain(
        state,
        &segments,
        NameGroup::PortInterfaceInstance,
        cursor_pos,
        uri,
    )?;

    // If the receiver is an interface instance, complete its ports.
    if let Some(port_interface) = port_interface_for_instance_symbol(state, &symbol) {
        return Some(completion_items_for_ports(
            state,
            port_interface,
            direction_filter,
            false,
        ));
    }

    // Otherwise the receiver is a qualifier still being typed (e.g. a
    // subtopology / module namespace); complete the interface instances in its
    // scope.
    state.analysis.symbol_scope_map.get(&symbol).map(|scope| {
        scope
            .get_group(NameGroup::PortInterfaceInstance)
            .iter()
            .map(|(_, child_symbol)| symbol_to_completion_item(state, child_symbol))
            .collect()
    })
}
