//! Utilities for writing C++ component test harness classes
//! (`ComponentTestUtils.scala`).

use crate::component::utils::*;
use crate::cpp_doc::{ClassMember, Param, SvQualifier, Type as CppType};
use crate::cpp_writer_state::is_primitive;
use crate::type_cpp_writer;
use fpp_analysis::semantics::{Direction, Event, PortInstance, Type};
use fpp_ast::SpecialPortInstanceKind;
use fpp_codegen::{Line, lines};
use std::sync::Arc;

/// The name of the constant for the history size.
pub const HISTORY_SIZE_CONSTANT_NAME: &str = "MAX_HISTORY_SIZE";

/// The name of the constant for the queue depth of the instance under test.
pub const QUEUE_DEPTH_CONSTANT_NAME: &str = "TEST_INSTANCE_QUEUE_DEPTH";

/// The name of the constant for the identifier of the instance under test.
pub const ID_CONSTANT_NAME: &str = "TEST_INSTANCE_ID";

/// The name of the tester base class.
pub fn tester_base_class_name(c: &ComponentCppWriterUtils) -> String {
    format!("{}TesterBase", c.component_name)
}

/// The name of the GTest base class.
pub fn gtest_class_name(c: &ComponentCppWriterUtils) -> String {
    format!("{}GTestBase", c.component_name)
}

/// The name of the test implementation class.
pub fn test_impl_class_name(c: &ComponentCppWriterUtils) -> String {
    format!("{}Tester", c.component_name)
}

/// Whether the component has typed output ports.
pub fn has_typed_output_ports(c: &ComponentCppWriterUtils) -> bool {
    !c.typed_output_ports.is_empty()
}

/// Whether the test harness has histories.
pub fn has_histories(c: &ComponentCppWriterUtils) -> bool {
    c.has_commands()
        || c.has_data_products()
        || c.has_events()
        || c.has_parameters()
        || c.has_telemetry()
        || has_typed_output_ports(c)
}

/// The special, typed and serial input ports.
pub fn input_ports(c: &ComponentCppWriterUtils) -> Vec<PortInstance> {
    [
        c.special_input_ports.clone(),
        c.typed_input_ports.clone(),
        c.serial_input_ports.clone(),
    ]
    .concat()
}

/// The special, typed and serial output ports.
pub fn output_ports(c: &ComponentCppWriterUtils) -> Vec<PortInstance> {
    [
        c.special_output_ports.clone(),
        c.typed_output_ports.clone(),
        c.serial_output_ports.clone(),
    ]
    .concat()
}

/// The parameters of the constructors of the test harness classes.
pub fn constructor_params() -> Vec<Param> {
    vec![
        param("const char* const", "compName", "The component name"),
        param(
            "const U32",
            "maxHistorySize",
            "The maximum size of each history",
        ),
    ]
}

/// The parameter for a time tag.
pub fn time_tag_param() -> Param {
    param("const Fw::Time&", "timeTag", "The time")
}

fn call_site_params() -> Vec<Param> {
    vec![
        param(
            "const char* const",
            "__callSiteFileName",
            "The name of the file containing the call site",
        ),
        param(
            "const U32",
            "__callSiteLineNumber",
            "The line number of the call site",
        ),
    ]
}

/// The parameters of a size assertion function.
pub fn size_assertion_function_params() -> Vec<Param> {
    let mut params = call_site_params();
    params.push(param("const U32", "size", "The asserted size"));
    params
}

/// The parameters of an assertion function.
pub fn assertion_function_params() -> Vec<Param> {
    let mut params = call_site_params();
    params.push(param("const U32", "__index", "The index"));
    params
}

/// A value in a form that an assertion can compare.
pub fn write_value(value: &str, t: &Arc<Type>) -> String {
    match &**t {
        Type::String(_) => format!("{value}.toChar()"),
        _ => value.to_string(),
    }
}

/// The assertion macro that compares values of a type.
pub fn write_assert_eq(t: &Arc<Type>) -> &'static str {
    match &**t {
        Type::String(_) => "ASSERT_STREQ",
        _ => "ASSERT_EQ",
    }
}

