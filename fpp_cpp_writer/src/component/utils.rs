//! The data and helpers shared by the writers of a component
//! (`ComponentCppWriterUtils.scala`).

use super::message_type::MessageType;
use crate::annotation_cpp_writer;
use crate::component::internal_error::internal_error;
use crate::compute_cpp_files::symbol_of;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::cpp_writer_state::CppWriterState;
use crate::formal_params_cpp_writer;
use crate::format_cpp_writer;
use crate::type_cpp_writer;
use crate::utils::lines_class_member;
use fpp_analysis::semantics::FormatPart;
use fpp_analysis::semantics::state_machine::{Kind as StateMachineKind, StateMachine};
use fpp_analysis::semantics::{
    Command, Component, Container, Direction, Event, GeneralKind, NonParamKind, Param as FppParam,
    ParamKind, PortInstance, PortInstanceType, Record, StateMachineInstance, Symbol, TlmChannel,
    Type,
};
use fpp_ast::{
    AstNode, ComponentKind, DefComponent, DefPort, EventSeverity, FormalParam, InputPortKind,
    QueueFull, SpecialPortInstanceKind, TlmChannelUpdate,
};
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};
use num_bigint::BigInt;
use std::collections::HashMap;
use std::sync::Arc;

/// `lines` of a formatted string.
macro_rules! flines {
    ($($arg:tt)*) => {
        fpp_codegen::lines(&format!($($arg)*))
    };
}
pub(crate) use flines;

mod accessors;
mod helpers;
mod messages;

pub use super::members::*;
pub use super::names::*;
pub use helpers::*;
pub use messages::*;

/// The name, the C++ type name and the type of a parameter.
pub type ParamTypeMapInfo = (String, String, Arc<Type>);

/// The name of the parameter of a serial port.
pub const SERIAL_PORT_PARAM_NAME: &str = "buffer";

/// The type of the parameter of a serial port.
pub const SERIAL_PORT_PARAM_TYPE: &str = "Fw::LinearBufferBase";

/// The name of the message type of external state machine signals.
pub const EXTERNAL_STATE_MACHINE_CPP_CONSTANT_NAME: &str = "EXTERNAL_STATE_MACHINE_SIGNAL";

/// The name of the message type of internal state machine signals.
pub const INTERNAL_STATE_MACHINE_MSG_TYPE: &str = "INTERNAL_STATE_MACHINE_SIGNAL";

