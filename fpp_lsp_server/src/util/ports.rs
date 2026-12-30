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
            component_of_instance(state, symbol).map(|component| &component.port_interface)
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

/// The names that a place of the text looks up, each with what it names.
/// Go to definition, hover and find references take the entry of the name
/// written at the place (`named_by` in `target.rs`); completion offers the
/// keys. So a name is offered exactly where it resolves.
pub(super) type Names<'a, T> = &'a indexmap::IndexMap<String, T, rustc_hash::FxBuildHasher>;

/// The ports after `instance.` in a connection or a topology port, for the
/// symbol that `instance` names: those of its port interface
pub(super) fn ports_of_instance<'a>(
    state: &'a GlobalState,
    instance: &Symbol,
) -> Option<Names<'a, PortInstance>> {
    port_interface_for_instance_symbol(state, instance).map(|interface| &interface.port_map)
}

/// The ports of `match a with b`: those of the component around it
pub(super) fn ports_of_match<'a>(
    state: &'a GlobalState,
    around: &[Node<'_>],
) -> Option<Names<'a, PortInstance>> {
    enclosing_component(state, around).map(Component::port_map)
}

/// The port instance that the port specifier `def` defines, in what is
/// written `around` it: none where the analysis has no port of it
pub(super) fn port_defined<'a>(
    state: &'a GlobalState,
    def: &Node<'_>,
    around: &[Node<'_>],
) -> Option<&'a PortInstance> {
    let name = match def {
        Node::SpecGeneralPortInstance(port) => &port.name,
        Node::SpecSpecialPortInstance(port) => &port.name,
        Node::SpecInternalPort(port) => &port.name,
        Node::SpecTopPort(port) => &port.name,
        _ => return None,
    };
    let analysis = &state.analysis;
    let ports = around.iter().find_map(|node| match node {
        Node::DefComponent(_) => Some(ports_of_match(state, around)),
        Node::DefInterface(interface) => Some(
            (analysis.symbol_map.get(&interface.node_id))
                .and_then(|symbol| analysis.interface_map.get(symbol))
                .map(|interface| &interface.port_interface.port_map),
        ),
        Node::DefTopology(topology) => Some(
            (analysis.symbol_map.get(&topology.node_id))
                .and_then(|symbol| analysis.topology_map.get(symbol))
                .map(|topology| &topology.port_interface.port_map),
        ),
        _ => None,
    })??;
    // Of two ports of one name the analysis has the first
    (ports.get(&name.data)).filter(|port| port.get_node_id() == def.id())
}

/// The channels after `instance.` in a telemetry packet, for the symbol that
/// `instance` names: those of the component of the instance
pub(super) fn channels_of_instance<'a>(
    state: &'a GlobalState,
    instance: &Symbol,
) -> Option<Names<'a, fpp_analysis::semantics::TlmChannel>> {
    component_of_instance(state, instance).map(|component| &component.tlm_channel_name_map)
}

/// The component of the instance `instance`. An instance that the
/// analysis left out for an error (in its identifiers, its sizes, its
/// priority: `stack size Stac`) is not in its map of instances, but its
/// name and its component are known ([`is_named`]): the component is the
/// one that the definition names.
fn component_of_instance<'a>(state: &'a GlobalState, instance: &Symbol) -> Option<&'a Component> {
    let analysis = &state.analysis;
    let component = match analysis.component_instance_map.get(instance) {
        Some(instance) => &instance.component_symbol,
        None => {
            let Symbol::ComponentInstance(definition) = instance else {
                return None;
            };
            if !is_named(instance) {
                return None;
            }
            analysis.use_def_map.get(&definition.component.id())?
        }
    };
    analysis.component_map.get(component)
}

/// The port instance that the port name of `instance.port` names: the
/// instance is a use of a symbol, the port is looked up in the ports of
/// what the symbol names ([`ports_of_instance`]).
pub(super) fn port_of_identifier(
    state: &GlobalState,
    pii: &fpp_ast::PortInstanceIdentifier,
) -> Option<PortInstance> {
    let analysis = &state.analysis;
    let instance = analysis
        .get_interface_instance_symbol(pii.interface_instance.id())
        .ok()??;
    ports_of_instance(state, &instance)?
        .get(&pii.port_name.data)
        .cloned()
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
    let analysis = &state.analysis;
    // A component that the analysis refused as a whole still has the ports
    // it was built with: a `match` that is wrong does not unname them
    (analysis.component_map.get(symbol)).or_else(|| analysis.refused_component_map.get(symbol))
}

