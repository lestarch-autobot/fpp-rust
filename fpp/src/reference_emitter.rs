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
//! followed by related locations (`previous occurrence is here:` and the
//! location) and notes (`note: <text>`). A location inside an included file or
//! a template expansion ends with `  included at <file>:<line>.<column>` and
//! `  expanded at <file>:<line>.<column>` lines. This is the Rust counterpart
//! of `Error.print` and `Location.toString` in the Scala implementation.
//!
//! The reference tools stop at the first error, so [`ReferenceEmitter`]
//! renders the first error diagnostic and ignores everything after it.

use std::cell::Cell;

use fpp_core::{
    DiagnosticData, DiagnosticDataChainKind, DiagnosticEmitter, DiagnosticMessageKind, Level,
    SpanData,
};

thread_local! {
    /// Whether the compilation running on this thread has reported an error.
    static ERROR_REPORTED: Cell<bool> = const { Cell::new(false) };
}

/// Whether the compilation running on this thread has reported an error.
///
/// The analysis passes report an error and carry on where they can, so that
/// the developer tools see every problem of a model. A tool that generates
/// output asks here whether the model is valid.
pub fn error_reported() -> bool {
    ERROR_REPORTED.get()
}

/// Collects the first error of a compilation, rendered in the reference format.
#[derive(Debug)]
pub struct ReferenceEmitter {
    tool: &'static str,
    first_error: Option<String>,
}

impl ReferenceEmitter {
    /// Create an emitter for the tool named `tool`.
    pub fn new(tool: &'static str) -> ReferenceEmitter {
        ERROR_REPORTED.set(false);
        ReferenceEmitter {
            tool,
            first_error: None,
        }
    }

    /// The text of the first error, if the compilation reported one.
    pub fn first_error(&self) -> Option<&str> {
        self.first_error.as_deref()
    }
}

impl DiagnosticEmitter for &mut ReferenceEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if diagnostic.level != Level::Error {
            return;
        }
        ERROR_REPORTED.set(true);
        if self.first_error.is_none() {
            self.first_error = Some(render(self.tool, &diagnostic));
        }
    }
}

/// Render an error that has no source location, e.g. an input file that cannot
/// be opened.
pub fn render_message(tool: &str, message: &str) -> String {
    format!("{tool}\nerror: {message}\n")
}

/// Render a diagnostic in the reference format.
fn render(tool: &str, diagnostic: &DiagnosticData) -> String {
    let mut out = format!(
        "{tool}\n{}\nerror: {}\n",
        location(&diagnostic.span),
        diagnostic.message
    );
    for child in &diagnostic.children {
        match (&child.span, child.kind) {
            (Some(span), _) => out.push_str(&format!("{}:\n{}\n", child.message, location(span))),
            (None, DiagnosticMessageKind::Note) => {
                out.push_str(&format!("note: {}\n", child.message));
            }
            (None, DiagnosticMessageKind::Primary) => {
                out.push_str(&format!("{}\n", child.message));
            }
        }
    }
    out
}

/// Render a location as Scala's `Location.toString` does: the file and
/// position, the source line with a caret under the position, and the chain of
/// includes and expansions that lead to it.
fn location(span: &SpanData) -> String {
    let snippet = span.snippet();
    let line = snippet.file_content.lines().next().unwrap_or("");
    let at_end_of_input = span.length == 0 && snippet.start as usize >= snippet.file_content.len();
    let mut out = if at_end_of_input && line.is_empty() {
        format!("{}: end of input", snippet.uri)
    } else {
        let prefix = &line[..(snippet.start as usize).min(line.len())];
        // The caret line keeps tabs so that the caret lines up in a terminal
        let padding: String = prefix
            .chars()
            .map(|c| if c == '\t' { '\t' } else { ' ' })
            .collect();
        format!(
            "{}:{}.{}\n{line}\n{padding}^",
            snippet.uri,
            snippet.line_offset + 1,
            prefix.chars().count() + 1
        )
    };
    for link in &snippet.includes_expands {
        let how = match link.kind {
            DiagnosticDataChainKind::Included => "included",
            DiagnosticDataChainKind::Expanded => "expanded",
        };
        out.push_str(&format!(
            "\n  {how} at {}:{}.{}",
            link.loc.uri,
            link.loc.line + 1,
            link.loc.column + 1
        ));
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
        assert_eq!(emitter.first_error(), None);
    }
}