/// A component and everything the component writers derive from it.
pub struct ComponentCppWriterUtils<'s, 'a> {
    /// The state of the C++ writer.
    pub s: &'s CppWriterState<'a>,
    /// The definition of the component.
    pub component_data: &'s DefComponent,
    /// The symbol of the component.
    pub component_symbol: Symbol,
    /// The component.
    pub component: &'s Component,
    /// The C++ name of the component.
    pub component_name: String,
    /// The namespaces enclosing the component.
    pub component_namespace_ident_list: Vec<String>,
    /// The name of the base class.
    pub component_class_name: String,
    /// Special input ports, sorted by name.
    pub special_input_ports: Vec<PortInstance>,
    /// Data product input ports.
    pub data_product_input_ports: Vec<PortInstance>,
    /// Special output ports, sorted by name.
    pub special_output_ports: Vec<PortInstance>,
    /// Data product output ports.
    pub data_product_output_ports: Vec<PortInstance>,
    /// Typed input ports.
    pub typed_input_ports: Vec<PortInstance>,
    /// Serial input ports.
    pub serial_input_ports: Vec<PortInstance>,
    /// Async data product input ports.
    pub data_product_async_input_ports: Vec<PortInstance>,
    /// Typed async input ports.
    pub typed_async_input_ports: Vec<PortInstance>,
    /// Serial async input ports.
    pub serial_async_input_ports: Vec<PortInstance>,
    /// Typed ports with an overflow hook.
    pub typed_hook_ports: Vec<PortInstance>,
    /// Serial ports with an overflow hook.
    pub serial_hook_ports: Vec<PortInstance>,
    /// Data product ports with an overflow hook.
    pub data_product_hook_ports: Vec<PortInstance>,
    /// Typed output ports.
    pub typed_output_ports: Vec<PortInstance>,
    /// Serial output ports.
    pub serial_output_ports: Vec<PortInstance>,
    /// State machine instances, sorted by name.
    pub state_machine_instances: Vec<StateMachineInstance>,
    /// Internal ports, sorted by name.
    pub internal_ports: Vec<PortInstance>,
    /// Internal ports with an overflow hook.
    pub internal_hook_ports: Vec<PortInstance>,
    /// Commands, sorted by opcode.
    pub sorted_cmds: Vec<(BigInt, Command)>,
    /// Non-parameter commands.
    pub non_param_cmds: Vec<(BigInt, Command)>,
    /// Async commands.
    pub async_cmds: Vec<(BigInt, Command)>,
    /// Async commands with an overflow hook.
    pub hook_cmds: Vec<(BigInt, Command)>,
    /// Guarded commands.
    pub guarded_cmds: Vec<(BigInt, Command)>,
    /// The function parameters of the non-parameter commands, by opcode.
    pub cmd_param_map: HashMap<BigInt, Vec<Param>>,
    /// Events, sorted by identifier.
    pub sorted_events: Vec<(BigInt, Event)>,
    /// Channels, sorted by identifier.
    pub sorted_channels: Vec<(BigInt, TlmChannel)>,
    /// Parameters, sorted by identifier.
    pub sorted_params: Vec<(BigInt, FppParam)>,
    /// Containers, sorted by identifier.
    pub containers_by_id: Vec<(BigInt, Container)>,
    /// Containers, sorted by name.
    pub containers_by_name: Vec<(BigInt, Container)>,
    /// Records, sorted by identifier.
    pub records_by_id: Vec<(BigInt, Record)>,
    /// Records, sorted by name.
    pub records_by_name: Vec<(BigInt, Record)>,
    /// The state machines with an instance, sorted by C++ name.
    pub sm_symbols: Vec<Symbol>,
    /// Whether a general input port is guarded.
    pub has_guarded_input_ports: bool,
    /// The parameters of the `init` function.
    pub init_params: Vec<Param>,
    /// The parameter names and types of the typed and internal ports, by
    /// port name.
    pub port_param_type_map: HashMap<String, Vec<ParamTypeMapInfo>>,
    /// The parameter names and types of the non-parameter commands.
    pub cmd_param_type_map: HashMap<BigInt, Vec<ParamTypeMapInfo>>,
    /// The parameter names and types of the events.
    pub event_param_type_map: HashMap<BigInt, Vec<ParamTypeMapInfo>>,
    pub(super) port_param_map: HashMap<String, Vec<Param>>,
}

