//! The JSON dictionary generator behind `fpp-to-dict`.
//!
//! For every deployment topology and every system defined in the input
//! files, the generator writes a JSON dictionary: the type definitions,
//! constants, commands, parameters, events, telemetry channels, data product
//! records and containers, and telemetry packet sets of the topology.

mod encoder;
mod json;
mod json_hash;
mod number;
mod scala_hash;
mod writer;

pub use encoder::DictionaryMetadata;
pub use writer::{DictionaryError, write_dictionaries};
