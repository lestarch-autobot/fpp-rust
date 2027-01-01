//! The C++ code generator behind `fpp-to-cpp`.
//!
//! Skeleton: the modules below are placeholders for the units named in them.
//! A unit that needs more than one file turns its module into a directory
//! (`component.rs` becomes `component/mod.rs` and siblings). Generators
//! build `fpp_codegen::Line`s; see `ARCHITECTURE.md`.

pub mod alias;
pub mod annotation_cpp_writer;
pub mod array;
pub mod component;
pub mod compute_cpp_files;
pub mod computed_names;
pub mod constant;
pub mod cpp_doc;
pub mod cpp_writer;
pub mod cpp_writer_state;
pub mod enumeration;
pub mod formal_params_cpp_writer;
pub mod format_cpp_writer;
pub mod port;
pub mod state_machine;
pub mod structure;
#[cfg(test)]
mod test_support;
pub mod topology;
pub mod type_cpp_writer;
pub mod utils;
pub mod value_cpp_writer;
pub mod vector;
