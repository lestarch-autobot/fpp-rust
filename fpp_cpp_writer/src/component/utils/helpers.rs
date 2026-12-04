//! Helpers that need no component: the parts of commands, ports and state
//! machine instances, the strings for their kinds, and the members that
//! several writers declare (`ComponentCppWriterUtils.scala`).

use super::*;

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
        Command::Param { .. } => internal_error("parameter command has no kind"),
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
        _ => internal_error("not a state machine symbol"),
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
    direction_string(
        p.get_direction()
            .unwrap_or_else(|| internal_error("port instance has a direction")),
    )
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
        PortInstance::Topology(_) => internal_error("topology port not flattened"),
    }
}

/// `typed`, `serial`, `special` or `internal`.
pub fn get_port_type_string(p: &PortInstance) -> &'static str {
    match p {
        PortInstance::General(_) if is_typed(p) => "typed",
        PortInstance::General(_) => "serial",
        PortInstance::Special(_) => "special",
        PortInstance::Internal(_) => "internal",
        PortInstance::Topology(_) => internal_error("topology port not flattened"),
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

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn capitalize_changes_only_the_first_character() {
        assert_eq!(capitalize(""), "");
        assert_eq!(capitalize("input"), "Input");
        assert_eq!(capitalize("aBC"), "ABC");
        assert_eq!(capitalize("élan"), "Élan");
    }

    #[test]
    fn directions_and_parameter_command_kinds_are_lower_case() {
        assert_eq!(direction_string(Direction::Input), "input");
        assert_eq!(direction_string(Direction::Output), "output");
        assert_eq!(get_cmd_param_kind_string(&ParamKind::Set), "set");
        assert_eq!(get_cmd_param_kind_string(&ParamKind::Save), "save");
    }

    #[test]
    fn state_machine_identifiers_are_in_the_sm_id_enumeration() {
        assert_eq!(write_sm_id_name("sm1"), "SmId::sm1");
    }

    #[test]
    fn standard_parameters() {
        let names = param_names(&[port_num_param(), opcode_param(), cmd_seq_param()]);
        assert_eq!(names, ["portNum", "opCode", "cmdSeq"]);
    }
}
