use crate::lsp::capabilities::PositionEncoding;
use fpp_core::{DiagnosticData, DiagnosticEmitter};
use lsp_types::{Diagnostic, DiagnosticRelatedInformation, DiagnosticSeverity, Location, Uri};
use rustc_hash::{FxHashMap, FxHashSet};
use std::{
    str::FromStr,
    sync::{Arc, Mutex, PoisonError},
};

#[derive(Clone, Debug)]
pub struct LspDiagnostic {
    id: usize,
    diagnostic: Diagnostic,
}

#[derive(Default)]
struct LspDiagnosticsEmitterInner {
    next_id: usize,
    diagnostics: FxHashMap<String, Vec<LspDiagnostic>>,
    garbage_collection_set: Option<FxHashSet<usize>>,
}

/// The diagnostics of the analysis, as the client is told them: grouped by
/// document, with ranges in the position encoding negotiated with the client.
#[derive(Clone)]
pub struct LspDiagnosticsEmitter(Arc<Mutex<LspDiagnosticsEmitterInner>>, PositionEncoding);

impl LspDiagnosticsEmitterInner {
    pub fn clear(&mut self) {
        self.diagnostics.clear();
    }

    /// Returns all diagnostics for a specific URI
    pub fn get(&self, uri: &str) -> Vec<Diagnostic> {
        self.diagnostics
            .get(uri)
            .map_or_else(std::vec::Vec::new, |v| v.clone())
            .into_iter()
            .map(|d| d.diagnostic)
            .collect()
    }
}

impl LspDiagnosticsEmitter {
    /// An emitter without diagnostics, for a client that counts columns in
    /// `encoding`.
    pub fn new(encoding: PositionEncoding) -> LspDiagnosticsEmitter {
        LspDiagnosticsEmitter(Default::default(), encoding)
    }

    pub fn clear(&mut self) {
        self.0
            .lock()
            .unwrap_or_else(PoisonError::into_inner)
            .clear();
    }

    /// Returns all diagnostics for a specific URI
    pub fn get(&self, uri: &str) -> Vec<Diagnostic> {
        self.0
            .lock()
            .unwrap_or_else(PoisonError::into_inner)
            .get(uri)
    }

    /// Snapshot of every URI's diagnostics. Used to push diagnostics to the client
    /// after analysis so it never has to pull (and never sees a stale window).
    pub fn all(&self) -> FxHashMap<String, Vec<Diagnostic>> {
        let state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        state
            .diagnostics
            .iter()
            .map(|(uri, diagnostics)| {
                (
                    uri.clone(),
                    diagnostics.iter().map(|d| d.diagnostic.clone()).collect(),
                )
            })
            .collect()
    }

    /// Start tracking all diagnostics
    pub fn start_garbage_collection(&self) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        assert!(state.garbage_collection_set.is_none());
        state.garbage_collection_set = Some(FxHashSet::default());
    }

    pub fn finish_garbage_collection(&self) -> FxHashSet<usize> {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        let gc = state.garbage_collection_set.take();
        gc.expect("diagnostic garbage collection was not set")
    }

    pub fn cleanup_garbage_collection(&self, set: &FxHashSet<usize>) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        state.diagnostics.retain(|_, diagnostics| {
            diagnostics.retain(|diagnostic| !set.contains(&diagnostic.id));
            !diagnostics.is_empty()
        })
    }
}

/// The location of a span. `None` if its file has been dropped from the
/// compiler context (it was deleted while the analysis ran) or has a name
/// that is not a URI: there is then no document to show a diagnostic in.
fn span_data_to_location(
    span: &fpp_core::SpanData,
    encoding: PositionEncoding,
) -> Option<Location> {
    let file = span.file.upgrade()?;
    let end = span.start + span.length;
    let range = crate::lsp::utils::range(
        &crate::lsp::utils::file_lines(&file),
        encoding,
        span.start.into(),
        end.into(),
    );
    Some(Location::new(Uri::from_str(&file.uri).ok()?, range))
}

