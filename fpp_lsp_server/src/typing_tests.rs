//! A name that is being typed silences nothing else, and a definition in
//! a file that is included n times answers for every inclusion (close-out
//! of unit F, findings 3.A1, 3.A2 and 3.I1).
//!
//! **Typing.** At a use of a valid workspace the name is cut in half, as
//! it is while it is typed: an error of the analysis (`symbol B is not
//! defined`), not of the syntax. Then
//!
//! 1. completion at the cut offers the name, when completion at the end of
//!    the whole name offers it in the valid text (3.A1);
//! 2. at every identifier of the file on another line, go to definition
//!    and find references answer what they answer in the valid text, but
//!    for the locations on the line of the cut, and hover answers where it
//!    answered (3.A1, 3.A2). An answer may be lost only at a member of
//!    what the cut name names (a port of the component whose name is cut
//!    in the definition of an instance): that is not known without it.
//!    In the models of the reference, where a cut is often in a
//!    definition that the rest of the file uses, a lost answer is counted
//!    and the count bounded ([`REFERENCE_LOST`]); another answer than
//!    that of the valid text is a failure everywhere.
//!
//! The expected values are those of the valid workspace, never those of
//! the workspace with the cut. Which uses are cut is [`chosen`], by a
//! seeded hash: the same on every run and platform.
//!
//! **Included n times.** For every identifier of a workspace, in every
//! file (the included ones too): where go to definition leads to one name,
//! find references at that name answers what it answers at the
//! identifier. A name in the text has one list of references, whichever
//! inclusion defines what a use of it names: so the references at a
//! definition are the union of those of its inclusions.
#![cfg(test)]

use crate::global_state::GlobalState;
use crate::handlers::{handle_completion, handle_goto_definition, handle_hover, handle_references};
use crate::lsp::utils::client_lines;
use crate::navigation_sweep_tests::{FPRIME_MODEL, copy, fpp_files, scratch, workspace};
use fpp_lsp_parser::{LexedStr, SyntaxKind};
use lsp_types::*;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::str::FromStr;

fn models() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models")
}

/// A location as (file, line, first column, last line, last column)
type Place = (String, u32, u32, u32, u32);

fn place(location: &Location) -> Place {
    let Range { start, end } = location.range;
    let uri = location.uri.as_str().to_string();
    (uri, start.line, start.character, end.line, end.character)
}

/// The offset of a line and a column in UTF-16 units, as the server
/// answers a client that names no encoding
fn offset_of(text: &str, line: u32, character: u32) -> Option<usize> {
    let mut start = 0;
    for _ in 0..line {
        start += text[start..].find('\n')? + 1;
    }
    let mut units = 0;
    for (at, c) in text[start..].char_indices() {
        if units >= character as usize {
            return Some(start + at);
        }
        units += c.len_utf16();
    }
    Some(text.len())
}

/// The answers at one identifier
#[derive(Debug, Clone, PartialEq, Default)]
struct Answer {
    definition: Vec<Place>,
    references: Vec<Place>,
    hover: Option<String>,
    /// Whether the identifier is the name of a definition
    is_name: bool,
}

/// An identifier of a file: where it starts and what it is
#[derive(Debug, Clone)]
struct Identifier {
    start: usize,
    line: u32,
    text: String,
}

fn identifiers(text: &str) -> Vec<Identifier> {
    let lexed = LexedStr::new(text);
    (0..lexed.len())
        .filter(|token| lexed.kind(*token) == SyntaxKind::IDENT)
        .map(|token| {
            let start = lexed.text_start(token);
            Identifier {
                start,
                line: text[..start].matches('\n').count() as u32,
                text: lexed.text(token).to_string(),
            }
        })
        .collect()
}

fn uri_of(file: &Path) -> Uri {
    Uri::from_str(&crate::uri::from_file_path(file).unwrap()).unwrap()
}

fn at(state: &GlobalState, uri: &Uri, text: &str, offset: usize) -> TextDocumentPositionParams {
    let position = crate::lsp::utils::position(
        &client_lines(text),
        state.capabilities.negotiated_encoding(),
        (offset as u32).into(),
    );
    TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: uri.clone() },
        position,
    }
}

