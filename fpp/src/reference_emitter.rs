//! Diagnostics in the format of the reference FPP tools.
//!
//! The reference tools print an error as
//!
//! ```text
//! <tool name>
//! <file>:<line>.<column>
//! <source line>
//! <caret under the column>
//! error: <message>
//! ```
//!
//! followed by the child messages of the diagnostic. Their kind
//! ([`DiagnosticMessageKind`]) selects the form:
//!
//! | Kind | With a location | Without |
//! | --- | --- | --- |
//! | `Note` | `<message>:` and the location | `note: <message>` |
//! | `Primary`, `ReferenceLine` | `<message>` (if any) and the location | `<message>` |
//! | `Cause` | a second error, in the form above | the same, without location |
//! | `EditorNote` | nothing: the reference does not report it | nothing |
//! | `ReferenceUnreported` | nothing, for the whole diagnostic | nothing |
//! | `ReferenceException` | `Exception in thread "main" <message>`, in place of the whole diagnostic | the same |
//!
//! A location inside an included file or a template expansion ends with
//! `  included at <file>:<line>.<column>` and
//! `  expanded at <file>:<line>.<column>` lines. Lines end at `\n` only and
//! columns count UTF-16 code units, as on the JVM
//! (`fpp_core::SpanData::reference_location`). This is the Rust counterpart
//! of `Error.print` in the Scala implementation.
//!
//! The reference tools stop at the first error, so [`ReferenceEmitter`]
//! renders the first error diagnostic and ignores everything after it. The
//! exception is the lexer, which in the reference reports every invalid
//! character of a file before it stops: the invalid-token errors of the first
//! reading of a file that has one are all rendered, and no error of a file
//! read later (`Progress`).

use fpp_core::{DiagnosticData, DiagnosticEmitter, DiagnosticMessageKind, Level};
use fpp_parser::INVALID_TOKEN_PREFIX;

thread_local! {
    /// Whether a [`ReferenceEmitter`] of this thread has seen an error
    static ERROR_REPORTED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Whether the compilation running on this thread has reported an error.
///
/// The passes of the analysis report their errors and carry on, where the
/// reference tools stop at the first one. A tool asks this before it writes
/// output, so that a failed compilation writes none.
pub fn error_reported() -> bool {
    ERROR_REPORTED.get()
}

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
        file: std::sync::Weak<fpp_core::SourceFileData>,
        start: fpp_core::BytePos,
    },
    /// The reference has stopped: no later error is printed
    Stopped,
}

/// An error that the reference prints
#[derive(Debug)]
struct Reported {
    diagnostic: DiagnosticData,
    /// The location is one column to the right of that of the diagnostic
    is_low_surrogate: bool,
}

/// Collects the errors of a compilation that the reference tools print, and
/// writes them in the reference format.
///
/// The errors are kept as they were reported and rendered one at a time
/// when they are written: the text of an error holds its source line, so
/// the text of the invalid tokens of one long line would take the square of
/// its length.
pub struct ReferenceEmitter {
    tool: &'static str,
    reported: Vec<Reported>,
    /// The source files of the locations of `reported`: a location does not
    /// keep its file, and the errors are written after the compilation
    files: Vec<std::sync::Arc<fpp_core::SourceFileData>>,
    progress: Progress,
}

impl ReferenceEmitter {
    /// Create an emitter for the tool named `tool`.
    pub fn new(tool: &'static str) -> ReferenceEmitter {
        ERROR_REPORTED.set(false);
        ReferenceEmitter {
            tool,
            reported: Vec::new(),
            files: Vec::new(),
            progress: Progress::NoError,
        }
    }

    /// Whether the compilation reported an error that the reference prints.
    pub fn has_error(&self) -> bool {
        !self.reported.is_empty()
    }

    /// Pass the text of each error to `write`, in the order of the reference.
    pub fn write_errors(&self, mut write: impl FnMut(&str)) {
        for error in &self.reported {
            write(&render(
                self.tool,
                &error.diagnostic,
                error.is_low_surrogate,
            ));
        }
    }

    /// The text of the errors to print, if the compilation reported one.
    pub fn rendered(&self) -> Option<String> {
        self.has_error().then(|| {
            let mut text = String::new();
            self.write_errors(|error| text.push_str(error));
            text
        })
    }

    /// The first error, or the one that replaces every error before it.
    fn report_only(&mut self, diagnostic: DiagnosticData) {
        self.reported.clear();
        self.files.clear();
        self.report(diagnostic, false);
    }

    /// Keep the files of `span` and of the locations that include and
    /// expand it.
    fn keep_files(&mut self, span: &fpp_core::SpanData) {
        if let Some(file) = span.file.upgrade()
            && !self
                .files
                .iter()
                .rev()
                .any(|kept| std::sync::Arc::ptr_eq(kept, &file))
        {
            self.files.push(file);
        }
        for link in [&span.include_span, &span.expand_span]
            .into_iter()
            .flatten()
        {
            self.keep_files(link);
        }
    }

    fn report(&mut self, diagnostic: DiagnosticData, is_low_surrogate: bool) {
        self.keep_files(&diagnostic.span);
        for span in diagnostic
            .children
            .iter()
            .filter_map(|child| child.span.as_ref())
        {
            self.keep_files(span);
        }
        self.reported.push(Reported {
            diagnostic,
            is_low_surrogate,
        });
    }
}

