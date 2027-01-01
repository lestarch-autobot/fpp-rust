//! The text of a hover, for symbols, nodes, port instances and the members
//! of state machines

use crate::global_state::GlobalState;
use fpp_analysis::semantics::state_machine::{StateMachine, StateMachineSymbol};
use fpp_analysis::semantics::{
    AnonArrayValue, AnonStructValue, Direction, NameGroup, PortInstance, PortInstanceType, Symbol,
    SymbolInterface, Value,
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
        Symbol::VectorType(_) => "Vector",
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

/// The one place where a hover is made: its range is the identifier asked
/// about, whatever is shown for it
fn hover(at: Option<lsp_types::Range>, line: String, annotated: &fpp_core::NodeData) -> Hover {
    let lines = (annotated.pre_annotation.iter().map(String::as_str))
        .chain(["", &line, ""])
        .chain(annotated.post_annotation.iter().map(String::as_str))
        .collect::<Vec<_>>();
    Hover {
        contents: HoverContents::Markup(MarkupContent {
            kind: MarkupKind::Markdown,
            value: lines.join("\n").trim().to_string(),
        }),
        range: at,
    }
}

pub fn hover_for_symbol(
    state: &GlobalState,
    at: Option<lsp_types::Range>,
    symbol: &Symbol,
) -> Hover {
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

    let value = state.analysis.value_map.get(&symbol.node());
    let symbol_kind_line = match value {
        Some(v) => format!("({symbol_kind}) {qual_ident} = {}", value_text(v)),
        None => format!("({symbol_kind}) {qual_ident}"),
    };

    hover(at, symbol_kind_line, node_data)
}

pub fn hover_for_node(
    state: &GlobalState,
    at: Option<lsp_types::Range>,
    hover_node: &Name,
    def_node: Node,
) -> Option<Hover> {
    // A port of a component that the analysis left out is described as
    // one that it has: what is written says which way it goes
    let direction = match def_node {
        Node::SpecGeneralPortInstance(port) => Some(match port.kind {
            fpp_ast::GeneralPortInstanceKind::Output => Some(Direction::Output),
            fpp_ast::GeneralPortInstanceKind::Input(_) => Some(Direction::Input),
        }),
        Node::SpecSpecialPortInstance(port) => Some(Some(match port.kind {
            fpp_ast::SpecialPortInstanceKind::CommandRecv
            | fpp_ast::SpecialPortInstanceKind::ProductRecv => Direction::Input,
            _ => Direction::Output,
        })),
        Node::SpecInternalPort(_) => Some(None),
        _ => None,
    };
    if let Some(direction) = direction {
        let kind_line = format!("({} port) {}", Direction::show(&direction), hover_node.data);
        let node_data = state.context.node_get(&def_node.id());
        return Some(hover(at, kind_line, node_data));
    }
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
        Node::DefVector(_) => "Vector",
        Node::DefChoice(_) => "Choice",
        Node::DefAction(_) => "Action",
        Node::DefGuard(_) => "Guard",
        Node::DefSignal(_) => "Signal",
        Node::DefState(_) => "State",
        Node::SpecCommand(_) => "Command",
        Node::SpecDirectConnectionGraph(_) => "Direct Connection Graph",
        Node::SpecPatternConnectionGraph(_) => "Pattern Connection Graph",
        Node::SpecContainer(_) => "Container",
        Node::SpecEvent(_) => "Event",
        Node::SpecGeneralPortInstance(_) => "Port Instance",
        Node::SpecInternalPort(_) => "Internal Port",
        Node::SpecParam(_) => "Parameter",
        Node::SpecRecord(_) => "Record",
        Node::SpecSpecialPortInstance(_) => "Special Port Instance",
        Node::SpecStateMachineInstance(_) => "State Machine Instance",
        Node::SpecTlmChannel(_) => "Telemetry Channel",
        Node::SpecTlmPacket(_) => "Telemetry Packet",
        Node::SpecTlmPacketSet(_) => "Telemetry Packet Set",
        Node::SpecTopPort(_) => "Topology Port",
        Node::FormalParam(_) => "Formal Parameter",
        Node::StructTypeMember(_) => "Struct Member",
        Node::StructExprMember(_) => "Struct Value Member",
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

    Some(hover(at, symbol_kind_line, node_data))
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
pub fn hover_for_port_instance(
    state: &GlobalState,
    at: Option<lsp_types::Range>,
    pi: &PortInstance,
) -> Hover {
    let direction = Direction::show(&pi.get_direction());
    let port_ty = PortInstanceType::show(&state.analysis, &pi.get_type());
    let signature = port_signature(state, pi).unwrap_or_default();

    let node_data = state.context.node_get(&pi.get_node_id());
    let kind_line = format!(
        "({direction} port) {}: {port_ty}{signature}",
        pi.get_unqualified_name()
    );

    hover(at, kind_line, node_data)
}

/// Build hover information for a resolved state machine symbol, mirroring the
/// `(kind) qualified.name` format used by [`hover_for_symbol`].
pub fn hover_for_sm_symbol(
    state: &GlobalState,
    at: Option<lsp_types::Range>,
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

    hover(at, kind_line, node_data)
}

/// The size of a value that a hover shows: the bits of its integers, the
/// bytes of its strings and one for each of its parts, together. A constant
/// may hold an integer of 2^31 bits, and its decimal digits take minutes.
const VALUE_SHOWN: u64 = 1 << 16;

/// The text of `value` in a hover and in the detail of a completion item
pub(crate) fn value_text(value: &Value) -> String {
    if shown(value, &mut VALUE_SHOWN.clone()) {
        value.to_string()
    } else {
        "(value too large to show)".to_string()
    }
}

/// Whether `value` is within what is `left` of [`VALUE_SHOWN`]
fn shown(value: &Value, left: &mut u64) -> bool {
    let mut take = |size: u64| {
        *left = left.saturating_sub(size.saturating_add(1));
        *left > 0
    };
    match value {
        Value::PrimitiveInteger(v) => take(v.value.bits()),
        Value::Integer(v) => take(v.0.bits()),
        Value::EnumConstant(v) => take(v.value.1.bits()),
        Value::String(v) => take(v.0.len() as u64),
        Value::AbsType(_) | Value::Float(_) | Value::Boolean(_) => take(0),
        Value::AnonArray(v) => shown_array(v, left),
        Value::Array(v) => shown_array(&v.anon_array, left),
        Value::AnonVector(v) => shown_array(&v.elements, left),
        Value::Vector(v) => shown_array(&v.elements, left),
        Value::AnonStruct(v) => shown_struct(v, left),
        Value::Struct(v) => shown_struct(&v.anon_struct, left),
    }
}

fn shown_array(array: &AnonArrayValue, left: &mut u64) -> bool {
    match &array.scalar {
        Some(scalar) => shown(scalar, left),
        None => array
            .iter()
            .all(|element| fpp_core::stack::grow(|| shown(element, left))),
    }
}

fn shown_struct(members: &AnonStructValue, left: &mut u64) -> bool {
    (members.members.iter()).all(|(name, member)| {
        *left = left.saturating_sub(name.len() as u64);
        fpp_core::stack::grow(|| shown(member, left))
    })
}