fn answer(state: &GlobalState, uri: &Uri, text: &str, offset: usize) -> Answer {
    let place_at = at(state, uri, text, offset);
    let place_of = place_at.clone();
    let definition = handle_goto_definition(
        state,
        GotoDefinitionParams {
            text_document_position_params: place_at.clone(),
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
        },
    );
    let mut definition: Vec<Place> = match definition.unwrap() {
        None => vec![],
        Some(GotoDefinitionResponse::Scalar(location)) => vec![place(&location)],
        Some(GotoDefinitionResponse::Array(locations)) => locations.iter().map(place).collect(),
        Some(GotoDefinitionResponse::Link(_)) => panic!("a link"),
    };
    definition.sort();
    let references = handle_references(
        state,
        ReferenceParams {
            text_document_position: place_at.clone(),
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
            context: ReferenceContext {
                include_declaration: true,
            },
        },
    );
    let mut references: Vec<Place> = (references.unwrap().iter().flatten()).map(place).collect();
    references.sort();
    let hover = handle_hover(
        state,
        HoverParams {
            text_document_position_params: place_at,
            work_done_progress_params: Default::default(),
        },
    );
    let hover = hover.unwrap().map(|hover| match hover.contents {
        HoverContents::Markup(contents) => contents.value,
        other => panic!("{other:?}"),
    });
    let position = &place_of.position;
    let is_name = crate::util::position_to_offset(state, uri, position)
        .and_then(|offset| crate::util::target_at(state, uri, offset))
        .is_some_and(|target| matches!(target.at, fpp_ast::Node::Name(_)));
    Answer {
        definition,
        references,
        hover,
        is_name,
    }
}

/// The labels that completion offers at `offset`
fn offered(state: &GlobalState, uri: &Uri, text: &str, offset: usize) -> Vec<String> {
    let answer = handle_completion(
        state,
        CompletionParams {
            text_document_position: at(state, uri, text, offset),
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
            context: None,
        },
    );
    match answer.unwrap() {
        None => vec![],
        Some(CompletionResponse::Array(items)) => items,
        Some(CompletionResponse::List(list)) => list.items,
    }
    .into_iter()
    .filter(|item| item.kind != Some(CompletionItemKind::KEYWORD))
    .map(|item| item.label.trim_start_matches('$').to_string())
    .collect()
}

/// The seed of the choice of the uses that are cut
const SEED: u64 = 0x0F_C1_05;

/// Whether the `identifier`-th identifier of the file `name` is cut, when
/// one in `every` is: by a hash (FNV-1a) of the seed, the name and the
/// index, so the choice depends neither on the order of the files nor on
/// the platform
fn chosen(name: &str, identifier: usize, every: usize) -> bool {
    let mut hash = 0xcbf2_9ce4_8422_2325_u64;
    let bytes = SEED.to_le_bytes().into_iter();
    let bytes = bytes
        .chain(name.bytes())
        .chain((identifier as u64).to_le_bytes());
    for byte in bytes {
        hash = (hash ^ u64::from(byte)).wrapping_mul(0x0100_0000_01b3);
    }
    (hash >> 32).is_multiple_of(every as u64)
}

/// What was asked
#[derive(Default, Debug)]
struct Asked {
    workspaces: usize,
    /// Uses cut
    cuts: usize,
    /// Cuts at which the name is offered
    offered: usize,
    /// Answers on other lines compared with those of the valid text
    compared: usize,
    /// Of them, those that say something in the valid text
    answered: usize,
    /// Answers lost at a member of what the cut name names
    members: usize,
    /// Answers lost elsewhere, where a loss is no failure
    lost: usize,
}

impl Asked {
    fn add(&mut self, other: Asked) {
        self.workspaces += other.workspaces;
        self.cuts += other.cuts;
        self.offered += other.offered;
        self.compared += other.compared;
        self.answered += other.answered;
        self.members += other.members;
        self.lost += other.lost;
    }
}

