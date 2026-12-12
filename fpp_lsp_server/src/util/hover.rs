//! The text of a hover, for symbols, nodes, port instances and the members
//! of state machines

use super::*;
use crate::global_state::GlobalState;
use fpp_analysis::semantics::state_machine::{StateMachine, StateMachineSymbol};
use fpp_analysis::semantics::{
    Direction, NameGroup, PortInstance, PortInstanceType, Symbol, SymbolInterface,
};
use fpp_ast::{AstNode, FormalParam, FormalParamKind, Name, Node, TemplateParam};
use lsp_types::{Hover, HoverContents, MarkupContent, MarkupKind};

/// The display names of the three template parameter kinds. A parameter is
/// described to the editor both as a declaration (in the body of the template
/// that declares it) and as a bound argument symbol (in an expansion), so both
/// paths name it the same way.
pub(super) const CONSTANT_TEMPLATE_PARAM: &str = "Constant Template Parameter";
pub(super) const TYPE_TEMPLATE_PARAM: &str = "Type Template Parameter";
pub(super) const INSTANCE_TEMPLATE_PARAM: &str = "Instance Template Parameter";

pub(super) fn symbol_kind_name(symbol: &Symbol) -> &'static str {
    match symbol {
        Symbol::AbsType(_) => "Abstract Type",
        Symbol::AliasType(_) => "Type Alias",
        Symbol::ArrayType(_) => "Array",
        Symbol::Component(_) => "Component",
        Symbol::ComponentInstance(_) => "Component Instance",
        Symbol::Constant(_) => "Constant",
        Symbol::EnumType(_) => "Enum",
        Symbol::EnumConstant(_) => "Enum Constant",
        Symbol::Interface(_) => "Interface",
        Symbol::Module(_) => "Module",
        Symbol::Port(_) => "Port",
        Symbol::StateMachine(_) => "State Machine",
        Symbol::StructType(_) => "Struct",
        Symbol::System(_) => "System",
        Symbol::Template(_) => "Module Template",
        Symbol::Topology(_) => "Topology",
        Symbol::TemplateConstantArg { .. } => CONSTANT_TEMPLATE_PARAM,
        Symbol::TemplateTypeArg { .. } => TYPE_TEMPLATE_PARAM,
        Symbol::TemplateInterfaceArg { .. } => INSTANCE_TEMPLATE_PARAM,
    }
}

/// Whether a template parameter's name is visible in name group `ng` inside the
/// body of the template that declares it.
pub(super) fn template_param_in_name_group(param: &TemplateParam, ng: NameGroup) -> bool {
    matches!(
        (param, ng),
        (TemplateParam::Constant(_), NameGroup::Value)
            | (TemplateParam::Type(_), NameGroup::Type)
            | (
                TemplateParam::Interface(_),
                NameGroup::PortInterfaceInstance
            )
    )
}

pub fn hover_for_symbol(state: &GlobalState, hover_node: Node, symbol: &Symbol) -> Hover {
    let node_data = state.context.node_get(&symbol.node());
    let symbol_kind = symbol_kind_name(symbol);

    // Convert the name into a fully qualified name by following the parent symbols
    let mut qualified_name = vec![symbol];
    let mut current = symbol;
    loop {
        match state.analysis.parent_symbol_map.get(current) {
            None => break,
            Some(parent) => {
                qualified_name.push(parent);
                current = parent;
            }
        }
    }

    qualified_name.reverse();
    let qualified_idents: Vec<&str> = qualified_name
        .into_iter()
        .map(|n| n.name().data.as_str())
        .collect();
    let qual_ident = qualified_idents.join(".");

    let symbol_kind_line = state.analysis.value_map.get(&symbol.node()).map_or_else(
        || format!("({symbol_kind}) {qual_ident}"),
        |v| format!("({symbol_kind}) {qual_ident} = {v}"),
    );

    let markdown_lines: Vec<String> = node_data
        .pre_annotation
        .clone()
        .into_iter()
        .chain(vec!["".to_string(), symbol_kind_line, "".to_string()])
        .chain(node_data.post_annotation.clone())
        .collect();

    Hover {
        contents: HoverContents::Markup(MarkupContent {
            kind: MarkupKind::Markdown,
            value: markdown_lines.join("\n").trim().to_string(),
        }),
        range: node_to_range(state, hover_node.id()),
    }
}

