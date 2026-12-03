//! The C++ constants file (`ConstantCppWriter.scala`).
//!
//! Not implemented yet (unit C1): writing reports an error.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the constants file `FppConstantsAc` for the constant definitions of
/// a list of translation units; nothing if there are none.
pub fn write(s: &mut CppWriterState, _tul: &[fpp_ast::TransUnit]) -> CppWriterResult {
    let hpp_file = format!("{}.hpp", crate::compute_cpp_files::file_names::CONSTANTS);
    if !s.location_map.contains_key(&hpp_file) {
        return Ok(());
    }
    Err(CppWriterError::NotImplemented(
        "C++ generation for constants",
    ))
}
