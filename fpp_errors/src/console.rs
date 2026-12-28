use crate::owned::{OwnedDiagnostic, renderer};
use annotate_snippets::Renderer;
use fpp_core::{DiagnosticData, Level};

pub struct ConsoleEmitter {
    renderer: Renderer,
    seen_errors: bool,
}

impl ConsoleEmitter {
    pub fn color() -> ConsoleEmitter {
        ConsoleEmitter {
            renderer: renderer(true),
            seen_errors: false,
        }
    }

    pub fn plain() -> ConsoleEmitter {
        ConsoleEmitter {
            renderer: renderer(false),
            seen_errors: false,
        }
    }

    pub fn has_errors(&self) -> bool {
        self.seen_errors
    }
}

impl fpp_core::DiagnosticEmitter for &mut ConsoleEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if diagnostic.level == Level::Error {
            self.seen_errors = true;
        }

        // A standard output that cannot be written is no panic (as
        // `println!` makes it): there is nowhere to say so
        let mut out = anstream::stdout().lock();
        let _ = std::io::Write::write_all(
            &mut out,
            format!(
                "{}\n\n",
                OwnedDiagnostic::from(&diagnostic).render(&self.renderer)
            )
            .as_bytes(),
        );
    }
}

#[cfg(test)]
mod tests {
    use super::ConsoleEmitter;
    use fpp_core::{CompilerContext, SourceFile, Span};

    /// The emitter remembers an error, and nothing else, in color or not.
    #[test]
    fn remembers_an_error() {
        for mut emitter in [ConsoleEmitter::plain(), ConsoleEmitter::color()] {
            let mut ctx = CompilerContext::new(&mut emitter);
            fpp_core::run(&mut ctx, || {
                let file = SourceFile::new("a.fpp", "constant a = b\n".to_string());
                Span::new(file, 13, 1, None).warning("unused").emit();
            });
            assert!(!emitter.has_errors());
            let mut ctx = CompilerContext::new(&mut emitter);
            fpp_core::run(&mut ctx, || {
                let file = SourceFile::new("a.fpp", "constant a = b\n".to_string());
                Span::new(file, 13, 1, None)
                    .error("undefined symbol")
                    .emit();
            });
            assert!(emitter.has_errors());
        }
    }
}
