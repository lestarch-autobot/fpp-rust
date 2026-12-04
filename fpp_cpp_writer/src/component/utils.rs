//! The data and helpers shared by the writers of a component
//! (`ComponentCppWriterUtils.scala`).

use super::message_type::MessageType;
use crate::annotation_cpp_writer;
use crate::compute_cpp_files::symbol_of;
use crate::cpp_doc::{
    Class, ClassMember, Constructor, Destructor, Function, LinesOutput, Member, Param, SvQualifier,
    Type as CppType,
};
use crate::cpp_writer_state::CppWriterState;
use crate::formal_params_cpp_writer;
use crate::format_cpp_writer;
use crate::type_cpp_writer;
use crate::utils::{
    add_conditional_prefix, lines_class_member, wrap_class_members_in_if_directive,
};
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
use std::collections::HashMap;
use std::sync::Arc;

/// `lines` of a formatted string.
macro_rules! flines {
    ($($arg:tt)*) => {
        fpp_codegen::lines(&format!($($arg)*))
    };
}
pub(crate) use flines;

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
    pub sorted_cmds: Vec<(i128, Command)>,
    /// Non-parameter commands.
    pub non_param_cmds: Vec<(i128, Command)>,
    /// Async commands.
    pub async_cmds: Vec<(i128, Command)>,
    /// Async commands with an overflow hook.
    pub hook_cmds: Vec<(i128, Command)>,
    /// Guarded commands.
    pub guarded_cmds: Vec<(i128, Command)>,
    /// The function parameters of the non-parameter commands, by opcode.
    pub cmd_param_map: HashMap<i128, Vec<Param>>,
    /// Events, sorted by identifier.
    pub sorted_events: Vec<(i128, Event)>,
    /// Channels, sorted by identifier.
    pub sorted_channels: Vec<(i128, TlmChannel)>,
    /// Parameters, sorted by identifier.
    pub sorted_params: Vec<(i128, FppParam)>,
    /// Containers, sorted by identifier.
    pub containers_by_id: Vec<(i128, Container)>,
    /// Containers, sorted by name.
    pub containers_by_name: Vec<(i128, Container)>,
    /// Records, sorted by identifier.
    pub records_by_id: Vec<(i128, Record)>,
    /// Records, sorted by name.
    pub records_by_name: Vec<(i128, Record)>,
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
    pub cmd_param_type_map: HashMap<i128, Vec<ParamTypeMapInfo>>,
    /// The parameter names and types of the events.
    pub event_param_type_map: HashMap<i128, Vec<ParamTypeMapInfo>>,
    port_param_map: HashMap<String, Vec<Param>>,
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
        let filter_cmds = |pred: &dyn Fn(&NonParamKind) -> bool| -> Vec<(i128, Command)> {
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
                (*opcode, params)
            })
            .collect();
        let cmd_param_type_map = non_param_cmds
            .iter()
            .map(|(opcode, cmd)| {
                let params = cmd_formal_params(cmd)
                    .iter()
                    .map(|param| param_type_info(s, param, "Fw::CmdStringArg"))
                    .collect();
                (*opcode, params)
            })
            .collect();

        let sorted_events = sorted_by_id(&component.event_map);
        let event_param_type_map = sorted_events
            .iter()
            .map(|(id, event)| (*id, event_param_types(s, event, "Fw::StringBase")))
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

    /// The name of the implementation class.
    pub fn component_impl_class_name(&self) -> &str {
        &self.component_name
    }

    /// External state machine instances.
    pub fn external_state_machine_instances(&self) -> Vec<&StateMachineInstance> {
        self.state_machine_instances_of_kind(StateMachineKind::External)
    }

    /// Internal state machine instances.
    pub fn internal_state_machine_instances(&self) -> Vec<&StateMachineInstance> {
        self.state_machine_instances_of_kind(StateMachineKind::Internal)
    }

    fn state_machine_instances_of_kind(
        &self,
        kind: StateMachineKind,
    ) -> Vec<&StateMachineInstance> {
        self.state_machine_instances
            .iter()
            .filter(|smi| sm_kind(smi) == kind)
            .collect()
    }

    /// The external state machines with an instance.
    pub fn external_sm_symbols(&self) -> Vec<&Symbol> {
        self.sm_symbols_of_kind(StateMachineKind::External)
    }

    /// The internal state machines with an instance.
    pub fn internal_sm_symbols(&self) -> Vec<&Symbol> {
        self.sm_symbols_of_kind(StateMachineKind::Internal)
    }

    fn sm_symbols_of_kind(&self, kind: StateMachineKind) -> Vec<&Symbol> {
        self.sm_symbols
            .iter()
            .filter(|symbol| sm_symbol_kind(symbol) == kind)
            .collect()
    }

    /// Events with a throttle.
    pub fn throttled_events(&self) -> Vec<&(i128, Event)> {
        self.events_where(|event| event.throttle.is_some())
    }

    /// Events with a throttle that has no timeout.
    pub fn throttled_events_no_timeout(&self) -> Vec<&(i128, Event)> {
        self.events_where(|event| matches!(&event.throttle, Some(t) if t.every.is_none()))
    }

    /// Events with a throttle that has a timeout.
    pub fn throttled_events_with_timeout(&self) -> Vec<&(i128, Event)> {
        self.events_where(|event| matches!(&event.throttle, Some(t) if t.every.is_some()))
    }

    fn events_where(&self, pred: impl Fn(&Event) -> bool) -> Vec<&(i128, Event)> {
        self.sorted_events
            .iter()
            .filter(|(_, event)| pred(event))
            .collect()
    }

    /// Channels updated on change.
    pub fn update_on_change_channels(&self) -> Vec<&(i128, TlmChannel)> {
        self.sorted_channels
            .iter()
            .filter(|(_, channel)| matches!(channel.update, TlmChannelUpdate::OnChange))
            .collect()
    }

    /// The special port of a kind.
    pub fn special_port(&self, kind: SpecialPortInstanceKind) -> Option<PortInstance> {
        self.component
            .special_port_map()
            .get(&kind)
            .cloned()
            .map(PortInstance::Special)
    }

    /// The command receive port.
    pub fn cmd_recv_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::CommandRecv)
    }

    /// The command response port.
    pub fn cmd_resp_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::CommandResp)
    }

    /// The command registration port.
    pub fn cmd_reg_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::CommandReg)
    }

    /// The time get port.
    pub fn time_get_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::TimeGet)
    }

    /// The data product get port.
    pub fn product_get_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::ProductGet)
    }

    /// The data product request port.
    pub fn product_request_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::ProductRequest)
    }

    /// The data product send port.
    pub fn product_send_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::ProductSend)
    }

    /// The data product receive port.
    pub fn product_recv_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::ProductRecv)
    }

    /// The event port.
    pub fn event_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::Event)
    }

    /// The text event port.
    pub fn text_event_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::TextEvent)
    }

    /// The telemetry port.
    pub fn tlm_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::Telemetry)
    }

    /// The parameter get port.
    pub fn prm_get_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::ParamGet)
    }

    /// The parameter set port.
    pub fn prm_set_port(&self) -> Option<PortInstance> {
        self.special_port(SpecialPortInstanceKind::ParamSet)
    }

    /// The kind of the component.
    pub fn kind(&self) -> &ComponentKind {
        &self.component_data.kind
    }

    /// Whether the component is passive.
    pub fn is_passive(&self) -> bool {
        matches!(self.kind(), ComponentKind::Passive)
    }

    /// Whether the component is queued.
    pub fn is_queued(&self) -> bool {
        matches!(self.kind(), ComponentKind::Queued)
    }

    /// Whether a command is guarded.
    pub fn has_guarded_commands(&self) -> bool {
        !self.guarded_cmds.is_empty()
    }

    /// Whether the component has serial async input ports.
    pub fn has_serial_async_input_ports(&self) -> bool {
        !self.serial_async_input_ports.is_empty()
    }

    /// Whether the component has internal ports.
    pub fn has_internal_ports(&self) -> bool {
        !self.internal_ports.is_empty()
    }

    /// Whether the component has a time get port.
    pub fn has_time_get_port(&self) -> bool {
        self.time_get_port().is_some()
    }

    /// Whether the component has commands.
    pub fn has_commands(&self) -> bool {
        self.component.has_commands()
    }

    /// Whether the component has events.
    pub fn has_events(&self) -> bool {
        self.component.has_events()
    }

    /// Whether the component has telemetry channels.
    pub fn has_channels(&self) -> bool {
        self.component.has_telemetry()
    }

    /// Whether the component has telemetry.
    pub fn has_telemetry(&self) -> bool {
        self.component.has_telemetry()
    }

    /// Whether the component has parameters.
    pub fn has_parameters(&self) -> bool {
        self.component.has_parameters()
    }

    /// Whether the component has external parameters.
    pub fn has_external_parameters(&self) -> bool {
        self.component.has_external_parameters()
    }

    /// Whether the component has data products.
    pub fn has_data_products(&self) -> bool {
        self.component.has_data_products()
    }

    /// Whether the component has containers.
    pub fn has_containers(&self) -> bool {
        !self.containers_by_name.is_empty()
    }

    /// Whether an event has a throttle with a timeout.
    pub fn has_events_with_timeout(&self) -> bool {
        !self.throttled_events_with_timeout().is_empty()
    }

    /// Whether the component has external state machine instances.
    pub fn has_external_state_machine_instances(&self) -> bool {
        !self.external_state_machine_instances().is_empty()
    }

    /// Whether the component has internal state machine instances.
    pub fn has_internal_state_machine_instances(&self) -> bool {
        !self.internal_state_machine_instances().is_empty()
    }

    /// Whether the component has a data product get port.
    pub fn has_product_get_port(&self) -> bool {
        self.product_get_port().is_some()
    }

    /// Whether the component has a data product receive port.
    pub fn has_product_recv_port(&self) -> bool {
        self.product_recv_port().is_some()
    }

    /// Whether the component has a data product request port.
    pub fn has_product_request_port(&self) -> bool {
        self.product_request_port().is_some()
    }

    /// Whether the component has state machine instances.
    pub fn has_state_machine_instances(&self) -> bool {
        !self.state_machine_instances.is_empty()
    }

    /// The function parameters of a non-parameter command.
    pub fn get_non_param_cmd_formal_params(&self, cmd: &Command, string_rep: &str) -> Vec<Param> {
        formal_params_cpp_writer::write(self.s, cmd_formal_params(cmd), string_rep)
    }

    /// The parameter names and types of an event.
    pub fn get_event_param_types(&self, event: &Event, string_rep: &str) -> Vec<ParamTypeMapInfo> {
        event_param_types(self.s, event, string_rep)
    }

    /// The qualified name of the port class of a port instance.
    pub fn get_qualified_port_type_name(&self, p: &PortInstance, direction: Direction) -> String {
        let direction = capitalize(direction_string(direction));
        match p.get_type() {
            Some(PortInstanceType::DefPort(def)) => {
                let symbol = Symbol::Port(def);
                let qualifier: String = self
                    .s
                    .a
                    .get_enclosing_names(&symbol)
                    .iter()
                    .map(|name| format!("{name}::"))
                    .collect();
                format!("{qualifier}{direction}{}Port", symbol.unqualified_name())
            }
            Some(PortInstanceType::Serial) => format!("Fw::{direction}SerializePort"),
            None => String::new(),
        }
    }

    /// The members of each port, in a text logging guard for the text event
    /// port.
    pub fn get_port_members_with_guard(
        &self,
        ports: &[PortInstance],
        get_port_members: impl Fn(&PortInstance) -> Vec<ClassMember>,
        output: LinesOutput,
    ) -> Vec<ClassMember> {
        ports
            .iter()
            .flat_map(|p| {
                let members = get_port_members(p);
                if is_text_event_port(p) {
                    wrap_class_members_in_if_directive(
                        "#if FW_ENABLE_TEXT_LOGGING == 1",
                        members,
                        output,
                    )
                } else {
                    members
                }
            })
            .collect()
    }

    /// The parameter names and C++ type names of a port; the type is missing
    /// for the buffer of a serial port.
    pub fn get_port_params(&self, p: &PortInstance) -> Vec<(String, String, Option<Arc<Type>>)> {
        match p.get_type() {
            Some(PortInstanceType::Serial) => vec![(
                SERIAL_PORT_PARAM_NAME.to_string(),
                SERIAL_PORT_PARAM_TYPE.to_string(),
                None,
            )],
            _ => self.port_param_type_map[p.get_unqualified_name()]
                .iter()
                .map(|(n, tn, t)| (n.clone(), tn.clone(), Some(t.clone())))
                .collect(),
        }
    }

    /// The names of the parameters of a port.
    pub fn get_port_param_names(&self, p: &PortInstance) -> Vec<String> {
        self.get_port_params(p).into_iter().map(|p| p.0).collect()
    }

    /// The function parameters of a port.
    pub fn get_port_function_params(&self, p: &PortInstance) -> Vec<Param> {
        match p.get_type() {
            Some(PortInstanceType::Serial) => vec![
                Param::new(CppType::new("Fw::LinearBufferBase&"), "buffer")
                    .with_comment("The serialization buffer"),
            ],
            _ => self.port_param_map[p.get_unqualified_name()].clone(),
        }
    }

    /// Whether a port has parameters.
    pub fn has_port_params(&self, p: &PortInstance) -> bool {
        !self.get_port_function_params(p).is_empty()
    }

    /// The return type of a port, if it has one.
    pub fn get_port_return_type_semantic(&self, p: &PortInstance) -> Option<Arc<Type>> {
        let def = get_port_def(p)?;
        let return_type = def.return_type.as_ref()?;
        Some(self.s.a.type_map[&return_type.id()].clone())
    }

    /// The C++ return type of a port, if it has one.
    pub fn get_port_return_type_as_string_option(&self, p: &PortInstance) -> Option<String> {
        self.get_port_return_type_semantic(p)
            .map(|t| type_cpp_writer::get_name_with_string_type(self.s, &t, "Fw::String"))
    }

    /// The C++ return type of a port; `void` without one.
    pub fn get_port_return_type_as_string(&self, p: &PortInstance) -> String {
        self.get_port_return_type_as_string_option(p)
            .unwrap_or_else(|| "void".to_string())
    }

    /// The return type of the invoker of a port.
    pub fn get_invoker_return_type_as_string(&self, p: &PortInstance) -> String {
        match p.get_type() {
            Some(PortInstanceType::Serial) => "Fw::SerializeStatus".to_string(),
            _ => self.get_port_return_type_as_string(p),
        }
    }

    /// The return type of the invoker of a port.
    pub fn get_invoker_return_type(&self, p: &PortInstance) -> CppType {
        CppType::new(self.get_invoker_return_type_as_string(p))
    }

    /// The return type of the handler of a port.
    pub fn get_handler_return_type_as_string(&self, p: &PortInstance) -> String {
        match p.get_type() {
            Some(PortInstanceType::Serial) => "void".to_string(),
            _ => self.get_port_return_type_as_string(p),
        }
    }

    /// Whether the invoker of a port returns a value.
    pub fn invoker_returns_non_void(&self, p: &PortInstance) -> bool {
        self.get_invoker_return_type_as_string(p) != "void"
    }

    /// An invocation of a port, returned if the invoker returns a value.
    pub fn add_return_to_invocation(&self, p: &PortInstance, s: &str) -> String {
        add_conditional_prefix(self.invoker_returns_non_void(p), "return", s)
    }

    /// Whether the base class needs an invoker for a port instance.
    pub fn invoker_required(&self, p: &PortInstance) -> bool {
        use SpecialPortInstanceKind::*;
        match p.get_special_kind() {
            Some(CommandReg | CommandResp) => self.has_commands() || self.has_parameters(),
            Some(Event | TextEvent) => self.has_events(),
            Some(ParamGet | ParamSet) => self.has_parameters(),
            Some(ProductGet | ProductRequest | ProductSend) => self.has_data_products(),
            Some(Telemetry) => self.has_telemetry(),
            _ => true,
        }
    }

    /// The C++ type of a parameter of an internal port.
    pub fn write_internal_port_param_type(&self, param: &FormalParam) -> String {
        let t = &self.s.a.type_map[&param.type_name.id()];
        type_cpp_writer::get_name_with_string_type(self.s, t, "Fw::InternalInterfaceString")
    }

    /// The C++ type of a formal parameter.
    pub fn write_formal_param_type(&self, param: &FormalParam, string_rep: &str) -> String {
        let t = &self.s.a.type_map[&param.type_name.id()];
        type_cpp_writer::get_name_with_string_type(self.s, t, string_rep)
    }

    /// The C++ type of a channel.
    pub fn write_channel_type(&self, t: &Arc<Type>, string_rep: &str) -> String {
        type_cpp_writer::get_name_with_string_type(self.s, t, string_rep)
    }

    /// The C++ type of a parameter.
    pub fn write_param_type(&self, t: &Arc<Type>, string_rep: &str) -> String {
        type_cpp_writer::get_name_with_string_type(self.s, t, string_rep)
    }

    /// The format string of an event.
    pub fn write_event_format(&self, event: &Event) -> String {
        let mut params = event.node.params.iter();
        event
            .format
            .0
            .iter()
            .map(|part| match part {
                FormatPart::Literal(text) => format_cpp_writer::escape_percent(text),
                FormatPart::FormatReplacement(field) => {
                    let param = params.next().expect("one parameter per format field");
                    let t = &self.s.a.type_map[&param.type_name.id()];
                    format_cpp_writer::write_field(&field.kind, t)
                }
            })
            .collect()
    }

    /// The C++ type of the implementation of a state machine.
    pub fn write_state_machine_impl_type(&self, symbol: &Symbol) -> String {
        match sm_symbol_kind(symbol) {
            StateMachineKind::External => self.s.write_symbol(symbol),
            StateMachineKind::Internal => self.s.write_symbol_as_ident(symbol),
        }
    }

    /// The lines that handle a full queue after sending a message.
    pub fn write_queue_full_lines(
        &self,
        queue_full: &QueueFull,
        message_type: MessageType,
        hook_base_name: &str,
        hook_params: &[Param],
    ) -> Vec<Line> {
        match queue_full {
            QueueFull::Drop => lines(
                "if (qStatus == Os::Queue::Status::FULL) {
                |  this->incNumMsgDropped();
                |  return;
                |}
                |",
            ),
            QueueFull::Hook => {
                let hook_name = input_overflow_hook_name(hook_base_name, message_type);
                let hook_arguments = param_names(hook_params).join(", ");
                flines!(
                    "if (qStatus == Os::Queue::Status::FULL) {{
                    |  this->{hook_name}({hook_arguments});
                    |  return;
                    |}}
                    |"
                )
            }
            _ => vec![],
        }
    }

    /// The lines that send a message to the queue and check the result.
    pub fn write_send_message_logic(
        &self,
        buffer_name: &str,
        queue_full: &QueueFull,
        priority: Option<i128>,
        message_type: MessageType,
        hook_base_name: &str,
        hook_params: &[Param],
    ) -> Vec<Line> {
        intersperse_blank_lines(vec![
            write_queue_send_lines(buffer_name, queue_full, priority),
            self.write_queue_full_lines(queue_full, message_type, hook_base_name, hook_params),
            write_queue_assert(),
        ])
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
    map: impl IntoIterator<Item = (&'m i128, &'m T)>,
) -> Vec<(i128, T)> {
    let mut entries: Vec<(i128, T)> = map
        .into_iter()
        .map(|(id, value)| (*id, value.clone()))
        .collect();
    entries.sort_by_key(|(id, _)| *id);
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

/// The formal parameters of a non-parameter command.
pub fn cmd_formal_params(cmd: &Command) -> &[FormalParam] {
    match cmd {
        Command::NonParam { node, .. } => &node.params,
        Command::Param { .. } => &[],
    }
}

/// The kind of a non-parameter command.
pub fn non_param_cmd_kind(cmd: &Command) -> &NonParamKind {
    match cmd {
        Command::NonParam { kind, .. } => kind,
        Command::Param { .. } => panic!("internal error: parameter command has no kind"),
    }
}

/// The names of function parameters.
pub fn param_names(params: &[Param]) -> Vec<String> {
    params.iter().map(|p| p.name.clone()).collect()
}

/// The port number parameter.
pub fn port_num_param() -> Param {
    Param::new(CppType::new("FwIndexType"), "portNum").with_comment("The port number")
}

/// The opcode parameter.
pub fn opcode_param() -> Param {
    Param::new(CppType::new("FwOpcodeType"), "opCode").with_comment("The opcode")
}

/// The command sequence number parameter.
pub fn cmd_seq_param() -> Param {
    Param::new(CppType::new("U32"), "cmdSeq").with_comment("The command sequence number")
}

/// The kind of the state machine of an instance.
pub fn sm_kind(smi: &StateMachineInstance) -> StateMachineKind {
    StateMachine::get_symbol_kind(&smi.state_machine)
}

/// The symbol of the state machine of an instance.
pub fn sm_symbol(smi: &StateMachineInstance) -> Symbol {
    Symbol::StateMachine(smi.state_machine.clone())
}

/// The kind of a state machine symbol.
pub fn sm_symbol_kind(symbol: &Symbol) -> StateMachineKind {
    match symbol {
        Symbol::StateMachine(def) => StateMachine::get_symbol_kind(def),
        _ => panic!("internal error: not a state machine symbol"),
    }
}

/// Whether a port instance is the text event port.
pub fn is_text_event_port(p: &PortInstance) -> bool {
    p.get_special_kind() == Some(SpecialPortInstanceKind::TextEvent)
}

/// The definition of the port of a typed port instance.
pub fn get_port_def(p: &PortInstance) -> Option<Arc<DefPort>> {
    match p.get_type() {
        Some(PortInstanceType::DefPort(def)) => Some(def),
        _ => None,
    }
}

/// `input` or `output`.
pub fn direction_string(direction: Direction) -> &'static str {
    match direction {
        Direction::Input => "input",
        Direction::Output => "output",
    }
}

