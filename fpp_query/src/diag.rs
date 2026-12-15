use fpp_core::{DiagnosticData, DiagnosticEmitter, Level};
use fpp_errors::{OwnedDiagnostic, Renderer, renderer};
use std::io::Write;

/// The diagnostics that are printed. An input can have one for every few
/// bytes (16 MiB of stray characters: 3 million, 1.5 GiB of text printed
/// over a minute); after this many, one line says that the rest is left out.
/// The count is of diagnostics, so the output is a function of the input.
pub const DIAGNOSTICS_LIMIT: usize = 10_000;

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
                eprintln!(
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
