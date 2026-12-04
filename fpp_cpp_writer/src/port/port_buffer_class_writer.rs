//! The buffer class of a port (`PortBufferClassWriter.scala`).

use super::port_cpp_writer_utils::PortCppWriterUtils;
use crate::cpp_doc::{Class, ClassMember, LinesOutput};
use crate::utils::{
    add_access_tag_and_comment, lines_class_member, write_static_serialized_size_expr, write_sum,
};
use fpp_codegen::{Line, indent_in, lines};

/// The buffer class, which holds the serialized arguments of the port.
pub(super) fn write(u: &PortCppWriterUtils) -> Class {
    Class {
        comment: Some(format!(
            "Serialization buffer for {} port\n{}",
            u.port_name, u.port_annotation
        )),
        name: u.port_buffer_name.clone(),
        superclass_decls: Some("public Fw::LinearBufferBase".to_string()),
        members: [
            get_public_constants(u),
            get_public_member_functions(u),
            get_private_member_variables(u),
        ]
        .concat(),
        is_final: false,
    }
}

fn get_private_member_variables(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let members = if u.has_params() {
        let mut content = vec![Line::blank()];
        content.extend(lines("U8 m_buff[CAPACITY];"));
        vec![lines_class_member(content, LinesOutput::Hpp)]
    } else {
        Vec::new()
    };
    add_access_tag_and_comment(
        "private",
        "Private member variables",
        members,
        LinesOutput::Hpp,
        None,
    )
}

fn get_public_constants(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    let mut content = lines(
        "
        |//! The buffer capacity. This is the sum of the static serialized
        |//! sizes of the port arguments.
        |static constexpr FwSizeType CAPACITY =",
    );
    content.extend(write_buffer_capacity(u).into_iter().map(indent_in));
    add_access_tag_and_comment(
        "public",
        &format!("Public constants for {}", u.port_buffer_name),
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}

fn get_public_member_functions(u: &PortCppWriterUtils) -> Vec<ClassMember> {
    // LinearBufferBase has no default constructor. A port without parameters
    // has no storage to forward to it.
    let base_init = if u.has_params() {
        "Fw::LinearBufferBase(m_buff, CAPACITY)"
    } else {
        "Fw::LinearBufferBase(nullptr, 0)"
    };
    let content = lines(&format!(
        "
        |//! Constructor
        |{}() : {base_init} {{
        |
        |}}",
        u.port_buffer_name
    ));
    add_access_tag_and_comment(
        "public",
        &format!("Public member functions for {}", u.port_buffer_name),
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}

fn write_buffer_capacity(u: &PortCppWriterUtils) -> Vec<Line> {
    let sizes: Vec<String> = u
        .port_params
        .iter()
        .map(|param| {
            write_static_serialized_size_expr(u.s, u.param_type(param), &u.param_type_name(param))
        })
        .collect();
    write_sum(&sizes, "0", "+", ";")
}