/// The direction of a port instance, as `input` or `output`.
pub fn port_direction_string(p: &PortInstance) -> &'static str {
    direction_string(p.get_direction().expect("port instance has a direction"))
}

/// A string with its first character in upper case.
pub fn capitalize(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        Some(first) => first.to_uppercase().chain(chars).collect(),
        None => String::new(),
    }
}

/// The lines of a port in a text logging guard for the text event port.
pub fn add_guard_for_port(p: &PortInstance, port_lines: Vec<Line>) -> Vec<Line> {
    if !is_text_event_port(p) {
        return port_lines;
    }
    let mut out = vec![Line::blank(), line("#if FW_ENABLE_TEXT_LOGGING == 1")];
    out.extend(port_lines);
    out.extend(lines("\n#endif"));
    out
}

/// The annotation of a port instance.
pub fn get_port_comment(p: &PortInstance) -> Option<String> {
    match p {
        PortInstance::General(p) => annotation_cpp_writer::as_string_opt(&*p.node),
        PortInstance::Special(p) => annotation_cpp_writer::as_string_opt(&*p.node),
        PortInstance::Internal(p) => annotation_cpp_writer::as_string_opt(&*p.node),
        PortInstance::Topology(_) => panic!("internal error: topology port not flattened"),
    }
}

