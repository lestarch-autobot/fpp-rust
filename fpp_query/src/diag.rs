use fpp_core::{DiagnosticData, DiagnosticEmitter, Level};
use fpp_errors::{OwnedDiagnostic, Renderer, renderer};
use std::io::Write;

/// The diagnostics that are printed: after this many, one line says that
/// the rest is left out
pub use fpp_core::stack::DIAGNOSTICS_LIMIT;

thread_local! {
    /// Whether the model is being read on this thread: see [`of_the_model`]
    static READING_THE_MODEL: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Runs `read`, which reads the model. Of the errors it reports, those are
/// printed that `fpp-syntax` prints of the same files, or `fpp-syntax -e`
/// of an included file
/// (`fpp_core::ReportedErrors`); the errors of a rules file are no errors
/// of the reference and are all printed.
pub fn of_the_model<T>(read: impl FnOnce() -> T) -> T {
    let before = READING_THE_MODEL.replace(true);
    let result = read();
    READING_THE_MODEL.set(before);
    result
}

pub struct StderrEmitter {
    renderer: Renderer,
    seen_errors: bool,
    /// Which errors of the model the reference reports: those are printed
    errors: fpp_core::ReportedErrors,
    emitted: usize,
}

impl StderrEmitter {
    pub fn new() -> StderrEmitter {
        StderrEmitter {
            renderer: renderer(true),
            seen_errors: false,
            errors: fpp_core::ReportedErrors::default(),
            emitted: 0,
        }
    }

    pub fn has_errors(&self) -> bool {
        self.seen_errors
    }
}

impl Default for StderrEmitter {
    fn default() -> Self {
        Self::new()
    }
}

impl DiagnosticEmitter for &mut StderrEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if diagnostic.level == Level::Error {
            self.seen_errors = true;
        }
        if READING_THE_MODEL.get() && !self.errors.writes(&diagnostic) {
            return;
        }
        self.emitted += 1;
        if self.emitted > DIAGNOSTICS_LIMIT {
            if self.emitted == DIAGNOSTICS_LIMIT + 1 {
                fpp_core::error_line!(
                    "fpp-query: the diagnostics after the first {DIAGNOSTICS_LIMIT} are not shown"
                );
            }
            return;
        }
        let mut owned = OwnedDiagnostic::from(&diagnostic);
        let mut rendered = owned.render(&self.renderer);
        // The text is drawn where the token is. `fpp-check` counts an error
        // after the end of a line as of the next line: its place is said
        // where it is another. It does not read a rules file
        if READING_THE_MODEL.get()
            && let Some(place) = owned.reference_place.clone()
            && !anstream::adapter::strip_str(&rendered)
                .to_string()
                .contains(&format!("--> {place}\n"))
        {
            owned.children.push(fpp_errors::OwnedDiagnosticMessage {
                kind: fpp_core::DiagnosticMessageKind::Note,
                message: format!("`fpp-check` reports this at {place}"),
                snippet: None,
            });
            rendered = owned.render(&self.renderer);
        }
        // One write for a diagnostic: the stream otherwise writes every
        // piece between two color sequences by itself
        let stderr = std::io::stderr();
        let text = format!("{rendered}\n\n");
        let text = match anstream::AutoStream::choice(&stderr) {
            anstream::ColorChoice::Never => anstream::adapter::strip_str(&text).to_string(),
            _ => text,
        };
        let _ = stderr.lock().write_all(text.as_bytes());
    }
}
