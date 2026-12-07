//! The JSON encoding of values.

use super::{DictionaryJsonEncoder, scala_map_as_json};
use crate::json::Json;
use fpp_analysis::semantics::{AnonArrayValue, StructValue, Symbol, Type, Value};
use fpp_ast::AstNode;

impl DictionaryJsonEncoder<'_> {
    /// The encoding of a value. An enumerated constant is encoded as its
    /// qualified name, not as its numeric value.
    pub(super) fn value_as_json(&self, value: &Value) -> Json {
        match value {
            Value::PrimitiveInteger(v) => Json::int(v.value.clone()),
            Value::Integer(v) => Json::int(v.0.clone()),
            Value::Float(v) => Json::double(v.value),
            Value::Boolean(v) => Json::Bool(v.0),
            Value::String(v) => Json::string(&v.0),
            Value::Array(v) => self.array_value_as_json(&v.anon_array),
            Value::EnumConstant(v) => {
                let symbol = Symbol::EnumType(v.ty.node.clone());
                let qualified_name = self.a.get_qualified_name(&symbol);
                Json::string(format!("{qualified_name}.{}", v.value.0))
            }
            Value::Struct(v) => self.struct_value_as_json(v),
            Value::AbsType(_) | Value::AnonArray(_) | Value::AnonStruct(_) => {
                Json::string(value.to_string())
            }
        }
    }

    /// The encoding of a struct value: an object of the member values, where
    /// the value of a member array is repeated for each of its elements.
    /// The encoding of the elements of an array. An element that the
    /// analysis holds once for the whole array is encoded once.
    pub(super) fn array_value_as_json(&self, value: &AnonArrayValue) -> Json {
        match value.repeated_element() {
            Some(element) => Json::repeat(self.value_as_json(element), value.len()),
            None => Json::array(value.iter().map(|element| self.value_as_json(element))),
        }
    }

    /// The encoding of a value of a struct type: a member that is an array
    /// has its value once for each element.
    fn struct_value_as_json(&self, value: &StructValue) -> Json {
        let Type::Struct(struct_type) = &*self.a.type_map[&value.ty.node.id()] else {
            panic!("a struct definition has a struct type")
        };
        self.members_as_json(value, |name, json| match struct_type.sizes.get(name) {
            // A size is a 32-bit integer, so it fits on the platforms that
            // the tools are built for; an array that is too large to count
            // is too large to write (see `Json::printable`)
            Some(size) => Json::repeat(json, usize::try_from(*size).unwrap_or(usize::MAX)),
            None => json,
        })
    }

    /// The encoding of the default value of a parameter. Unlike elsewhere, a
    /// member of a struct value that is an array has its value once.
    pub(super) fn param_default_as_json(&self, value: &Value) -> Json {
        match value {
            Value::Struct(v) => self.members_as_json(v, |_, json| json),
            _ => self.value_as_json(value),
        }
    }

    /// The members of a struct value as an object in the order of a Scala
    /// map; `member` turns the encoding of the value of a member into the
    /// encoding of the member.
    fn members_as_json(&self, value: &StructValue, member: impl Fn(&str, Json) -> Json) -> Json {
        let members = value.anon_struct.members.iter();
        scala_map_as_json(
            members
                .map(|(name, v)| (name.clone(), member(name, self.value_as_json(v))))
                .collect(),
        )
    }
}