/// Completion items for a port name of `match a with b`: the names of
/// [`ports_of_match`], every one of them. The language has no rule about
/// which of the two is the output port, and a name that the rules of the
/// language refuse there (a special port, the port it is matched with, a
/// port of another size) is still one that go to definition resolves.
pub(crate) fn completion_items_for_port_match(
    state: &GlobalState,
    document: &Uri,
    position: BytePos,
) -> Option<Vec<CompletionItem>> {
    let nodes = nodes_at_offset(state, document, position)?;
    Some(completion_items_for_ports(
        state,
        ports_of_match(state, &nodes)?,
    ))
}

/// Completion items for the ports that a place looks up ([`ports_of_instance`],
/// [`ports_of_match`]): every one (general, special and internal). No port is
/// left out for its direction: a name that go to definition resolves is
/// offered, and the detail of each item says the direction.
///
/// Each item is formatted like a function-call lookup: the label detail carries
/// the port's `(params): ReturnType` signature (from the underlying port
/// definition) alongside its direction and port type, and the port instance's
/// annotation is shown as documentation.
pub(super) fn completion_items_for_ports(
    state: &GlobalState,
    ports: Names<'_, PortInstance>,
) -> Vec<CompletionItem> {
    let mut items: Vec<CompletionItem> = ports
        .values()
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
/// we complete interface-instance names).
pub fn completion_items_for_port_instance(
    state: &GlobalState,
    receiver_tokens: &[SyntaxToken],
    after_dot: bool,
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
    let segments: Vec<String> = receiver_tokens.iter().map(plain_name).collect();

    if segments.is_empty() {
        return Some(global_instances(state));
    }

    // A one-segment receiver may be an instance template parameter of the
    // template whose body encloses the cursor. Such a parameter is not in any of
    // the scopes the chain walks, so resolve it from its declaration first.
    if let [name] = segments.as_slice()
        && !is_absolute(receiver_tokens)
        && let Some(port_interface) =
            template_param_port_interface(state, uri, cursor_pos.into(), name)
    {
        return Some(completion_items_for_ports(state, &port_interface.port_map));
    }

    let symbol = resolve_symbol_in_scope_chain(
        state,
        &segments,
        is_absolute(receiver_tokens),
        NameGroup::PortInterfaceInstance,
        cursor_pos,
        uri,
    )?;

    // If the receiver is an interface instance, complete its ports.
    if let Some(ports) = ports_of_instance(state, &symbol) {
        return Some(completion_items_for_ports(state, ports));
    }

    // Otherwise the receiver is a qualifier still being typed (e.g. a
    // subtopology / module namespace); complete the interface instances in its
    // scope.
    state.analysis.symbol_scope_map.get(&symbol).map(|scope| {
        scope
            .get_group(NameGroup::PortInterfaceInstance)
            .iter()
            .filter_map(|(_, child_symbol)| symbol_to_completion_item(state, child_symbol))
            .collect()
    })
}

/// Completion items for a part of the channel identifier of a packet
/// (`instance.channel`): the first part and the parts after a qualifier are
/// the instances there, the part after an instance is a telemetry channel
/// of its component.
pub fn completion_items_for_tlm_channel(
    state: &GlobalState,
    receiver_tokens: &[SyntaxToken],
    after_dot: bool,
    cursor_pos: TextSize,
    uri: &Uri,
) -> Option<Vec<CompletionItem>> {
    let group = NameGroup::PortInterfaceInstance;
    if !after_dot {
        return completion_items_in_name_group(state, cursor_pos, group, uri, false);
    }
    let segments: Vec<String> = receiver_tokens.iter().map(plain_name).collect();
    if segments.is_empty() {
        return Some(global_instances(state));
    }
    let symbol = resolve_symbol_in_scope_chain(
        state,
        &segments,
        is_absolute(receiver_tokens),
        group,
        cursor_pos,
        uri,
    )?;
    if let Some(channels) = channels_of_instance(state, &symbol) {
        return Some(
            (channels.keys())
                .map(|name| CompletionItem {
                    label: name.clone(),
                    kind: Some(CompletionItemKind::FIELD),
                    detail: Some("telemetry channel".to_string()),
                    ..Default::default()
                })
                .collect(),
        );
    }
    let analysis = &state.analysis;
    analysis.symbol_scope_map.get(&symbol).map(|scope| {
        (scope.get_group(group).iter())
            .filter_map(|(_, child)| symbol_to_completion_item(state, child))
            .collect()
    })
}

/// The instances of the global scope: what a name that starts with a dot
/// (`.c`) starts with
fn global_instances(state: &GlobalState) -> Vec<CompletionItem> {
    let group = NameGroup::PortInterfaceInstance;
    (state.analysis.global_scope.get_group(group).iter())
        .filter_map(|(_, symbol)| symbol_to_completion_item(state, symbol))
        .collect()
}