/// `typed`, `serial`, `special` or `internal`.
pub fn get_port_type_string(p: &PortInstance) -> &'static str {
    match p {
        PortInstance::General(_) if is_typed(p) => "typed",
        PortInstance::General(_) => "serial",
        PortInstance::Special(_) => "special",
        PortInstance::Internal(_) => "internal",
        PortInstance::Topology(_) => panic!("internal error: topology port not flattened"),
    }
}

/// The type string of the first port of a list.
pub fn get_port_list_type_string(ports: &[PortInstance]) -> &'static str {
    ports.first().map(get_port_type_string).unwrap_or("")
}

/// The direction of the first port of a list.
pub fn get_port_list_direction_string(ports: &[PortInstance]) -> &'static str {
    ports.first().map(port_direction_string).unwrap_or("")
}

/// `save` or `set`.
pub fn get_cmd_param_kind_string(kind: &ParamKind) -> &'static str {
    match kind {
        ParamKind::Save => "save",
        ParamKind::Set => "set",
    }
}

/// The name of a state machine identifier.
pub fn write_sm_id_name(name: &str) -> String {
    format!("SmId::{name}")
}

/// The lines that send a message buffer to the queue.
pub fn write_queue_send_lines(
    buffer_name: &str,
    queue_full: &QueueFull,
    priority: Option<i128>,
) -> Vec<Line> {
    let queue_blocking = match queue_full {
        QueueFull::Block => "BLOCKING",
        _ => "NONBLOCKING",
    };
    let priority = priority.unwrap_or(0);
    flines!(
        "// Send message
        |Os::Queue::BlockingType _block = Os::Queue::{queue_blocking};
        |Os::Queue::Status qStatus = this->m_queue.send({buffer_name}, {priority}, _block);"
    )
}

