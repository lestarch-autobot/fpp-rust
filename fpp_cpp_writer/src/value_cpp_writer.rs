//! Writes an FPP value as a C++ expression (`ValueCppWriter.scala`).

use crate::cpp_writer_state::CppWriterState;
use crate::type_cpp_writer;
use fpp_analysis::semantics::{StructValue, Value, java_double_to_string};
use fpp_ast::FloatKind;

/// Write a value as a C++ expression.
pub fn write(s: &CppWriterState, v: &Value) -> String {
    let type_name = || type_cpp_writer::get_name(s, &v.get_type());
    match v {
        Value::AbsType(_) => format!("{}()", type_name()),
        Value::Array(array) => {
            let mut elements = array.anon_array.iter();
            let first = elements.next().expect("an array value has an element");
            // An array of equal elements is constructed from one element
            let args = if elements.all(|element| equal(element, first)) {
                write(s, first)
            } else {
                let elements: Vec<String> = array.anon_array.iter().map(|e| write(s, e)).collect();
                format!("{{{}}}", elements.join(", "))
            };
            format!("{}({args})", type_name())
        }
        Value::Boolean(b) => b.0.to_string(),
        Value::EnumConstant(constant) => format!("{}::{}", type_name(), constant.value.0),
        Value::Float(float) => {
            let digits = java_double_to_string(float.value);
            match float.kind {
                FloatKind::F32 => format!("{digits}f"),
                FloatKind::F64 => digits,
            }
        }
        Value::Integer(integer) => integer.0.to_string(),
        Value::PrimitiveInteger(integer) => integer.value.to_string(),
        Value::String(string) => format!(
            "Fw::String(\"{}\")",
            string
                .0
                .replace('\\', "\\\\")
                .replace('"', "\\\"")
                .replace('\n', "\\n")
        ),
        Value::Struct(st) => format!("{}({})", type_name(), write_struct_members(s, st)),
        Value::AnonArray(_) | Value::AnonStruct(_) => {
            panic!("internal error: value {v} has no C++ expression")
        }
    }
}

/// Write the members of a struct value, in the order of the struct
/// definition, as a comma-separated list of C++ expressions.
pub fn write_struct_members(s: &CppWriterState, v: &StructValue) -> String {
    let members: Vec<String> =
        v.ty.node
            .members
            .iter()
            .map(|member| write(s, &v.anon_struct.members[&member.name.data]))
            .collect();
    members.join(", ")
}

/// Whether two values are equal, as the values of the reference are: same
/// kind, same type and same content.
pub fn equal(v1: &Value, v2: &Value) -> bool {
    match (v1, v2) {
        (Value::PrimitiveInteger(a), Value::PrimitiveInteger(b)) => {
            a.value == b.value && a.kind == b.kind
        }
        (Value::Integer(a), Value::Integer(b)) => a.0 == b.0,
        (Value::Float(a), Value::Float(b)) => a.value == b.value && a.kind == b.kind,
        (Value::Boolean(a), Value::Boolean(b)) => a.0 == b.0,
        (Value::String(a), Value::String(b)) => a.0 == b.0,
        (Value::AbsType(a), Value::AbsType(b)) => a.ty.node.node_id == b.ty.node.node_id,
        (Value::EnumConstant(a), Value::EnumConstant(b)) => {
            a.value == b.value && a.ty.node.node_id == b.ty.node.node_id
        }
        (Value::AnonArray(a), Value::AnonArray(b)) => equal_lists(a.iter(), b.iter()),
        (Value::Array(a), Value::Array(b)) => {
            a.ty.node.node_id == b.ty.node.node_id
                && equal_lists(a.anon_array.iter(), b.anon_array.iter())
        }
        (Value::AnonStruct(a), Value::AnonStruct(b)) => equal_members(a, b),
        (Value::Struct(a), Value::Struct(b)) => {
            a.ty.node.node_id == b.ty.node.node_id && equal_members(&a.anon_struct, &b.anon_struct)
        }
        _ => false,
    }
}

fn equal_lists<'v>(
    a: impl ExactSizeIterator<Item = &'v Value>,
    b: impl ExactSizeIterator<Item = &'v Value>,
) -> bool {
    a.len() == b.len() && a.zip(b).all(|(a, b)| equal(a, b))
}

fn equal_members(
    a: &fpp_analysis::semantics::AnonStructValue,
    b: &fpp_analysis::semantics::AnonStructValue,
) -> bool {
    a.members.len() == b.members.len()
        && a.members
            .iter()
            .all(|(name, v)| b.members.get(name).is_some_and(|w| equal(v, w)))
}
