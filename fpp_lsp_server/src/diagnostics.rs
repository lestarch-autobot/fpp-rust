use crate::lsp::capabilities::PositionEncoding;
use fpp_core::{Admitted, DiagnosticData, DiagnosticEmitter, ReportedErrors};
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
    /// For each translation unit, the places where a name that is missing
    /// was read (`fpp_parser::parse_with_missing_name`): file and offset
    missing_names: FxHashMap<String, Vec<(String, fpp_core::BytePos)>>,
    /// For each translation unit, the qualifiers that a name that is
    /// missing ends (`A.B.`): file, where it starts and where the name is
    missing_qualifiers: FxHashMap<String, Vec<(String, fpp_core::BytePos, fpp_core::BytePos)>>,
    /// Those of them where the name of a definition is read, and not a
    /// use of a name
    missing_definitions: FxHashMap<String, Vec<(String, fpp_core::BytePos)>>,
    /// For each translation unit, where its text and that of the files it
    /// includes is not read as written, to the end of the file
    /// (`fpp_parser::parse_with_missing_name`): file and offset, and
    /// whether the definitions after it are not those of the finished
    /// text (not so after an enclosure that holds no definition:
    /// `fpp_parser::TextNotRead::elements`)
    unread: FxHashMap<String, Vec<(String, fpp_core::BytePos, bool)>>,
    /// The translation units with an error that is left
    /// (`fpp_parser::TextNotRead::error_left`) and no name that the parser
    /// read where one is missing
    error_left: FxHashSet<String>,
    /// The translation units with an error that is left (the parser
    /// skipped the element of it) or whose text goes on after its end
    /// (`fpp_parser::TextNotRead::goes_on`)
    skipped: FxHashSet<String>,
    /// The translation unit that is being parsed, if one is
    parsing: Option<String>,
    /// By translation unit, the file of its syntax error (the unit or a
    /// file that it includes). `fpp-check` reports the first syntax error
    /// of a text and nothing else of it: what the parser reports after it
    /// are places where it read on, and what the analysis reports there
    /// is of a text that was not written.
    syntax_errors: FxHashMap<String, (String, ReportedErrors)>,
}

/// The diagnostics of the analysis, as the client is told them: grouped by
/// document, with ranges in the position encoding negotiated with the client.
#[derive(Clone)]
pub struct LspDiagnosticsEmitter(
    Arc<Mutex<LspDiagnosticsEmitterInner>>,
    PositionEncoding,
    crate::uri::Paths,
);

impl LspDiagnosticsEmitterInner {
    pub fn clear(&mut self) {
        self.diagnostics.clear();
        self.missing_names.clear();
        self.missing_definitions.clear();
        self.missing_qualifiers.clear();
        self.unread.clear();
        self.error_left.clear();
        self.skipped.clear();
        self.syntax_errors.clear();
    }

    /// Returns all diagnostics for a specific URI
    #[cfg(test)]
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
    pub fn new(encoding: PositionEncoding, paths: crate::uri::Paths) -> LspDiagnosticsEmitter {
        LspDiagnosticsEmitter(Default::default(), encoding, paths)
    }

    /// The places where a definition is read with a name that is not
    /// written: file and offset. The definition is not one of the model
    /// (`fpp_analysis::Analysis::names_not_written`). A use that is read
    /// with such a name is not among them: what is around it is analyzed,
    /// and completion there has its candidates.
    pub fn missing_definitions(&self) -> Vec<(String, fpp_core::BytePos)> {
        let inner = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        inner
            .missing_definitions
            .values()
            .flatten()
            .cloned()
            .collect()
    }

    /// Where the text of the model is not read as written: file and the
    /// offset from which, to the end of the file. What is read there is
    /// not of the model (`fpp_analysis::Analysis::text_not_read`), and a
    /// diagnostic of the analysis there is left out.
    pub fn unread(&self) -> Vec<(String, fpp_core::BytePos)> {
        let inner = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        (inner.unread.values().flatten())
            .filter(|(_, _, definitions)| *definitions)
            .map(|(uri, at, _)| (uri.clone(), *at))
            .collect()
    }