pub fn hover_for_node(state: &GlobalState, hover_node: &Name, def_node: Node) -> Option<Hover> {
    let symbol_kind = match def_node {
        Node::DefAbsType(_) => "Abstract Type",
        Node::DefAliasType(_) => "Type Alias",
        Node::DefArray(_) => "Array",
        Node::DefComponent(_) => "Component",
        Node::DefComponentInstance(_) => "Component Instance",
        Node::DefConstant(_) => "Constant",
        Node::DefEnum(_) => "Enum",
        Node::DefEnumConstant(_) => "Enum Constant",
        Node::DefInterface(_) => "Interface",
        Node::DefModule(_) => "Module",
        Node::DefModuleTemplate(_) => "Module Template",
        Node::DefPort(_) => "Port",
        Node::DefStateMachine(_) => "State Machine",
        Node::DefStruct(_) => "Struct",
        Node::DefSystem(_) => "System",
        Node::DefTopology(_) => "Topology",
        Node::DefChoice(_) => "Choice",
        Node::DefGuard(_) => "Guard",
        Node::DefSignal(_) => "Signal",
        Node::DefState(_) => "State",
        Node::SpecCommand(_) => "Command",
        Node::SpecDirectConnectionGraph(_) => "Direct Connection Graph",
        Node::SpecPatternConnectionGraph(_) => "Pattern Connection Graph",
        Node::SpecContainer(_) => "Container",
        Node::SpecEvent(_) => "Event",
        Node::SpecGeneralPortInstance(_) => "Port Instance",
        Node::SpecParam(_) => "Parameter",
        Node::SpecRecord(_) => "Record",
        Node::SpecSpecialPortInstance(_) => "Special Port Instance",
        Node::SpecStateMachineInstance(_) => "State Machine Instance",
        Node::SpecTlmChannel(_) => "Telemetry Channel",
        Node::SpecTlmPacket(_) => "Telemetry Packet",
        Node::SpecTlmPacketSet(_) => "Telemetry Packet Set",
        Node::SpecTopPort(_) => "Topology Port",
        Node::FormalParam(_) => "Formal Parameter",
        // A template parameter binds a name only where the template is expanded,
        // so it is not in the symbol map: the qualified name below falls back to
        // the unqualified one.
        Node::TemplateParamConstant(_) => CONSTANT_TEMPLATE_PARAM,
        Node::TemplateParamType(_) => TYPE_TEMPLATE_PARAM,
        Node::TemplateParamInterface(_) => INSTANCE_TEMPLATE_PARAM,
        _ => return None,
    };

    let node_data = state.context.node_get(&def_node.id());

    // Convert the name into a fully qualified name by following the parent symbols
    let qual_ident = {
        if let Some(symbol) = state.analysis.symbol_map.get(&def_node.id()) {
            let mut qualified_name = vec![symbol];
            let mut current = symbol;
            loop {
                match state.analysis.parent_symbol_map.get(current) {
                    None => break,
                    Some(parent) => {
                        qualified_name.push(parent);
                        current = parent;
                    }
                }
            }

            qualified_name.reverse();
            let qualified_idents: Vec<&str> = qualified_name
                .into_iter()
                .map(|n| n.name().data.as_str())
                .collect();

            qualified_idents.join(".")
        } else {
            hover_node.data.clone()
        }
    };

    let symbol_kind_line = format!("({symbol_kind}) {qual_ident}");

    let markdown_lines: Vec<String> = node_data
        .pre_annotation
        .clone()
        .into_iter()
        .chain(vec!["".to_string(), symbol_kind_line, "".to_string()])
        .chain(node_data.post_annotation.clone())
        .collect();

    Some(Hover {
        contents: HoverContents::Markup(MarkupContent {
            kind: MarkupKind::Markdown,
            value: markdown_lines.join("\n").trim().to_string(),
        }),
        range: node_to_range(state, hover_node.id()),
    })
}