impl<'s, 'a> ComponentCppWriterUtils<'s, 'a> {
    /// Collect the data of a component.
    pub fn new(s: &'s CppWriterState<'a>, def: &'s DefComponent) -> Self {
        let component_symbol = symbol_of(s, def);
        let component = &s.a.component_map[&component_symbol];
        let component_name = s.get_name(&component_symbol);

        let mut all_ports: Vec<PortInstance> = component.port_map().values().cloned().collect();
        all_ports.sort_by(|a, b| a.get_unqualified_name().cmp(b.get_unqualified_name()));
        let general_ports: Vec<PortInstance> =
            filter(&all_ports, |p| matches!(p, PortInstance::General(_)));
        let general_input_ports = filter_by_direction(&general_ports, Direction::Input);
        let output_ports = filter_by_direction(&general_ports, Direction::Output);
        let mut special_ports: Vec<PortInstance> = component
            .special_port_map()
            .values()
            .cloned()
            .map(PortInstance::Special)
            .collect();
        special_ports.sort_by(|a, b| a.get_unqualified_name().cmp(b.get_unqualified_name()));
        let special_input_ports = filter_by_direction(&special_ports, Direction::Input);
        let data_product_input_ports = filter(&special_input_ports, |p| {
            p.get_special_kind() == Some(SpecialPortInstanceKind::ProductRecv)
        });
        let special_output_ports = filter_by_direction(&special_ports, Direction::Output);
        let data_product_output_ports = filter(&special_output_ports, |p| {
            matches!(
                p.get_special_kind(),
                Some(
                    SpecialPortInstanceKind::ProductGet
                        | SpecialPortInstanceKind::ProductRequest
                        | SpecialPortInstanceKind::ProductSend
                )
            )
        });
        let typed_input_ports = filter(&general_input_ports, is_typed);
        let serial_input_ports = filter(&general_input_ports, |p| !is_typed(p));
        let data_product_async_input_ports = filter(&data_product_input_ports, |p| match p {
            PortInstance::Special(p) => matches!(p.node.input_kind, Some(InputPortKind::Async)),
            _ => false,
        });
        let typed_async_input_ports = filter(&typed_input_ports, is_async_general);
        let serial_async_input_ports = filter(&serial_input_ports, is_async_general);
        let typed_hook_ports = filter(&typed_async_input_ports, has_general_hook);
        let serial_hook_ports = filter(&serial_input_ports, has_general_hook);
        let data_product_hook_ports = filter(&data_product_async_input_ports, |p| match p {
            PortInstance::Special(p) => matches!(p.queue_full, Some(QueueFull::Hook)),
            _ => false,
        });
        let typed_output_ports = filter(&output_ports, is_typed);
        let serial_output_ports = filter(&output_ports, |p| !is_typed(p));
        let internal_ports = filter(&all_ports, |p| matches!(p, PortInstance::Internal(_)));
        let internal_hook_ports = filter(&internal_ports, |p| match p {
            PortInstance::Internal(p) => matches!(p.queue_full, QueueFull::Hook),
            _ => false,
        });

        let mut state_machine_instances: Vec<StateMachineInstance> = component
            .state_machine_instance_map
            .values()
            .cloned()
            .collect();
        state_machine_instances.sort_by(|a, b| a.get_name().cmp(b.get_name()));
        let mut sm_symbols: Vec<Symbol> = Vec::new();
        for smi in &state_machine_instances {
            let symbol = Symbol::StateMachine(smi.state_machine.clone());
            if !sm_symbols.contains(&symbol) {
                sm_symbols.push(symbol);
            }
        }
        sm_symbols.sort_by_key(|symbol| s.write_symbol(symbol));

        let sorted_cmds = sorted_by_id(&component.command_map);
        let non_param_kind = |cmd: &Command| match cmd {
            Command::NonParam { kind, .. } => Some(kind.clone()),
            Command::Param { .. } => None,
        };
        let filter_cmds = |pred: &dyn Fn(&NonParamKind) -> bool| -> Vec<(BigInt, Command)> {
            sorted_cmds
                .iter()
                .filter(|(_, cmd)| non_param_kind(cmd).is_some_and(|kind| pred(&kind)))
                .cloned()
                .collect()
        };
        let non_param_cmds = filter_cmds(&|_| true);
        let async_cmds = filter_cmds(&|kind| matches!(kind, NonParamKind::Async { .. }));
        let hook_cmds = filter_cmds(&|kind| {
            matches!(
                kind,
                NonParamKind::Async {
                    queue_full: QueueFull::Hook,
                    ..
                }
            )
        });
        let guarded_cmds = filter_cmds(&|kind| matches!(kind, NonParamKind::Guarded));
        let cmd_param_map = non_param_cmds
            .iter()
            .map(|(opcode, cmd)| {
                let params =
                    formal_params_cpp_writer::write(s, cmd_formal_params(cmd), "Fw::CmdStringArg");
                (opcode.clone(), params)
            })
            .collect();
        let cmd_param_type_map = non_param_cmds
            .iter()
            .map(|(opcode, cmd)| {
                let params = cmd_formal_params(cmd)
                    .iter()
                    .map(|param| param_type_info(s, param, "Fw::CmdStringArg"))
                    .collect();
                (opcode.clone(), params)
            })
            .collect();

        let sorted_events = sorted_by_id(&component.event_map);
        let event_param_type_map = sorted_events
            .iter()
            .map(|(id, event)| (id.clone(), event_param_types(s, event, "Fw::StringBase")))
            .collect();

        let mut port_param_type_map = HashMap::new();
        let mut port_param_map = HashMap::new();
        let ports_with_params = special_input_ports
            .iter()
            .chain(&typed_input_ports)
            .chain(&special_output_ports)
            .chain(&typed_output_ports)
            .chain(&internal_ports);
        for p in ports_with_params {
            let (params, string_type_name) = match p {
                PortInstance::Internal(p) => (p.node.params.clone(), "Fw::InternalInterfaceString"),
                _ => match p.get_type() {
                    Some(PortInstanceType::DefPort(def)) => (def.params.clone(), "Fw::StringBase"),
                    _ => continue,
                },
            };
            let name = p.get_unqualified_name().to_string();
            let tuples = params
                .iter()
                .map(|param| param_type_info(s, param, string_type_name))
                .collect();
            port_param_type_map.insert(name.clone(), tuples);
            port_param_map.insert(
                name,
                formal_params_cpp_writer::write(s, &params, string_type_name),
            );
        }

        let has_serial_async_input_ports = !serial_async_input_ports.is_empty();
        let mut init_params = Vec::new();
        if !matches!(def.kind, ComponentKind::Passive) {
            init_params.push(
                Param::new(CppType::new("FwSizeType"), "queueDepth")
                    .with_comment("The queue depth"),
            );
        }
        if has_serial_async_input_ports {
            init_params.push(
                Param::new(CppType::new("FwSizeType"), "msgSize").with_comment("The message size"),
            );
        }
        init_params.push(Param {
            t: CppType::new("FwEnumStoreType"),
            name: "instance".to_string(),
            comment: Some("The instance number".to_string()),
            default: Some("0".to_string()),
        });

        let has_guarded_input_ports = general_input_ports.iter().any(|p| {
            matches!(
                p,
                PortInstance::General(p) if matches!(p.kind, GeneralKind::GuardedInput)
            )
        });

        let by_name = |a: &str, b: &str| a.cmp(b);
        let containers_by_id = sorted_by_id(&component.container_map);
        let mut containers_by_name = containers_by_id.clone();
        containers_by_name.sort_by(|a, b| by_name(a.1.get_name(), b.1.get_name()));
        let records_by_id = sorted_by_id(&component.record_map);
        let mut records_by_name = records_by_id.clone();
        records_by_name.sort_by(|a, b| by_name(a.1.get_name(), b.1.get_name()));

        ComponentCppWriterUtils {
            s,
            component_data: def,
            component,
            component_namespace_ident_list: s.get_namespace_ident_list(&component_symbol),
            component_symbol,
            component_class_name: format!("{component_name}ComponentBase"),
            component_name,
            special_input_ports,
            data_product_input_ports,
            special_output_ports,
            data_product_output_ports,
            typed_input_ports,
            serial_input_ports,
            data_product_async_input_ports,
            typed_async_input_ports,
            serial_async_input_ports,
            typed_hook_ports,
            serial_hook_ports,
            data_product_hook_ports,
            typed_output_ports,
            serial_output_ports,
            state_machine_instances,
            internal_ports,
            internal_hook_ports,
            sorted_cmds,
            non_param_cmds,
            async_cmds,
            hook_cmds,
            guarded_cmds,
            cmd_param_map,
            sorted_events,
            sorted_channels: sorted_by_id(&component.tlm_channel_map),
            sorted_params: sorted_by_id(&component.param_map),
            containers_by_id,
            containers_by_name,
            records_by_id,
            records_by_name,
            sm_symbols,
            has_guarded_input_ports,
            init_params,
            port_param_type_map,
            cmd_param_type_map,
            event_param_type_map,
            port_param_map,
        }
    }
}

