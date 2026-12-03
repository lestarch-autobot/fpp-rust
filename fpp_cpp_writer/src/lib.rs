//! The C++ code generator behind `fpp-to-cpp`.
//!
//! Skeleton: the modules below are placeholders for the units named in them.
//! A unit that needs more than one file turns its module into a directory
//! (`component.rs` becomes `component/mod.rs` and siblings). Generators
//! build `fpp_codegen::Line`s; see `ARCHITECTURE.md`.

pub mod alias;
pub mod array;
pub mod component;
pub mod computed_names;
pub mod constant;
pub mod cpp_doc;
pub mod enumeration;
pub mod port;
pub mod state_machine;
pub mod structure;
pub mod topology;
pub mod utils;
