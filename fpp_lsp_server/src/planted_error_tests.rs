//! One error, planted, changes the diagnostics to those of `fpp-check` and
//! no answer in another file to a different one (order 1 after the
//! fourteenth external review).
//!
//! The cases are `tests/models/planted/cases.tsv`, which
//! `scripts/planted-errors.py` writes from the reference `fpp-check` alone:
//! one model of every class of error message of the `fpp-check` tests that
//! the reference rejects (406 classes at this pin), each
//!
//! * `new`: as a new file that nothing uses, of the F Prime model and of a
//!   model of the reference suite;
//! * `used`: next to a file that uses every definition of its valid twin
//!   (the model with the lines of the error blank) that the reference lets
//!   it use: a constant, a type, a port, a component, an instance, a
//!   topology, an interface, a state machine, a template;
//! * `host`: fragments with an error, in definitions of F Prime that other
//!   files name (component, port, type, enum, struct, array, constant,
//!   state machine, instance, topology, connections, an included file).
//!
//! The rows `none` say which class has no `used` row and why; the test
//! `the_cases_cover_the_classes` holds their number.
//!
//! What is asserted of each case:
//!
//! 1. The diagnostics that the server publishes for the workspace are the
//!    one error of the row (file, line, message): no other, none twice.
//! 2. In every other file, at the first character of an identifier, go to
//!    definition and hover answer what they answer in the valid workspace,
//!    or nothing where the place depends on the failed item, or (a
//!    hover) the name without the value where the definition does; find
//!    references and completion answer no location and no label that the
//!    valid workspace does not answer (but those of the planted text), and
//!    lack only those of places that depend on the failed item;
//!    `fpp/diagramElements` and `fpp/diagram` answer the same, or lack the
//!    elements that depend on it. An answer that is there and differs (a
//!    port number, a target) is a failure.
//!
//! **Depends on**, as decided here, from the text and the valid workspace
//! only: a *unit* is an outermost block in braces that is not a module
//! (a component, a topology, a state machine, an enum, a struct, a module
//! template), or a line outside of such a block (with the lines that its
//! open parentheses and brackets continue on). The failed units are those
//! that the planted lines are in. A unit uses another when go to
//! definition, in the valid workspace, leads from an identifier of the one
//! into the other, or when the analysis of the valid workspace has an
//! implied use (of a port or a type of the framework, for a specifier
//! that names none) from the one into the other. The lines of a file that
//! an `include` inside a block names are of the unit of that block. A
//! place depends on the failed item when its unit is a failed one or uses
//! one, directly or through other units.
//!
//! The expected values are those of the reference (1) and of the valid
//! workspace (2), never those of the workspace with the error.
//!
//! Narrowed, by a seeded hash of the file and the number of the identifier
//! ([`chosen`]): in the F Prime model, one identifier in
//! [`FPRIME_EVERY`] is asked (every diagram of every file is); in the
//! other workspaces every identifier.
//!
//! Run time, measured on 8 cores in a release build: `the_reference_cases`
//! under 2 minutes (bound: 10), `the_f_prime_cases` under 20 minutes
//! (bound: 45; the workflow step has that timeout).
#![cfg(test)]

use crate::global_state::GlobalState;
use crate::handlers::{
    handle_completion, handle_diagram, handle_diagram_elements, handle_goto_definition,
    handle_hover, handle_references,
};
use crate::lsp::utils::client_lines;
use crate::navigation_sweep_tests::{FPRIME_MODEL, copy, fpp_files, scratch, workspace};
use fpp_lsp_parser::{LexedStr, SyntaxKind};
use lsp_types::*;
use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::path::{Path, PathBuf};
use std::str::FromStr;

const PLANTED: &str = "zz-planted.fpp";
const USERS: &str = "zz-users.fpp";
/// One identifier in so many is asked in the F Prime model
const FPRIME_EVERY: u64 = 40;
const SEED: u64 = 0x14_F0_0D;

fn repository() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn unescaped(text: &str) -> String {
    let mut out = String::new();
    let mut chars = text.chars();
    while let Some(c) = chars.next() {
        if c != '\\' {
            out.push(c);
            continue;
        }
        match chars.next() {
            Some('n') => out.push('\n'),
            Some('t') => out.push('\t'),
            Some(other) => out.push(other),
            None => {}
        }
    }
    out
}

fn rows() -> Vec<Vec<String>> {
    let cases = repository().join("fpp_lsp_server/tests/models/planted/cases.tsv");
    (std::fs::read_to_string(cases).unwrap().lines())
        .map(|line| line.split('\t').map(str::to_string).collect())
        .collect()
}

/// Whether the identifier `number` of `file` is asked, of one in `every`
fn chosen(file: &str, number: usize, every: u64) -> bool {
    let mut hash = SEED ^ 0xcbf2_9ce4_8422_2325;
    for byte in file.bytes().chain(number.to_le_bytes()) {
        hash = (hash ^ u64::from(byte)).wrapping_mul(0x0100_0000_01b3);
    }
    (hash >> 17).is_multiple_of(every)
}

#[test]
fn the_choice_is_seeded_and_about_one_in_so_many() {
    let asked = (0..40_000)
        .filter(|n| chosen("Svc/A.fpp", *n, FPRIME_EVERY))
        .count();
    assert!((800..1_200).contains(&asked), "{asked}");
    assert_eq!(
        chosen("Svc/A.fpp", 7, FPRIME_EVERY),
        chosen("Svc/A.fpp", 7, FPRIME_EVERY)
    );
}

/// The text of a line without its comment and its strings
fn code(line: &str) -> String {
    let mut out = String::new();
    let mut in_string = false;
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '"' => in_string = !in_string,
            '\\' if in_string => {
                chars.next();
            }
            '#' | '@' if !in_string => break,
            _ if in_string => {}
            _ => out.push(c),
        }
    }
    out
}

