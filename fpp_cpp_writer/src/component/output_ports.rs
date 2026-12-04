//! The output port instances of a component base class
//! (`ComponentOutputPorts.scala`).

use super::utils::*;
use crate::cpp_doc::{ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::utils::{
    add_access_tag_and_comment, wrap_class_members_in_if_directive, write_function_call,
};
use fpp_analysis::semantics::{Direction, PortInstance, PortInstanceType};

fn is_serial(p: &PortInstance) -> bool {
    matches!(p.get_type(), Some(PortInstanceType::Serial))
}

/// The connection status queries of a component or tester base class.
pub fn generate_connection_status_queries(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
    port_name: &dyn Fn(&str) -> String,
    get_is_connected_name: &dyn Fn(&str) -> String,
    get_num_getter_name: &dyn Fn(&PortInstance) -> String,
    get_variable_name: &dyn Fn(&PortInstance) -> String,
) -> Vec<ClassMember> {
    c.get_port_members_with_guard(
        ports,
        |p| {
            let name = p.get_unqualified_name();
            vec![generate_connection_status_query(
                &port_name(name),
                &get_is_connected_name(name),
                &get_num_getter_name(p),
                &get_variable_name(p),
            )]
        },
        LinesOutput::Both,
    )
}

/// The connectors of a component or tester base class, for typed or serial
/// ports.
pub fn generate_connectors(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
    comment: &str,
    get_connector_name: &dyn Fn(&str) -> String,
    get_num_getter_name: &dyn Fn(&PortInstance) -> String,
    get_variable_name: &dyn Fn(&PortInstance) -> String,
) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        comment,
        c.get_port_members_with_guard(
            ports,
            |p| {
                generate_connector(
                    c,
                    p,
                    &get_connector_name(p.get_unqualified_name()),
                    &get_num_getter_name(p),
                    &get_variable_name(p),
                )
            },
            LinesOutput::Both,
        ),
        LinesOutput::Both,
        None,
    )
}

/// The connectors of serial input ports to a list of output ports.
pub fn get_serial_connectors(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
) -> Vec<ClassMember> {
    let output_port_kind = get_port_list_type_string(ports);
    let input_port_kind = if output_port_kind == "serial" {
        "typed and serial"
    } else {
        "serial"
    };
    wrap_class_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS && FW_PORT_SERIALIZATION",
        add_access_tag_and_comment(
            "public",
            &format!("Connect {input_port_kind} input ports to {output_port_kind} output ports"),
            c.get_port_members_with_guard(
                ports,
                |p| get_serial_connector_for_port(c, p),
                LinesOutput::Both,
            ),
            LinesOutput::Both,
            None,
        ),
        LinesOutput::Both,
    )
}

/// The connectors of typed input ports to a list of output ports.
pub fn get_typed_connectors(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
) -> Vec<ClassMember> {
    let type_str = get_port_list_type_string(ports);
    let comment = if type_str == "special" {
        format!("Connect input ports to {type_str} output ports")
    } else {
        format!("Connect {type_str} input ports to {type_str} output ports")
    };
    wrap_class_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS",
        generate_connectors(
            c,
            ports,
            &comment,
            &output_port_connector_name,
            &port_num_getter_name,
            &port_variable_name,
        ),
        LinesOutput::Both,
    )
}

/// The invokers of a list of output ports.
pub fn get_invokers(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
    access_specifier: &str,
    type_string: Option<&str>,
) -> Vec<ClassMember> {
    let type_string = type_string.unwrap_or_else(|| get_port_list_type_string(ports));
    wrap_class_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS",
        add_access_tag_and_comment(
            access_specifier,
            &format!("Invocation functions for {type_string} output ports"),
            ports
                .iter()
                .flat_map(|p| get_invoker_for_port_instance(c, p))
                .collect(),
            LinesOutput::Both,
            None,
        ),
        LinesOutput::Cpp,
    )
}

/// The connection status queries of a component base class.
pub fn get_connection_status_queries(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
) -> Vec<ClassMember> {
    wrap_class_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS",
        add_access_tag_and_comment(
            "protected",
            &format!(
                "Connection status queries for {} output ports",
                get_port_list_type_string(ports)
            ),
            generate_connection_status_queries(
                c,
                ports,
                &|name| name.to_string(),
                &output_port_is_connected_name,
                &port_num_getter_name,
                &port_variable_name,
            ),
            LinesOutput::Both,
            None,
        ),
        LinesOutput::Cpp,
    )
}