/// The chain of template expansion specifiers that copied `span` here, as
/// related information.
///
/// A template body is analyzed once per expansion, so one line of a template body
/// can carry one diagnostic per expansion of that template. Those diagnostics have
/// the same range and, when the arguments differ only in what they name, the same
/// message: without the expansion point they cannot be told apart in the editor.
fn expansion_related_information(
    span: &fpp_core::SpanData,
    encoding: PositionEncoding,
) -> impl Iterator<Item = DiagnosticRelatedInformation> {
    let mut current = span.expand_span.clone();
    std::iter::from_fn(move || {
        let expand = current.take()?;
        current = expand.expand_span.clone();
        Some(DiagnosticRelatedInformation {
            location: span_data_to_location(&expand, encoding)?,
            // The location carries the file and position that the command line
            // renderer prints after this phrase.
            message: "expanded at".to_string(),
        })
    })
}

fn diagnostic_level_to_severity(level: fpp_core::Level) -> DiagnosticSeverity {
    match level {
        fpp_core::Level::Error => DiagnosticSeverity::ERROR,
        fpp_core::Level::Warning => DiagnosticSeverity::WARNING,
        fpp_core::Level::Note => DiagnosticSeverity::INFORMATION,
        fpp_core::Level::Help => DiagnosticSeverity::HINT,
        _ => DiagnosticSeverity::INFORMATION,
    }
}

impl DiagnosticEmitter for LspDiagnosticsEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        let encoding = self.1;
        let (Some(file), Some(Location { uri, range })) = (
            diagnostic.span.file.upgrade(),
            span_data_to_location(&diagnostic.span, encoding),
        ) else {
            return;
        };

        let uri_c = uri.clone();
        let expansions = expansion_related_information(&diagnostic.span, encoding);
        let related_information = Some(
            diagnostic
                .children
                .into_iter()
                // Text of the reference format: an editor note says the same
                .filter(|sub| {
                    !matches!(
                        sub.kind,
                        fpp_core::DiagnosticMessageKind::ReferenceLine
                            | fpp_core::DiagnosticMessageKind::ReferenceException
                            | fpp_core::DiagnosticMessageKind::ReferenceUnreported
                    )
                })
                .filter_map(|sub| {
                    let location = match sub.span {
                        None => Location::new(uri_c.clone(), range),
                        Some(span) => span_data_to_location(&span, encoding)?,
                    };

                    Some(DiagnosticRelatedInformation {
                        location,
                        message: sub.message,
                    })
                })
                .chain(expansions)
                .collect(),
        );

        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        let id = state.next_id;

        let lsp_diagnostic = LspDiagnostic {
            id,
            diagnostic: Diagnostic {
                range,
                severity: Some(diagnostic_level_to_severity(diagnostic.level)),
                source: Some("fpp".to_owned()),
                message: uris_to_paths(diagnostic.message),
                related_information,
                ..Diagnostic::default()
            },
        };

        match &mut state.garbage_collection_set {
            None => {}
            Some(gc) => {
                gc.insert(id);
            }
        }

        state.next_id += 1;

        match state.diagnostics.get_mut(&file.uri) {
            None => {
                state
                    .diagnostics
                    .insert(file.uri.clone(), vec![lsp_diagnostic]);
            }
            Some(c) => c.push(lsp_diagnostic),
        }
    }
}

/// Replace each `file://` URI in `message` by its path. The server names files
/// by URI, so a message about a file (one that cannot be opened, say) carries
/// the URI where `fpp-check` prints the path.
fn uris_to_paths(message: String) -> String {
    if !message.contains("file://") {
        return message;
    }
    message
        .split(' ')
        .map(|word| match crate::uri::to_file_path(word) {
            Some(path) if word.starts_with("file://") => path.display().to_string(),
            _ => word.to_string(),
        })
        .collect::<Vec<_>>()
        .join(" ")
}