/// A completion item without what it quotes of the text of its definition
/// (`labelDetails`: the parameters of a port)
fn without_quote(item: &Value) -> Value {
    let mut item = item.clone();
    if let Some(item) = item.as_object_mut() {
        item.remove("labelDetails");
    }
    item
}

/// Whether the hover `answer` is `expected` up to the value or the type
/// of what it describes (`(Constant) a` of `(Constant) a = 1`)
fn without_value(answer: &Value, expected: &Value) -> bool {
    let text = |hover: &Value| hover["contents"]["value"].as_str().map(str::to_string);
    let (Some(is), Some(was)) = (text(answer), text(expected)) else {
        return false;
    };
    answer["range"] == expected["range"]
        && (was.strip_prefix(&is))
            .is_some_and(|rest| rest.starts_with(" = ") || rest.starts_with(": "))
}

/// The units of a text ([module documentation](self)): for every line, the
/// first line of its unit
fn units(text: &str) -> Vec<usize> {
    let mut unit = vec![];
    // The blocks that are open: whether each is a module
    let mut blocks: Vec<bool> = vec![];
    let mut started = None;
    let mut continued = 0i64;
    // Whether the line before ends with `\`: this one continues it
    let mut joined = false;
    for (number, line) in text.lines().enumerate() {
        let code = code(line);
        let in_block = blocks.iter().any(|module| !module);
        let first = match (in_block, started) {
            (true, Some(first)) => first,
            _ if continued > 0 || joined => started.unwrap_or(number),
            _ => number,
        };
        started = Some(first);
        unit.push(first);
        let head = code.trim_start();
        let module = head.starts_with("module ") && !head.starts_with("module template");
        for c in code.chars() {
            match c {
                '{' => blocks.push(module && !blocks.iter().any(|module| !module)),
                '}' => {
                    blocks.pop();
                }
                '(' | '[' => continued += 1,
                ')' | ']' => continued -= 1,
                _ => {}
            }
        }
        joined = code.trim_end().ends_with('\\');
        if !blocks.iter().any(|module| !module) && continued <= 0 && !joined {
            continued = 0;
            started = None;
        }
    }
    unit
}

#[test]
fn the_units_of_a_text() {
    let text = "module M {\n  constant a = 1\n  passive component C {\n    enum E { X }\n  }\n  \
                array A = [\n    3\n  ] U32\n}\nconstant b = 2\n";
    assert_eq!(units(text), [0, 1, 2, 2, 2, 5, 5, 5, 8, 9]);
}

/// (file, first line of the unit)
type Unit = (String, usize);