impl DiagnosticEmitter for &mut ReferenceEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if diagnostic.level != Level::Error {
            return;
        }
        let invalid_token = diagnostic
            .message
            .starts_with(INVALID_TOKEN_PREFIX)
            .then(|| (diagnostic.span.file.clone(), diagnostic.span.start));
        match (&self.progress, invalid_token) {
            (Progress::Stopped, _) => {}
            (Progress::NoError, None) => {
                self.report_only(diagnostic);
                self.progress = Progress::Stopped;
            }
            (Progress::NoError, Some((file, start))) => {
                self.report_only(diagnostic);
                self.progress = Progress::InvalidTokens { file, start };
            }
            // The first error of the parser: the reference stopped when the
            // lexer had read the file
            (Progress::InvalidTokens { .. }, None) => self.progress = Progress::Stopped,
            // An invalid token of another file: the reference stopped at the
            // file that had the first
            (Progress::InvalidTokens { file: last, .. }, Some((file, _)))
                if !last.ptr_eq(&file) =>
            {
                self.progress = Progress::Stopped;
            }
            // The lexer of the reference stopped reading the file before
            // this (see `fpp_lexer`, `LexerError::reference_reports`)
            (Progress::InvalidTokens { .. }, Some(_)) if is_unreported(&diagnostic) => {}
            // The lexer of the reference reads the whole file before it
            // reports an error, so an exception replaces the errors before it
            (Progress::InvalidTokens { .. }, Some((file, start)))
                if reference_exception(&diagnostic).is_some() =>
            {
                self.report_only(diagnostic);
                self.progress = Progress::InvalidTokens { file, start };
            }
            (Progress::InvalidTokens { start: last, .. }, Some((file, start))) => {
                // The lexer reports an invalid character outside the basic
                // multilingual plane twice, once for each UTF-16 code unit
                let is_low_surrogate = *last == start;
                self.report(diagnostic, is_low_surrogate);
                self.progress = Progress::InvalidTokens { file, start };
            }
        }
        ERROR_REPORTED.set(true);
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

/// Render an error that has no source location, e.g. an input file that cannot
/// be opened.
pub fn render_message(tool: &str, message: &str) -> String {
    format!("{tool}\nerror: {message}\n")
}

/// The uncaught exception that the reference ends with where it has no error
/// for `diagnostic`
fn reference_exception(diagnostic: &DiagnosticData) -> Option<&str> {
    diagnostic
        .children
        .iter()
        .find(|child| child.kind == DiagnosticMessageKind::ReferenceException)
        .map(|child| child.message.as_str())
}

/// Render a diagnostic in the reference format. `is_low_surrogate` moves the
/// location of the diagnostic one column to the right.
fn render(tool: &str, diagnostic: &DiagnosticData, is_low_surrogate: bool) -> String {
    // The Java runtime prints this line, then a stack trace (not reproduced)
    if let Some(exception) = reference_exception(diagnostic) {
        return format!("Exception in thread \"main\" {exception}\n");
    }
    let mut out = format!("{tool}\n");
    if !diagnostic.unlocated {
        out.push_str(&diagnostic.span.reference_location(is_low_surrogate));
        out.push('\n');
    }
    out.push_str(&format!("error: {}\n", diagnostic.message));
    for child in &diagnostic.children {
        let message = &child.message;
        let loc = child
            .span
            .as_ref()
            .map(|span| span.reference_location(false));
        match (child.kind, loc) {
            (
                DiagnosticMessageKind::EditorNote
                | DiagnosticMessageKind::ReferenceException
                | DiagnosticMessageKind::ReferenceUnreported,
                _,
            ) => {}
            (DiagnosticMessageKind::Note, Some(loc)) => {
                out.push_str(&format!("{message}:\n{loc}\n"));
            }
            (DiagnosticMessageKind::Note, None) => out.push_str(&format!("note: {message}\n")),
            (DiagnosticMessageKind::Primary | DiagnosticMessageKind::ReferenceLine, Some(loc)) => {
                if !message.is_empty() {
                    out.push_str(&format!("{message}\n"));
                }
                out.push_str(&format!("{loc}\n"));
            }
            (DiagnosticMessageKind::Primary | DiagnosticMessageKind::ReferenceLine, None) => {
                out.push_str(&format!("{message}\n"))
            }
            (DiagnosticMessageKind::Cause, Some(loc)) => {
                out.push_str(&format!("{tool}\n{loc}\nerror: {message}\n"));
            }
            (DiagnosticMessageKind::Cause, None) => out.push_str(&render_message(tool, message)),
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn message_without_location() {
        assert_eq!(
            render_message("fpp-check", "cannot open file a.fpp"),
            "fpp-check\nerror: cannot open file a.fpp\n"
        );
    }

    #[test]
    fn a_new_emitter_starts_without_errors() {
        ERROR_REPORTED.set(true);
        let emitter = ReferenceEmitter::new("fpp-check");
        assert!(!error_reported());
        assert_eq!(emitter.rendered(), None);
    }
}
