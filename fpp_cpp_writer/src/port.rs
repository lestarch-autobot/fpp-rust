//! C++ for ports (`PortCppWriter/*.scala`).
//!
//! Not implemented yet (unit C1): writing reports an error.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of a port.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefPort) -> CppWriterResult {
    Err(CppWriterError::NotImplemented("C++ generation for ports"))
}
