//! What the writers ask about a component: its members by kind, its special
//! ports, and the C++ types of its members (the accessors of
//! `ComponentCppWriterUtils.scala`).

use super::*;
use num_bigint::BigInt;

impl<'s, 'a> ComponentCppWriterUtils<'s, 'a> {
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
    pub fn throttled_events(&self) -> Vec<&(BigInt, Event)> {
        self.events_where(|event| event.throttle.is_some())
    }

    /// Events with a throttle that has no timeout.
    pub fn throttled_events_no_timeout(&self) -> Vec<&(BigInt, Event)> {
        self.events_where(|event| matches!(&event.throttle, Some(t) if t.every.is_none()))
    }

    /// Events with a throttle that has a timeout.
    pub fn throttled_events_with_timeout(&self) -> Vec<&(BigInt, Event)> {
        self.events_where(|event| matches!(&event.throttle, Some(t) if t.every.is_some()))
    }

    fn events_where(&self, pred: impl Fn(&Event) -> bool) -> Vec<&(BigInt, Event)> {
        self.sorted_events
            .iter()
            .filter(|(_, event)| pred(event))
            .collect()
    }

    /// Channels updated on change.
    pub fn update_on_change_channels(&self) -> Vec<&(BigInt, TlmChannel)> {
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

    /// The C++ type of the implementation of a state machine.
    pub fn write_state_machine_impl_type(&self, symbol: &Symbol) -> String {
        match sm_symbol_kind(symbol) {
            StateMachineKind::External => self.s.write_symbol(symbol),
            StateMachineKind::Internal => self.s.write_symbol_as_ident(symbol),
        }
    }
}
