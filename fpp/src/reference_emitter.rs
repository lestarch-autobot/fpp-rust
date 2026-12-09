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
//! file that has one are all rendered.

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

/// The invalid-token error rendered last, while the errors of the lexer are
/// being collected
#[derive(Debug)]
struct LexerError {
    uri: String,
    start: fpp_core::BytePos,
}

/// Collects the errors of a compilation that the reference tools print,
/// rendered in the reference format.
#[derive(Debug)]
pub struct ReferenceEmitter {
    tool: &'static str,
    rendered: Option<String>,
    /// Set while every error so far is an invalid token of one file
    last_lexer_error: Option<LexerError>,
}

impl ReferenceEmitter {
    /// Create an emitter for the tool named `tool`.
    pub fn new(tool: &'static str) -> ReferenceEmitter {
        ERROR_REPORTED.set(false);
        ReferenceEmitter {
            tool,
            rendered: None,
            last_lexer_error: None,
        }
    }

    /// The text of the errors to print, if the compilation reported one.
    pub fn rendered(&self) -> Option<&str> {
        self.rendered.as_deref()
    }
}

impl DiagnosticEmitter for &mut ReferenceEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if diagnostic.level != Level::Error {
            return;
        }
        // The lexer of the reference stopped reading the file before this
        let unreported = diagnostic
            .children
            .iter()
            .any(|child| child.kind == DiagnosticMessageKind::ReferenceUnreported);
        if self.rendered.is_some() && unreported {
            return;
        }
        let lexer_error = diagnostic
            .message
            .starts_with(INVALID_TOKEN_PREFIX)
            .then(|| LexerError {
                uri: diagnostic.span.uri(),
                start: diagnostic.span.start,
            });
        match (&mut self.rendered, &self.last_lexer_error, &lexer_error) {
            (None, _, _) => {
                self.rendered = Some(render(self.tool, &diagnostic, false));
                ERROR_REPORTED.set(true);
            }
            // The lexer of the reference reads the whole file before it
            // reports an error, so an exception replaces the errors before it
            (Some(rendered), Some(last), Some(this))
                if last.uri == this.uri && reference_exception(&diagnostic).is_some() =>
            {
                *rendered = render(self.tool, &diagnostic, false);
            }
            (Some(rendered), Some(last), Some(this)) if last.uri == this.uri => {
                // The lexer reports an invalid character outside the basic
                // multilingual plane twice, once for each UTF-16 code unit
                let is_low_surrogate = last.start == this.start;
                rendered.push_str(&render(self.tool, &diagnostic, is_low_surrogate));
            }
            _ => {}
        }
        self.last_lexer_error = lexer_error;
    }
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