/// An event argument in a form that an assertion can compare.
pub fn write_event_value(value: &str, type_name: &str) -> String {
    match type_name {
        "Fw::StringBase" => format!("{value}.toChar()"),
        _ => value.to_string(),
    }
}

/// The assertion macro that compares event arguments of a type.
pub fn write_event_assert_eq(type_name: &str) -> &'static str {
    match type_name {
        "Fw::StringBase" => "ASSERT_STREQ",
        _ => "ASSERT_EQ",
    }
}

/// The C++ type of a function parameter of type `t`.
pub fn write_cpp_type(
    c: &ComponentCppWriterUtils,
    t: &Arc<Type>,
    string_rep: Option<&str>,
) -> String {
    let type_name = match string_rep {
        Some(string_rep) => type_cpp_writer::get_name_with_string_type(c.s, t, string_rep),
        None => type_cpp_writer::get_name(c.s, t),
    };
    let underlying = Type::underlying_type(t);
    if is_primitive(&underlying) {
        format!("const {type_name}")
    } else if matches!(&*underlying, Type::String(_)) {
        match string_rep {
            Some(string_rep) => format!("const {string_rep}&"),
            None => "const char* const".to_string(),
        }
    } else {
        format!("const {type_name}&")
    }
}

/// The lines of a macro: every line ends with a backslash.
pub fn write_macro(s: &str) -> Vec<Line> {
    Line::add_suffix(lines(s), "\\")
}

/// The name of the tester input port for an output port.
pub fn input_port_name(name: &str) -> String {
    format!("from_{name}")
}

/// The name of the tester output port for an input port.
pub fn output_port_name(name: &str) -> String {
    format!("to_{name}")
}

/// The name of the tester port for a port of the component under test.
pub fn tester_port_name(p: &PortInstance) -> String {
    match p.get_direction() {
        Some(Direction::Input) => output_port_name(p.get_unqualified_name()),
        Some(Direction::Output) => input_port_name(p.get_unqualified_name()),
        None => panic!("internal error: tester port without direction"),
    }
}

/// The name of the getter of the number of tester ports.
pub fn tester_port_num_getter_name(p: &PortInstance) -> String {
    format!("getNum_{}", tester_port_name(p))
}

/// The name of the variable of a tester port.
pub fn tester_port_variable_name(p: &PortInstance) -> String {
    format!("m_{}", tester_port_name(p))
}

/// The name of the connection status query of a to port.
pub fn to_port_is_connected_name(name: &str) -> String {
    format!("isConnected_{}", output_port_name(name))
}

/// The name of the connector of a to port.
pub fn to_port_connector_name(name: &str) -> String {
    format!("connect_{}", output_port_name(name))
}

/// The name of the invoker of a to port.
pub fn to_port_invoker_name(name: &str) -> String {
    format!("invoke_{}", output_port_name(name))
}

/// The name of the getter of a from port.
pub fn from_port_getter_name(name: &str) -> String {
    format!("get_{}", input_port_name(name))
}

/// The name of the handler of a from port.
pub fn from_port_handler_name(name: &str) -> String {
    input_port_handler_name(&input_port_name(name))
}

/// The name of the handler base of a from port.
pub fn from_port_handler_base_name(name: &str) -> String {
    input_port_handler_base_name(&input_port_name(name))
}

/// The name of the callback of a from port.
pub fn from_port_callback_name(name: &str) -> String {
    format!("{}_static", input_port_name(name))
}

/// The name of the function that pushes a from port history entry.
pub fn from_port_push_entry_name(name: &str) -> String {
    format!("pushFromPortEntry_{name}")
}

/// The name of the history size variable of a from port.
pub fn from_port_history_size_name(name: &str) -> String {
    format!("fromPortHistorySize_{name}")
}

/// The name of the history variable of a from port.
pub fn from_port_history_name(name: &str) -> String {
    format!("fromPortHistory_{name}")
}

