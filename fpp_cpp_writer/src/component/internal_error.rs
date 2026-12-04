//! Violations of invariants that the analysis guarantees (`InternalError` in
//! `util/Error.scala`).
//!
//! # Why this unwinds
//!
//! The reference throws `InternalError` from the middle of a writer, and the
//! writers ported here have the signatures of the reference: they return
//! lines, members and names, not results. Threading a `Result` through every
//! one of them for conditions that the analysis rules out would bury the
//! structure that makes the port comparable with the Scala sources. So
//! [`internal_error`] unwinds, and [`catching`], at the two entry points of
//! the component writers, turns the unwinding into an ordinary
//! [`CppWriterError::Internal`]. Nothing else in the crate catches.
//!
//! Two conditions make this sound, and both are enforced:
//!
//! - Unwinding must exist. A build with `panic = "abort"` would end the
//!   process instead of reporting the error, so it does not compile (see
//!   the `compile_error!` below).
//! - No state may be relied on after an unwinding that interrupted its
//!   update. An internal error ends the run: the error returned by
//!   [`catching`] goes straight up to the tool, which reports it and exits,
//!   and the writer state is not used again. The documents under
//!   construction are owned by the closure and are dropped with it. That is
//!   what `AssertUnwindSafe` asserts.

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use std::panic::{AssertUnwindSafe, catch_unwind, resume_unwind};

#[cfg(panic = "abort")]
compile_error!(
    "fpp_cpp_writer reports internal errors by unwinding (component::internal_error); \
     build it with panic = \"unwind\""
);

/// A broken invariant of the analyzed model, in flight from
/// [`internal_error`] to [`catching`].
struct InternalError(String);

/// Stop on a broken invariant of the analyzed model.
///
/// The component writers rely on what the analysis has checked: a component
/// with commands has the command ports, a port instance of a component has a
/// direction, and so on. The reference throws `InternalError` where such an
/// invariant does not hold; this does the same. The entry points of the
/// component writers run inside [`catching`], which turns it into
/// [`CppWriterError::Internal`], so the tool reports `internal error: ...`
/// and exits with status 1 instead of panicking. A model that gets here
/// shows a gap in the analysis, which must report the error as a diagnostic.
pub(crate) fn internal_error(what: &str) -> ! {
    // Unlike `panic!`, this does not run the panic hook: nothing is printed
    resume_unwind(Box::new(InternalError(what.to_string())))
}

/// Run a component writer and return an [`internal_error`] raised in it as
/// an error. Any other panic continues.
pub(crate) fn catching<T>(f: impl FnOnce() -> CppWriterResult<T>) -> CppWriterResult<T> {
    match catch_unwind(AssertUnwindSafe(f)) {
        Ok(result) => result,
        Err(payload) => match payload.downcast::<InternalError>() {
            Ok(error) => Err(CppWriterError::Internal(error.0)),
            Err(payload) => resume_unwind(payload),
        },
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_internal_error_becomes_an_error_of_the_writer() {
        let result: CppWriterResult = catching(|| internal_error("not a guard"));
        assert_eq!(
            result,
            Err(CppWriterError::Internal("not a guard".to_string()))
        );
    }

    #[test]
    fn a_result_passes_through() {
        assert_eq!(catching(|| Ok(1)), Ok(1));
        let failed: CppWriterResult = catching(|| Err(CppWriterError::Reported));
        assert_eq!(failed, Err(CppWriterError::Reported));
    }

    #[test]
    #[should_panic(expected = "something else")]
    fn another_panic_continues() {
        let _: CppWriterResult = catching(|| panic!("something else"));
    }
}
