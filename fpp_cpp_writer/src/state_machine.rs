//! Writes C++ for state machine definitions.
//!
//! Skeleton, owned by unit C3. Ports `codegen/CppWriter/StateMachineCppWriter/` of the Scala implementation.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of an internal state machine.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefStateMachine) -> CppWriterResult {
    Err(CppWriterError::NotImplemented(
        "C++ generation for state machines",
    ))
}
