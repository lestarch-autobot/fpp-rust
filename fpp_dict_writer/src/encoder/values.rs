//! The JSON encoding of values.

use super::{DictionaryJsonEncoder, scala_map_as_json};
use crate::json::Json;
use fpp_analysis::semantics::{StructValue, Symbol, Type, Value};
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
            Value::Array(v) => Json::Array(
                v.anon_array
                    .iter()
                    .map(|element| self.value_as_json(element))
                    .collect(),
            ),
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
    fn struct_value_as_json(&self, value: &StructValue) -> Json {
        let Type::Struct(struct_type) = &*self.a.type_map[&value.ty.node.id()] else {
            panic!("a struct definition has a struct type")
        };
        let members = value.anon_struct.members.iter().map(|(name, v)| {
            let json = self.value_as_json(v);
            let json = match struct_type.sizes.get(name) {
                Some(size) => Json::Repeat(Box::new(json), *size as usize),
                None => json,
            };
            (name.clone(), json)
        });
        scala_map_as_json(members.collect())
    }

    /// The encoding of the default value of a parameter. Unlike in
    /// [`Self::value_as_json`], the value of a member array of a struct is
    /// not repeated.
    pub(super) fn param_default_as_json(&self, value: &Value) -> Json {
        match value {
            Value::Struct(v) => {
                let members = v.anon_struct.members.iter();
                scala_map_as_json(
                    members
                        .map(|(name, v)| (name.clone(), self.value_as_json(v)))
                        .collect(),
                )
            }
            _ => self.value_as_json(value),
        }
    }
}
