//! The internal ports of a component base class
//! (`ComponentInternalPort.scala`).

use super::message_type::MessageType;
use super::utils::*;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::{ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::utils::add_access_tag_and_comment;
use fpp_analysis::semantics::PortInstance;
use fpp_codegen::{Line, intersperse_blank_lines};

/// The overflow hooks, handlers and handler base functions of the internal
/// ports.
pub fn get_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [get_overflow_hooks(c), get_handlers(c), get_handler_bases(c)].concat()
}

fn get_overflow_hooks(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Hooks for internal ports
        |
        |Each of these functions is invoked just before dropping a message
        |on the corresponding internal port. You should override them to provide
        |specific drop behavior.
        |",
        c.internal_hook_ports
            .iter()
            .map(|p| {
                let name = p.get_unqualified_name();
                function_class_member(
                    Some(format!("Overflow hook for async input port {name}")),
                    input_overflow_hook_name(name, MessageType::Port),
                    c.get_port_function_params(p),
                    CppType::new("void"),
                    vec![],
                    SvQualifier::PureVirtual,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_handlers(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Internal interface handlers",
        c.internal_ports
            .iter()
            .map(|p| {
                let name = p.get_unqualified_name();
                function_class_member(
                    Some(format!("Internal interface handler for {name}")),
                    internal_interface_handler_name(name),
                    c.get_port_function_params(p),
                    CppType::new("void"),
                    vec![],
                    SvQualifier::PureVirtual,
                )
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn get_handler_bases(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Internal interface base-class functions",
        c.internal_ports
            .iter()
            .map(|p| {
                let name = p.get_unqualified_name();
                function_class_member(
                    Some(format!("Internal interface base-class function for {name}")),
                    format!("{name}_internalInterfaceInvoke"),
                    c.get_port_function_params(p),
                    CppType::new("void"),
                    write_handler_base_body(c, p),
                    SvQualifier::NonSv,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn write_handler_base_body(c: &ComponentCppWriterUtils, p: &PortInstance) -> Vec<Line> {
    let PortInstance::Internal(internal) = p else {
        internal_error("not an internal port");
    };
    intersperse_blank_lines(vec![
        flines!(
            "ComponentIpcSerializableBuffer msg;
            |Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
            |
            |// Serialize the message ID
            |_status = msg.serializeFrom(static_cast<FwEnumStoreType>({}));
            |FW_ASSERT (
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |
            |// Fake port number to make message dequeue work
            |_status = msg.serializeFrom(static_cast<FwIndexType>(0));
            |FW_ASSERT (
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |",
            internal_port_cpp_constant_name(p)
        ),
        intersperse_blank_lines(
            c.get_port_param_names(p)
                .iter()
                .map(|n| {
                    flines!(
                        "_status = msg.serializeFrom({n});
                        |FW_ASSERT(
                        |  _status == Fw::FW_SERIALIZE_OK,
                        |  static_cast<FwAssertArgType>(_status)
                        |);
                        |"
                    )
                })
                .collect(),
        ),
        c.write_send_message_logic(
            "msg",
            &internal.queue_full,
            internal.priority.as_ref(),
            MessageType::Port,
            p.get_unqualified_name(),
            &c.get_port_function_params(p),
        ),
    ])
}