/// The name of the history entry struct of a from port.
pub fn from_port_entry_name(name: &str) -> String {
    format!("FromPortEntry_{name}")
}

/// The name of the assertion function of a from port.
pub fn from_port_assertion_func_name(name: &str) -> String {
    format!("assert_{}", input_port_name(name))
}

/// The name of the size assertion function of a from port.
pub fn from_port_size_assertion_func_name(name: &str) -> String {
    format!("{}_size", from_port_assertion_func_name(name))
}

/// The name of the function that sends a command.
pub fn command_send_name(name: &str) -> String {
    format!("sendCmd_{name}")
}

/// The name of the handler of an event.
pub fn event_handler_name(event: &Event) -> String {
    format!("logIn_{}_{}", write_severity(event), event.get_name())
}

/// The name of the history size variable of an event.
pub fn event_size_name(name: &str) -> String {
    format!("eventsSize_{name}")
}

/// The name of the history variable of an event.
pub fn event_history_name(name: &str) -> String {
    format!("eventHistory_{name}")
}

/// The name of the history entry struct of an event.
pub fn event_entry_name(name: &str) -> String {
    format!("EventEntry_{name}")
}

/// The name of the assertion function of an event.
pub fn event_assertion_func_name(name: &str) -> String {
    format!("assertEvents_{name}")
}

/// The name of the size assertion function of an event.
pub fn event_size_assertion_func_name(name: &str) -> String {
    format!("{}_size", event_assertion_func_name(name))
}

/// The name of the handler of a telemetry channel.
pub fn tlm_handler_name(name: &str) -> String {
    format!("tlmInput_{name}")
}

/// The name of the history variable of a telemetry channel.
pub fn tlm_history_name(name: &str) -> String {
    format!("tlmHistory_{name}")
}

/// The name of the history entry struct of a telemetry channel.
pub fn tlm_entry_name(name: &str) -> String {
    format!("TlmEntry_{name}")
}

/// The name of the assertion function of a telemetry channel.
pub fn tlm_assertion_func_name(name: &str) -> String {
    format!("assertTlm_{name}")
}

/// The name of the size assertion function of a telemetry channel.
pub fn tlm_size_assertion_func_name(name: &str) -> String {
    format!("{}_size", tlm_assertion_func_name(name))
}

/// The name of the variable of a parameter.
pub fn param_variable_name(name: &str) -> String {
    format!("m_param_{name}")
}

/// The name of the validity flag of a parameter in the tester.
pub fn tester_param_validity_flag_name(name: &str) -> String {
    format!("m_param_{name}_valid")
}

/// The name of the setter of a parameter.
pub fn param_set_name(name: &str) -> String {
    format!("paramSet_{name}")
}

/// The name of the function that sends a parameter.
pub fn param_send_name(name: &str) -> String {
    format!("paramSend_{name}")
}

/// The name of the function that saves a parameter.
pub fn param_save_name(name: &str) -> String {
    format!("paramSave_{name}")
}

/// Whether a port instance is used for testing.
pub fn port_instance_is_used(c: &ComponentCppWriterUtils, p: &PortInstance) -> bool {
    use SpecialPortInstanceKind::*;
    let PortInstance::Special(special) = p else {
        return true;
    };
    match special.node.kind {
        CommandRecv | CommandReg | CommandResp => c.has_commands(),
        Event | TextEvent => c.has_events(),
        ParamGet | ParamSet => c.has_parameters(),
        ProductGet | ProductRecv | ProductRequest | ProductSend => c.has_data_products(),
        Telemetry => c.has_telemetry(),
        TimeGet => true,
    }
}

/// A member function without a qualifier.
pub fn function(
    comment: &str,
    name: impl Into<String>,
    params: Vec<Param>,
    ret_type: &str,
    body: Vec<Line>,
) -> ClassMember {
    function_class_member(
        Some(comment.to_string()),
        name,
        params,
        CppType::new(ret_type),
        body,
        SvQualifier::NonSv,
    )
}
