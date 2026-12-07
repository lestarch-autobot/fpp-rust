//! The topology layout generator behind `fpp-to-layout`.
//!
//! For every topology defined in the input files, the generator writes the
//! directory `<qualified name>Layout` with one text file per connection
//! graph. A file lists the connections of the graph, seven lines each: the
//! instance, the port and the port number of the source, the same for the
//! target, and a blank line.
//!
//! # Invariant
//!
//! The generator runs on a model that passed the semantic checks without any
//! error (`fpp::tool::check` stops the tool otherwise), so the analysis has a
//! symbol and a resolved topology for every topology definition. A lookup
//! that fails nevertheless is `LayoutError::Internal`, which the tool prints
//! as `internal error: ...` with status 1, where the reference throws an
//! internal error.

mod java_files;
mod layout;

pub use layout::{LayoutError, write_layouts};
