use crate::interface::with;
use crate::{Span, Spanned};

/// An enum representing a diagnostic level.
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
#[non_exhaustive]
pub enum Level {
    /// An error.
    Error,
    /// A warning.
    Warning,
    /// A note.
    Note,
    /// A help message.
    Help,
}

#[derive(Copy, Clone, Debug, PartialEq, Eq)]
/// The kind of a child message of a diagnostic.
///
/// The kind also selects how the tools render the child in the format of
/// the reference implementation (`fpp::reference_emitter`).
pub enum DiagnosticMessageKind {
    /// Part of the error itself. The reference format prints the message on
    /// a line of its own, followed by the location if there is one.
    Primary,
    /// A related location (printed as `<message>:` and the location), or a
    /// note without a location (printed as `note: <message>`)
    Note,
    /// A note for editors that the reference implementation does not
    /// report. The reference format leaves it out.
    EditorNote,
    /// A line, a location, or both, that only the reference format prints,
    /// like `Primary`. Editors leave it out: an `EditorNote` says the same
    /// in their terms.
    ReferenceLine,
    /// The error that caused this one. The reference format prints it as an
    /// error of its own.
    Cause,
    /// The reference implementation has no error for this input: it ends
    /// with an uncaught exception, whose class and message are the message
    /// of this child (`internal error: ...` or `java.util...: ...`). The
    /// reference format prints `Exception in thread "main" <message>` in
    /// place of the whole diagnostic, without the stack trace that follows
    /// it in the reference. Editors leave the child out and show the
    /// diagnostic.
    ReferenceException,
    /// The reference implementation does not report this diagnostic: its
    /// lexer stopped reading the file at an earlier error. The reference
    /// format prints nothing for the diagnostic; editors leave the child
    /// out and show the diagnostic.
    ReferenceUnreported,
}

#[derive(Clone, Debug)]
pub(crate) struct DiagnosticMessage {
    pub kind: DiagnosticMessageKind,
    pub message: String,
    pub span: Option<Span>,
}

/// A structure representing a diagnostic message and associated children
/// messages.
#[derive(Clone, Debug)]
pub struct Diagnostic {
    pub(crate) level: Level,
    pub(crate) msg: String,
    pub(crate) span: Span,
    pub(crate) unlocated: bool,
    pub(crate) children: Vec<DiagnosticMessage>,
}

macro_rules! diagnostic_child_methods {
    ($spanned:ident, $regular:ident, $kind:expr) => {
        #[doc = concat!("Adds a new child diagnostics message to `self` with the [`",
                                stringify!($kind), "`] level, and the given `span` and `message`.")]
        pub fn $spanned<S, T>(mut self, span: S, message: T) -> Diagnostic
        where
            S: Spanned,
            T: Into<String>,
        {
            self.children.push(DiagnosticMessage {
                kind: $kind,
                message: message.into(),
                span: Some(span.span()),
            });
            self
        }

        #[doc = concat!("Adds a new child diagnostic message to `self` with the [`",
                                stringify!($kind), "`] level, and the given `message`.")]
        pub fn $regular<T: Into<String>>(mut self, message: T) -> Diagnostic {
            self.children.push(DiagnosticMessage {
                kind: $kind,
                message: message.into(),
                span: None,
            });
            self
        }
    };
}

impl Diagnostic {
    /// Creates a new diagnostic with the given `span`, `level` and `message`
    pub fn new<S, T>(span: S, level: Level, message: T) -> Diagnostic
    where
        S: Spanned,
        T: Into<String>,
    {
        Diagnostic {
            level,
            msg: message.into(),
            span: span.span(),
            unlocated: false,
            children: vec![],
        }
    }

    diagnostic_child_methods!(span_annotation, annotation, DiagnosticMessageKind::Primary);
    diagnostic_child_methods!(span_note, note, DiagnosticMessageKind::Note);
    diagnostic_child_methods!(
        span_editor_note,
        editor_note,
        DiagnosticMessageKind::EditorNote
    );
    diagnostic_child_methods!(
        span_reference_line,
        reference_line,
        DiagnosticMessageKind::ReferenceLine
    );

    /// Record that the reference ends with the uncaught exception
    /// `exception` (class and message) where this diagnostic is reported.
    /// See [`DiagnosticMessageKind::ReferenceException`].
    pub fn reference_exception<T: Into<String>>(mut self, exception: T) -> Diagnostic {
        self.children.push(DiagnosticMessage {
            kind: DiagnosticMessageKind::ReferenceException,
            message: exception.into(),
            span: None,
        });
        self
    }

    /// Record that the reference does not report this diagnostic.
    /// See [`DiagnosticMessageKind::ReferenceUnreported`].
    pub fn unreported_by_reference(mut self) -> Diagnostic {
        self.children.push(DiagnosticMessage {
            kind: DiagnosticMessageKind::ReferenceUnreported,
            message: String::new(),
            span: None,
        });
        self
    }

    /// Mark the diagnostic as an error of the model as a whole. The span
    /// still says where an editor shows the diagnostic; the reference format
    /// prints the error without a location.
    pub fn unlocated(mut self) -> Diagnostic {
        self.unlocated = true;
        self
    }

    /// Adds `inner` to `self` as the error that caused it: a child at the span of
    /// `inner` carrying its message, followed by the child messages of `inner`.
    pub fn span_note_diagnostic(mut self, inner: Diagnostic) -> Diagnostic {
        self.children.push(DiagnosticMessage {
            kind: DiagnosticMessageKind::Cause,
            message: inner.msg,
            span: Some(inner.span),
        });
        self.children.extend(inner.children);
        self
    }

    /// The place that the diagnostic is about
    pub fn span(&self) -> Span {
        self.span
    }

    /// Emit the diagnostic.
    /// The message and those of the notes, each changed by `f`
    pub fn map_messages(mut self, f: impl Fn(&str) -> String) -> Diagnostic {
        self.msg = f(&self.msg);
        for child in &mut self.children {
            child.message = f(&child.message);
        }
        self
    }

    /// The message, then those of the notes
    pub fn messages(&self) -> impl Iterator<Item = &str> {
        std::iter::once(&*self.msg).chain(self.children.iter().map(|child| &*child.message))
    }

    pub fn emit(self) {
        with(|w| w.diagnostic_emit(self));
    }
}