/// `places` without those on `line` of `uri`: there the cut moved or took
/// away what was written
fn elsewhere(places: &[Place], uri: &Uri, line: u32) -> Vec<Place> {
    (places.iter())
        .filter(|place| !(place.0 == uri.as_str() && place.1 == line))
        .cloned()
        .collect()
}

/// Whether `inner` is written in the definition whose name is at `name`:
/// after the name and before the next definition at the indentation of
/// that one or less (the models are indented), in the same file
fn is_member_of(texts: &BTreeMap<String, String>, inner: &Place, name: &Place) -> bool {
    if inner.0 != name.0 || inner.1 < name.1 {
        return false;
    }
    let Some(text) = texts.get(&name.0) else {
        return false;
    };
    let lines: Vec<&str> = text.split('\n').collect();
    let indent = |line: &str| line.len() - line.trim_start().len();
    let of_name = indent(lines[name.1 as usize]);
    ((name.1 + 1)..=inner.1).all(|line| {
        let line = lines[line as usize];
        line.trim().is_empty() || indent(line) > of_name || line.trim_start().starts_with('}')
    })
}

/// Cuts one use in `every` of the valid workspace `directory` in half and
/// compares (see the module); a workspace with a diagnostic is not asked
fn sweep(directory: &Path, every: usize, strict: bool, failures: &mut Vec<String>) -> Asked {
    let mut asked = Asked::default();
    let mut files = vec![];
    fpp_files(directory, &mut files, true);
    files.sort();
    let texts: BTreeMap<String, String> = (files.iter())
        .filter_map(|file| {
            Some((
                uri_of(file).as_str().to_string(),
                std::fs::read_to_string(file).ok()?,
            ))
        })
        .collect();
    let valid: BTreeMap<(String, usize), Answer> = {
        let state = workspace(directory);
        if (state.diagnostics.all().values()).any(|found| !found.is_empty()) {
            return asked;
        }
        fpp_core::run_ref(&state.context, || {
            let mut valid = BTreeMap::new();
            for (uri, text) in &texts {
                let document = Uri::from_str(uri).unwrap();
                for identifier in identifiers(text) {
                    let found = answer(&state, &document, text, identifier.start);
                    valid.insert((uri.clone(), identifier.start), found);
                }
            }
            valid
        })
    };
    asked.workspaces = 1;
    for file in &files {
        let uri = uri_of(file);
        let Some(text) = texts.get(uri.as_str()) else {
            continue;
        };
        let name = (file.strip_prefix(directory).unwrap())
            .to_string_lossy()
            .to_string();
        let all = identifiers(text);
        for (index, cut) in all.iter().enumerate() {
            let was = &valid[&(uri.as_str().to_string(), cut.start)];
            let is_use = !was.definition.is_empty() && !was.is_name;
            let half = cut.text.len() / 2;
            if !is_use || half == 0 || !cut.text.is_ascii() || !chosen(&name, index, every) {
                continue;
            }
            let (state_valid_offers, typed) = {
                let typed = format!(
                    "{}{}",
                    &text[..cut.start + half],
                    &text[cut.start + cut.text.len()..]
                );
                (cut.text.trim_start_matches('$').to_string(), typed)
            };
            std::fs::write(file, &typed).unwrap();
            let state = workspace(directory);
            asked.cuts += 1;
            let mut differ = 0;
            let mut fail = |what: String| {
                differ += 1;
                if differ <= 3 {
                    failures.push(format!(
                        "{name}:{}: `{}` cut to `{}`: {what}",
                        cut.line + 1,
                        cut.text,
                        &cut.text[..half]
                    ));
                }
            };
            fpp_core::run_ref(&state.context, || {
                let labels = offered(&state, &uri, &typed, cut.start + half);
                if labels.contains(&state_valid_offers) {
                    asked.offered += 1;
                } else {
                    fail(format!("completion does not offer it: {labels:?}"));
                }
                let removed = cut.text.len() - half;
                for other in all.iter().filter(|other| other.line != cut.line) {
                    let was = &valid[&(uri.as_str().to_string(), other.start)];
                    let moved = if other.start > cut.start { removed } else { 0 };
                    let is = answer(&state, &uri, &typed, other.start - moved);
                    asked.compared += 3;
                    asked.answered += usize::from(!was.definition.is_empty())
                        + usize::from(!was.references.is_empty())
                        + usize::from(was.hover.is_some());
                    // What is defined in the definition that the cut name
                    // names is not known without that name
                    let is_member = (valid[&(uri.as_str().to_string(), cut.start)].definition)
                        .iter()
                        .any(|named| {
                            (was.definition.iter()).any(|inner| is_member_of(&texts, inner, named))
                        });
                    if is_member && is.definition.is_empty() {
                        asked.members += 1;
                        continue;
                    }
                    let place = format!("at `{}` of line {}", other.text, other.line + 1);
                    let (is_definition, was_definition) = (
                        elsewhere(&is.definition, &uri, cut.line),
                        elsewhere(&was.definition, &uri, cut.line),
                    );
                    let (is_references, was_references) = (
                        elsewhere(&is.references, &uri, cut.line),
                        elsewhere(&was.references, &uri, cut.line),
                    );
                    // Never another answer; and in a strict sweep never
                    // less of the answer
                    let lost_definition = is_definition.is_empty() && !was_definition.is_empty();
                    let lost_references = is_references.len() < was_references.len()
                        && is_references
                            .iter()
                            .all(|place| was_references.contains(place));
                    let lost_hover = was.hover.is_some() && is.hover.is_none();
                    if !strict {
                        asked.lost += usize::from(lost_definition)
                            + usize::from(lost_references)
                            + usize::from(lost_hover);
                    }
                    if is_definition != was_definition && (strict || !lost_definition) {
                        fail(format!(
                            "{place} the definition is {:?}, was {:?}",
                            is.definition, was.definition
                        ));
                    }
                    if is_references != was_references && (strict || !lost_references) {
                        fail(format!(
                            "{place} the references are {:?}, were {:?}",
                            is.references, was.references
                        ));
                    }
                    if lost_hover && strict {
                        fail(format!("{place} there is no hover, was {:?}", was.hover));
                    }
                }
            });
            if differ > 3 {
                failures.push(format!("{name}:{}: {differ} answers differ", cut.line + 1));
            }
        }
        std::fs::write(file, text).unwrap();
    }
    asked
}

