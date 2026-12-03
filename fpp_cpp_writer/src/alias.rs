//! C++ for type aliases (`AliasCppWriter.scala`).
//!
//! Not implemented yet (unit C1): writing reports an error.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the header of a type alias.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefAliasType) -> CppWriterResult {
    Err(CppWriterError::NotImplemented(
        "C++ generation for type aliases",
    ))
}