/// The assertion that sending a message succeeded.
pub fn write_queue_assert() -> Vec<Line> {
    lines(
        "FW_ASSERT(
        |  qStatus == Os::Queue::OP_OK,
        |  static_cast<FwAssertArgType>(qStatus)
        |);
        |",
    )
}

/// The severity of an event as the suffix of an `Fw::LogSeverity` constant.
pub fn write_severity(event: &Event) -> String {
    match event.node.severity {
        EventSeverity::ActivityHigh => "ACTIVITY_HI".to_string(),
        EventSeverity::ActivityLow => "ACTIVITY_LO".to_string(),
        EventSeverity::WarningHigh => "WARNING_HI".to_string(),
        EventSeverity::WarningLow => "WARNING_LO".to_string(),
        ref severity => severity.to_string().to_uppercase().replace(' ', "_"),
    }
}

fn get_port_type_base_name(p: &PortInstance) -> String {
    match p.get_type() {
        Some(PortInstanceType::DefPort(def)) => def.name.data.clone(),
        Some(PortInstanceType::Serial) => "serial".to_string(),
        None => String::new(),
    }
}

/// The name of the message type constant of a general port.
pub fn port_cpp_constant_name(p: &PortInstance) -> String {
    format!(
        "{}_{}",
        p.get_unqualified_name(),
        get_port_type_base_name(p)
    )
    .to_uppercase()
}