    /// Whether the parser skipped an element of the model: a definition
    /// may be missing (`fpp_analysis::Analysis::text_not_read`)
    pub fn element_skipped(&self) -> bool {
        let inner = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        !inner.skipped.is_empty()
    }

    /// See [`LspDiagnosticsEmitter::unread`]. `skipped`: an error is left
    /// in the unit, or its text goes on. With `error_left`, the
    /// unit has an error and no name is read where one is missing: no
    /// diagnostic of the analysis is published while it is so. A place
    /// with `false` is where an enclosure that holds no definition is
    /// closed (`(`, `[`): the definitions after it are read as written
    /// and stay in the analysis, and a diagnostic of the analysis there
    /// is left out as after any other place (what is read in the
    /// enclosure may be what the text will have after it).
    pub fn set_unread(
        &self,
        unit: &str,
        places: Vec<(String, fpp_core::BytePos, bool)>,
        skipped: bool,
        error_left: bool,
    ) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        match skipped {
            true => state.skipped.insert(unit.to_string()),
            false => state.skipped.remove(unit),
        };
        match error_left {
            true => state.error_left.insert(unit.to_string()),
            false => state.error_left.remove(unit),
        };
        match places.is_empty() {
            true => state.unread.remove(unit),
            false => state.unread.insert(unit.to_string(), places),
        };
    }

    /// See [`LspDiagnosticsEmitter::missing_definitions`]
    pub fn set_missing_definitions(&self, unit: &str, names: Vec<(String, fpp_core::BytePos)>) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        match names.is_empty() {
            true => state.missing_definitions.remove(unit),
            false => state.missing_definitions.insert(unit.to_string(), names),
        };
    }

    pub fn clear(&mut self) {
        self.0
            .lock()
            .unwrap_or_else(PoisonError::into_inner)
            .clear();
    }

    /// The qualifiers that a name that is not written ends in the
    /// translation unit `unit` (`A.B.`): file, start and the place of the
    /// name. The qualifier is read as the whole use, which it is not: a
    /// diagnostic that starts in one is left out as one at the name is.
    pub fn set_missing_qualifiers(
        &self,
        unit: &str,
        qualifiers: Vec<(String, fpp_core::BytePos, fpp_core::BytePos)>,
    ) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        match qualifiers.is_empty() {
            true => state.missing_qualifiers.remove(unit),
            false => state
                .missing_qualifiers
                .insert(unit.to_string(), qualifiers),
        };
    }

    /// The places where the translation unit `unit` is read with a name
    /// that is not written. A diagnostic that is reported from now on at a
    /// location that holds one of them is left out: the syntax error at
    /// the place, which was reported before, says what is wrong there.
    pub fn set_missing_names(&self, unit: &str, names: Vec<(String, fpp_core::BytePos)>) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        match names.is_empty() {
            true => state.missing_names.remove(unit),
            false => state.missing_names.insert(unit.to_string(), names),
        };
    }

    /// Returns all diagnostics for a specific URI
    #[cfg(test)]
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

    /// The translation unit `unit` is no longer of the analysis: nothing
    /// that was kept of its parse is left
    pub fn forget_unit(&self, unit: &str) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        state.missing_names.remove(unit);
        state.missing_qualifiers.remove(unit);
        state.missing_definitions.remove(unit);
        state.unread.remove(unit);
        state.error_left.remove(unit);
        state.skipped.remove(unit);
        state.syntax_errors.remove(unit);
    }

    /// Start tracking all diagnostics
    /// The syntax errors reported from now on are of the translation unit
    /// `unit`, which is parsed again (`None`: the parse is over)
    pub fn set_parsing(&self, unit: Option<&str>) {
        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        if let Some(unit) = unit {
            state.syntax_errors.remove(unit);
        }
        state.parsing = unit.map(str::to_string);
    }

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

