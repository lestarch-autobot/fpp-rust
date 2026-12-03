//! C++ for arrays (`ArrayCppWriter.scala`).
//!
//! Not implemented yet (unit C1): writing reports an error.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of an array.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefArray) -> CppWriterResult {
    Err(CppWriterError::NotImplemented("C++ generation for arrays"))
}
