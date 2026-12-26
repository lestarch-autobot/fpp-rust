use crate::owned::{OwnedDiagnostic, renderer};
use annotate_snippets::Renderer;
use fpp_core::{DiagnosticData, DiagnosticEmitter};
use std::io::Write;

pub struct WriteEmitter<W: Write> {
    renderer: Renderer,
    write: W,
}

impl<W: Write> WriteEmitter<W> {
    pub fn new(w: W) -> WriteEmitter<W> {
        WriteEmitter {
            renderer: renderer(false),
            write: w,
        }
    }
}

impl<W: Write> DiagnosticEmitter for WriteEmitter<W> {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        let mut out = OwnedDiagnostic::from(&diagnostic).render(&self.renderer);
        out.push('\n');
        out.push('\n');
        // A stream that cannot be written (a full device, a reader that is
        // gone) is no second error: there is nowhere to report it
        // (sixteenth review, finding 3: this was a panic)
        let _ = self.write.write_all(out.as_bytes());
    }
}