/// What a workspace answers: per request, by (file, offset or element)
#[derive(Default)]
struct Answers {
    /// (file, offset, request) to (line, answer)
    at: BTreeMap<(String, usize, &'static str), (usize, Value)>,
    /// file to its diagram elements
    elements: BTreeMap<String, Value>,
    /// (file, element) to its diagram: `Null` without one
    diagrams: BTreeMap<(String, String), Value>,
}

fn value<T: serde::Serialize, E>(answer: Result<Option<T>, E>) -> Value {
    match answer {
        Ok(Some(answer)) => serde_json::to_value(answer).unwrap(),
        _ => Value::Null,
    }
}

/// The answers in `files` of `directory`: at one identifier in `every`
fn answers(state: &GlobalState, directory: &Path, files: &[String], every: u64) -> Answers {
    let mut answers = Answers::default();
    for name in files {
        let file = directory.join(name);
        let Ok(text) = std::fs::read_to_string(&file) else {
            continue;
        };
        let uri = Uri::from_str(&crate::uri::from_file_path(&file).unwrap()).unwrap();
        let lines = client_lines(&text);
        let lexed = LexedStr::new(&text);
        let mut identifiers = 0;
        for token in 0..lexed.len() {
            if lexed.kind(token) != SyntaxKind::IDENT {
                continue;
            }
            identifiers += 1;
            if !chosen(name, identifiers, every) {
                continue;
            }
            let at = lexed.text_start(token);
            let position = crate::lsp::utils::position(
                &lines,
                state.capabilities.negotiated_encoding(),
                (at as u32).into(),
            );
            let line = position.line as usize;
            let place = TextDocumentPositionParams {
                text_document: TextDocumentIdentifier { uri: uri.clone() },
                position,
            };
            let definition = handle_goto_definition(
                state,
                GotoDefinitionParams {
                    text_document_position_params: place.clone(),
                    work_done_progress_params: Default::default(),
                    partial_result_params: Default::default(),
                },
            );
            let hover = handle_hover(
                state,
                HoverParams {
                    text_document_position_params: place.clone(),
                    work_done_progress_params: Default::default(),
                },
            );
            let references = handle_references(
                state,
                ReferenceParams {
                    text_document_position: place.clone(),
                    work_done_progress_params: Default::default(),
                    partial_result_params: Default::default(),
                    context: ReferenceContext {
                        include_declaration: true,
                    },
                },
            );
            let completion = handle_completion(
                state,
                CompletionParams {
                    text_document_position: place.clone(),
                    work_done_progress_params: Default::default(),
                    partial_result_params: Default::default(),
                    context: None,
                },
            );
            // As the server sends it: without what holds the synthetic name
            // of the parser (`crate::missing::answer`, applied to every
            // answer where the requests are dispatched)
            let mut add = |request, method, answer| {
                let answer = crate::missing::answer(method, answer).unwrap_or(Value::Null);
                (answers.at).insert((name.clone(), at, request), (line, answer));
            };
            add("definition", "textDocument/definition", value(definition));
            add("hover", "textDocument/hover", value(hover));
            add("references", "textDocument/references", value(references));
            add("completion", "textDocument/completion", value(completion));
        }
        let elements =
            handle_diagram_elements(state, crate::lsp_ext::UriRequest { uri: uri.clone() });
        for element in elements.iter().flatten() {
            let diagram = handle_diagram(
                state,
                crate::lsp_ext::DiagramParams {
                    kind: element.kind,
                    name: element.name.clone(),
                    hide_unused_ports: false,
                    transition_action_mode: Default::default(),
                    topology_view: Default::default(),
                    bundle_edges: false,
                },
            );
            answers.diagrams.insert(
                (name.clone(), format!("{:?} {}", element.kind, element.name)),
                crate::missing::answer("fpp/diagram", diagram.unwrap_or(Value::Null))
                    .unwrap_or(Value::Null),
            );
        }
        let elements = (elements.iter().flatten())
            .filter(|element| !crate::missing::names_it(&element.name))
            .map(|element| Value::String(format!("{:?} {}", element.kind, element.name)))
            .collect();
        answers
            .elements
            .insert(name.clone(), Value::Array(elements));
    }
    answers
}

/// The locations in an answer: (file, line, the location)
fn locations(directory: &Path, answer: &Value, into: &mut Vec<(String, usize, String)>) {
    match answer {
        Value::Array(all) => all.iter().for_each(|one| locations(directory, one, into)),
        Value::Object(object) => {
            let uri = object.get("uri").or_else(|| object.get("targetUri"));
            let range = (object.get("range")).or_else(|| object.get("targetSelectionRange"));
            if let (Some(Value::String(uri)), Some(range)) = (uri, range) {
                let root = crate::uri::from_file_path(directory).unwrap();
                let file = uri.strip_prefix(&root).unwrap_or(uri);
                let line = range["start"]["line"].as_u64().unwrap_or(0) as usize;
                into.push((
                    file.trim_start_matches('/').to_string(),
                    line,
                    range.to_string(),
                ));
            }
        }
        _ => {}
    }
}

/// The labels of a completion answer, each with its item
fn labels(answer: &Value) -> BTreeMap<String, &Value> {
    let items = match answer {
        Value::Array(items) => items.as_slice(),
        Value::Object(list) => list["items"].as_array().map_or(&[][..], Vec::as_slice),
        _ => &[],
    };
    (items.iter())
        .map(|item| (item["label"].as_str().unwrap_or_default().to_string(), item))
        .collect()
}

/// The valid workspace: its answers and what depends on what
struct Valid {
    directory: PathBuf,
    files: Vec<String>,
    answers: Answers,
    units: HashMap<String, Vec<usize>>,
    texts: HashMap<String, String>,
    /// unit to the units that use it
    users: HashMap<Unit, HashSet<Unit>>,
    /// included file to the unit that includes it ([`includes`])
    includes: HashMap<String, Unit>,
}

/// Each file that an `include` inside a block (a component, a topology)
/// names, with the unit of that block: its lines are of that unit. (A
/// file that is included outside of a block has its own units.)
fn includes(
    texts: &HashMap<String, String>,
    units: &HashMap<String, Vec<usize>>,
) -> HashMap<String, Unit> {
    let mut includes: HashMap<String, Unit> = HashMap::new();
    for (file, text) in texts {
        for (line, written) in text.split('\n').enumerate() {
            let Some(named) = written.trim().strip_prefix("include \"") else {
                continue;
            };
            let first = units[file].get(line).copied().unwrap_or(line);
            if first == line {
                continue;
            }
            let named = named.split('"').next().unwrap_or_default();
            let mut path: Vec<&str> = file.split('/').collect();
            path.pop();
            for part in named.split('/') {
                match part {
                    "." | "" => {}
                    ".." => drop(path.pop()),
                    part => path.push(part),
                }
            }
            includes.insert(path.join("/"), (file.clone(), first));
        }
    }
    // A file included by an included file is of the outermost unit
    for _ in 0..8 {
        for (file, unit) in includes.clone() {
            if let Some(outer) = includes.get(&unit.0) {
                includes.insert(file, outer.clone());
            }
        }
    }
    includes
}

impl Valid {
    /// The valid workspace in `directory`: `every` as in [`answers`]; the
    /// uses are those of every identifier
    fn new(directory: &Path, every: u64) -> Result<Valid, String> {
        let state = workspace(directory);
        let found = published(&state, directory);
        if !found.is_empty() {
            return Err(format!("the valid workspace has errors: {found:?}"));
        }
        let mut paths = vec![];
        fpp_files(directory, &mut paths, true);
        paths.sort();
        let files: Vec<String> = (paths.iter())
            .map(|path| {
                (path.strip_prefix(directory).unwrap())
                    .to_string_lossy()
                    .to_string()
            })
            .collect();
        let texts: HashMap<String, String> = (files.iter())
            .filter_map(|file| {
                let text = std::fs::read_to_string(directory.join(file)).ok()?;
                Some((file.clone(), text))
            })
            .collect();
        let units: HashMap<String, Vec<usize>> = (texts.iter())
            .map(|(file, text)| (file.clone(), units(text)))
            .collect();
        let all = fpp_core::run_ref(&state.context, || answers(&state, directory, &files, 1));
        let includes = includes(&texts, &units);
        let unit_of = |file: &str, line: usize| -> Unit {
            if let Some(includer) = includes.get(file) {
                return includer.clone();
            }
            let first = units.get(file).and_then(|unit| unit.get(line)).copied();
            (file.to_string(), first.unwrap_or(line))
        };
        let mut users: HashMap<Unit, HashSet<Unit>> = HashMap::new();
        // The uses that no identifier is written for: the ports and the
        // types of the framework that a specifier implies
        fpp_core::run_ref(&state.context, || {
            let root = crate::uri::from_file_path(directory).unwrap();
            let place = |node: &fpp_core::Node| {
                let span = fpp_core::Spanned::span(node);
                let (start, uri) = (span.start(), span.file().uri());
                let file = uri.strip_prefix(&root).unwrap_or(&uri);
                unit_of(file.trim_start_matches('/'), start.line() as usize)
            };
            for (user, implied) in &state.analysis.implied_use_map {
                let all = (implied.constants.iter())
                    .chain(&implied.ports)
                    .chain(&implied.types);
                for used in all {
                    if let Some(symbol) = state.analysis.use_def_map.get(&used.id()) {
                        (users
                            .entry(place(&fpp_analysis::semantics::SymbolInterface::node(
                                symbol,
                            )))
                            .or_default())
                        .insert(place(user));
                    }
                }
            }
        });
        for ((file, _, request), (line, answer)) in &all.at {
            if *request != "definition" {
                continue;
            }
            let mut targets = vec![];
            locations(directory, answer, &mut targets);
            for (target, target_line, _) in targets {
                (users.entry(unit_of(&target, target_line)).or_default())
                    .insert(unit_of(file, *line));
            }
        }
        let mut answers = all;
        if every > 1 {
            let mut number: HashMap<String, usize> = HashMap::new();
            let mut last = None;
            answers.at.retain(|(file, at, _), _| {
                if last != Some((file.clone(), *at)) {
                    *number.entry(file.clone()).or_default() += 1;
                    last = Some((file.clone(), *at));
                }
                chosen(file, number[file], every)
            });
        }
        Ok(Valid {
            directory: directory.to_path_buf(),
            files,
            answers,
            units,
            texts,
            users,
            includes,
        })
    }

