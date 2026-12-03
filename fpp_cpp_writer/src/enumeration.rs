//! C++ for enums (`EnumCppWriter.scala`).
//!
//! Not implemented yet (unit C1): writing reports an error.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of an enum.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefEnum) -> CppWriterResult {
    Err(CppWriterError::NotImplemented("C++ generation for enums"))
}