pub(super) fn formal_param_to_string(state: &GlobalState, param: &FormalParam) -> String {
    let kind_s = match param.kind {
        FormalParamKind::Ref => "ref ",
        FormalParamKind::Value => "",
    };

    format!(
        "{kind_s}{}: {}",
        param.name.data,
        state
            .analysis
            .type_map
            .get(&param.type_name.node_id)
            .map_or_else(|| "???".to_string(), |ty| ty.to_string())
    )
}

/// Format the signature of the port definition backing a port instance, as a
/// function-call-style string: `(param: Type, ...): ReturnType`.
///
/// Returns `None` for serial ports and instances with no underlying port
/// definition (e.g. internal ports), which have no parameter signature.
pub(super) fn port_signature(state: &GlobalState, pi: &PortInstance) -> Option<String> {
    let def = match pi.get_type()? {
        PortInstanceType::DefPort(symbol) => symbol,
        PortInstanceType::Serial => return None,
    };

    let args: Vec<String> = def
        .params
        .iter()
        .map(|prm| formal_param_to_string(state, prm))
        .collect();

    let return_ty = def.return_type.as_ref().and_then(|tn| {
        state
            .analysis
            .type_map
            .get(&tn.node_id)
            .map(|ty| format!(": {ty}"))
    });

    Some(format!(
        "({}){}",
        args.join(", "),
        return_ty.unwrap_or_default()
    ))
}

/// Build hover information for a resolved port instance, mirroring the
/// signature + annotation format used by the port completion items.
pub fn hover_for_port_instance(state: &GlobalState, hover_node: Node, pi: &PortInstance) -> Hover {
    let direction = Direction::show(&pi.get_direction());
    let port_ty = PortInstanceType::show(&state.analysis, &pi.get_type());
    let signature = port_signature(state, pi).unwrap_or_default();

    let node_data = state.context.node_get(&pi.get_node_id());
    let kind_line = format!(
        "({direction} port) {}: {port_ty}{signature}",
        pi.get_unqualified_name()
    );

    let markdown_lines: Vec<String> = node_data
        .pre_annotation
        .clone()
        .into_iter()
        .chain(vec!["".to_string(), kind_line, "".to_string()])
        .chain(node_data.post_annotation.clone())
        .collect();

    Hover {
        contents: HoverContents::Markup(MarkupContent {
            kind: MarkupKind::Markdown,
            value: markdown_lines.join("\n").trim().to_string(),
        }),
        range: node_to_range(state, hover_node.id()),
    }
}

/// Build hover information for a resolved state machine symbol, mirroring the
/// `(kind) qualified.name` format used by [`hover_for_symbol`].
pub fn hover_for_sm_symbol(
    state: &GlobalState,
    hover_node: Node,
    state_machine: &StateMachine,
    symbol: &StateMachineSymbol,
) -> Hover {
    let kind = match symbol {
        StateMachineSymbol::Action(_) => "Action",
        StateMachineSymbol::Guard(_) => "Guard",
        StateMachineSymbol::Signal(_) => "Signal",
        StateMachineSymbol::State(_) => "State",
        StateMachineSymbol::Choice(_) => "Choice",
    };

    let node_data = state.context.node_get(&symbol.node());
    let sm_name = state_machine.node.name.data.as_str();
    let qualified_name = format!("{sm_name}.{}", state_machine.sma.get_qualified_name(symbol));
    let kind_line = format!("({kind}) {qualified_name}");

    let markdown_lines: Vec<String> = node_data
        .pre_annotation
        .clone()
        .into_iter()
        .chain(vec!["".to_string(), kind_line, "".to_string()])
        .chain(node_data.post_annotation.clone())
        .collect();

    Hover {
        contents: HoverContents::Markup(MarkupContent {
            kind: MarkupKind::Markdown,
            value: markdown_lines.join("\n").trim().to_string(),
        }),
        range: node_to_range(state, hover_node.id()),
    }
}
