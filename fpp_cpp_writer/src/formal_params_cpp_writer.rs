//! Formal parameters as C++ parameters (`FormalParamsCppWriter.scala`).

use crate::annotation_cpp_writer;
use crate::cpp_doc::{Param, Type};
use crate::cpp_writer_state::{CppWriterState, is_primitive};
use crate::type_cpp_writer;
use fpp_ast::{AstNode, FormalParam, FormalParamKind};

/// Writes a list of formal parameters as C++ function parameters; `str_name`
/// is the C++ type of a string parameter.
pub fn write(s: &CppWriterState, params: &[FormalParam], str_name: &str) -> Vec<Param> {
    params
        .iter()
        .map(|param| Param {
            t: get_formal_param_type(s, param, str_name),
            name: param.name.data.clone(),
            comment: annotation_cpp_writer::as_string_opt(param),
            default: None,
        })
        .collect()
}

/// The C++ type of a formal parameter: a reference for a `ref` parameter,
/// a value for a primitive parameter, and a reference to const otherwise.
pub fn get_formal_param_type(s: &CppWriterState, param: &FormalParam, str_name: &str) -> Type {
    let t = &s.a.type_map[&param.type_name.id()];
    let type_name = type_cpp_writer::get_name_with_string_type(s, t, str_name);
    Type::new(match param.kind {
        FormalParamKind::Ref => format!("{type_name}&"),
        FormalParamKind::Value if is_primitive(t) => type_name,
        FormalParamKind::Value => format!("const {type_name}&"),
    })
}