/// The name of the constant for the number of ports of an instance.
pub fn num_ports_constant_name(p: &PortInstance) -> String {
    format!(
        "NUM_{}_{}_PORTS",
        p.get_unqualified_name().to_uppercase(),
        port_direction_string(p).to_uppercase()
    )
}

/// The name of the message type constant of an internal port.
pub fn internal_port_cpp_constant_name(p: &PortInstance) -> String {
    format!("INT_IF_{}", p.get_unqualified_name().to_uppercase())
}

/// The name of the message type constant of a command.
pub fn command_cpp_constant_name(cmd: &Command) -> String {
    format!("CMD_{}", cmd.get_name().to_uppercase())
}

/// The name of the function that gets the number of ports of an instance.
pub fn port_num_getter_name(p: &PortInstance) -> String {
    format!(
        "getNum_{}_{}Ports",
        p.get_unqualified_name(),
        capitalize(port_direction_string(p))
    )
}

/// The name of the member variable of a port instance.
pub fn port_variable_name(p: &PortInstance) -> String {
    format!(
        "m_{}_{}Port",
        p.get_unqualified_name(),
        capitalize(port_direction_string(p))
    )
}

/// The name of the getter of an input port.
pub fn input_port_getter_name(name: &str) -> String {
    format!("get_{name}_InputPort")
}

