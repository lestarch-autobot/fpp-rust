//! How values print, as `Value.toString` of the reference.

use super::{
    AbsTypeValue, AnonArrayValue, AnonStructValue, ArrayValue, BooleanValue, EnumConstantValue,
    FloatValue, IntegerValue, PrimitiveIntegerValue, StringValue, StructValue, Value,
};
use crate::semantics::Type;
use crate::semantics::java_double_to_string;
use fpp_scala::collections::collection_order;
use fpp_scala::hash::string_hash;
use std::fmt;
use std::fmt::Formatter;

impl fmt::Display for Value {
    /// A value is as deep as the model nests it, so each level gets more
    /// stack where little is left ([`fpp_core::stack::grow`])
    fn fmt(&self, f: &mut Formatter<'_>) -> fmt::Result {
        fpp_core::stack::grow(|| self.fmt_level(f))
    }
}

impl Value {
    /// One level of [`fmt::Display`]
    fn fmt_level(&self, f: &mut Formatter<'_>) -> fmt::Result {
        match self {
            Value::PrimitiveInteger(PrimitiveIntegerValue { value, kind }) => {
                write!(f, "{value}: {kind:?}")
            }
            Value::AbsType(AbsTypeValue { ty }) => {
                write!(f, "value of type {}", Type::Abs(ty.clone()))
            }
            Value::Integer(IntegerValue(value)) => write!(f, "{value}"),
            Value::Float(FloatValue { value, kind }) => {
                write!(f, "{}: {kind:?}", java_double_to_string(*value))
            }
            Value::Boolean(BooleanValue(value)) => write!(f, "{value}"),
            Value::String(StringValue(value)) => write!(f, "\"{value}\""),
            Value::EnumConstant(EnumConstantValue {
                value: (name, value),
                ty,
            }) => write!(f, "({name},{value}): {}", ty.node.name.data),
            Value::AnonArray(anon_array) => fmt::Display::fmt(anon_array, f),
            Value::Array(ArrayValue { anon_array, ty }) => {
                write!(f, "{}: {}", anon_array, ty.node.name.data)
            }
            Value::AnonVector(vector) => vector_elements(&vector.elements, f),
            Value::Vector(vector) => {
                vector_elements(&vector.elements, f)?;
                write!(f, ": {}", vector.ty.node.name.data)
            }
            Value::AnonStruct(anon_struct) => fmt::Display::fmt(anon_struct, f),
            Value::Struct(StructValue { anon_struct, ty }) => {
                write!(f, "{}: {}", anon_struct, ty.node.name.data)
            }
        }
    }
}

/// `< 1, 2 >`, or `< >` if there are no elements
fn vector_elements(elements: &AnonArrayValue, f: &mut Formatter<'_>) -> fmt::Result {
    f.write_str("<")?;
    for (i, element) in elements.iter().enumerate() {
        write!(f, "{} {element}", if i > 0 { "," } else { "" })?;
    }
    f.write_str(" >")
}

impl fmt::Display for AnonArrayValue {
    fn fmt(&self, f: &mut Formatter<'_>) -> fmt::Result {
        match &self.scalar {
            Some(scalar) => write!(f, "[ {}, ... ]", scalar),
            None => {
                f.write_str("[ ")?;
                for (i, elt) in self.iter().enumerate() {
                    if i > 0 {
                        f.write_str(", ")?;
                    }
                    fmt::Display::fmt(elt, f)?;
                }
                f.write_str(" ]")
            }
        }
    }
}

impl fmt::Display for AnonStructValue {
    fn fmt(&self, f: &mut Formatter<'_>) -> fmt::Result {
        match self.members.len() {
            0 => f.write_str("{ }"),
            _ => {
                f.write_str("{ ")?;
                // The reference keeps the members in a Scala map
                let members = collection_order(self.members.iter().collect(), |m| string_hash(m.0));
                for (i, (name, v)) in members.into_iter().enumerate() {
                    if i > 0 {
                        f.write_str(", ")?;
                    }
                    write!(f, "{} = {}", name, v)?;
                }
                f.write_str(" }")
            }
        }
    }
}
