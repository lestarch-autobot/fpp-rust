//! Which errors of a run are reported: the one place that decides it.
//!
//! The reference tools stop at the first error, so a tool reports the first
//! error diagnostic and nothing after it. The exception is the lexer, which
//! in the reference reports every invalid character of a file before it
//! stops: the invalid-token errors of the first reading of a file that has
//! one are all reported, and no error of a file read later. Every consumer
//! of the diagnostics (the compiler tools, `fpp-diagram`, `fpp-query`, the
//! Python bindings, the language server) asks [`ReportedErrors::admit`].

use crate::{DiagnosticData, DiagnosticMessageKind, Level};

/// The start of the message of an invalid token, which the lexer of the
/// reference reports
pub const INVALID_TOKEN_PREFIX: &str = "invalid token: ";

/// How far the reference has got when a diagnostic arrives.
///
/// The reference parses one file at a time (`Parser.parseFile`) and stops at
/// the first that fails: a file given on the command line, or one read for an
/// include specifier (`ResolveSpecInclude`). Its lexer reads the whole file
/// and reports every invalid token before the reading fails (`Lexer.list`);
/// the parser, and every pass after it, reports one error.
#[derive(Debug)]
enum Progress {
    /// No error so far
    NoError,
    /// The lexer is reporting the invalid tokens of `file`, the last one at
    /// `start`. A file that is read again is another `file`.
    InvalidTokens {
        file: std::sync::Weak<crate::SourceFileData>,
        start: crate::BytePos,
    },
    /// The reference has stopped: no later error is reported
    Stopped,
}

/// What becomes of a diagnostic
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Admitted {
    /// Not reported
    No,
    /// Reported, and it replaces every error reported before it
    Only,
    /// Reported after the errors before it. `is_low_surrogate`: its location
    /// is one column to the right of that of the diagnostic
    Also { is_low_surrogate: bool },
}

/// The errors of one run that the reference reports, decided as they arrive
#[derive(Debug)]
pub struct ReportedErrors {
    progress: Progress,
}

impl Default for ReportedErrors {
    fn default() -> Self {
        ReportedErrors {
            progress: Progress::NoError,
        }
    }
}

impl ReportedErrors {
    /// Whether `diagnostic`, the next of the run, is reported. Only errors
    /// are: the reference has no other level.
    pub fn admit(&mut self, diagnostic: &DiagnosticData) -> Admitted {
        if diagnostic.level != Level::Error {
            return Admitted::No;
        }
        let invalid_token = diagnostic
            .message
            .starts_with(INVALID_TOKEN_PREFIX)
            .then(|| (diagnostic.span.file.clone(), diagnostic.span.start));
        match (&self.progress, invalid_token) {
            (Progress::Stopped, _) => Admitted::No,
            (Progress::NoError, None) => {
                self.progress = Progress::Stopped;
                Admitted::Only
            }
            (Progress::NoError, Some((file, start))) => {
                self.progress = Progress::InvalidTokens { file, start };
                Admitted::Only
            }
            // The first error of the parser: the reference stopped when the
            // lexer had read the file
            (Progress::InvalidTokens { .. }, None) => {
                self.progress = Progress::Stopped;
                Admitted::No
            }
            // An invalid token of another file: the reference stopped at the
            // file that had the first
            (Progress::InvalidTokens { file: last, .. }, Some((file, _)))
                if !last.ptr_eq(&file) =>
            {
                self.progress = Progress::Stopped;
                Admitted::No
            }
            // The lexer of the reference stopped reading the file before
            // this (see `fpp_lexer`, `LexerError::reference_reports`)
            (Progress::InvalidTokens { .. }, Some(_)) if is_unreported(diagnostic) => Admitted::No,
            // The lexer of the reference reads the whole file before it
            // reports an error, so an exception replaces the errors before it
            (Progress::InvalidTokens { .. }, Some((file, start)))
                if reference_exception(diagnostic).is_some() =>
            {
                self.progress = Progress::InvalidTokens { file, start };
                Admitted::Only
            }
            (Progress::InvalidTokens { start: last, .. }, Some((file, start))) => {
                // The lexer reports an invalid character outside the basic
                // multilingual plane twice, once for each UTF-16 code unit
                let is_low_surrogate = *last == start;
                self.progress = Progress::InvalidTokens { file, start };
                Admitted::Also { is_low_surrogate }
            }
        }
    }

    /// Whether a tool writes `diagnostic`, the next of the run, as it
    /// arrives: an error that is reported, or what is not an error
    pub fn writes(&mut self, diagnostic: &DiagnosticData) -> bool {
        diagnostic.level != Level::Error || self.admit(diagnostic) != Admitted::No
    }
}

/// Whether the reference does not report `diagnostic` (see
/// `Diagnostic::unreported_by_reference`)
fn is_unreported(diagnostic: &DiagnosticData) -> bool {
    diagnostic
        .children
        .iter()
        .any(|child| child.kind == DiagnosticMessageKind::ReferenceUnreported)
}

/// The uncaught exception that the reference ends with where it has no error
/// for `diagnostic`
pub fn reference_exception(diagnostic: &DiagnosticData) -> Option<&str> {
    diagnostic
        .children
        .iter()
        .find(|child| child.kind == DiagnosticMessageKind::ReferenceException)
        .map(|child| child.message.as_str())
}
