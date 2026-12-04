//! The JSON encoding of types.

use super::{BOOL_SIZE, DictionaryJsonEncoder};
use crate::json::Json;
use fpp_analysis::semantics::{Symbol, Type};
use fpp_ast::{FloatKind, IntegerKind};
use num_bigint::BigInt;

impl DictionaryJsonEncoder<'_> {
    /// The encoding of a type: a primitive type by its properties, a defined
    /// type by its qualified name.
    pub(super) fn type_as_json(&self, ty: &Type) -> Json {
        match ty {
            Type::PrimitiveInt(kind) => {
                let (size, signed) = match kind {
                    IntegerKind::I8 => (8, true),
                    IntegerKind::I16 => (16, true),
                    IntegerKind::I32 => (32, true),
                    IntegerKind::I64 => (64, true),
                    IntegerKind::U8 => (8, false),
                    IntegerKind::U16 => (16, false),
                    IntegerKind::U32 => (32, false),
                    IntegerKind::U64 => (64, false),
                };
                Json::obj([
                    ("name", Json::string(kind.to_string())),
                    ("kind", Json::string("integer")),
                    ("size", Json::int(size)),
                    ("signed", Json::Bool(signed)),
                ])
            }
            Type::Float(kind) => {
                let size = match kind {
                    FloatKind::F32 => 32,
                    FloatKind::F64 => 64,
                };
                Json::obj([
                    ("name", Json::string(kind.to_string())),
                    ("kind", Json::string("float")),
                    ("size", Json::int(size)),
                ])
            }
            Type::Boolean => Json::obj([
                ("name", Json::string("bool")),
                ("kind", Json::string("bool")),
                ("size", Json::int(BOOL_SIZE)),
            ]),
            Type::String(size) => Json::obj([
                ("name", Json::string("string")),
                ("kind", Json::string("string")),
                (
                    "size",
                    Json::int(size.as_ref().map_or_else(
                        || self.fw_default_string_size(),
                        |size| BigInt::from(size.size),
                    )),
                ),
            ]),
            Type::Array(array) => self.qualified_identifier(Symbol::ArrayType(array.node.clone())),
            Type::Enum(e) => self.qualified_identifier(Symbol::EnumType(e.node.clone())),
            Type::Struct(s) => self.qualified_identifier(Symbol::StructType(s.node.clone())),
            Type::Alias(alias) => self.qualified_identifier(Symbol::AliasType(alias.node.clone())),
            Type::Integer | Type::Abs(_) | Type::AnonArray(_) | Type::AnonStruct(_) => {
                panic!("type not supported in JSON dictionary spec")
            }
        }
    }

    fn qualified_identifier(&self, symbol: Symbol) -> Json {
        Json::obj([
            ("name", Json::string(self.a.get_qualified_name(&symbol))),
            ("kind", Json::string("qualifiedIdentifier")),
        ])
    }
}