    fn unit(&self, file: &str, line: usize) -> Unit {
        if let Some(includer) = self.includes.get(file) {
            return includer.clone();
        }
        let first = (self.units.get(file)).and_then(|unit| unit.get(line));
        (file.to_string(), first.copied().unwrap_or(line))
    }

    /// The units that depend on the lines `lines` of `file`
    /// `file` and the files that include it, directly or not: the files
    /// that the reference does not read when `file` has a syntax error
    fn unread_with(&self, file: &str) -> Vec<String> {
        let mut unread = vec![file.to_string()];
        for _ in 0..8 {
            for (includer, text) in &self.texts {
                let includes = text.split('\n').any(|line| {
                    (line.trim().strip_prefix("include \""))
                        .and_then(|named| named.split('"').next())
                        .and_then(|named| named.rsplit('/').next())
                        .is_some_and(|named| {
                            unread.iter().any(|file| {
                                file.rsplit('/').next() == Some(named)
                                    && file.split('/').count() > 1
                                    && includer.rsplit_once('/').map(|(d, _)| d)
                                        == file.rsplit_once('/').map(|(d, _)| d)
                            })
                        })
                });
                if includes && !unread.contains(includer) {
                    unread.push(includer.clone());
                }
            }
        }
        unread
    }

    fn dependents(&self, file: &str, lines: impl Iterator<Item = usize>) -> HashSet<Unit> {
        let mut depend: HashSet<Unit> = HashSet::new();
        let mut next: Vec<Unit> = lines.map(|line| self.unit(file, line)).collect();
        while let Some(unit) = next.pop() {
            if depend.insert(unit.clone()) {
                next.extend(self.users.get(&unit).into_iter().flatten().cloned());
            }
        }
        depend
    }
}

/// The diagnostics of the workspace as (file, line, first line of the
/// message), in order
fn published(state: &GlobalState, directory: &Path) -> Vec<(String, usize, String)> {
    let root = crate::uri::from_file_path(directory).unwrap();
    let mut all: Vec<(String, usize, String)> = (state.diagnostics.all().iter())
        .flat_map(|(uri, diagnostics)| {
            let file = uri.strip_prefix(&root).unwrap_or(uri);
            let file = file.trim_start_matches('/').to_string();
            (diagnostics.iter()).map(move |d| {
                let message = d.message.lines().next().unwrap_or_default().to_string();
                (file.clone(), d.range.start.line as usize, message)
            })
        })
        .collect();
    all.sort();
    all
}

/// One case: the workspace in the directory of `valid` has the error now
struct Planted<'a> {
    name: String,
    valid: &'a Valid,
    /// The file and the lines of the error
    file: &'a str,
    first: usize,
    last: usize,
    /// The text with the error, of those lines or of the new file
    text: &'a str,
    expected: (String, usize, String),
    /// The other errors of a model of several (`more` of the row)
    more: Vec<(usize, String)>,
    /// The reference does not say what the other errors are (`*`)
    any_more: bool,
    /// Whether the reference's own `fpp-syntax` rejects the text (the
    /// row says so): no definition of the file is analyzed then, and
    /// every unit of the file is a failed one
    unread: bool,
    every: u64,
}

