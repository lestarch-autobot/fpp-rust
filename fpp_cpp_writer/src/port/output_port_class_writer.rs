//! The output port class of a port (`OutputPortClassWriter.scala`).

use super::port_cpp_writer_utils::{PortCppWriterUtils, default_constructor};
use crate::cpp_doc::{Class, ClassMember, Function, LinesOutput, Param, Type};
use crate::utils::{add_access_tag_and_comment, function, lines_class_member};
use fpp_codegen::{Line, lines};

/// The output port class, which invokes the input port it is connected to.
pub(super) fn write(u: &PortCppWriterUtils) -> Class {
    Class {
        comment: Some(format!(
            "Output {} port\n{}",
            u.port_name, u.port_annotation
        )),
        name: u.output_port_class_name.clone(),
        superclass_decls: Some("public Fw::OutputPortBase".to_string()),
        members: [
            get_public_constructor_members(u),
            get_public_function_members(u),
            get_private_variable_members(u),
        ]
        .concat(),
        is_final: false,
    }
}

fn get_add_call_port_function(u: &PortCppWriterUtils) -> Function {
    function(
        "Register an input port",
        "addCallPort",
        vec![
            Param::new(
                Type::new(format!("{}*", u.input_port_class_name)),
                "callPort",
            )
            .with_comment("The input port"),
        ],
        "void",
        lines(
            "FW_ASSERT(callPort != nullptr);
            |
            |this->m_port = callPort;
            |this->m_connObj = callPort;
            |
            |#if FW_PORT_SERIALIZATION == 1
            |this->m_serPort = nullptr;
            |#endif",
        ),
    )
}

fn get_init_function() -> Function {
    function(
        "Initialization function",
        "init",
        Vec::new(),
        "void",
        lines("Fw::OutputPortBase::init();"),
    )
}

fn get_invoke_function(u: &PortCppWriterUtils) -> Function {
    let return_comment = if u.has_return_type {
        "\n\\return The return value of the port handler"
    } else {
        ""
    };
    let mut body = lines(
        "#if FW_PORT_TRACING == 1
        |this->trace();
        |#endif",
    );
    body.extend(if u.has_return_type {
        write_invoke_body_non_void(u)
    } else {
        write_invoke_body_void(u)
    });
    Function {
        is_const: true,
        ..function(
            &format!("Invoke a port connection{return_comment}"),
            "invoke",
            u.port_function_params.clone(),
            &u.return_type,
            body,
        )
    }
}

fn get_private_variable_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let content = lines(&format!(
        "
        |//! The pointer to the input port
        |{}* m_port;",
        u.input_port_class_name
    ));
    add_access_tag_and_comment(
        "private",
        &format!("Private member variables for {}", u.output_port_class_name),
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}

fn get_public_constructor_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let initializers = vec![
        "Fw::OutputPortBase()".to_string(),
        "m_port(nullptr)".to_string(),
    ];
    add_access_tag_and_comment(
        "public",
        &format!("Public constructors for {}", u.output_port_class_name),
        vec![ClassMember::Constructor(default_constructor(initializers))],
        LinesOutput::Both,
        None,
    )
}

fn get_public_function_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        &format!("Public member functions for {}", u.output_port_class_name),
        vec![
            ClassMember::Function(get_init_function()),
            ClassMember::Function(get_add_call_port_function(u)),
            ClassMember::Function(get_invoke_function(u)),
        ],
        LinesOutput::Both,
        None,
    )
}

fn write_invoke_body_non_void(u: &PortCppWriterUtils) -> Vec<Line> {
    lines(&format!(
        "
        |FW_ASSERT(this->m_port != nullptr);
        |return this->m_port->invoke({});",
        u.write_param_names()
    ))
}

fn write_invoke_body_void(u: &PortCppWriterUtils) -> Vec<Line> {
    let param_names = u.write_param_names();
    let serialization = if u.has_params() {
        lines(&format!(
            "
            |  _status = {}::serializePortArgs({param_names}, _buffer);
            |  FW_ASSERT(_status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(_status));",
            u.port_serializer_name
        ))
    } else {
        Vec::new()
    };
    [
        lines(&format!(
            "
            |#if FW_PORT_SERIALIZATION
            |FW_ASSERT((this->m_port != nullptr) || (this->m_serPort != nullptr));
            |
            |if (this->m_port != nullptr) {{
            |  this->m_port->invoke({param_names});
            |}}
            |else {{
            |  Fw::SerializeStatus _status;
            |  {} _buffer;",
            u.port_buffer_name
        )),
        serialization,
        lines(&format!(
            "
            |  _status = this->m_serPort->invokeSerial(_buffer);
            |  FW_ASSERT(_status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(_status));
            |}}
            |#else
            |FW_ASSERT(this->m_port != nullptr);
            |this->m_port->invoke({param_names});
            |#endif"
        )),
    ]
    .concat()
}
