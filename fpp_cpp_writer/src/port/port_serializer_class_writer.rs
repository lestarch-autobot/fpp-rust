//! The serializer class of a port (`PortSerializerClassWriter.scala`).

use super::port_cpp_writer_utils::{
    PortCppWriterUtils, default_constructor, serial_buffer_function_param,
};
use crate::cpp_doc::{Class, ClassMember, Function, LinesOutput, SvQualifier};
use crate::utils::{
    add_access_tag_and_comment, function, get_buffer_name, lines_class_member, write_string_size,
};
use fpp_analysis::semantics::Type as FppType;
use fpp_ast::FormalParam;
use fpp_codegen::{Line, line, lines};

/// The serializer class, which serializes the arguments of the port into a
/// buffer and deserializes them into its members.
pub(super) fn write(u: &PortCppWriterUtils) -> Class {
    Class {
        comment: Some(format!(
            "Serializer for {} port\n{}",
            u.port_name, u.port_annotation
        )),
        name: u.port_serializer_name.clone(),
        superclass_decls: None,
        members: [
            get_public_constructors(u),
            get_public_member_functions(u),
            get_public_static_functions(u),
            get_private_member_variables(u),
            get_public_member_variables(u),
        ]
        .concat(),
        is_final: false,
    }
}

/// The code that applies a function of the serial buffer to each parameter.
fn write_for_params(u: &PortCppWriterUtils, call: impl Fn(&str) -> String) -> Vec<Line> {
    let mut body = lines("Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;");
    for param in u.port_params {
        body.extend(lines(&format!(
            "if (_status == Fw::FW_SERIALIZE_OK) {{
            |  _status = _buffer.{};
            |}}",
            call(&param.name.data)
        )));
    }
    body.extend(lines("return _status;"));
    body
}

fn get_deserialize_function(u: &PortCppWriterUtils) -> Function {
    function(
        "Deserialze port arguments into members",
        "deserializePortArgs",
        vec![serial_buffer_function_param()],
        "Fw::SerializeStatus",
        write_for_params(u, |name| format!("deserializeTo(m_{name})")),
    )
}

fn get_serialize_function(u: &PortCppWriterUtils) -> Function {
    let mut params = u.port_function_params.clone();
    params.push(serial_buffer_function_param());
    Function {
        sv_qualifier: SvQualifier::Static,
        ..function(
            "Serialize port arguments into a buffer",
            "serializePortArgs",
            params,
            "Fw::SerializeStatus",
            write_for_params(u, |name| format!("serializeFrom({name})")),
        )
    }
}

fn get_param_variable(u: &PortCppWriterUtils, param: &FormalParam) -> Line {
    let name = &param.name.data;
    if u.is_string_param(param) {
        line(format!("Fw::ExternalString m_{name};"))
    } else {
        line(format!("{} m_{name};", u.param_type_name(param)))
    }
}

fn get_string_buffer(u: &PortCppWriterUtils, param: &FormalParam) -> Vec<Line> {
    match &*crate::cpp_writer_state::representation_type(u.param_type(param)) {
        FppType::String(size) => lines(&format!(
            "char m_{}[Fw::StringBase::BUFFER_SIZE({})];",
            get_buffer_name(&param.name.data),
            write_string_size(u.s, size)
        )),
        _ => Vec::new(),
    }
}

fn write_initializer(u: &PortCppWriterUtils, param: &FormalParam) -> String {
    let name = &param.name.data;
    if u.is_string_param(param) {
        let buffer_name = get_buffer_name(name);
        format!("m_{name}(m_{buffer_name}, sizeof m_{buffer_name})")
    } else {
        format!("m_{name}()")
    }
}

fn get_private_member_variables(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let members = if u.has_string_params {
        let mut content = vec![Line::blank()];
        content.extend(
            u.port_params
                .iter()
                .flat_map(|param| get_string_buffer(u, param)),
        );
        vec![lines_class_member(content, LinesOutput::Hpp)]
    } else {
        Vec::new()
    };
    add_access_tag_and_comment(
        "private",
        &format!("Private member variables for {}", u.port_serializer_name),
        members,
        LinesOutput::Hpp,
        None,
    )
}

fn get_public_constructors(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let initializers = u
        .port_params
        .iter()
        .map(|param| write_initializer(u, param))
        .collect();
    add_access_tag_and_comment(
        "public",
        &format!("Public constructors for {}", u.port_serializer_name),
        vec![ClassMember::Constructor(default_constructor(initializers))],
        LinesOutput::Both,
        None,
    )
}

fn get_public_member_functions(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        &format!("Public member functions for {}", u.port_serializer_name),
        vec![ClassMember::Function(get_deserialize_function(u))],
        LinesOutput::Both,
        None,
    )
}

fn get_public_member_variables(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let mut content = vec![Line::blank()];
    content.extend(
        u.port_params
            .iter()
            .map(|param| get_param_variable(u, param)),
    );
    add_access_tag_and_comment(
        "public",
        &format!("Public member variables for {}", u.port_serializer_name),
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}

fn get_public_static_functions(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        &format!("Public static functions for {}", u.port_serializer_name),
        vec![ClassMember::Function(get_serialize_function(u))],
        LinesOutput::Both,
        None,
    )
}
