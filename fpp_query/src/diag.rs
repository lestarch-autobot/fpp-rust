use fpp_core::{DiagnosticData, DiagnosticEmitter, Level};
use fpp_errors::{OwnedDiagnostic, Renderer, renderer};
use std::io::Write;

/// The diagnostics that are printed: after this many, one line says that
/// the rest is left out
pub use fpp_core::stack::DIAGNOSTICS_LIMIT;

pub struct StderrEmitter {
    renderer: Renderer,
    seen_errors: bool,
    emitted: usize,
}

impl StderrEmitter {
    pub fn new() -> StderrEmitter {
        StderrEmitter {
            renderer: renderer(true),
            seen_errors: false,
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
        self.emitted += 1;
        if self.emitted > DIAGNOSTICS_LIMIT {
            if self.emitted == DIAGNOSTICS_LIMIT + 1 {
                fpp_core::error_line!(
                    "fpp-query: the diagnostics after the first {DIAGNOSTICS_LIMIT} are not shown"
                );
            }
            return;
        }
        let rendered = OwnedDiagnostic::from(&diagnostic).render(&self.renderer);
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