/// The name of the handler of an input port.
pub fn input_port_handler_name(name: &str) -> String {
    format!("{name}_handler")
}

/// The name of the handler base function of an input port.
pub fn input_port_handler_base_name(name: &str) -> String {
    format!("{name}_handlerBase")
}

/// The name of the callback of an input port.
pub fn input_port_callback_name(name: &str) -> String {
    format!("m_p_{name}_in")
}

/// The name of the pre-message hook of an async input port.
pub fn input_port_hook_name(name: &str) -> String {
    format!("{name}_preMsgHook")
}

/// The name of the overflow hook of an async input.
pub fn input_overflow_hook_name(name: &str, message_type: MessageType) -> String {
    match message_type {
        MessageType::Port => format!("{name}_overflowHook"),
        MessageType::Command => format!("{name}_cmdOverflowHook"),
        MessageType::StateMachine => format!("{name}_stateMachineOverflowHook"),
    }
}

/// The name of the connector of an output port.
pub fn output_port_connector_name(name: &str) -> String {
    format!("set_{name}_OutputPort")
}

/// The name of the connection status function of an output port.
pub fn output_port_is_connected_name(name: &str) -> String {
    format!("isConnected_{name}_OutputPort")
}

/// The name of the invoker of an output port.
pub fn output_port_invoker_name(name: &str) -> String {
    format!("{name}_out")
}