/// The greatest number of notes that the client is told below one
/// diagnostic; one more says how many were left out
pub(crate) const RELATED_LIMIT: usize = 64;

/// The greatest number of diagnostics that are kept for one document; one
/// more says that the others are left out
pub use fpp_core::stack::DIAGNOSTICS_LIMIT;

fn diagnostic_level_to_severity(level: fpp_core::Level) -> DiagnosticSeverity {
    match level {
        fpp_core::Level::Error => DiagnosticSeverity::ERROR,
        fpp_core::Level::Warning => DiagnosticSeverity::WARNING,
        fpp_core::Level::Note => DiagnosticSeverity::INFORMATION,
        fpp_core::Level::Help => DiagnosticSeverity::HINT,
        _ => DiagnosticSeverity::INFORMATION,
    }
}

/// How much work the analysis does after its first error, in the units of
/// `Analysis::spend`. `fpp-check` stops at that error; the editor goes on,
/// to show the other errors of the model as well, and that is all the work
/// of the analysis: on a model that is valid but for one early error it
/// takes what `fpp-check` takes on the valid model. So the editor goes on
/// through this much work, counted from the first place after the error
/// where `fpp-check` would have stopped, and then stops at the next such
/// place. What is published is what was reported until then.
///
/// The rule reads no clock: the diagnostics of a model are the same on a
/// fast machine and a loaded one. A unit is one member (instance,
/// connection, port) of a topology or interface that is resolved, imported
/// members included, which is the only work of the analysis that grows
/// faster than the model. The passes that count nothing are linear in the
/// model and always run to their end. A topology of 1,000 instances and
/// 5,000 connections is about 6,000 units; a million units are about two
/// seconds in a release build.
pub const WORK_AFTER_FIRST_ERROR: u64 = 1_000_000;

thread_local! {
    /// Whether the analysis running on this thread reported an error
    static ERROR_REPORTED: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    /// The work that was done at the first stop after that error
    static WORK_AT_FIRST_ERROR: std::cell::Cell<Option<u64>> = const { std::cell::Cell::new(None) };
}

thread_local! {
    /// Whether what the analysis on this thread reports from now on is
    /// left out: see [`analysis_goes_on`]
    static AFTER_AN_ERROR: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
    /// Which errors of the analysis running on this thread are published
    static OF_THE_ANALYSIS: std::cell::RefCell<ReportedErrors> = std::cell::RefCell::default();
}

/// The analysis of the server goes on where `fpp-check` ends
/// (`Analysis::go_on_past_errors`), so that what does not depend on an
/// error is still analyzed and answered. What it reports from there on is
/// not published, as before, when it ended there: it may be a consequence
/// of the error that ended it, and `fpp-check` reports neither.
pub fn analysis_goes_on() {
    AFTER_AN_ERROR.set(true)
}

/// The analysis is over: what this thread reports next (the syntax errors
/// of the next file it parses) is published
pub fn analysis_ends() {
    AFTER_AN_ERROR.set(false)
}

thread_local! {
    /// Whether what this thread reports now is kept beyond [`DIAGNOSTICS_LIMIT`]
    static BEYOND_LIMIT: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Runs `report`; what it reports is kept even when its document is at
/// [`DIAGNOSTICS_LIMIT`]. For the one diagnostic that says that the document
/// was not analyzed: it must not be among those left out.
pub fn beyond_limit(report: impl FnOnce()) {
    BEYOND_LIMIT.set(true);
    report();
    BEYOND_LIMIT.set(false);
}

/// For the tests (`--fault-injection`): the milliseconds to wait at every
/// place where the analysis asks whether to stop
pub static SLOW_ANALYSIS_MS: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);

/// A new analysis starts on this thread
pub fn analysis_starts() {
    ERROR_REPORTED.set(false);
    WORK_AT_FIRST_ERROR.set(None);
    AFTER_AN_ERROR.set(false);
    OF_THE_ANALYSIS.take();
}