/// [`sweep`] of each model as a workspace of its own (with the files that
/// it includes), on every core
fn sweep_each(name: &str, models: &[PathBuf], every: usize) -> (Asked, Vec<String>) {
    let threads = std::thread::available_parallelism().map_or(4, |n| n.get());
    let results: Vec<(Asked, Vec<String>)> = std::thread::scope(|scope| {
        let handles: Vec<_> = (0..threads)
            .map(|t| {
                // The stack of the server (`fpp_core::stack`)
                let thread = std::thread::Builder::new().stack_size(1 << 30);
                let spawned = thread.spawn_scoped(scope, move || {
                    let mut total = Asked::default();
                    let mut failures = vec![];
                    for (index, model) in models.iter().enumerate() {
                        if index % threads != t {
                            continue;
                        }
                        let directory = scratch(&format!("typing-{name}/{index}"));
                        copy(model.parent().unwrap(), &directory, &|path| {
                            path.is_dir()
                                || (path.extension().is_some_and(|e| e == "fpp") && path != model)
                        });
                        let before = failures.len();
                        total.add(sweep(&directory, every, false, &mut failures));
                        for failure in &mut failures[before..] {
                            *failure = format!("{}: {failure}", model.display());
                        }
                        let _ = std::fs::remove_dir_all(&directory);
                    }
                    (total, failures)
                });
                spawned.unwrap()
            })
            .collect();
        handles.into_iter().map(|h| h.join().unwrap()).collect()
    });
    let mut total = Asked::default();
    let mut failures = vec![];
    for (asked, mut failed) in results {
        total.add(asked);
        failures.append(&mut failed);
    }
    failures.sort();
    (total, failures)
}

fn report(failures: &[String], asked: &Asked) {
    println!("{asked:#?}");
    assert!(
        failures.is_empty(),
        "{} failures:\n{}",
        failures.len(),
        failures[..failures.len().min(60)].join("\n")
    );
}

