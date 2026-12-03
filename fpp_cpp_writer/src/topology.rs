//! Writes C++ for topology definitions and telemetry packet sets.
//!
//! Skeleton, owned by unit C3. Ports `codegen/CppWriter/TopologyCppWriter/, TlmPacketSetCppWriter.scala` of the Scala implementation.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;

/// Writes the files of a deployment topology.
pub fn write(_s: &mut CppWriterState, _def: &fpp_ast::DefTopology) -> CppWriterResult {
    Err(CppWriterError::NotImplemented(
        "C++ generation for topologies",
    ))
}

/// Writes the files of a telemetry packet set of a deployment topology.
pub fn write_tlm_packet_set(
    _s: &mut CppWriterState,
    _topology: &fpp_ast::DefTopology,
    _set: &fpp_ast::SpecTlmPacketSet,
) -> CppWriterResult {
    Err(CppWriterError::NotImplemented(
        "C++ generation for telemetry packet sets",
    ))
}
