//! The JSON encoding of types.

use super::{BOOL_SIZE, DictionaryJsonEncoder};
use crate::json::Json;
use fpp_analysis::semantics::{RangeBound, RangeType, Symbol, Type};
use fpp_ast::{FloatKind, IntegerKind, RangeBoundKind};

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
                    size.as_ref().map_or_else(
                        || self.fw_default_string_size(),
                        |size| self.value_as_json(&size.value),
                    ),
                ),
            ]),
            Type::Range(range) => self.range_as_json(range),
            Type::Array(array) => self.qualified_identifier(Symbol::ArrayType(array.node.clone())),
            Type::Enum(e) => self.qualified_identifier(Symbol::EnumType(e.node.clone())),
            Type::Struct(s) => self.qualified_identifier(Symbol::StructType(s.node.clone())),
            Type::Alias(alias) => self.qualified_identifier(Symbol::AliasType(alias.node.clone())),
            Type::Vector(v) => self.qualified_identifier(Symbol::VectorType(v.node.clone())),
            Type::Integer
            | Type::Abs(_)
            | Type::AnonArray(_)
            | Type::AnonStruct(_)
            | Type::AnonVector(_) => self.violated("a type of a dictionary is displayable"),
        }
    }

    /// The encoding of a range type. The reference has none: this is the
    /// schema of nasa/fpp `vector-range-types-dictionary`
    /// (docs/V4.md). A bound `--` has no key.
    fn range_as_json(&self, range: &RangeType) -> Json {
        let bound = |name, bound: &Option<RangeBound>| {
            let bound = bound.as_ref()?;
            let inclusive = bound.kind == RangeBoundKind::Inclusive;
            let value = self.value_as_json(bound.value.as_ref()?);
            Some((
                name,
                Json::obj([("value", value), ("inclusive", Json::Bool(inclusive))]),
            ))
        };
        let text = |bound: &Option<RangeBound>| match bound {
            Some(bound) => (bound.value.as_ref())
                .map_or_else(String::new, |value| self.value_as_json(value).print()),
            None => "--".to_string(),
        };
        let inclusive = |bound: &Option<RangeBound>| matches!(bound, Some(bound) if bound.kind == RangeBoundKind::Inclusive);
        // The type as FPP writes it, with the values of its bounds
        let name = format!(
            "{} in {}{}, {}{}",
            match &*range.base_type {
                Type::Alias(alias) => {
                    self.a
                        .get_qualified_name(&Symbol::AliasType(alias.node.clone()))
                        .to_string()
                }
                base_type => base_type.to_string(),
            },
            if inclusive(&range.lower) { '[' } else { '(' },
            text(&range.lower),
            text(&range.upper),
            if inclusive(&range.upper) { ']' } else { ')' },
        );
        let base_type = [
            ("name", Json::string(name)),
            ("kind", Json::string("range")),
            ("baseType", self.type_as_json(&range.base_type)),
        ];
        let bounds = [
            bound("lowerBound", &range.lower),
            bound("upperBound", &range.upper),
        ];
        Json::obj(base_type.into_iter().chain(bounds.into_iter().flatten()))
    }

    fn qualified_identifier(&self, symbol: Symbol) -> Json {
        Json::obj([
            ("name", Json::string(self.a.get_qualified_name(&symbol))),
            ("kind", Json::string("qualifiedIdentifier")),
        ])
    }
}