/// Whether the analysis on this thread has reported an error
pub fn error_is_reported() -> bool {
    ERROR_REPORTED.get()
}

/// Whether the analysis on this thread, which has done `work`, has done
/// [`WORK_AFTER_FIRST_ERROR`] since its first error
/// (`Analysis::stop_after_error`)
pub fn budget_after_first_error_is_spent(work: u64) -> bool {
    let slow = SLOW_ANALYSIS_MS.load(std::sync::atomic::Ordering::Relaxed);
    if slow > 0 {
        std::thread::sleep(std::time::Duration::from_millis(slow));
    }
    if !ERROR_REPORTED.get() {
        return false;
    }
    let at = WORK_AT_FIRST_ERROR.get().unwrap_or_else(|| {
        WORK_AT_FIRST_ERROR.set(Some(work));
        work
    });
    work - at >= WORK_AFTER_FIRST_ERROR
}

impl DiagnosticEmitter for LspDiagnosticsEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if diagnostic.level == fpp_core::Level::Error {
            ERROR_REPORTED.set(true);
        }
        let encoding = self.1;
        // Before the location: it is not computed for what is left out
        let counted = !BEYOND_LIMIT.get();
        if AFTER_AN_ERROR.get() && counted {
            return;
        }
        if let Some(file) = diagnostic.span.file.upgrade() {
            let state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
            let span = &diagnostic.span;
            let is_of_missing_name = state.missing_names.values().flatten().any(|(uri, at)| {
                *uri == file.uri && (span.start..=span.start + span.length).contains(at)
            });
            let is_of_its_qualifier = (state.missing_qualifiers.values().flatten())
                .any(|(uri, from, at)| *uri == file.uri && (*from..*at).contains(&span.start));
            if is_of_missing_name || is_of_its_qualifier {
                return;
            }
        }
        if diagnostic.level == fpp_core::Level::Error
            && counted
            && let Some(file) = diagnostic.span.file.upgrade()
        {
            let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
            // Which errors are published is the rule of every tool
            // (`fpp_core::ReportedErrors`), asked once for the text of
            // each unit and once for the analysis
            match state.parsing.clone() {
                // The syntax errors of the unit that `fpp-syntax` reports
                Some(unit) => {
                    let (_, reported) = state
                        .syntax_errors
                        .entry(unit)
                        .or_insert_with(|| (file.uri.clone(), ReportedErrors::default()));
                    if reported.admit(&diagnostic) == Admitted::No {
                        return;
                    }
                }
                // `fpp-check` ends at a syntax error and reports nothing
                // of the analysis, in any file: what the analysis finds
                // may follow from what the text with the syntax error no
                // longer defines. So nothing is said while a unit has an
                // error and no missing name is read. Where the parser
                // repaired the text, the analysis leaves out what is not
                // read as written (`Analysis::text_not_read`, and the
                // member around an error that is left), and nothing is
                // said there: what it reports is of the text as written
                None => {
                    let state = &*state;
                    let start = diagnostic.span.start;
                    if !state.error_left.is_empty()
                        || (state.unread.values().flatten()).any(|(uri, at, definitions)| {
                            // (an error of the member around an element
                            // that is not read is of that element too)
                            let from = match definitions {
                                true => start,
                                false => start + diagnostic.span.length as fpp_core::BytePos,
                            };
                            *uri == file.uri && from >= *at
                        })
                    {
                        return;
                    }
                    // The analysis publishes one error, its first, which
                    // is the one of `fpp-check`: of what it reports after
                    // it, some passes would tell what follows from the
                    // first and some would not
                    let admitted = OF_THE_ANALYSIS.with_borrow_mut(|of| of.admit(&diagnostic));
                    if admitted == Admitted::No {
                        return;
                    }
                }
            }
        }
        if let Some(file) = diagnostic.span.file.upgrade()
            && counted
        {
            let state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
            if state
                .diagnostics
                .get(&file.uri)
                .is_some_and(|kept| kept.len() > DIAGNOSTICS_LIMIT)
            {
                return;
            }
        }
        let (Some(file), Some(Location { uri, range })) = (
            diagnostic.span.file.upgrade(),
            span_data_to_location(&diagnostic.span, encoding),
        ) else {
            return;
        };

        let uri_c = uri.clone();
        let expansions = expansion_related_information(&diagnostic.span, encoding);
        // A compiler tool prints the notes of its first error only. Here
        // every error is kept: one with a chain of imports below each of
        // thousands of definitions would hold a number of notes that is
        // the square of the size of the model
        let mut notes = diagnostic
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
            });
        let mut related: Vec<DiagnosticRelatedInformation> = notes
            .by_ref()
            .take(RELATED_LIMIT)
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
            .collect();
        let left_out = notes.count();
        related.extend(expansions.take(RELATED_LIMIT));
        if left_out > 0 {
            related.push(DiagnosticRelatedInformation {
                location: Location::new(uri_c.clone(), range),
                message: format!(
                    "{left_out} more notes are not shown; fpp-check prints all of them"
                ),
            });
        }
        // A diagnostic that follows from a name that is not written yet
        // and says the synthetic name (`cannot convert ... to array
        // <missing>`) is not one of the model: the syntax error where the
        // name is missing, reported before, is what is wrong
        if crate::missing::names_it(&diagnostic.message)
            || (related.iter()).any(|note| crate::missing::names_it(&note.message))
        {
            return;
        }
        let related_information = Some(related);

        let mut state = self.0.lock().unwrap_or_else(PoisonError::into_inner);
        let id = state.next_id;
        let last = counted
            && state
                .diagnostics
                .get(&file.uri)
                .is_some_and(|kept| kept.len() == DIAGNOSTICS_LIMIT);

        let lsp_diagnostic = LspDiagnostic {
            id,
            diagnostic: if last {
                Diagnostic {
                    range,
                    severity: Some(DiagnosticSeverity::WARNING),
                    source: Some("fpp".to_owned()),
                    message: format!(
                        "the diagnostics of this document after the first {DIAGNOSTICS_LIMIT} are not shown"
                    ),
                    ..Diagnostic::default()
                }
            } else {
                Diagnostic {
                    range,
                    severity: Some(diagnostic_level_to_severity(diagnostic.level)),
                    source: Some("fpp".to_owned()),
                    message: uris_to_paths(&self.2, diagnostic.message),
                    related_information,
                    ..Diagnostic::default()
                }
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
fn uris_to_paths(paths: &crate::uri::Paths, message: String) -> String {
    if !message.contains("file://") {
        return message;
    }
    message
        .split(' ')
        .map(|word| match paths.path_in_a_message(word) {
            Some(path) if word.starts_with("file://") => path.display().to_string(),
            _ => word.to_string(),
        })
        .collect::<Vec<_>>()
        .join(" ")
}

/// The errors that the analyses of this process reported outside the one
/// rule (`fpp_analysis::errors_outside_the_rule`): what depends on the cause of
/// such an error is not left out, and reports errors that follow from it
static ERRORS_OUTSIDE_THE_RULE: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);

/// An analysis ended with `errors` reported outside the rule
pub(crate) fn count_errors_outside_the_rule(errors: u64) {
    if errors > 0 {
        tracing::error!("{errors} errors reported outside the rule of failed items");
        ERRORS_OUTSIDE_THE_RULE.fetch_add(errors, std::sync::atomic::Ordering::Relaxed);
    }
}

/// The errors that the analyses of this process have reported outside the
/// rule: the tests that plant errors require that there is none
#[cfg(test)]
pub(crate) fn errors_outside_the_rule() -> u64 {
    ERRORS_OUTSIDE_THE_RULE.load(std::sync::atomic::Ordering::Relaxed)
}
