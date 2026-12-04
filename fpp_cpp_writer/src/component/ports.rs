//! The port instances of a component base class (`ComponentPorts.scala`).

use super::utils::*;
use super::{input_ports, output_ports};
use crate::component::internal_error::internal_error;
use crate::cpp_doc::{ClassMember, LinesOutput};
use crate::utils::{
    Radix, add_access_tag_and_comment, lines_class_member, wrap_class_members_in_if_directive,
    wrap_in_enum, write_enum_constant,
};
use fpp_analysis::semantics::{Direction, PortInstance};
use fpp_codegen::{Line, line};

/// The constants for the numbers of ports.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_constants(&c.special_input_ports),
        get_constants(&c.typed_input_ports),
        get_constants(&c.serial_input_ports),
        get_constants(&c.special_output_ports),
        get_constants(&c.typed_output_ports),
        get_constants(&c.serial_output_ports),
    ]
    .concat()
}

/// The getters of the input ports and the connectors of the output ports.
pub fn get_public_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        input_ports::get_getters(c, &c.special_input_ports),
        input_ports::get_getters(c, &c.typed_input_ports),
        input_ports::get_getters(c, &c.serial_input_ports),
        output_ports::get_typed_connectors(c, &c.special_output_ports),
        output_ports::get_typed_connectors(c, &c.typed_output_ports),
        output_ports::get_serial_connectors(c, &c.special_output_ports),
        output_ports::get_serial_connectors(c, &c.typed_output_ports),
        output_ports::get_serial_connectors(c, &c.serial_output_ports),
    ]
    .concat()
}

/// The protected port functions.
pub fn get_protected_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_num_getters(c, &c.special_input_ports),
        get_num_getters(c, &c.typed_input_ports),
        get_num_getters(c, &c.serial_input_ports),
        get_num_getters(c, &c.special_output_ports),
        get_num_getters(c, &c.typed_output_ports),
        get_num_getters(c, &c.serial_output_ports),
        output_ports::get_connection_status_queries(c, &c.special_output_ports),
        output_ports::get_connection_status_queries(c, &c.typed_output_ports),
        output_ports::get_connection_status_queries(c, &c.serial_output_ports),
        input_ports::get_handler_bases(c, &c.special_input_ports),
        input_ports::get_handlers(c, &c.typed_input_ports),
        input_ports::get_handler_bases(c, &c.typed_input_ports),
        input_ports::get_handlers(c, &c.serial_input_ports),
        input_ports::get_handler_bases(c, &c.serial_input_ports),
        input_ports::get_pre_msg_hooks(c, &c.data_product_async_input_ports),
        input_ports::get_pre_msg_hooks(c, &c.typed_async_input_ports),
        input_ports::get_pre_msg_hooks(c, &c.serial_async_input_ports),
        input_ports::get_overflow_hooks(c, &c.data_product_hook_ports),
        input_ports::get_overflow_hooks(c, &c.typed_hook_ports),
        input_ports::get_overflow_hooks(c, &c.serial_hook_ports),
        output_ports::get_invokers(c, &c.typed_output_ports, "protected", None),
        output_ports::get_invokers(c, &c.serial_output_ports, "protected", None),
    ]
    .concat()
}

/// The callbacks of the input ports and the invokers of the special output
/// ports.
pub fn get_private_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let special_invoker_ports: Vec<PortInstance> = c
        .special_output_ports
        .iter()
        .filter(|p| c.invoker_required(p))
        .cloned()
        .collect();
    [
        input_ports::get_callbacks(c, &c.special_input_ports),
        input_ports::get_callbacks(c, &c.typed_input_ports),
        input_ports::get_callbacks(c, &c.serial_input_ports),
        output_ports::get_invokers(c, &special_invoker_ports, "private", Some("special")),
    ]
    .concat()
}

/// The port member variables.
pub fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_variables(c, &c.special_input_ports),
        get_variables(c, &c.typed_input_ports),
        get_variables(c, &c.serial_input_ports),
        get_variables(c, &c.special_output_ports),
        get_variables(c, &c.typed_output_ports),
        get_variables(c, &c.serial_output_ports),
    ]
    .concat()
}

fn get_constants(ports: &[PortInstance]) -> Vec<ClassMember> {
    if ports.is_empty() {
        return vec![];
    }
    let kind = get_port_list_type_string(ports);
    let direction = get_port_list_direction_string(ports);
    let constants = ports
        .iter()
        .flat_map(|p| {
            write_enum_constant(
                &num_ports_constant_name(p),
                &p.get_array_size().into(),
                None,
                Radix::Decimal,
            )
        })
        .collect();
    let mut content = vec![
        Line::blank(),
        line(format!(
            "//! Enumerations for numbers of {kind} {direction} ports"
        )),
    ];
    content.extend(wrap_in_enum(constants));
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

/// Whether generated code is inside or outside the component class.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum InternalOrExternal {
    /// Inside the component class.
    Internal,
    /// Outside the component class, as in the tester base class.
    External,
}

/// The functions that get the numbers of ports.
pub fn generate_num_getters(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
    port_name: &dyn Fn(&PortInstance) -> String,
    num_getter_name: &dyn Fn(&PortInstance) -> String,
    ioe: InternalOrExternal,
) -> Vec<ClassMember> {
    let constant_prefix = match ioe {
        InternalOrExternal::Internal => String::new(),
        InternalOrExternal::External => format!("{}::", c.component_class_name),
    };
    c.get_port_members_with_guard(
        ports,
        |p| {
            let name = port_name(p);
            vec![lines_class_member(
                flines!(
                    "
                    |//! Get the number of {name} ports
                    |//!
                    |//! \\return The number of {name} ports
                    |static constexpr FwIndexType {}() {{
                    |  return {constant_prefix}{};
                    |}}
                    |",
                    num_getter_name(p),
                    num_ports_constant_name(p)
                ),
                LinesOutput::Hpp,
            )]
        },
        LinesOutput::Hpp,
    )
}

fn get_num_getters(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    let direction = get_port_list_direction_string(ports);
    let kind = get_port_list_type_string(ports);
    add_access_tag_and_comment(
        "protected",
        &format!("Getters for numbers of {kind} {direction} ports"),
        generate_num_getters(
            c,
            ports,
            &|p| format!("{} {}", p.get_unqualified_name(), port_direction_string(p)),
            &port_num_getter_name,
            InternalOrExternal::Internal,
        ),
        LinesOutput::Hpp,
        None,
    )
}

fn get_variables(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    let direction = get_port_list_direction_string(ports);
    let variable = |p: &PortInstance| {
        let port_direction: Direction = p
            .get_direction()
            .unwrap_or_else(|| internal_error("port instance has a direction"));
        let type_name = c.get_qualified_port_type_name(p, port_direction);
        flines!(
            "
            |//! {} port {}
            |{type_name} {}[{}];
            |",
            capitalize(port_direction_string(p)),
            p.get_unqualified_name(),
            port_variable_name(p),
            num_ports_constant_name(p)
        )
    };
    wrap_class_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS",
        add_access_tag_and_comment(
            "private",
            &format!(
                "{} {direction} ports",
                capitalize(get_port_list_type_string(ports))
            ),
            c.get_port_members_with_guard(
                ports,
                |p| vec![lines_class_member(variable(p), LinesOutput::Hpp)],
                LinesOutput::Hpp,
            ),
            LinesOutput::Hpp,
            None,
        ),
        LinesOutput::Hpp,
    )
}
