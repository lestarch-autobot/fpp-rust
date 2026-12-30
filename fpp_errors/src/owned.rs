//! An owned, context-free copy of a [`DiagnosticData`].
//!
//! `DiagnosticData` borrows the compiler context: its spans hold a `Weak`
//! reference to the source file, so resolving one after the context is gone
//! panics. [`OwnedDiagnostic`] resolves every span to its
//! [`DiagnosticDataSnippet`] up front — the covered source lines, the byte range
//! inside them, and the include chain — so it can be stored, moved between
//! threads, and rendered later.
//!
//! Rendering goes through the same group builder the emitters use, so an owned
//! diagnostic renders byte-for-byte like the one the console printed.

use crate::snippet::{diagnostic_to_snippet_group, with_places};
use annotate_snippets::Renderer;
use annotate_snippets::renderer::DecorStyle;
use fpp_core::{
    Admitted, DiagnosticData, DiagnosticDataSnippet, DiagnosticMessageKind, Level, ReportedErrors,
};

/// A diagnostic detached from the compiler context that produced it.
#[derive(Clone, Debug)]
pub struct OwnedDiagnostic {
    pub level: Level,
    pub message: String,
    /// The primary source location. `None` for a diagnostic with no location —
    /// one built by hand rather than emitted by the compiler.
    pub snippet: Option<DiagnosticDataSnippet>,
    /// The place that `fpp-check` reports the diagnostic at
    /// (`SpanData::reference_place`): it counts an error at the end of a
    /// line as column 0 of the next line, where `snippet` has the end of
    /// the line. `None` for a diagnostic about the model as a whole and for
    /// one built by hand.
    pub reference_place: Option<String>,
    pub children: Vec<OwnedDiagnosticMessage>,
}

/// A child message of an [`OwnedDiagnostic`]: a further annotated span, or a
/// standalone note.
#[derive(Clone, Debug)]
pub struct OwnedDiagnosticMessage {
    pub kind: DiagnosticMessageKind,
    pub message: String,
    pub snippet: Option<DiagnosticDataSnippet>,
}

impl From<&DiagnosticData> for OwnedDiagnostic {
    fn from(diagnostic: &DiagnosticData) -> OwnedDiagnostic {
        OwnedDiagnostic {
            level: diagnostic.level,
            message: diagnostic.message.clone(),
            snippet: Some(diagnostic.span.snippet()),
            reference_place: (!diagnostic.unlocated).then(|| diagnostic.span.reference_place()),
            children: diagnostic
                .children
                .iter()
                .map(|child| OwnedDiagnosticMessage {
                    kind: child.kind,
                    message: child.message.clone(),
                    snippet: child.span.as_ref().map(|span| span.snippet()),
                })
                .collect(),
        }
    }
}

impl OwnedDiagnostic {
    /// Render this diagnostic the way an emitter would, without the trailing
    /// blank line the emitters add between diagnostics.
    pub fn render(&self, renderer: &Renderer) -> String {
        let mut places = Vec::new();
        let group = diagnostic_to_snippet_group(self, &mut places);
        with_places(renderer.render(&[group]), &places)
    }
}

/// The renderer the emitters use: ASCII decorations, with ANSI styling when
/// `color`.
pub fn renderer(color: bool) -> Renderer {
    let renderer = if color {
        Renderer::styled()
    } else {
        Renderer::plain()
    };
    renderer.decor_style(DecorStyle::Ascii)
}

/// The diagnostics of a run that a tool reports, as owned data: the errors
/// that `fpp-check` reports (`fpp_core::ReportedErrors`) and every
/// diagnostic that is not an error.
#[derive(Debug, Default)]
pub struct ReportedDiagnostics {
    errors: ReportedErrors,
    reported: Vec<OwnedDiagnostic>,
}

impl ReportedDiagnostics {
    /// The next diagnostic of the run
    pub fn add(&mut self, diagnostic: &DiagnosticData) {
        if diagnostic.level == Level::Error {
            match self.errors.admit(diagnostic) {
                Admitted::No => return,
                Admitted::Only => self.reported.retain(|kept| kept.level != Level::Error),
                Admitted::Also { .. } => {}
            }
        }
        self.reported.push(OwnedDiagnostic::from(diagnostic));
    }

    /// The reported diagnostics, which are no longer held
    pub fn take(&mut self) -> Vec<OwnedDiagnostic> {
        std::mem::take(&mut self.reported)
    }
}

#[cfg(test)]
mod tests {
    use super::ReportedDiagnostics;
    use fpp_core::{CompilerContext, DiagnosticData, Level, SourceFile, Span};

    #[derive(Default)]
    struct Kept(ReportedDiagnostics);

    impl fpp_core::DiagnosticEmitter for &mut Kept {
        fn emit(&mut self, diagnostic: DiagnosticData) {
            self.0.add(&diagnostic);
        }
    }

    /// Of the errors of a run the first is reported, as `fpp-check` does,
    /// with the place it reports it at; what is not an error is reported
    /// wherever it comes.
    #[test]
    fn the_first_error_and_every_warning_are_reported() {
        let mut kept = Kept::default();
        let mut ctx = CompilerContext::new(&mut kept);
        fpp_core::run(&mut ctx, || {
            let file = SourceFile::new("a.fpp", "constant a = b\nconstant c = d\n".to_string());
            Span::new(file, 9, 1, None).warning("unused").emit();
            Span::new(file, 13, 1, None)
                .error("undefined symbol b")
                .emit();
            Span::new(file, 28, 1, None)
                .error("undefined symbol d")
                .emit();
            Span::new(file, 24, 1, None).warning("unused").emit();
        });
        let reported = kept.0.take();
        let shown: Vec<_> = reported
            .iter()
            .map(|diagnostic| (diagnostic.level, diagnostic.message.as_str()))
            .collect();
        assert_eq!(
            shown,
            [
                (Level::Warning, "unused"),
                (Level::Error, "undefined symbol b"),
                (Level::Warning, "unused"),
            ]
        );
        assert!(
            reported[1]
                .reference_place
                .as_deref()
                .is_some_and(|place| place.contains("a.fpp")),
            "{:?}",
            reported[1].reference_place
        );
        assert!(kept.0.take().is_empty());
    }
}
