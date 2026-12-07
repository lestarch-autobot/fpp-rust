//! Encodes the dictionary of a topology as JSON.
//!
//! Ports `codegen/DictionaryJsonWriter/DictionaryJsonEncoder.scala` of the
//! Scala implementation. The order of the fields of an object and of the
//! elements of an array is part of the output; where the Scala implementation
//! goes through an immutable `Set` or `Map`, the order is the iteration order
//! of that collection (see [`fpp_scala`]).

mod entries;
mod symbols;
mod types;
mod values;

use crate::json::{Json, OutOfMemoryError};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::{Dictionary, SymbolInterface, Value};
use fpp_core::Annotated;
use fpp_scala::collections::collection_order;
use fpp_scala::hash::string_hash;
use num_bigint::BigInt;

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
pub struct DictionaryJsonEncoder<'a> {
    /// The result of semantic analysis.
    a: &'a Analysis,
    /// The dictionary to encode.
    dictionary: &'a Dictionary,
    /// The metadata of the dictionary.
    metadata: &'a DictionaryMetadata,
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
        }
    }

    /// The complete dictionary, unless it is too large to print.
    pub fn dictionary_as_json(&self) -> Result<Json, OutOfMemoryError> {
        let d = self.dictionary;
        let json = Json::obj([
            ("metadata", self.metadata_as_json()),
            ("typeDefinitions", self.type_definitions_as_json()?),
            ("constants", self.constants_as_json()?),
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
    fn fw_default_string_size(&self) -> BigInt {
        let symbol = &self.a.framework_definitions.constant_map["FW_FIXED_LENGTH_STRING_SIZE"];
        match &self.a.value_map[&symbol.node()] {
            Value::Integer(value) => value.0.clone(),
            _ => panic!("expected integer value"),
        }
    }
}

/// The entries of a dictionary map, by increasing identifier.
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
