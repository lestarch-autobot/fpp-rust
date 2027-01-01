//! The JSON encoding of the type definitions and constants a dictionary uses.

use super::{DictionaryJsonEncoder, annotation, scala_map_as_json, with_optional_values};
use crate::json::Json;
use crate::json::OutOfMemoryError;
use crate::json_hash::json_hash;
use fpp_analysis::semantics::{Symbol, SymbolInterface, Type, Value};
use fpp_ast::{
    AstNode, DefAliasType, DefArray, DefConstant, DefEnum, DefStruct, DefVector, IntegerKind,
};
use fpp_scala::collections::hash_set_order;
use num_bigint::Sign;
use std::collections::HashMap;

impl DictionaryJsonEncoder<'_> {
    /// The array, enum, struct, vector and alias type definitions of the dictionary.
    pub(super) fn type_definitions_as_json(&self) -> Result<Json, OutOfMemoryError> {
        self.symbol_set_as_json(|symbol| match symbol {
            Symbol::ArrayType(node) => Some(self.array_as_json(symbol, node)),
            Symbol::VectorType(node) => Some(self.vector_as_json(symbol, node)),
            Symbol::EnumType(node) => Some(self.enum_as_json(symbol, node)),
            Symbol::StructType(node) => Some(self.struct_as_json(symbol, node)),
            Symbol::AliasType(node) => Some(self.alias_as_json(symbol, node)),
            _ => None,
        })
    }

    /// The constants of the dictionary that the dictionary can represent.
    pub(super) fn constants_as_json(&self) -> Result<Json, OutOfMemoryError> {
        self.symbol_set_as_json(|symbol| match symbol {
            Symbol::Constant(node) if self.constant_is_representable(node) => {
                Some(self.constant_as_json(symbol, node))
            }
            _ => None,
        })
    }

    /// The encodings of the used symbols that `f` selects, in the order of
    /// the Scala implementation, which maps the set of used symbols to a set
    /// of JSON values (DictionaryJsonEncoder.scala,
    /// `dictionarySymbolSetAsJson`). The used symbols always include the
    /// framework definitions, which are more than four, so they are a Scala
    /// `HashSet`, and so is every set derived from it: the symbols iterate
    /// in the order of their hashes, and so do the JSON values, however few
    /// they are. Values with equal hashes are in the order of their symbols.
    fn symbol_set_as_json(
        &self,
        f: impl Fn(&Symbol) -> Option<Json>,
    ) -> Result<Json, OutOfMemoryError> {
        // Symbols with equal hashes would be in the order in which the
        // reference finds the uses; here they are in the order of the
        // definitions
        let mut selected: Vec<(&Symbol, Json)> = Vec::new();
        for symbol in &self.dictionary.used_symbol_set {
            if let Some(json) = f(symbol) {
                selected.push((symbol, json));
            }
        }
        selected.sort_by_key(|(symbol, _)| symbol.node());
        // The reference first selects the symbols (`getTypeDefSymbols`,
        // `getConstantSymbols`): the order of the selection is that of a
        // hash set of its symbols alone, which is not their order in the
        // set of all used symbols
        let selected = hash_set_order(selected, |(symbol, _)| symbol.scala_hash());
        // The distinct values, in the order of their first occurrence; the
        // hash narrows the search for an equal value to a few candidates
        let mut elements: Vec<Json> = Vec::new();
        let mut indices_by_hash: HashMap<Option<i32>, Vec<usize>> = HashMap::new();
        for (_, json) in selected {
            // Hashing takes a step for each element of an array, however
            // the array is held. A value that cannot be printed even alone
            // may have more elements than there is time for, and is found
            // among the few of its kind by comparison, which takes a step
            // for each run
            let hash = json.printable().is_ok().then(|| json_hash(&json));
            let indices = indices_by_hash.entry(hash).or_default();
            if !indices.iter().any(|index| elements[*index] == json) {
                indices.push(elements.len());
                elements.push(json);
            }
        }
        Ok(Json::array(hash_set_order(elements, json_hash)))
    }

    fn array_as_json(&self, symbol: &Symbol, node: &DefArray) -> Json {
        let Some(Type::Array(array)) = self.type_of(node).map(|ty| &**ty) else {
            return self.violated("an array definition has an array type");
        };
        let default = match &array.default {
            Some(default) => self.array_value_as_json(&default.anon_array),
            None => Json::array([]),
        };
        let size = match array.anon_array.size {
            Some(size) => Json::int(size as i128),
            None => Json::Null,
        };
        let json = Json::obj([
            ("kind", Json::string("array")),
            ("qualifiedName", self.qualified_name(symbol)),
            ("size", size),
            ("elementType", self.type_as_json(&array.anon_array.elt_type)),
            ("default", default),
        ]);
        let format = node.format.as_ref().map(|f| Json::string(&f.data));
        with_optional_values(json, [("format", format), ("annotation", annotation(node))])
    }

    /// The encoding of a vector type. The pinned reference has none: this is
    /// the schema of nasa/fpp `vector-range-types-dictionary` (docs/V4.md).
    fn vector_as_json(&self, symbol: &Symbol, node: &DefVector) -> Json {
        let Some(Type::Vector(vector)) = self.type_of(node).map(|ty| &**ty) else {
            return self.violated("a vector definition has a vector type");
        };
        let (Some(default), Some(max_size), Some(length_type)) =
            (&vector.default, vector.max_size, vector.length_type(self.a))
        else {
            return self.violated("a vector type is finalized");
        };
        let json = Json::obj([
            ("kind", Json::string("vector")),
            ("qualifiedName", self.qualified_name(symbol)),
            ("maxSize", Json::int(max_size as i128)),
            ("elementType", self.type_as_json(vector.elt_type())),
            ("lengthRepresentationType", self.type_as_json(&length_type)),
            ("default", self.array_value_as_json(&default.elements)),
        ]);
        let format = node.format.as_ref().map(|f| Json::string(&f.data));
        with_optional_values(json, [("format", format), ("annotation", annotation(node))])
    }

    fn enum_as_json(&self, symbol: &Symbol, node: &DefEnum) -> Json {
        let Some(Type::Enum(enum_type)) = self.type_of(node).map(|ty| &**ty) else {
            return self.violated("an enum definition has an enum type");
        };
        let qualified_name = self.a.get_qualified_name(symbol);
        let default = match &enum_type.default {
            Some(default) => default.value.0.as_str(),
            None => "",
        };
        let constants = node.constants.iter().map(|constant| {
            let Some(Value::EnumConstant(value)) = self.value_of(constant) else {
                return self.violated("an enumerated constant has an enumerated constant value");
            };
            let json = Json::obj([
                ("name", Json::string(&constant.name.data)),
                ("value", Json::int(value.value.1.clone())),
            ]);
            with_optional_values(json, [("annotation", annotation(constant))])
        });
        let json = Json::obj([
            ("kind", Json::string("enum")),
            ("qualifiedName", Json::string(&qualified_name)),
            (
                "representationType",
                self.type_as_json(&Type::PrimitiveInt(enum_type.rep_type)),
            ),
            ("enumeratedConstants", Json::array(constants)),
            (
                "default",
                Json::string(format!("{qualified_name}.{default}")),
            ),
        ]);
        with_optional_values(json, [("annotation", annotation(node))])
    }

    fn struct_as_json(&self, symbol: &Symbol, node: &DefStruct) -> Json {
        let Some(Type::Struct(struct_type)) = self.type_of(node).map(|ty| &**ty) else {
            return self.violated("a struct definition has a struct type");
        };
        let members = node.members.iter().enumerate().map(|(index, member)| {
            let json = Json::obj([
                ("type", self.type_of_as_json(&member.type_name)),
                ("index", Json::int(index as i128)),
            ]);
            let size = struct_type.sizes.get(&member.name.data);
            let format = member.format.as_ref().map(|f| Json::string(&f.data));
            let json = with_optional_values(
                json,
                [
                    ("size", size.map(|size| Json::int(*size))),
                    ("format", format),
                    ("annotation", annotation(member)),
                ],
            );
            (member.name.data.clone(), json)
        });
        let json = Json::obj([
            ("kind", Json::string("struct")),
            ("qualifiedName", self.qualified_name(symbol)),
            ("members", scala_map_as_json(members.collect())),
        ]);
        let default = struct_type.default.as_ref();
        let default = default.map(|v| self.value_as_json(&Value::Struct(v.clone())));
        with_optional_values(
            json,
            [("default", default), ("annotation", annotation(node))],
        )
    }

    fn alias_as_json(&self, symbol: &Symbol, node: &DefAliasType) -> Json {
        let Some(alias) = self.type_of(node) else {
            return Json::Null;
        };
        let Type::Alias(alias_type) = &**alias else {
            return self.violated("an alias type definition has an alias type");
        };
        let json = Json::obj([
            ("kind", Json::string("alias")),
            ("qualifiedName", self.qualified_name(symbol)),
            ("type", self.type_as_json(&alias_type.alias_type)),
            (
                "underlyingType",
                self.type_as_json(&Type::underlying_type(alias)),
            ),
        ]);
        with_optional_values(json, [("annotation", annotation(node))])
    }

    fn constant_as_json(&self, symbol: &Symbol, node: &DefConstant) -> Json {
        let Some(value) = self.value_of(node) else {
            return Json::Null;
        };
        let ty = match value {
            Value::Integer(v) if v.0.sign() == Sign::Minus => {
                Type::PrimitiveInt(IntegerKind::I64).into()
            }
            Value::Integer(_) => Type::PrimitiveInt(IntegerKind::U64).into(),
            _ => value.get_type(),
        };
        let json = Json::obj([
            ("kind", Json::string("constant")),
            ("qualifiedName", self.qualified_name(symbol)),
            ("type", self.type_as_json(&ty)),
            ("value", self.value_as_json(value)),
        ]);
        with_optional_values(json, [("annotation", annotation(node))])
    }

    /// Whether the dictionary can represent a constant: its type is an
    /// integer or displayable.
    fn constant_is_representable(&self, node: &DefConstant) -> bool {
        // A constant without a type is selected, and found to be an error
        // where it is encoded
        self.a
            .type_map
            .get(&node.id())
            .is_none_or(|ty| matches!(**ty, Type::Integer) || ty.is_displayable())
    }

    fn qualified_name(&self, symbol: &Symbol) -> Json {
        Json::string(self.a.get_qualified_name(symbol))
    }
}
