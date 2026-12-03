//! Writes an FPP type as a C++ type name (`TypeCppWriter.scala`).

use crate::cpp_writer_state::CppWriterState;
use fpp_analysis::semantics::{Symbol, Type};
use std::sync::Arc;

/// The C++ name of string types where no other name is asked for.
pub const DEFAULT_STRING_TYPE_NAME: &str = "Fw::StringBase";

/// The C++ name of a type; a string type is `Fw::StringBase`.
pub fn get_name(s: &CppWriterState, t: &Arc<Type>) -> String {
    get_name_with_string_type(s, t, DEFAULT_STRING_TYPE_NAME)
}

/// The C++ name of a type, with the given name for string types. An alias
/// of a string type is written as the string type, because the C++ type of
/// a string depends on where it is used.
pub fn get_name_with_string_type(
    s: &CppWriterState,
    t: &Arc<Type>,
    string_type_name: &str,
) -> String {
    match &**t {
        Type::Abs(abs) => s.write_symbol(&Symbol::AbsType(abs.node.clone())),
        Type::Alias(alias) => match *Type::underlying_type(t) {
            Type::String(_) => string_type_name.to_string(),
            _ => s.write_symbol(&Symbol::AliasType(alias.node.clone())),
        },
        Type::Array(array) => s.write_symbol(&Symbol::ArrayType(array.node.clone())),
        Type::Boolean => "bool".to_string(),
        Type::Enum(e) => s.write_symbol(&Symbol::EnumType(e.node.clone())),
        Type::Float(kind) => kind.to_string(),
        Type::PrimitiveInt(kind) => kind.to_string(),
        Type::String(_) => string_type_name.to_string(),
        Type::Struct(st) => s.write_symbol(&Symbol::StructType(st.node.clone())),
        Type::Integer | Type::AnonArray(_) | Type::AnonStruct(_) => {
            panic!("internal error: type {t} has no C++ name")
        }
    }
}
