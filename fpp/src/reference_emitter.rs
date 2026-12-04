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

use fpp_core::{
    DiagnosticData, DiagnosticDataChainKind, DiagnosticEmitter, DiagnosticMessageKind, Level,
    SpanData,
};

thread_local! {
    /// Whether a compilation on this thread has reported an error.
    static ERROR_REPORTED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Whether the compilation has reported an error so far.
///
/// The analysis passes are shared with the developer tools, so some of them
/// report an error and carry on. A tool asks here before it acts on the
/// result of a pass: the reference tools stop at the first error.
pub fn error_reported() -> bool {
    ERROR_REPORTED.with(std::cell::Cell::get)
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
        ERROR_REPORTED.with(|reported| reported.set(false));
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
        if diagnostic.level == Level::Error && self.first_error.is_none() {
            self.first_error = Some(render(self.tool, &diagnostic));
            ERROR_REPORTED.with(|reported| reported.set(true));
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