impl Planted<'_> {
    fn check(&self, failures: &mut Vec<String>, counts: &mut Counts) {
        let valid = self.valid;
        let state = workspace(&valid.directory);
        counts.cases += 1;
        // 1. The diagnostics are the one of the reference
        let found = published(&state, &valid.directory);
        let (file, line, message) = &self.expected;
        let first = |one: &(String, usize, String)| {
            one.2 == *message && (file.is_empty() || one == &self.expected)
        };
        let other = |one: &(String, usize, String)| {
            one.0 == self.file
                && one.1 != self.expected.1
                && (self.any_more || self.more.contains(&(one.1, one.2.clone())))
        };
        // The lexer of the reference reports every invalid token of the
        // file (`fpp_core::ReportedErrors`); the row has its first
        let token = fpp_core::INVALID_TOKEN_PREFIX;
        let further_token = |one: &(String, usize, String)| {
            message.starts_with(token) && one.0 == self.file && one.2.starts_with(token)
        };
        let once = found.iter().collect::<BTreeSet<_>>().len() == found.len();
        let same = once
            && found
                .first()
                .is_some_and(|one| first(one) || !message.starts_with(token))
            && found.iter().filter(|one| first(one)).count() == 1
            && found
                .iter()
                .all(|one| first(one) || other(one) || further_token(one));
        if !same {
            failures.push(format!(
                "{}: the diagnostics are {found:?}, the reference reports {file}:{line}: {message}",
                self.name
            ));
        }
        // 2. The answers in the other files
        let others: Vec<String> = (valid.files.iter())
            .filter(|file| *file != self.file)
            .cloned()
            .collect();
        let found = fpp_core::run_ref(&state.context, || {
            answers(&state, &valid.directory, &others, self.every)
        });
        // The failed items: the units of the planted lines and of the
        // lines where the reference reports the errors (the head of a
        // component that lacks a port for the planted line)
        let reported = (self.expected.0 == self.file).then_some(self.expected.1);
        let failed = (self.first..=self.last)
            .chain(reported)
            .chain(self.more.iter().map(|(line, _)| *line));
        let mut depend = valid.dependents(self.file, failed);
        if self.unread {
            // And every unit of the file, and of the file that includes it
            let unread = valid.unread_with(self.file);
            for file in &unread {
                let lines = valid.texts[file].split('\n').count();
                depend.extend(valid.dependents(file, 0..lines));
            }
        }
        let depends = |file: &str, line: usize| depend.contains(&valid.unit(file, line));
        let in_planted =
            |file: &str, line: usize| file == self.file && (self.first..=self.last).contains(&line);
        let mut differ = 0;
        let mut fail = |what: String| {
            differ += 1;
            if differ <= 3 {
                failures.push(format!("{}: {what}", self.name));
            }
        };
        for (key, (line, expected)) in &valid.answers.at {
            let (file, at, request) = key;
            if file == self.file {
                continue;
            }
            counts.compared += 1;
            let Some((_, answer)) = found.at.get(key) else {
                fail(format!("{file}:{at} {request}: not asked"));
                continue;
            };
            if answer == expected {
                continue;
            }
            let place = format!("{file}:{} ({at}) {request}", line + 1);
            match *request {
                "references" => {
                    let (mut was, mut is) = (vec![], vec![]);
                    locations(&valid.directory, expected, &mut was);
                    locations(&valid.directory, answer, &mut is);
                    for location in &is {
                        if !was.contains(location) && location.0 != self.file {
                            fail(format!("{place}: {location:?} is new"));
                        }
                    }
                    // A planted text of more lines than it replaces
                    // moves what is below it in its file
                    let grown = self.text.split('\n').count() - (self.last - self.first + 1);
                    for location in &was {
                        let (file, line, range) = location;
                        let moved = (file == self.file && *line > self.last).then(|| {
                            let mut range: Value = serde_json::from_str(range).unwrap();
                            for end in ["start", "end"] {
                                let at = range[end]["line"].as_u64().unwrap();
                                range[end]["line"] = (at + grown as u64).into();
                            }
                            (file.clone(), line + grown, range.to_string())
                        });
                        if !is.contains(moved.as_ref().unwrap_or(location))
                            && !in_planted(file, *line)
                            && !depends(file, *line)
                        {
                            fail(format!("{place}: {location:?} is gone and does not depend"));
                        }
                    }
                    counts.absent += 1;
                }
                "completion" => {
                    let (was, is) = (labels(expected), labels(answer));
                    for (label, item) in &is {
                        match was.get(label) {
                            Some(expected) if expected == item => {}
                            // What the item quotes of the failed definition
                            // is of the planted text, which the valid
                            // workspace does not have, and what it quotes
                            // of a definition that depends on the failed
                            // one is unknown: the rest is the same
                            Some(expected)
                                if (self.failed_names(label)
                                    || self.names_what_depends(label, &depend))
                                    && without_quote(expected) == without_quote(item) => {}
                            Some(expected) => {
                                fail(format!("{place}: `{label}` is {item}, was {expected}"))
                            }
                            None if self.names(label) || self.expands(label) => {}
                            None => fail(format!("{place}: `{label}` is new")),
                        }
                    }
                    for label in was.keys() {
                        if !is.contains_key(label)
                            && !depends(file, *line)
                            && !self.names_what_depends(label, &depend)
                        {
                            fail(format!("{place}: `{label}` is gone and does not depend"));
                        }
                    }
                    counts.absent += 1;
                }
                _ if answer.is_null() && depends(file, *line) => counts.absent += 1,
                // A definition that depends on the failed item is still
                // named (`crate::util::is_named`): described as in the
                // valid workspace, without the value that is unknown
                "hover"
                    if without_value(answer, expected) && {
                        let mut defined = vec![];
                        if let Some((_, definition)) =
                            valid.answers.at.get(&(file.clone(), *at, "definition"))
                        {
                            locations(&valid.directory, definition, &mut defined);
                        }
                        (defined.iter())
                            .any(|(file, line, _)| in_planted(file, *line) || depends(file, *line))
                    } =>
                {
                    counts.absent += 1
                }
                _ if answer.is_null() => fail(format!(
                    "{place}: no answer, and the place does not depend: was {expected:.300}"
                )),
                _ => fail(format!("{place}: {answer:.300}\n    was {expected:.300}")),
            }
        }
        for (file, expected) in &valid.answers.elements {
            if file == self.file {
                continue;
            }
            counts.compared += 1;
            let answer = found.elements.get(file).unwrap_or(&Value::Null);
            if answer == expected {
                continue;
            }
            let none = vec![];
            let is = answer.as_array().unwrap_or(&none);
            for element in is {
                if !expected.as_array().is_some_and(|was| was.contains(element)) {
                    fail(format!("{file} diagram elements: {element} is new"));
                }
            }
            for element in expected.as_array().unwrap_or(&none) {
                let name = element.as_str().unwrap_or_default();
                if !is.contains(element) && !self.element_depends(file, name, &depend) {
                    fail(format!(
                        "{file} diagram elements: {element} is gone and does not depend"
                    ));
                }
            }
            counts.absent += 1;
        }
        for (key, expected) in &valid.answers.diagrams {
            let (file, element) = key;
            if file == self.file {
                continue;
            }
            counts.compared += 1;
            counts.diagrams += usize::from(!expected.is_null());
            let answer = found.diagrams.get(key).unwrap_or(&Value::Null);
            if answer == expected {
                continue;
            }
            if answer.is_null() && self.element_depends(file, element, &depend) {
                counts.absent += 1;
            } else if answer.is_null() {
                fail(format!(
                    "{file} diagram of {element}: none, and it does not depend"
                ));
            } else {
                let (is, was) = (answer.to_string(), expected.to_string());
                let at = is
                    .bytes()
                    .zip(was.bytes())
                    .take_while(|(a, b)| a == b)
                    .count();
                let from = at.saturating_sub(60);
                fail(format!(
                    "{file} diagram of {element} differs: ...{}\n    was ...{}",
                    is.get(from..(at + 60).min(is.len())).unwrap_or_default(),
                    was.get(from..(at + 60).min(was.len())).unwrap_or_default()
                ));
            }
        }
        if differ > 3 {
            failures.push(format!("{}: {differ} answers differ", self.name));
        }
    }

    /// Whether the planted text names `label`
    fn names(&self, label: &str) -> bool {
        let last = label.rsplit('.').next().unwrap_or(label);
        self.text
            .split(|c: char| !c.is_alphanumeric() && c != '_')
            .any(|word| word == last)
    }

    /// Whether the planted text expands a template and its file names
    /// `label`: what an expansion that failed defines is named (a use of
    /// it resolves, `crate::util::is_named`), and the valid workspace,
    /// which has no such expansion, does not have it
    fn expands(&self, label: &str) -> bool {
        let last = label.rsplit('.').next().unwrap_or(label);
        let is_word = |text: &str, wanted: &str| {
            text.split(|c: char| !c.is_alphanumeric() && c != '_')
                .any(|word| word == wanted)
        };
        is_word(self.text, "expand")
            && (self.valid.texts.get(self.file)).is_some_and(|text| is_word(text, last))
    }

    /// Whether the unit with the planted lines opens with the name `label`
    fn failed_names(&self, label: &str) -> bool {
        let last = label.rsplit('.').next().unwrap_or(label);
        let (Some(text), Some(units)) = (
            self.valid.texts.get(self.file),
            self.valid.units.get(self.file),
        ) else {
            return false;
        };
        (units.get(self.first))
            .and_then(|first| text.lines().nth(*first))
            .is_some_and(|line| {
                line.split(|c: char| !c.is_alphanumeric() && c != '_')
                    .any(|word| word == last)
            })
    }

    /// Whether a unit that depends on the failed item names `label`
    fn names_what_depends(&self, label: &str, depend: &HashSet<Unit>) -> bool {
        let last = label.rsplit('.').next().unwrap_or(label);
        depend.iter().any(|(file, first)| {
            let (Some(text), Some(units)) =
                (self.valid.texts.get(file), self.valid.units.get(file))
            else {
                return false;
            };
            (text.lines().zip(units))
                .filter(|(_, unit)| *unit == first)
                .flat_map(|(line, _)| line.split(|c: char| !c.is_alphanumeric() && c != '_'))
                .any(|word| word == last)
        }) || (self.valid.includes.iter()).any(|(included, unit)| {
            // (the lines of a file that such a unit includes are of it)
            depend.contains(unit)
                && (self.valid.texts.get(included)).is_some_and(|text| {
                    text.split(|c: char| !c.is_alphanumeric() && c != '_')
                        .any(|word| word == last)
                })
        })
    }

    /// Whether the diagram element `element` ("Kind Qualified.Name") of
    /// `file` depends on the failed item: a unit of the file that depends
    /// on it opens with its name (for a connection group: with the name
    /// of its topology)
    fn element_depends(&self, file: &str, element: &str, depend: &HashSet<Unit>) -> bool {
        // A connection group is of its topology: `Topology.Group`
        let element = match element.strip_prefix("ConnectionGroup ") {
            Some(group) => group
                .rsplit_once('.')
                .map_or(group, |(topology, _)| topology),
            None => element,
        };
        let name = element.rsplit(['.', ' ']).next().unwrap_or(element);
        let Some(text) = self.valid.texts.get(file) else {
            return false;
        };
        depend.iter().any(|(of, first)| {
            of == file
                && (text.lines().nth(*first)).is_some_and(|line| {
                    line.split(|c: char| !c.is_alphanumeric() && c != '_')
                        .any(|word| word == name)
                })
        })
    }
}

