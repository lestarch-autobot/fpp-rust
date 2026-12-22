//! Encodes the dictionary of a topology as JSON.
//!
//! Ports `codegen/DictionaryJsonWriter/DictionaryJsonEncoder.scala` of the
//! Scala implementation. The order of the fields of an object and of the
//! elements of an array is part of the output; where the Scala implementation
//! goes through an immutable `Set` or `Map`, the order is the iteration order
//! of that collection (see [`fpp_scala`]).
//!
//! The encoder relies on what the analysis guarantees of a model that it
//! accepted: a definition has a type of its kind, a use has a definition,
//! a type of a dictionary can be displayed. Where a guarantee does not hold,
//! the encoder does not panic: it notes the guarantee, puts `null` in place
//! of the value, and [`DictionaryJsonEncoder::dictionary_as_json`] returns
//! [`EncodeError::Internal`] instead of the dictionary. This is the only
//! path for such errors.

mod entries;
mod symbols;
mod types;
mod values;

use crate::json::{Json, OutOfMemoryError};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::{Dictionary, SymbolInterface, Type, Value};
use fpp_ast::AstNode;
use fpp_core::Annotated;
use fpp_scala::collections::collection_order;
use fpp_scala::hash::string_hash;
use num_bigint::BigInt;
use std::cell::RefCell;
use std::sync::Arc;

/// The size in bits of a `bool` in the dictionary.
const BOOL_SIZE: u32 = 8;

/// The metadata of a dictionary.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct DictionaryMetadata {
    /// The qualified name of the deployment topology.
    pub deployment_name: String,
    /// The version of the project.
    pub project_version: String,
    /// The version of the F Prime framework.
    pub framework_version: String,
    /// The versions of the libraries the project uses.
    pub library_versions: Vec<String>,
    /// The version of the dictionary specification.
    pub dictionary_spec_version: String,
}

/// Encodes one dictionary as JSON.
/// Why a dictionary has no encoding.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum EncodeError {
    /// The reference cannot print the dictionary: it is too large.
    TooLarge(OutOfMemoryError),
    /// The reference cannot build the dictionary: it has more JSON values
    /// than the memory of any machine holds.
    HeapExhausted(OutOfMemoryError),
    /// The analysis does not hold what it guarantees; the text names the
    /// guarantee.
    Internal(String),
}

impl From<OutOfMemoryError> for EncodeError {
    fn from(error: OutOfMemoryError) -> Self {
        EncodeError::TooLarge(error)
    }
}

/// The number of JSON values from which a dictionary ends the reference
/// with `Java heap space` on every machine. The reference holds every value
/// at once before it prints, and an object of the Java runtime takes 16
/// bytes or more (its header, aligned), so 2^43 values need 2^47 bytes: 128
/// TiB, the user address space of x86-64 and the first heap that the pinned
/// JVM refuses to start with (measured: `-Xmx64t` starts, `-Xmx128t` does
/// not). Below it the outcome of the reference depends on the heap of the
/// machine, and the dictionary is treated as one that a heap holds
/// ([`Json::printable`]); HISTORY.md, "Declared differences from the
/// reference", declares that band. The line is that of the Java runtime of
/// the jar; the native image has `Garbage-collected heap size exceeded.
/// Consider increasing the maximum Java heap size, for example with '-Xmx'.`
const UNHOLDABLE_VALUES: u128 = 1 << 43;

pub struct DictionaryJsonEncoder<'a> {
    /// The result of semantic analysis.
    a: &'a Analysis,
    /// The dictionary to encode.
    dictionary: &'a Dictionary,
    /// The metadata of the dictionary.
    metadata: &'a DictionaryMetadata,
    /// The first guarantee of the analysis that was found not to hold.
    violation: RefCell<Option<String>>,
}

impl<'a> DictionaryJsonEncoder<'a> {
    /// An encoder of `dictionary`.
    pub fn new(
        a: &'a Analysis,
        dictionary: &'a Dictionary,
        metadata: &'a DictionaryMetadata,
    ) -> Self {
        DictionaryJsonEncoder {
            a,
            dictionary,
            metadata,
            violation: RefCell::new(None),
        }
    }