/// The name of the handler of an internal interface.
pub fn internal_interface_handler_name(name: &str) -> String {
    format!("{name}_internalInterfaceHandler")
}

/// The name of the handler of a command.
pub fn command_handler_name(name: &str) -> String {
    format!("{name}_cmdHandler")
}

/// The name of the handler base function of a command.
pub fn command_handler_base_name(name: &str) -> String {
    format!("{name}_cmdHandlerBase")
}

/// The name of the opcode constant of a command.
pub fn command_constant_name(cmd: &Command) -> String {
    match cmd {
        Command::NonParam { .. } => format!("OPCODE_{}", cmd.get_name().to_uppercase()),
        Command::Param { node, kind } => param_command_constant_name(&node.name.data, kind),
    }
}

/// The name of the opcode constant of a parameter command.
pub fn param_command_constant_name(name: &str, kind: &ParamKind) -> String {
    format!(
        "OPCODE_{}_{}",
        name.to_uppercase(),
        get_cmd_param_kind_string(kind).to_uppercase()
    )
}

/// The name of the throttle counter of an event.
pub fn event_throttle_counter_name(name: &str) -> String {
    format!("m_{name}Throttle")
}

/// The name of the throttle time of an event.
pub fn event_throttle_time_name(name: &str) -> String {
    format!("m_{name}ThrottleTime")
}

/// The name of the identifier constant of an event.
pub fn event_id_constant_name(name: &str) -> String {
    format!("EVENTID_{}", name.to_uppercase())
}

/// The name of the first-update flag of a channel.
pub fn channel_update_flag_name(name: &str) -> String {
    format!("m_first_update_{name}")
}