#[derive(Debug, Default)]
struct Counts {
    cases: usize,
    compared: usize,
    /// The answers that differ from the valid one and are accepted: they
    /// lack what depends on the failed item
    absent: usize,
    diagrams: usize,
}

fn report(failures: &[String], counts: &Counts) {
    // Every error of every case was reported in the visit of a member,
    // which the rule then left out (`fpp_analysis::errors_outside_the_rule`)
    assert_eq!(
        crate::diagnostics::errors_outside_the_rule(),
        0,
        "errors were reported outside the rule of failed items"
    );
    println!("{counts:?}");
    if !failures.is_empty() {
        let shown: Vec<&str> = failures.iter().take(60).map(String::as_str).collect();
        panic!("{} failures:\n{}", failures.len(), shown.join("\n"));
    }
}

fn more(field: &str) -> Vec<(usize, String)> {
    (unescaped(field).lines())
        .filter_map(|line| line.split_once(' '))
        .map(|(line, message)| (line.parse().unwrap(), message.to_string()))
        .collect()
}

fn line_of(row: &[String], field: usize) -> usize {
    row[field].parse().unwrap()
}

/// The classes: each has a `new` row in F Prime and in a reference model,
/// or says why not, and the classes without a `used` row are those of a
/// command line
#[test]
fn the_cases_cover_the_classes() {
    let rows = rows();
    let classes = |kind: &str, with: &dyn Fn(&[String]) -> bool| -> BTreeSet<String> {
        (rows.iter())
            .filter(|row| row[0] == kind && with(row))
            .map(|row| row[1].clone())
            .collect()
    };
    let all: BTreeSet<String> = (rows.iter())
        .filter(|row| row[0] != "host")
        .map(|row| row[1].clone())
        .collect();
    assert!(all.len() >= 406, "{}", all.len());
    let in_fprime = classes("new", &|row| row[3] == "fprime");
    let in_reference = classes("new", &|row| row[3] != "fprime");
    let used = classes("used", &|_| true);
    let unused = classes("none", &|row| !row[3].starts_with("another error"));
    // (The reference accepts the model of the others in that workspace:
    // each such row says so)
    assert!(in_fprime.len() >= 305, "{}", in_fprime.len());
    assert!(in_reference.len() >= 380, "{}", in_reference.len());
    assert_eq!(used.len() + unused.len(), all.len());
    assert!(used.len() >= 398, "{}", used.len());
    // The classes without one are the errors of a command line (a file
    // that cannot be opened), which no definition holds
    let of_command_line = classes("none", &|row| row[3] == "command line");
    let without: Vec<&String> = all.difference(&used).collect();
    assert!(
        (without.iter()).all(|class| {
            of_command_line.contains(*class) && class.starts_with("cannot open file")
        }),
        "{without:?}"
    );
    assert_eq!(without.len(), 8, "{without:?}");
    let kinds: BTreeSet<&str> = (rows.iter())
        .filter(|row| row[0] == "host")
        .map(|row| row[1].trim_end_matches(" own"))
        .collect();
    assert_eq!(
        kinds.into_iter().collect::<Vec<_>>(),
        [
            "array",
            "component",
            "connections",
            "constant",
            "enum",
            "included",
            "instance",
            "port",
            "state machine",
            "struct",
            "topology",
            "type"
        ]
    );
}