/// The models of the review, every use cut: `default B` of an enumeration
/// (3.A1) and `stack size Stac` of an instance (3.A2) are two of the cuts;
/// and a name that is a keyword when half is typed (`instance typeDemo` to
/// `instance type` in a topology), which is read as the name
#[test]
fn a_name_half_typed_silences_nothing_else() {
    let mut total = Asked::default();
    let mut failures = vec![];
    for model in ["enumdef", "inst", "keyword"] {
        let directory = scratch(&format!("typing-hand/{model}"));
        copy(&models().join("typing").join(model), &directory, &|_| false);
        let before = failures.len();
        total.add(sweep(&directory, 1, true, &mut failures));
        for failure in &mut failures[before..] {
            *failure = format!("{model}: {failure}");
        }
    }
    report(&failures, &total);
    assert_eq!(total.workspaces, 3, "{total:?}");
    assert!(total.cuts >= 15, "{total:?}");
    assert_eq!(total.offered, total.cuts, "{total:?}");
    assert!(total.answered >= 1_000, "{total:?}");
    assert_eq!(total.lost, 0, "{total:?}");
}

/// The answers of the review, written out (sections "A1" and "A2" of its
/// report): what is withheld is the value that the error makes unknown
#[test]
fn the_answers_while_a_name_is_typed() {
    let ask = |model: &str, valid: &str, typed: &str| {
        let directory = scratch(&format!("typing-written/{model}"));
        copy(&models().join("typing").join(model), &directory, &|_| false);
        let file = directory.join("a.fpp");
        let text = std::fs::read_to_string(&file).unwrap();
        assert_eq!(text.matches(valid).count(), 1);
        let text = text.replace(valid, typed);
        std::fs::write(&file, &text).unwrap();
        (workspace(&directory), uri_of(&file), text)
    };
    let offset =
        |text: &str, needle: &str, nth: usize| text.match_indices(needle).nth(nth).unwrap().0;

    let (state, uri, text) = ask("enumdef", "default BB", "default B");
    fpp_core::run_ref(&state.context, || {
        let published: Vec<String> = (state.diagnostics.all().values().flatten())
            .map(|diagnostic| diagnostic.message.clone())
            .collect();
        assert_eq!(published, ["symbol B is not defined"]);
        let after_b = offset(&text, "default B", 0) + "default B".len();
        let labels = offered(&state, &uri, &text, after_b);
        // (what starts with the word before the cursor: not `AA`)
        assert_eq!(labels, ["BB"]);
        let before_c = offset(&text, "constant d = c", 0) + "constant d = ".len();
        let labels = offered(&state, &uri, &text, before_c);
        for label in ["c", "E", "k", "N"] {
            assert!(labels.contains(&label.to_string()), "{labels:?}");
        }
        let hover = |needle: &str, nth: usize| {
            answer(&state, &uri, &text, offset(&text, needle, nth)).hover
        };
        assert_eq!(hover("AA", 1).as_deref(), Some("(Enum Constant) M.E.AA"));
        // Without the value: the enumeration has none with this error
        assert_eq!(hover("c }", 0).as_deref(), Some("(Constant) M.c"));
    });

    let (state, uri, text) = ask("inst", "stack size Stack \\", "stack size Stac \\");
    fpp_core::run_ref(&state.context, || {
        let published: Vec<String> = (state.diagnostics.all().values().flatten())
            .map(|diagnostic| diagnostic.message.clone())
            .collect();
        assert_eq!(published, ["symbol Stac is not defined"]);
        let line_of = |needle: &str| text[..offset(&text, needle, 0)].matches('\n').count() as u32;
        let (pin, pout) = (line_of("port pin"), line_of("port pout"));
        let (first, second) = (line_of("c1.pout -> c2.pin"), line_of("c2.pout -> c1.pin"));
        let lines = |places: &[Place]| places.iter().map(|place| place.1).collect::<Vec<_>>();
        let found = answer(&state, &uri, &text, offset(&text, "c1.pout", 0) + 3);
        assert_eq!(lines(&found.definition), [pout]);
        assert_eq!(lines(&found.references), [pout, first, second]);
        assert!(found.hover.is_some_and(|hover| hover.contains("pout")));
        let found = answer(&state, &uri, &text, offset(&text, "c2.pin", 0) + 3);
        assert_eq!(lines(&found.definition), [pin]);
        assert_eq!(lines(&found.references), [pin, first, second]);
    });
}