fn filter(ports: &[PortInstance], pred: impl Fn(&PortInstance) -> bool) -> Vec<PortInstance> {
    ports.iter().filter(|p| pred(p)).cloned().collect()
}

fn filter_by_direction(ports: &[PortInstance], direction: Direction) -> Vec<PortInstance> {
    filter(ports, |p| p.get_direction() == Some(direction))
}

fn is_typed(p: &PortInstance) -> bool {
    matches!(p.get_type(), Some(PortInstanceType::DefPort(_)))
}

fn is_async_general(p: &PortInstance) -> bool {
    matches!(p, PortInstance::General(p) if matches!(p.kind, GeneralKind::AsyncInput { .. }))
}

fn has_general_hook(p: &PortInstance) -> bool {
    matches!(
        p,
        PortInstance::General(p) if matches!(
            p.kind,
            GeneralKind::AsyncInput { queue_full: QueueFull::Hook, .. }
        )
    )
}

/// The entries of an identifier map, sorted by identifier.
fn sorted_by_id<'m, T: Clone + 'm>(
    map: impl IntoIterator<Item = (&'m BigInt, &'m T)>,
) -> Vec<(BigInt, T)> {
    let mut entries: Vec<(BigInt, T)> = map
        .into_iter()
        .map(|(id, value)| (id.clone(), value.clone()))
        .collect();
    entries.sort_by(|(a, _), (b, _)| a.cmp(b));
    entries
}

fn param_type_info(s: &CppWriterState, param: &FormalParam, string_rep: &str) -> ParamTypeMapInfo {
    let t = s.a.type_map[&param.type_name.id()].clone();
    let type_name = type_cpp_writer::get_name_with_string_type(s, &t, string_rep);
    (param.name.data.clone(), type_name, t)
}

fn event_param_types(s: &CppWriterState, event: &Event, string_rep: &str) -> Vec<ParamTypeMapInfo> {
    event
        .node
        .params
        .iter()
        .map(|param| param_type_info(s, param, string_rep))
        .collect()
}