/// The cases in workspaces of the reference models: `used`, and `new` in a
/// model of the reference suite
#[test]
fn the_reference_cases() {
    let rows = rows();
    let mut failures = vec![];
    let mut counts = Counts::default();
    let only = std::env::var("FPP_PLANTED_ONLY").ok();
    for (number, row) in rows.iter().enumerate() {
        let name = format!("{} {} ({})", row[0], row[1], row[2]);
        if only
            .as_ref()
            .is_some_and(|only| !name.contains(only.as_str()))
        {
            continue;
        }
        match row[0].as_str() {
            "used" => {
                let mut model = std::fs::read_to_string(repository().join(&row[2])).unwrap();
                if let Some(wrap) = row.get(10).filter(|wrap| !wrap.is_empty()) {
                    model = format!("{wrap}\n{}\n}}\n", model.trim_end_matches('\n'));
                }
                let (first, last) = (line_of(row, 3), line_of(row, 4));
                let filler = row.get(11).map(String::as_str).unwrap_or_default();
                let twin: Vec<&str> = (model.split('\n').enumerate())
                    .map(|(line, text)| match line {
                        line if line == first => filler,
                        line if (first..=last).contains(&line) => "",
                        _ => text,
                    })
                    .collect();
                let directory = scratch(&format!("planted/used-{number}"));
                std::fs::write(directory.join(PLANTED), twin.join("\n")).unwrap();
                std::fs::write(directory.join(USERS), unescaped(&row[5])).unwrap();
                let valid = match Valid::new(&directory, 1) {
                    Ok(valid) => valid,
                    Err(error) => {
                        failures.push(format!("{name}: {error:.300}"));
                        continue;
                    }
                };
                std::fs::write(directory.join(PLANTED), &model).unwrap();
                let text = model.split('\n').collect::<Vec<_>>()[first..=last].join("\n");
                Planted {
                    name,
                    valid: &valid,
                    file: PLANTED,
                    first,
                    last,
                    text: &text,
                    expected: (row[6].clone(), line_of(row, 7), unescaped(&row[8])),
                    more: more(&row[9]),
                    any_more: row[9] == "*",
                    every: 1,
                    unread: false,
                }
                .check(&mut failures, &mut counts);
                let _ = std::fs::remove_dir_all(&directory);
            }
            "new" if row[3] != "fprime" => {
                let model = std::fs::read_to_string(repository().join(&row[2])).unwrap();
                let directory = scratch(&format!("planted/new-{number}"));
                std::fs::copy(repository().join(&row[3]), directory.join("model.fpp")).unwrap();
                let valid = match Valid::new(&directory, 1) {
                    Ok(valid) => valid,
                    Err(error) => {
                        failures.push(format!("{name}: {error:.300}"));
                        continue;
                    }
                };
                std::fs::write(directory.join(PLANTED), &model).unwrap();
                Planted {
                    name,
                    valid: &valid,
                    file: PLANTED,
                    first: 0,
                    last: 0,
                    text: &model,
                    expected: (row[4].clone(), line_of(row, 5), unescaped(&row[6])),
                    more: more(&row[7]),
                    any_more: row[7] == "*",
                    every: 1,
                    unread: false,
                }
                .check(&mut failures, &mut counts);
                let _ = std::fs::remove_dir_all(&directory);
            }
            _ => {}
        }
    }
    report(&failures, &counts);
    if only.is_none() {
        assert!(counts.cases >= 680, "{counts:?}");
        assert!(counts.compared > 20_000, "{counts:?}");
    }
}

