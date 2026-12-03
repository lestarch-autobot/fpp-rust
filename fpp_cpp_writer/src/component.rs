//! Writes C++ for component definitions: base classes, test harnesses and implementation templates.
//!
//! Skeleton, owned by unit C2. Ports `codegen/CppWriter/ComponentCppWriter/ (including TestWriter and ComponentImplWriter)` of the Scala implementation.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of a component.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefComponent) -> CppWriterResult {
    Err(CppWriterError::NotImplemented(
        "C++ generation for components",
    ))
}