    /// The complete dictionary, unless it is too large to print.
    pub fn dictionary_as_json(&self) -> Result<Json, EncodeError> {
        let d = self.dictionary;
        let json = Json::obj([
            ("metadata", self.metadata_as_json()),
            ("typeDefinitions", self.type_definitions_as_json()?),
            ("constants", self.constants_as_json()?),
            ("componentInstances", self.component_instances_as_json()),
            (
                "commands",
                entry_map_as_json(&d.command_entry_map, |id, e| self.command_as_json(id, e)),
            ),
            (
                "parameters",
                entry_map_as_json(&d.param_entry_map, |id, e| self.param_as_json(id, e)),
            ),
            (
                "events",
                entry_map_as_json(&d.event_entry_map, |id, e| self.event_as_json(id, e)),
            ),
            (
                "telemetryChannels",
                entry_map_as_json(&d.tlm_channel_entry_map, |id, e| {
                    self.channel_as_json(id, e)
                }),
            ),
            (
                "records",
                entry_map_as_json(&d.record_entry_map, |id, e| self.record_as_json(id, e)),
            ),
            (
                "containers",
                entry_map_as_json(&d.container_entry_map, |id, e| {
                    self.container_as_json(id, e)
                }),
            ),
            ("telemetryPacketSets", self.tlm_packet_sets_as_json()),
        ]);
        if let Some(guarantee) = self.violation.take() {
            return Err(EncodeError::Internal(guarantee));
        }
        // The reference builds a JSON value for every element of an array
        // before it prints (`valueAsJson`), so it runs out of heap first
        if json.values() >= UNHOLDABLE_VALUES {
            return Err(EncodeError::HeapExhausted(OutOfMemoryError(
                "java.lang.OutOfMemoryError: Java heap space".to_string(),
            )));
        }
        json.printable()?;
        Ok(json)
    }

    fn metadata_as_json(&self) -> Json {
        let m = self.metadata;
        Json::obj([
            ("deploymentName", Json::string(&m.deployment_name)),
            ("projectVersion", Json::string(&m.project_version)),
            ("frameworkVersion", Json::string(&m.framework_version)),
            ("libraryVersions", Json::strings(&m.library_versions)),
            (
                "dictionarySpecVersion",
                Json::string(&m.dictionary_spec_version),
            ),
        ])
    }

    /// The size of a string type that does not give one: the value of the
    /// framework constant `FW_FIXED_LENGTH_STRING_SIZE`.
    fn fw_default_string_size(&self) -> Json {
        let constants = &self.a.framework_definitions.constant_map;
        let symbol = constants.get("FW_FIXED_LENGTH_STRING_SIZE");
        match symbol.and_then(|symbol| self.a.value_map.get(&symbol.node())) {
            Some(Value::Integer(value)) => Json::int(value.0.clone()),
            _ => self.violated("FW_FIXED_LENGTH_STRING_SIZE is an integer constant"),
        }
    }

    /// Note that a guarantee of the analysis does not hold. The result
    /// stands for the value that has no encoding.
    fn violated(&self, guarantee: &str) -> Json {
        self.violation
            .borrow_mut()
            .get_or_insert_with(|| guarantee.to_string());
        Json::Null
    }

    /// The type of a definition or of a type name.
    fn type_of(&self, node: &impl AstNode) -> Option<&Arc<Type>> {
        let ty = self.a.type_map.get(&node.id());
        if ty.is_none() {
            self.violated("a definition and a type name have a type");
        }
        ty
    }

    /// The encoding of the type of a type name.
    fn type_of_as_json(&self, node: &impl AstNode) -> Json {
        self.type_of(node)
            .map_or(Json::Null, |ty| self.type_as_json(ty))
    }

    /// The value of a constant definition.
    fn value_of(&self, node: &impl AstNode) -> Option<&Value> {
        let value = self.a.value_map.get(&node.id());
        if value.is_none() {
            self.violated("a constant has a value");
        }
        value
    }
}

fn entry_map_as_json<'m, T: 'm>(
    map: impl IntoIterator<Item = (&'m BigInt, &'m T)>,
    f: impl Fn(&BigInt, &T) -> Json,
) -> Json {
    let mut entries: Vec<(&BigInt, &T)> = map.into_iter().collect();
    entries.sort_by_key(|(id, _)| *id);
    Json::array(entries.into_iter().map(|(id, e)| f(id, e)))
}

/// A JSON object whose fields are the entries of a Scala `Map` with string
/// keys, given in insertion order.
fn scala_map_as_json(entries: Vec<(String, Json)>) -> Json {
    Json::obj(collection_order(entries, |(key, _)| string_hash(key)))
}

/// `json` with the fields of `optionals` that have a value added at the end.
fn with_optional_values<const N: usize>(json: Json, optionals: [(&str, Option<Json>); N]) -> Json {
    optionals
        .into_iter()
        .fold(json, |json, (key, value)| match value {
            Some(value) => json.with_field(key, value),
            None => json,
        })
}

/// The annotation of a node: the lines of its pre- and post-annotation, or
/// `None` if there are none.
fn annotation(node: &impl Annotated) -> Option<Json> {
    let mut lines = node.pre_annotation();
    lines.extend(node.post_annotation());
    let annotation = lines.join("\n");
    (!annotation.is_empty()).then_some(Json::String(annotation))
}