/// The cases in the F Prime model: `new` and `host`
#[test]
#[ignore = "needs a checkout of nasa/fprime: FPP_NAVIGATION_FPRIME"]
fn the_f_prime_cases() {
    let fprime = PathBuf::from(
        std::env::var_os("FPP_NAVIGATION_FPRIME").expect("FPP_NAVIGATION_FPRIME is not set"),
    );
    let directory = scratch("planted/fprime");
    for model in FPRIME_MODEL {
        copy(&fprime.join(model), &directory.join(model), &|path| {
            path.file_name().is_some_and(|name| name == "test")
        });
    }
    let valid = Valid::new(&directory, FPRIME_EVERY).unwrap();
    let rows = rows();
    let mut failures = vec![];
    let mut counts = Counts::default();
    let only = std::env::var("FPP_PLANTED_ONLY").ok();
    for row in &rows {
        let name = format!("{} {} ({})", row[0], row[1], row[2]);
        if only
            .as_ref()
            .is_some_and(|only| !name.contains(only.as_str()))
        {
            continue;
        }
        match row[0].as_str() {
            "new" if row[3] == "fprime" => {
                let model = std::fs::read_to_string(repository().join(&row[2])).unwrap();
                std::fs::write(directory.join(PLANTED), &model).unwrap();
                Planted {
                    name,
                    valid: &valid,
                    file: PLANTED,
                    first: 0,
                    last: 0,
                    text: &model,
                    expected: (row[4].clone(), line_of(row, 5), unescaped(&row[6])),
                    more: more(&row[7]),
                    any_more: row[7] == "*",
                    every: FPRIME_EVERY,
                    unread: false,
                }
                .check(&mut failures, &mut counts);
                std::fs::remove_file(directory.join(PLANTED)).unwrap();
            }
            "host" => {
                let file = &row[2];
                let line = line_of(row, 3);
                let text = unescaped(&row[4]);
                let original = std::fs::read_to_string(directory.join(file)).unwrap();
                let mut lines: Vec<&str> = original.split('\n').collect();
                lines[line] = &text;
                std::fs::write(directory.join(file), lines.join("\n")).unwrap();
                Planted {
                    name,
                    valid: &valid,
                    file,
                    first: line,
                    last: line,
                    text: &text,
                    expected: (row[6].clone(), line_of(row, 7), unescaped(&row[8])),
                    more: vec![],
                    any_more: false,
                    every: FPRIME_EVERY,
                    unread: row.get(9).is_some_and(|read| read == "syntax"),
                }
                .check(&mut failures, &mut counts);
                std::fs::write(directory.join(file), original).unwrap();
            }
            _ => {}
        }
    }
    report(&failures, &counts);
    if only.is_none() {
        assert!(counts.cases >= 380, "{counts:?}");
        assert!(counts.diagrams >= 100 * counts.cases / 2, "{counts:?}");
    }
}

/// Two errors that share nothing, in two files: the analysis publishes one
/// error, its first, which is the one that the reference reports for the
/// model (fifteenth review, finding 3). `tests/models/independent`: the
/// reference reports an error for the model with `a.fpp` and one for the
/// model with `b.fpp` (`each`), and `expected` for the model with both;
/// `scripts/server-fixtures.py` writes and checks the two files. With
/// either file alone the server reports that file's.
#[test]
fn of_two_independent_errors_the_first_is_published() {
    let cases = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/independent");
    let mut names: Vec<String> = (std::fs::read_dir(&cases).unwrap().flatten())
        .map(|entry| entry.file_name().to_string_lossy().into_owned())
        .collect();
    names.sort();
    assert!(names.len() >= 9, "{names:?}");
    let error = |line: &str| -> (String, usize, String) {
        let mut parts = line.splitn(3, ':');
        let file = parts.next().unwrap().to_string();
        let at = parts.next().unwrap().parse().unwrap();
        (file, at, parts.next().unwrap().trim_start().to_string())
    };
    let mut failures = vec![];
    for name in &names {
        let case = cases.join(name);
        let read = |file: &str| std::fs::read_to_string(case.join(file)).unwrap();
        let (each, expected) = (read("each"), read("expected"));
        let each: Vec<_> = each.lines().map(error).collect();
        let models: [(&[&str], _); 3] = [
            (&["b.fpp"], each[0].clone()),
            (&["a.fpp"], each[1].clone()),
            (&[], error(expected.trim_end_matches('\n'))),
        ];
        for (without, expected) in models {
            let directory = scratch(&format!("independent/{name}/{}", without.len()));
            copy(&case, &directory, &|path| {
                (without.iter()).any(|file| path.file_name().is_some_and(|n| n == *file))
            });
            let state = workspace(&directory);
            let found = published(&state, &directory);
            if found != [expected.clone()] {
                failures.push(format!(
                    "{name} without {without:?}: {found:?}, the reference reports {expected:?}"
                ));
            }
        }
    }
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}
