//! Infrastructure shared by every FPP code generator.
//!
//! All generators (C++, JSON dictionaries, layouts, FPP source, AST dumps)
//! build their output as lists of [`Line`]s — a string plus an indentation —
//! and write them with [`write_lines`]. This crate is the Rust counterpart of
//! `Line.scala`, `Indentation.scala` and `LineUtils.scala` in the `codegen`
//! package of the Scala implementation; the functions keep the Scala names (in
//! snake case) so that a generator can be ported line by line.

mod line;
mod line_utils;
pub mod scala_collections;

pub use line::{IndentMode, Line};
pub use line_utils::*;
