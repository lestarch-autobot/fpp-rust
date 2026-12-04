//! The input port class of a port (`InputPortClassWriter.scala`).

use super::port_cpp_writer_utils::{
    PortCppWriterUtils, default_constructor, get_serializer_param_names,
    linear_buffer_function_param,
};
use crate::cpp_doc::{Class, ClassMember, Function, LinesOutput, Param, Type};
use crate::formal_params_cpp_writer;
use crate::utils::{
    add_access_tag_and_comment, comma_prefix, function, lines_class_member,
    wrap_class_members_in_if_directive,
};
use fpp_codegen::{Line, add_separators, indent_in, line, lines};

/// The input port class, which calls a handler function of a component.
pub(super) fn write(u: &PortCppWriterUtils) -> Class {
    Class {
        comment: Some(format!("Input {} port\n{}", u.port_name, u.port_annotation)),
        name: u.input_port_class_name.clone(),
        superclass_decls: Some("public Fw::InputPortBase".to_string()),
        members: [
            get_public_type_members(u),
            get_public_constructor_members(u),
            get_public_function_members(u),
            get_private_function_members(u),
            get_private_variable_members(u),
        ]
        .concat(),
        is_final: false,
    }
}

/// The members of the serializer appended to a comma-separated list.
fn append_serializer_param_names(u: &PortCppWriterUtils) -> String {
    comma_prefix(&get_serializer_param_names(u.port_params).join(", "))
}

fn get_add_call_comp_function() -> Function {
    function(
        "Register a component",
        "addCallComp",
        vec![
            Param::new(Type::new("Fw::PassiveComponentBase*"), "callComp")
                .with_comment("The containing component"),
            Param::new(Type::new("CompFuncPtr"), "funcPtr")
                .with_comment("The port callback function"),
        ],
        "void",
        lines(
            "FW_ASSERT(callComp != nullptr);
            |FW_ASSERT(funcPtr != nullptr);
            |
            |this->m_comp = callComp;
            |this->m_func = funcPtr;
            |this->m_connObj = callComp;",
        ),
    )
}

fn get_comp_func_params(u: &PortCppWriterUtils) -> Vec<Line> {
    let mut params = vec![
        line("Fw::PassiveComponentBase* callComp"),
        line("FwIndexType portNum"),
    ];
    params.extend(u.port_params.iter().map(|param| {
        let t = formal_params_cpp_writer::get_formal_param_type(u.s, param, "Fw::StringBase");
        line(format!("{} {}", t.hpp_type, param.name.data))
    }));
    add_separators(",", params)
}

fn get_comp_func_type(u: &PortCppWriterUtils) -> ClassMember {
    let mut content = lines(&format!(
        "
        |//! The port callback function type
        |typedef {} (*CompFuncPtr)(",
        u.return_type
    ));
    content.extend(get_comp_func_params(u).into_iter().map(indent_in));
    content.extend(lines(");"));
    lines_class_member(content, LinesOutput::Hpp)
}

fn get_init_function() -> Function {
    function(
        "Initialization function",
        "init",
        Vec::new(),
        "void",
        lines("Fw::InputPortBase::init();"),
    )
}

fn get_invoke_function(u: &PortCppWriterUtils) -> Function {
    function(
        "Invoke a port interface",
        "invoke",
        u.port_function_params.clone(),
        &u.return_type,
        lines(&format!(
            "#if FW_PORT_TRACING == 1
            |this->trace();
            |#endif
            |
            |FW_ASSERT(this->m_comp != nullptr);
            |FW_ASSERT(this->m_func != nullptr);
            |
            |return this->m_func(this->m_comp, this->m_portNum{});",
            u.append_param_names()
        )),
    )
}

fn get_invoke_serial_function(u: &PortCppWriterUtils) -> Function {
    function(
        "Invoke the port with serialized arguments\n\\return The serialize status",
        "invokeSerial",
        vec![linear_buffer_function_param()],
        "Fw::SerializeStatus",
        if u.has_return_type {
            write_invoke_serial_body_non_void()
        } else {
            write_invoke_serial_body_void(u)
        },
    )
}

fn get_private_function_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        &format!("Private member functions for {}", u.input_port_class_name),
        wrap_class_members_in_if_directive(
            "#if FW_PORT_SERIALIZATION == 1",
            vec![ClassMember::Function(get_invoke_serial_function(u))],
            LinesOutput::Both,
        ),
        LinesOutput::Both,
        None,
    )
}

fn get_private_variable_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let content = lines(
        "
        |//! The pointer to the port callback function
        |CompFuncPtr m_func;",
    );
    add_access_tag_and_comment(
        "private",
        &format!("Private member variables for {}", u.input_port_class_name),
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}

fn get_public_constructor_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let initializers = vec![
        "Fw::InputPortBase()".to_string(),
        "m_func(nullptr)".to_string(),
    ];
    add_access_tag_and_comment(
        "public",
        &format!("Public constructors for {}", u.input_port_class_name),
        vec![ClassMember::Constructor(default_constructor(initializers))],
        LinesOutput::Both,
        None,
    )
}

fn get_public_function_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        &format!("Public member functions for {}", u.input_port_class_name),
        vec![
            ClassMember::Function(get_init_function()),
            ClassMember::Function(get_add_call_comp_function()),
            ClassMember::Function(get_invoke_function(u)),
        ],
        LinesOutput::Both,
        None,
    )
}

fn get_public_type_members(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        &format!("Public types for {}", u.input_port_class_name),
        vec![get_comp_func_type(u)],
        LinesOutput::Hpp,
        None,
    )
}

fn write_invoke_serial_body_non_void() -> Vec<Line> {
    lines(
        "// For ports with a return type, invokeSerial is not used
        |(void) _buffer;
        |
        |FW_ASSERT(false);
        |return Fw::FW_SERIALIZE_OK;",
    )
}

fn write_invoke_serial_body_void(u: &PortCppWriterUtils) -> Vec<Line> {
    let deserialization = if u.has_params() {
        lines(&format!(
            "
            |{} _serializer;
            |Fw::SerializeStatus _status = _serializer.deserializePortArgs(_buffer);
            |if (_status != Fw::FW_SERIALIZE_OK) {{
            |  return _status;
            |}}",
            u.port_serializer_name
        ))
    } else {
        lines(
            "
            |(void) _buffer;",
        )
    };
    [
        lines(
            "#if FW_PORT_TRACING == 1
            |this->trace();
            |#endif
            |
            |FW_ASSERT(this->m_comp != nullptr);
            |FW_ASSERT(this->m_func != nullptr);",
        ),
        deserialization,
        lines(&format!(
            "
            |this->m_func(this->m_comp, this->m_portNum{});
            |
            |return Fw::FW_SERIALIZE_OK;",
            append_serializer_param_names(u)
        )),
    ]
    .concat()
}
