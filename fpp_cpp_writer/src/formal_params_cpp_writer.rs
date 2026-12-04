//! Writes formal parameters as C++ function parameters
//! (`FormalParamsCppWriter.scala`).

use crate::annotation_cpp_writer;
use crate::cpp_doc::{Param, Type as CppType};
use crate::cpp_writer_state::{CppWriterState, is_primitive};
use crate::type_cpp_writer;
use fpp_ast::{AstNode, FormalParam, FormalParamKind};

/// The formal parameters as function parameters; `string_type_name` is the
/// C++ name of string types.
pub fn write(s: &CppWriterState, params: &[FormalParam], string_type_name: &str) -> Vec<Param> {
    params
        .iter()
        .map(|param| Param {
            t: get_formal_param_type(s, param, string_type_name),
            name: param.name.data.clone(),
            comment: annotation_cpp_writer::as_string_opt(param),
            default: None,
        })
        .collect()
}

/// The C++ type of a formal parameter: a reference for `ref`, a value for a
/// primitive type, and a constant reference otherwise.
pub fn get_formal_param_type(
    s: &CppWriterState,
    param: &FormalParam,
    string_type_name: &str,
) -> CppType {
    let t = &s.a.type_map[&param.type_name.id()];
    let type_name = type_cpp_writer::get_name_with_string_type(s, t, string_type_name);
    CppType::new(match param.kind {
        FormalParamKind::Ref => format!("{type_name}&"),
        FormalParamKind::Value if is_primitive(t) => type_name,
        FormalParamKind::Value => format!("const {type_name}&"),
    })
}