/// Every model of the tools of the reference that is valid, each alone,
/// every use cut ([`REFERENCE_EVERY`])
#[test]
fn the_reference_models() {
    let tools = Path::new(env!("CARGO_MANIFEST_DIR")).join("../reference/fpp/compiler/tools");
    let mut models = vec![];
    fpp_files(&tools, &mut models, false);
    models.sort();
    assert!(
        models.len() > 1000,
        "the reference submodule is not checked out"
    );
    let (total, failures) = sweep_each("reference", &models, REFERENCE_EVERY);
    report(&failures, &total);
    assert!(total.workspaces >= 300, "{total:?}");
    assert!(total.cuts >= 1_000, "{total:?}");
    assert_eq!(total.offered, total.cuts, "{total:?}");
    assert!(total.answered >= 150_000, "{total:?}");
    assert!(total.lost <= REFERENCE_LOST, "{total:?}");
}

/// The most answers that the cuts of the reference models may take away
/// on other lines: what uses the definition that the cut is in (the ports
/// of a topology whose instance is cut, the connections of a pattern).
/// The number at the reference pin; with the ports of an instance lost
/// for an error in its definition (3.A2) it is higher, and so it is when
/// a name that is cut to a keyword (`parameters` to `param`) is not read
/// as the name (67 more).
const REFERENCE_LOST: usize = 1_416;

/// One use in so many of the reference models is cut: each cut is an
/// analysis of the workspace
const REFERENCE_EVERY: usize = 1;

/// One use in so many of the model of F Prime is cut
const FPRIME_EVERY: usize = 10;

/// As [`REFERENCE_LOST`], in the model of F Prime at the commit that
/// `devtools.yml` checks out. With `typeDemo` cut to the keyword `type`
/// in the topology of Ref not read as the name, it is 997 higher.
const FPRIME_LOST: usize = 661;

/// The model of the Ref deployment of F Prime, as one workspace
#[test]
#[ignore = "needs a checkout of nasa/fprime: FPP_NAVIGATION_FPRIME"]
fn the_ref_deployment_of_f_prime() {
    let fprime = PathBuf::from(
        std::env::var_os("FPP_NAVIGATION_FPRIME").expect("FPP_NAVIGATION_FPRIME is not set"),
    );
    let directory = scratch("typing-fprime");
    for model in FPRIME_MODEL {
        copy(&fprime.join(model), &directory.join(model), &|path| {
            path.file_name().is_some_and(|name| name == "test")
        });
    }
    let mut failures = vec![];
    let asked = sweep(&directory, FPRIME_EVERY, false, &mut failures);
    report(&failures, &asked);
    assert!(asked.cuts >= 400, "{asked:?}");
    assert_eq!(asked.offered, asked.cuts, "{asked:?}");
    assert!(asked.answered >= 50_000, "{asked:?}");
    assert!(asked.lost <= FPRIME_LOST, "{asked:?}");
}

/// The round trip of the module in the workspace `directory`: returns the
/// identifiers asked and those in a file that is included more than once
fn round_trip(directory: &Path, failures: &mut Vec<String>) -> (usize, usize) {
    let state = workspace(directory);
    let mut files = vec![];
    fpp_files(directory, &mut files, true);
    files.sort();
    let (mut asked, mut included) = (0, 0);
    fpp_core::run_ref(&state.context, || {
        let mut at_definition: BTreeMap<Place, Vec<Place>> = BTreeMap::new();
        for file in &files {
            let Ok(text) = std::fs::read_to_string(file) else {
                continue;
            };
            let uri = uri_of(file);
            let inclusions = state.files.get(uri.as_str()).map_or(0, |files| files.len());
            let name = file.strip_prefix(directory).unwrap().display().to_string();
            for identifier in identifiers(&text) {
                let found = answer(&state, &uri, &text, identifier.start);
                let [definition] = &found.definition[..] else {
                    continue;
                };
                asked += 1;
                included += usize::from(inclusions > 1);
                let listed = at_definition.entry(definition.clone()).or_insert_with(|| {
                    let document = Uri::from_str(&definition.0).unwrap();
                    let text = &state.vfs.read_sync(&definition.0).unwrap();
                    let offset = offset_of(text, definition.1, definition.2);
                    answer(&state, &document, text, offset.unwrap()).references
                });
                if found.references != *listed {
                    let missing = &found.references;
                    failures.push(format!(
                        "{name}:{}: `{}`: the references at its definition {:?} are not {missing:?}",
                        identifier.line + 1,
                        identifier.text,
                        (definition.1 + 1, definition.2 + 1)
                    ));
                }
            }
        }
    });
    (asked, included)
}

