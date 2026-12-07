//! The JSON dictionary generator behind `fpp-to-dict`.
//!
//! For every deployment topology and every system defined in the input
//! files, the generator writes a JSON dictionary: the type definitions,
//! constants, commands, parameters, events, telemetry channels, data product
//! records and containers, and telemetry packet sets of the topology.
//!
//! # Invariant
//!
//! The generator runs on a model that passed the semantic checks, including
//! the dictionary checks, without any error (`fpp::tool::check` stops the
//! tool otherwise). So the analysis is complete: every definition has a
//! symbol, a type and, where it applies, a value of the matching kind; the
//! framework definitions exist; `FW_FIXED_LENGTH_STRING_SIZE` is an integer;
//! and every type that reaches the dictionary is displayable (no abstract
//! type). The encoder relies on these facts when it indexes the maps of the
//! analysis and panics, naming the fact, if one is broken, like the
//! reference, which throws an internal error at the same points. The
//! supplemental tests `fpp-to-dict/invariant_*` hold the inputs that come
//! closest to breaking them; each is rejected by the checks.

mod encoder;
mod java_string_builder;
mod json;
mod json_hash;
mod number;
mod writer;

#[cfg(test)]
mod tests;

pub use encoder::DictionaryMetadata;
pub use writer::{DictionaryError, write_dictionaries};
