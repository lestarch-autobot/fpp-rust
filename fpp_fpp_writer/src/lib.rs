//! Generators whose output is FPP source or an AST dump.
//!
//! Generators build `fpp_codegen::Line`s; see `ARCHITECTURE.md`.

pub mod ast_writer;
pub mod fpp_writer;
pub mod locate_defs_writer;