/// The name of the storage variable of a channel.
pub fn channel_storage_name(name: &str) -> String {
    format!("m_last_{name}")
}

/// The name of the identifier constant of a channel.
pub fn channel_id_constant_name(name: &str) -> String {
    format!("CHANNELID_{}", name.to_uppercase())
}

/// The name of the set or save handler of a parameter.
pub fn param_handler_name(name: &str, kind: &ParamKind) -> String {
    format!(
        "param{}_{name}",
        capitalize(get_cmd_param_kind_string(kind))
    )
}

/// The name of the validity flag of a parameter.
pub fn param_validity_flag_name(name: &str) -> String {
    format!("m_param_{name}_valid")
}

/// The name of the identifier constant of a parameter.
pub fn param_id_constant_name(name: &str) -> String {
    format!("PARAMID_{}", name.to_uppercase())
}

/// The handler for receiving a data product container; pure virtual
/// without a body.
pub fn get_dp_recv_handler(name: &str, body: Vec<Line>) -> ClassMember {
    let sv_qualifier = if body.is_empty() {
        SvQualifier::PureVirtual
    } else {
        SvQualifier::Override
    };
    function_class_member(
        Some(format!("Receive a container of type {name}")),
        format!("dpRecv_{name}_handler"),
        vec![
            Param::new(CppType::new("DpContainer&"), "container").with_comment("The container"),
            Param::new(CppType::new("Fw::Success::T"), "status")
                .with_comment("The container status"),
        ],
        CppType::new("void"),
        body,
        sv_qualifier,
    )
}

/// The pure virtual overflow hook of an async input.
pub fn get_virtual_overflow_hook(
    name: &str,
    msg_type: MessageType,
    params: Vec<Param>,
) -> ClassMember {
    function_class_member(
        Some(format!("Overflow hook for {msg_type} {name}")),
        input_overflow_hook_name(name, msg_type),
        params,
        CppType::new("void"),
        vec![],
        SvQualifier::PureVirtual,
    )
}

/// The validity flag of a parameter.
pub fn get_validity_flag_for_param(param: &FppParam) -> ClassMember {
    let param_name = param.get_name();
    let flag_name = param_validity_flag_name(param_name);
    lines_class_member(
        flines!(
            "
            |//! The validity flag for {param_name}
            |Fw::ParamValid {flag_name} = Fw::ParamValid::UNINIT;
            |"
        ),
        LinesOutput::Hpp,
    )
}

/// A class as a document member.
pub fn class_member(
    comment: Option<String>,
    name: impl Into<String>,
    superclass_decls: Option<String>,
    members: Vec<ClassMember>,
) -> Member {
    Member::Class(Class {
        comment,
        name: name.into(),
        superclass_decls,
        members,
        is_final: false,
    })
}

/// A member function.
pub fn function_class_member(
    comment: Option<String>,
    name: impl Into<String>,
    params: Vec<Param>,
    ret_type: CppType,
    body: Vec<Line>,
    sv_qualifier: SvQualifier,
) -> ClassMember {
    ClassMember::Function(Function {
        comment,
        name: name.into(),
        params,
        ret_type,
        body,
        sv_qualifier,
        is_const: false,
        cpp_file_name_base: None,
    })
}

/// A constant member function.
pub fn const_function_class_member(
    comment: Option<String>,
    name: impl Into<String>,
    params: Vec<Param>,
    ret_type: CppType,
    body: Vec<Line>,
    sv_qualifier: SvQualifier,
) -> ClassMember {
    match function_class_member(comment, name, params, ret_type, body, sv_qualifier) {
        ClassMember::Function(function) => ClassMember::Function(Function {
            is_const: true,
            ..function
        }),
        member => member,
    }
}

/// A constructor.
pub fn constructor_class_member(
    comment: Option<String>,
    params: Vec<Param>,
    initializers: Vec<String>,
    body: Vec<Line>,
) -> ClassMember {
    ClassMember::Constructor(Constructor {
        comment,
        params,
        initializers,
        body,
        is_explicit: false,
        cpp_file_name_base: None,
    })
}

/// A destructor.
pub fn destructor_class_member(
    comment: Option<String>,
    body: Vec<Line>,
    is_virtual: bool,
) -> ClassMember {
    ClassMember::Destructor(Destructor {
        comment,
        body,
        is_virtual,
        cpp_file_name_base: None,
    })
}

/// A function parameter with a comment.
pub fn param(t: &str, name: &str, comment: &str) -> Param {
    Param::new(CppType::new(t), name).with_comment(comment)
}
