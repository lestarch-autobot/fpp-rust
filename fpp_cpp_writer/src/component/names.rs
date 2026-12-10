//! The names of the generated constants, functions and variables of a
//! component (the naming functions of `ComponentCppWriterUtils.scala`).

use super::message_type::MessageType;
use super::utils::{capitalize, get_cmd_param_kind_string, port_direction_string};
use fpp_analysis::semantics::{Command, ParamKind, PortInstance, PortInstanceType};
use fpp_core::to_upper_case;

fn get_port_type_base_name(p: &PortInstance) -> String {
    match p.get_type() {
        Some(PortInstanceType::DefPort(def)) => def.name.data.clone(),
        Some(PortInstanceType::Serial) => "serial".to_string(),
        None => String::new(),
    }
}

/// The name of the message type constant of a general port.
pub fn port_cpp_constant_name(p: &PortInstance) -> String {
    to_upper_case(&format!(
        "{}_{}",
        p.get_unqualified_name(),
        get_port_type_base_name(p)
    ))
}

/// The name of the constant for the number of ports of an instance.
pub fn num_ports_constant_name(p: &PortInstance) -> String {
    format!(
        "NUM_{}_{}_PORTS",
        to_upper_case(p.get_unqualified_name()),
        to_upper_case(port_direction_string(p))
    )
}

/// The name of the message type constant of an internal port.
pub fn internal_port_cpp_constant_name(p: &PortInstance) -> String {
    format!("INT_IF_{}", to_upper_case(p.get_unqualified_name()))
}

/// The name of the message type constant of a command.
pub fn command_cpp_constant_name(cmd: &Command) -> String {
    format!("CMD_{}", to_upper_case(&cmd.get_name()))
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
        Command::NonParam { .. } => format!("OPCODE_{}", to_upper_case(&cmd.get_name())),
        Command::Param { node, kind } => param_command_constant_name(&node.name.data, kind),
    }
}

/// The name of the opcode constant of a parameter command.
pub fn param_command_constant_name(name: &str, kind: &ParamKind) -> String {
    format!(
        "OPCODE_{}_{}",
        to_upper_case(name),
        to_upper_case(get_cmd_param_kind_string(kind))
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
    format!("EVENTID_{}", to_upper_case(name))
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
    format!("CHANNELID_{}", to_upper_case(name))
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
    format!("PARAMID_{}", to_upper_case(name))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn input_port_names_wrap_the_port_name() {
        assert_eq!(input_port_getter_name("cmdIn"), "get_cmdIn_InputPort");
        assert_eq!(input_port_handler_name("p"), "p_handler");
        assert_eq!(input_port_handler_base_name("p"), "p_handlerBase");
        assert_eq!(input_port_callback_name("p"), "m_p_p_in");
        assert_eq!(input_port_hook_name("p"), "p_preMsgHook");
    }

    #[test]
    fn overflow_hooks_are_named_by_message_type() {
        let name = |t| input_overflow_hook_name("x", t);
        assert_eq!(name(MessageType::Port), "x_overflowHook");
        assert_eq!(name(MessageType::Command), "x_cmdOverflowHook");
        assert_eq!(
            name(MessageType::StateMachine),
            "x_stateMachineOverflowHook"
        );
    }

    #[test]
    fn output_port_names_wrap_the_port_name() {
        assert_eq!(output_port_connector_name("out"), "set_out_OutputPort");
        assert_eq!(
            output_port_is_connected_name("out"),
            "isConnected_out_OutputPort"
        );
        assert_eq!(output_port_invoker_name("out"), "out_out");
    }

    #[test]
    fn command_and_internal_port_names() {
        assert_eq!(
            internal_interface_handler_name("i"),
            "i_internalInterfaceHandler"
        );
        assert_eq!(command_handler_name("C"), "C_cmdHandler");
        assert_eq!(command_handler_base_name("C"), "C_cmdHandlerBase");
    }

    #[test]
    fn constants_are_upper_case_and_keep_non_ascii_letters() {
        assert_eq!(event_id_constant_name("evtA"), "EVENTID_EVTA");
        assert_eq!(channel_id_constant_name("chanÄ"), "CHANNELID_CHANÄ");
        assert_eq!(param_id_constant_name("p1"), "PARAMID_P1");
        assert_eq!(
            param_command_constant_name("p1", &ParamKind::Set),
            "OPCODE_P1_SET"
        );
        assert_eq!(
            param_command_constant_name("p1", &ParamKind::Save),
            "OPCODE_P1_SAVE"
        );
    }

    #[test]
    fn member_variable_names() {
        assert_eq!(event_throttle_counter_name("E"), "m_EThrottle");
        assert_eq!(event_throttle_time_name("E"), "m_EThrottleTime");
        assert_eq!(channel_update_flag_name("T"), "m_first_update_T");
        assert_eq!(channel_storage_name("T"), "m_last_T");
        assert_eq!(param_validity_flag_name("P"), "m_param_P_valid");
        assert_eq!(param_handler_name("P", &ParamKind::Set), "paramSet_P");
        assert_eq!(param_handler_name("P", &ParamKind::Save), "paramSave_P");
    }
}
