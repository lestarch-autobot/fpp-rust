//! Writes an FPP value as a C++ expression (`ValueCppWriter.scala`).

use crate::cpp_writer_state::CppWriterState;
use crate::type_cpp_writer;
use fpp_analysis::semantics::{
    AnonArrayValue, AnonStructType, AnonStructValue, ArrayType, ArrayValue, EnumConstantValue,
    EnumType, StructType, StructValue, Type as FppType, Value, VectorType, VectorValue,
    java_double_to_string,
};
use fpp_ast::FloatKind;
use std::sync::Arc;

/// Write a value as a C++ expression.
pub fn write(s: &CppWriterState, v: &Value) -> String {
    let type_name = || type_cpp_writer::get_name(s, &v.get_type());
    match v {
        Value::AbsType(_) => format!("{}()", type_name()),
        Value::Array(array) => {
            let first = array
                .anon_array
                .get(0)
                .expect("an array value has an element");
            // An array of equal elements is constructed from one element
            let args = if all_elements_equal(&array.anon_array) {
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
            let digits = java_double_to_string(float.decimal_value());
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
        Value::Vector(vector) => {
            let elements: Vec<String> = vector.elements.iter().map(|e| write(s, e)).collect();
            format!("{}({{{}}})", type_name(), elements.join(", "))
        }
        Value::AnonArray(_) | Value::AnonStruct(_) | Value::AnonVector(_) => {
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

/// Whether two values are equal, as the values of the reference are: the
/// structural equality of Scala case classes.
///
/// A value carries its type, and a type carries the default value that
/// `FinalizeTypeDefs` computes. A value that was computed before its type
/// was finalized therefore differs from the same value computed after: for
/// example, a struct `{ x = E.X }` written in the model differs from the
/// default value of the struct type, although both print the same.
///
/// One object equals itself, as in Scala, without a comparison of its parts:
/// default values share their members, so a comparison of the parts of a
/// chain of nested struct types would visit 2^n values.
pub fn equal(v1: &Value, v2: &Value) -> bool {
    let _call = compared::Call::begin();
    equal_values(v1, v2)
}

/// The pairs of element lists and of member maps that one call of [`equal`]
/// has already compared, by their places in memory.
///
/// Values share their parts, but two values that are equal need not share
/// them (an array expression `[c, c]` converted to an array type holds two
/// conversions of `c`): without this, a chain of n such constants is
/// compared in 2^n steps, as in the reference. Both values are borrowed for
/// the whole call and the table is emptied when it returns, so no address
/// in it outlives its object.
mod compared {
    use std::cell::RefCell;
    use std::collections::HashMap;

    #[derive(Default)]
    struct Table {
        depth: usize,
        pairs: HashMap<(usize, usize), bool>,
    }

    thread_local! {
        static TABLE: RefCell<Table> = RefCell::default();
    }

    pub(super) struct Call;

    impl Call {
        pub(super) fn begin() -> Call {
            TABLE.with_borrow_mut(|table| table.depth += 1);
            Call
        }
    }

    impl Drop for Call {
        fn drop(&mut self) {
            TABLE.with_borrow_mut(|table| {
                table.depth -= 1;
                if table.depth == 0 {
                    table.pairs = HashMap::new();
                }
            });
        }
    }

    /// Whether the objects at `a` and `b` are equal, found by `equal` the
    /// first time in this call
    pub(super) fn once(a: usize, b: usize, equal: impl FnOnce() -> bool) -> bool {
        let _call = Call::begin();
        if let Some(known) = TABLE.with_borrow(|table| table.pairs.get(&(a, b)).copied()) {
            return known;
        }
        let found = equal();
        TABLE.with_borrow_mut(|table| table.pairs.insert((a, b), found));
        found
    }
}

fn equal_values(v1: &Value, v2: &Value) -> bool {
    match (v1, v2) {
        (Value::PrimitiveInteger(a), Value::PrimitiveInteger(b)) => {
            a.value == b.value && a.kind == b.kind
        }
        (Value::Integer(a), Value::Integer(b)) => a.0 == b.0,
        (Value::Float(a), Value::Float(b)) => a.value == b.value && a.kind == b.kind,
        (Value::Boolean(a), Value::Boolean(b)) => a.0 == b.0,
        (Value::String(a), Value::String(b)) => a.0 == b.0,
        (Value::AbsType(a), Value::AbsType(b)) => a.ty.node.node_id == b.ty.node.node_id,
        (Value::EnumConstant(a), Value::EnumConstant(b)) => equal_enum_constants(a, b),
        (Value::AnonArray(a), Value::AnonArray(b)) => equal_anon_arrays(a, b),
        (Value::Array(a), Value::Array(b)) => equal_arrays(a, b),
        (Value::Vector(a), Value::Vector(b)) => equal_vectors(a, b),
        (Value::AnonStruct(a), Value::AnonStruct(b)) => equal_anon_structs(a, b),
        (Value::Struct(a), Value::Struct(b)) => equal_structs(a, b),
        _ => false,
    }
}

fn equal_options<T>(a: &Option<T>, b: &Option<T>, equal: impl Fn(&T, &T) -> bool) -> bool {
    match (a, b) {
        (Some(a), Some(b)) => equal(a, b),
        (None, None) => true,
        _ => false,
    }
}

fn equal_enum_constants(a: &EnumConstantValue, b: &EnumConstantValue) -> bool {
    a.value == b.value && equal_enum_types(&a.ty, &b.ty)
}

/// Whether the elements of an array value are all equal. An array that is
/// one repeated element (the default value of an array type) is not
/// compared element by element: nested, that is the product of the sizes.
pub fn all_elements_equal(array: &AnonArrayValue) -> bool {
    if array.repeated_element().is_some() {
        return true;
    }
    let mut elements = array.iter();
    match elements.next() {
        Some(first) => elements.all(|element| equal(element, first)),
        None => true,
    }
}

fn equal_anon_arrays(a: &AnonArrayValue, b: &AnonArrayValue) -> bool {
    if a.same_elements(b) {
        return true;
    }
    match (a.storage(), b.storage()) {
        (Some(x), Some(y)) => compared::once(x, y, || equal_elements(a, b)),
        _ => equal_elements(a, b),
    }
}

fn equal_elements(a: &AnonArrayValue, b: &AnonArrayValue) -> bool {
    a.len() == b.len()
        && match (a.repeated_element(), b.repeated_element()) {
            (Some(x), Some(y)) => equal(x, y),
            _ => a.iter().zip(b.iter()).all(|(a, b)| equal(a, b)),
        }
        && equal_options(&a.scalar, &b.scalar, |a, b| equal(a, b))
}

fn equal_arrays(a: &ArrayValue, b: &ArrayValue) -> bool {
    equal_anon_arrays(&a.anon_array, &b.anon_array) && equal_array_types(&a.ty, &b.ty)
}

fn equal_vectors(a: &VectorValue, b: &VectorValue) -> bool {
    equal_anon_arrays(&a.elements, &b.elements) && equal_vector_types(&a.ty, &b.ty)
}

fn equal_anon_structs(a: &AnonStructValue, b: &AnonStructValue) -> bool {
    Arc::ptr_eq(&a.members, &b.members)
        || compared::once(
            Arc::as_ptr(&a.members) as usize,
            Arc::as_ptr(&b.members) as usize,
            || {
                a.members.len() == b.members.len()
                    && a.members
                        .iter()
                        .all(|(name, v)| b.members.get(name).is_some_and(|w| equal(v, w)))
            },
        )
}

fn equal_structs(a: &StructValue, b: &StructValue) -> bool {
    equal_anon_structs(&a.anon_struct, &b.anon_struct) && equal_struct_types(&a.ty, &b.ty)
}

fn equal_enum_types(a: &EnumType, b: &EnumType) -> bool {
    std::ptr::eq(a, b)
        || a.node.node_id == b.node.node_id
            && a.rep_type == b.rep_type
            && equal_options(&a.default, &b.default, equal_enum_constants)
}

// The format of an array and the formats of the members of a struct follow
// from the definition, so two types of the same definition can only differ
// in whether they have been computed yet.
fn equal_array_types(a: &ArrayType, b: &ArrayType) -> bool {
    std::ptr::eq(a, b)
        || a.node.node_id == b.node.node_id
            && a.anon_array.size == b.anon_array.size
            && equal_types(&a.anon_array.elt_type, &b.anon_array.elt_type)
            && equal_options(&a.default, &b.default, equal_arrays)
            && a.format.is_some() == b.format.is_some()
}

fn equal_vector_types(a: &VectorType, b: &VectorType) -> bool {
    std::ptr::eq(a, b)
        || a.node.node_id == b.node.node_id
            && a.max_size == b.max_size
            && equal_types(a.elt_type(), b.elt_type())
            && equal_options(&a.default, &b.default, equal_vectors)
            && a.format.is_some() == b.format.is_some()
}

fn equal_struct_types(a: &StructType, b: &StructType) -> bool {
    std::ptr::eq(a, b)
        || a.node.node_id == b.node.node_id
            && equal_anon_struct_types(&a.anon_struct, &b.anon_struct)
            && equal_options(&a.default, &b.default, equal_structs)
            && a.sizes == b.sizes
            && a.formats.len() == b.formats.len()
            && a.formats.keys().all(|name| b.formats.contains_key(name))
}

fn equal_anon_struct_types(a: &AnonStructType, b: &AnonStructType) -> bool {
    a.members.len() == b.members.len()
        && a.members
            .iter()
            .all(|(name, t)| b.get_member(name).is_some_and(|u| equal_types(t, u)))
}

fn equal_types(a: &FppType, b: &FppType) -> bool {
    // As the `equals` of a Scala case class: one object equals itself
    if std::ptr::eq(a, b) {
        return true;
    }
    match (a, b) {
        (FppType::PrimitiveInt(a), FppType::PrimitiveInt(b)) => a == b,
        (FppType::Float(a), FppType::Float(b)) => a == b,
        (FppType::String(a), FppType::String(b)) => a == b,
        (FppType::Boolean, FppType::Boolean) | (FppType::Integer, FppType::Integer) => true,
        (FppType::Abs(a), FppType::Abs(b)) => a.node.node_id == b.node.node_id,
        (FppType::Alias(a), FppType::Alias(b)) => {
            a.node.node_id == b.node.node_id && equal_types(&a.alias_type, &b.alias_type)
        }
        (FppType::Array(a), FppType::Array(b)) => equal_array_types(a, b),
        (FppType::Vector(a), FppType::Vector(b)) => equal_vector_types(a, b),
        (FppType::AnonArray(a), FppType::AnonArray(b)) => {
            a.size == b.size && equal_types(&a.elt_type, &b.elt_type)
        }
        (FppType::Enum(a), FppType::Enum(b)) => equal_enum_types(a, b),
        (FppType::Struct(a), FppType::Struct(b)) => equal_struct_types(a, b),
        (FppType::AnonStruct(a), FppType::AnonStruct(b)) => equal_anon_struct_types(a, b),
        _ => false,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use fpp_analysis::Analysis;
    use fpp_analysis::semantics::{
        BooleanValue, FloatValue, IntegerValue, PrimitiveIntegerValue, StringValue,
    };
    use fpp_ast::IntegerKind;

    fn written(v: Value) -> String {
        let mut a = Analysis::new();
        write(&CppWriterState::new(&mut a), &v)
    }

    fn float(value: f64, kind: FloatKind) -> Value {
        Value::Float(FloatValue { value, kind })
    }

    #[test]
    fn scalars_are_written_as_cpp_literals() {
        assert_eq!(written(Value::Boolean(BooleanValue(true))), "true");
        assert_eq!(written(Value::Integer(IntegerValue((-12).into()))), "-12");
        let primitive = PrimitiveIntegerValue {
            value: 255.into(),
            kind: IntegerKind::U8,
        };
        assert_eq!(written(Value::PrimitiveInteger(primitive)), "255");
    }

    #[test]
    fn floats_are_written_as_java_writes_doubles() {
        assert_eq!(written(float(1.0, FloatKind::F64)), "1.0");
        assert_eq!(written(float(1.0e10, FloatKind::F64)), "1.0E10");
        assert_eq!(written(float(5e-324, FloatKind::F64)), "4.9E-324");
        assert_eq!(written(float(0.5, FloatKind::F32)), "0.5f");
    }

    #[test]
    fn strings_escape_backslashes_quotes_and_newlines() {
        let string = Value::String(StringValue("a\\b\"c\nd".into()));
        assert_eq!(written(string), r#"Fw::String("a\\b\"c\nd")"#);
    }

    #[test]
    fn equality_compares_values_and_their_types() {
        let one = Value::Integer(IntegerValue(1.into()));
        assert!(equal(&one, &Value::Integer(IntegerValue(1.into()))));
        assert!(!equal(&one, &Value::Integer(IntegerValue(2.into()))));
        assert!(!equal(&one, &float(1.0, FloatKind::F64)));
        assert!(!equal(
            &float(1.0, FloatKind::F32),
            &float(1.0, FloatKind::F64)
        ));
    }
}