fn generate_connection_status_query(
    port_name: &str,
    is_connected_name: &str,
    num_getter_name: &str,
    variable_name: &str,
) -> ClassMember {
    const_function_class_member(
        Some(format!(
            "Check whether port {port_name} is connected
            |
            |\\return Whether port {port_name} is connected
            |"
        )),
        is_connected_name,
        vec![port_num_param()],
        CppType::new("bool"),
        flines!(
            "FW_ASSERT(
            |  (0 <= portNum) && (portNum < this->{num_getter_name}()),
            |  static_cast<FwAssertArgType>(portNum)
            |);
            |
            |return this->{variable_name}[portNum].isConnected();
            |"
        ),
        SvQualifier::NonSv,
    )
}

fn generate_connector(
    c: &ComponentCppWriterUtils,
    p: &PortInstance,
    connector_name: &str,
    num_getter_name: &str,
    variable_name: &str,
) -> Vec<ClassMember> {
    let (connection_function, port_type) = if is_serial(p) {
        ("registerSerialPort", "Fw::InputSerializePort*".to_string())
    } else {
        (
            "addCallPort",
            format!("{}*", c.get_qualified_port_type_name(p, Direction::Input)),
        )
    };
    vec![function_class_member(
        Some(format!(
            "Connect port to {}[portNum]",
            p.get_unqualified_name()
        )),
        connector_name,
        vec![
            port_num_param(),
            param(&port_type, "port", "The input port"),
        ],
        CppType::new("void"),
        flines!(
            "FW_ASSERT(
            |  (0 <= portNum) && (portNum < this->{num_getter_name}()),
            |  static_cast<FwAssertArgType>(portNum)
            |);
            |
            |this->{variable_name}[portNum].{connection_function}(port);
            |"
        ),
        SvQualifier::NonSv,
    )]
}

fn get_invoker_for_port_instance(
    c: &ComponentCppWriterUtils,
    p: &PortInstance,
) -> Vec<ClassMember> {
    let invoke_function = if is_serial(p) {
        "invokeSerial"
    } else {
        "invoke"
    };
    let variable_name = port_variable_name(p);
    let mut params = vec![port_num_param()];
    params.extend(c.get_port_function_params(p));
    let mut body = flines!(
        "FW_ASSERT(
        |  (0 <= portNum) && (portNum < this->{}()),
        |  static_cast<FwAssertArgType>(portNum)
        |);
        |
        |FW_ASSERT(
        |  this->{variable_name}[portNum].isConnected(),
        |  static_cast<FwAssertArgType>(portNum)
        |);
        |",
        port_num_getter_name(p)
    );
    body.extend(write_function_call(
        &c.add_return_to_invocation(
            p,
            &format!("this->{variable_name}[portNum].{invoke_function}"),
        ),
        &[],
        &c.get_port_param_names(p),
    ));
    let name = output_port_invoker_name(p.get_unqualified_name());
    let comment = Some(format!("Invoke output port {}", p.get_unqualified_name()));
    let ret_type = c.get_invoker_return_type(p);
    let member = if is_serial(p) {
        function_class_member(comment, name, params, ret_type, body, SvQualifier::NonSv)
    } else {
        const_function_class_member(comment, name, params, ret_type, body, SvQualifier::NonSv)
    };
    if is_text_event_port(p) {
        wrap_class_members_in_if_directive(
            "#if FW_ENABLE_TEXT_LOGGING",
            vec![member],
            LinesOutput::Both,
        )
    } else {
        vec![member]
    }
}

fn get_serial_connector_for_port(
    c: &ComponentCppWriterUtils,
    p: &PortInstance,
) -> Vec<ClassMember> {
    if c.get_port_return_type_as_string_option(p).is_some() {
        return vec![];
    }
    let port_type = if is_serial(p) {
        "Fw::InputPortBase*"
    } else {
        "Fw::InputSerializePort*"
    };
    vec![function_class_member(
        Some(format!(
            "Connect port to {}[portNum]",
            p.get_unqualified_name()
        )),
        output_port_connector_name(p.get_unqualified_name()),
        vec![port_num_param(), param(port_type, "port", "The port")],
        CppType::new("void"),
        flines!(
            "FW_ASSERT(
            |  (0 <= portNum) && (portNum < this->{}()),
            |  static_cast<FwAssertArgType>(portNum)
            |);
            |
            |this->{}[portNum].registerSerialPort(port);
            |",
            port_num_getter_name(p),
            port_variable_name(p)
        ),
        SvQualifier::NonSv,
    )]
}
