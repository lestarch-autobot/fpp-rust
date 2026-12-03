//! C++ for structs (`StructCppWriter.scala`).
//!
//! Not implemented yet (unit C1): writing reports an error.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of a struct.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefStruct) -> CppWriterResult {
    Err(CppWriterError::NotImplemented("C++ generation for structs"))
}