/// The model of the review (3.I1): `k.fppi` defines `k` and is included in
/// the modules `A` and `B`
#[test]
fn a_definition_in_a_file_included_twice_answers_for_each_inclusion() {
    let directory = scratch("included-twice");
    copy(&models().join("included-twice"), &directory, &|_| false);
    let mut failures = vec![];
    let (asked, included) = round_trip(&directory, &mut failures);
    assert!(failures.is_empty(), "{failures:#?}");
    assert_eq!((asked, included), (7, 1));

    let state = workspace(&directory);
    let (model, included) = (directory.join("a.fpp"), directory.join("k.fppi"));
    let text = std::fs::read_to_string(&included).unwrap();
    fpp_core::run_ref(&state.context, || {
        let found = answer(&state, &uri_of(&included), &text, text.find('k').unwrap());
        let at = |file: &Path, line: u32, column: u32| {
            (
                uri_of(file).as_str().to_string(),
                line,
                column,
                line,
                column + 1,
            )
        };
        // The uses in `A` and in `B`, and the name itself once
        assert_eq!(
            found.references,
            [at(&model, 2, 16), at(&model, 6, 16), at(&included, 0, 9)]
        );
        assert_eq!(found.definition, [at(&included, 0, 9)]);
        // A use names the definition of its inclusion, which is written
        // where that of the other is: one name in the text, one list
        let model_text = std::fs::read_to_string(&model).unwrap();
        for (nth, name) in [(0, "A.k"), (1, "B.k")] {
            let offset = model_text.match_indices("= k").nth(nth).unwrap().0 + 2;
            let at_use = answer(&state, &uri_of(&model), &model_text, offset);
            assert_eq!(at_use.references, found.references);
            assert_eq!(at_use.definition, found.definition);
            assert_eq!(at_use.hover, Some(format!("(Constant) {name} = 1")));
        }
        let hover = found.hover.unwrap();
        let mut described: Vec<&str> = hover.split("\n\n---\n\n").collect();
        described.sort();
        assert_eq!(described, ["(Constant) A.k = 1", "(Constant) B.k = 1"]);
    });
}

/// The directories of F Prime with the files that are included more than
/// once (five state machines, in a module and in a component)
const FPRIME_INCLUDED: &[&str] = &["Fw", "default", "FppTestProject/FppTest/state_machine"];

/// The round trip in the test models of F Prime that include one file at
/// two places
#[test]
#[ignore = "needs a checkout of nasa/fprime: FPP_NAVIGATION_FPRIME"]
fn the_included_files_of_the_ref_deployment_of_f_prime() {
    let fprime = PathBuf::from(
        std::env::var_os("FPP_NAVIGATION_FPRIME").expect("FPP_NAVIGATION_FPRIME is not set"),
    );
    let directory = scratch("included-fprime");
    for model in FPRIME_INCLUDED {
        copy(&fprime.join(model), &directory.join(model), &|_| false);
    }
    let mut failures = vec![];
    let (asked, included) = round_trip(&directory, &mut failures);
    println!("{asked} identifiers, {included} in a file included more than once");
    assert!(
        failures.is_empty(),
        "{} failures:\n{}",
        failures.len(),
        failures.join("\n")
    );
    assert!(asked >= 1_000, "{asked}");
    assert!(included >= 50, "{included}");
}
