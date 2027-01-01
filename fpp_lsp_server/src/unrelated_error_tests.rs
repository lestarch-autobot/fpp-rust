//! An error in one file does not change the answers in the other files
//! (finding 1 of the thirteenth external review).
//!
//! Every workspace of the corpus gets one more file, a model of its own
//! module (`tests/models/planted`): once valid, then once with each error
//! of `kinds.tsv` (a name that is not defined, a duplicate port, a name
//! repeated in a `match`, a channel type that is not displayable or not
//! defined, a redefinition, a use-def cycle, a syntax error). With each
//! error, on the first character of every identifier of every other file,
//! go to definition, hover, references and completion answer what they
//! answer with the valid file, and so do `fpp/diagramElements` of every
//! other file and `fpp/diagram` of each of its elements.
//!
//! That the answers with the valid file are the right ones is what
//! `navigation_sweep_tests` (against the maps of the analysis) and
//! `scripts/lsp-requests-vs-scala.py` (against the reference) check; the
//! latter also runs with each error planted (`--planted`), so that an
//! answer that is wrong both with and without the error does not pass.
#![cfg(test)]

use crate::global_state::{GlobalState, Task};
use crate::handlers::{
    handle_completion, handle_diagram, handle_diagram_elements, handle_goto_definition,
    handle_hover, handle_references,
};
use crate::lsp::utils::client_lines;
use crate::navigation_sweep_tests::{
    FPRIME_MODEL, SUPPLEMENTAL_BYTES, copy, fpp_files, scratch, workspace,
};
use fpp_lsp_parser::{LexedStr, SyntaxKind};
use lsp_types::*;
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::str::FromStr;

const PLANTED: &str = "zz-planted.fpp";

fn planted() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/planted")
}

/// (name, text of the planted file) of each error
fn kinds() -> Vec<(String, String)> {
    let valid = std::fs::read_to_string(planted().join("valid.fpp")).unwrap();
    let kinds = std::fs::read_to_string(planted().join("kinds.tsv")).unwrap();
    (kinds.lines())
        .map(|line| {
            let fields: Vec<&str> = line.split('\t').collect();
            let [name, text, replacement] = fields[..] else {
                panic!("{line:?}")
            };
            assert_eq!(valid.matches(text).count(), 1, "{line:?}");
            let replaced = valid.replace(text, &replacement.replace("\\n", "\n"));
            (name.to_string(), replaced)
        })
        .collect()
}

/// What was answered, by request
#[derive(Default, Debug)]
struct Asked {
    workspaces: usize,
    /// Workspaces without a diagnostic with the valid file, times the
    /// errors planted in them
    valid_workspaces: usize,
    identifiers: usize,
    /// Answers that are not empty, with the valid file
    answered: BTreeMap<&'static str, usize>,
    /// Answers compared with those of the valid file, by error
    compared: BTreeMap<String, usize>,
}

impl Asked {
    fn add(&mut self, other: Asked) {
        self.workspaces += other.workspaces;
        self.valid_workspaces += other.valid_workspaces;
        self.identifiers += other.identifiers;
        for (request, count) in other.answered {
            *self.answered.entry(request).or_default() += count;
        }
        for (kind, count) in other.compared {
            *self.compared.entry(kind).or_default() += count;
        }
    }
}

/// Completion at every identifier
const EVERY: usize = 1;

/// Completion at one identifier in so many, for the supplemental models:
/// an answer of completion reads the text of the file again, the other
/// answers do not, so it is most of the time of that sweep (154 minutes
/// with [`EVERY`], 11 to 23 with one in 8, by the load of the machine). This narrows what the sweep
/// asks: on the supplemental models seven identifiers in eight are not
/// asked for completion (they are asked every other request). The other
/// corpora ask it at every identifier. Which identifiers are asked is
/// [`chosen`]: the same ones on every run and every platform
const SUPPLEMENTAL_COMPLETIONS: usize = 8;

/// The seed of the choice of the identifiers at which completion is asked
const SEED: u64 = 0x13_F0_0D;

/// Whether completion is asked at the `identifier`-th identifier of the
/// file `name` (its path in the workspace), when it is asked at one in
/// `completions`: by a hash (FNV-1a) of the seed, the name and the index,
/// so the choice does not depend on the order of the files, nor on the
/// platform, and another seed asks at other identifiers
fn chosen(name: &str, identifier: usize, completions: usize) -> bool {
    let mut hash = 0xcbf2_9ce4_8422_2325_u64;
    let bytes = SEED.to_le_bytes().into_iter();
    let bytes = bytes
        .chain(name.bytes())
        .chain((identifier as u64).to_le_bytes());
    for byte in bytes {
        hash = (hash ^ u64::from(byte)).wrapping_mul(0x0100_0000_01b3);
    }
    // The high bits: the low ones of FNV-1a follow those of the last byte
    (hash >> 32).is_multiple_of(completions as u64)
}

#[test]
fn the_choice_of_completions_is_seeded_and_about_one_in_so_many() {
    let asked = |completions| {
        (0..8000)
            .filter(|&at| chosen("a/b.fpp", at, completions))
            .count()
    };
    assert_eq!(asked(EVERY), 8000);
    let some = asked(SUPPLEMENTAL_COMPLETIONS);
    assert!((800..1200).contains(&some), "{some}");
    // The same ones each time, and others in another file
    let of = |name| {
        (0..64)
            .filter(|&at| chosen(name, at, 8))
            .collect::<Vec<_>>()
    };
    assert_eq!(of("a/b.fpp"), of("a/b.fpp"));
    assert_ne!(of("a/b.fpp"), of("a/c.fpp"));
}

/// An answer as it is compared: an error by its message, without the
/// stack backtrace that it carries when `RUST_BACKTRACE` is set (the
/// frames are not those of the other analysis)
fn shown<T: std::fmt::Debug, E: std::fmt::Display>(answer: &Result<T, E>) -> String {
    match answer {
        Ok(answer) => format!("Ok({answer:?})"),
        Err(error) => format!("Err({error:#})"),
    }
}

/// Every answer in the files of `directory` but the planted one: (file,
/// offset or element, request) to the answer; completion at one identifier
/// in `completions`
fn answers(
    state: &GlobalState,
    directory: &Path,
    completions: usize,
) -> BTreeMap<(String, String, &'static str), String> {
    let mut files = vec![];
    fpp_files(directory, &mut files, true);
    files.sort();
    files.retain(|file| !file.ends_with(PLANTED) && !file.ends_with("zz-planted-fw.fpp"));
    let mut answers = BTreeMap::new();
    for file in files {
        let Ok(text) = std::fs::read_to_string(&file) else {
            continue;
        };
        let name = (file.strip_prefix(directory).unwrap())
            .to_string_lossy()
            .to_string();
        let uri = Uri::from_str(&crate::uri::from_file_path(&file).unwrap()).unwrap();
        let lines = client_lines(&text);
        let lexed = LexedStr::new(&text);
        let mut identifiers = 0;
        for token in 0..lexed.len() {
            if lexed.kind(token) != SyntaxKind::IDENT {
                continue;
            }
            identifiers += 1;
            let at = lexed.text_start(token);
            let position = crate::lsp::utils::position(
                &lines,
                state.capabilities.negotiated_encoding(),
                (at as u32).into(),
            );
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
            let completion = chosen(&name, identifiers, completions).then(|| {
                handle_completion(
                    state,
                    CompletionParams {
                        text_document_position: place.clone(),
                        work_done_progress_params: Default::default(),
                        partial_result_params: Default::default(),
                        context: None,
                    },
                )
            });
            let key = |request| (name.clone(), format!("{at:08}"), request);
            answers.insert(key("definition"), shown(&definition));
            answers.insert(key("hover"), shown(&hover));
            answers.insert(key("references"), shown(&references));
            if let Some(completion) = completion {
                answers.insert(key("completion"), shown(&completion));
            }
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
            answers.insert(
                (
                    name.clone(),
                    format!("{:?} {}", element.kind, element.name),
                    "diagram",
                ),
                shown(&diagram),
            );
        }
        answers.insert(
            (name.clone(), String::new(), "diagram elements"),
            shown(&elements),
        );
    }
    answers
}

/// Whether an answer says something
fn is_answer(request: &str, answer: &str) -> bool {
    match request {
        "diagram elements" => answer != "Ok([])",
        "diagram" => answer.starts_with("Ok("),
        "references" => answer != "Ok(None)" && answer != "Ok(Some([]))",
        _ => answer != "Ok(None)" && answer != "Ok(Some(Array([])))",
    }
}

/// Compares the answers in `directory` with each error planted to those
/// with the valid file
fn sweep(directory: &Path, completions: usize, failures: &mut Vec<String>) -> Asked {
    let mut asked = Asked {
        workspaces: 1,
        ..Default::default()
    };
    let mut models = vec![];
    fpp_files(directory, &mut models, true);
    let has_fw = models
        .iter()
        .any(|model| std::fs::read_to_string(model).is_ok_and(|text| text.contains("module Fw")));
    if !has_fw {
        std::fs::copy(
            planted().join("fw.fpp"),
            directory.join("zz-planted-fw.fpp"),
        )
        .unwrap();
    }
    std::fs::copy(planted().join("valid.fpp"), directory.join(PLANTED)).unwrap();
    let (expected, valid) = {
        let state = workspace(directory);
        let valid = state
            .diagnostics
            .all()
            .values()
            .all(|found| found.is_empty());
        (
            fpp_core::run_ref(&state.context, || answers(&state, directory, completions)),
            valid,
        )
    };
    for ((_, _, request), answer) in &expected {
        if *request == "definition" {
            asked.identifiers += 1;
        }
        if is_answer(request, answer) {
            *asked.answered.entry(request).or_default() += 1;
        }
    }
    for (kind, text) in kinds() {
        std::fs::write(directory.join(PLANTED), text).unwrap();
        let state = workspace(directory);
        let found = fpp_core::run_ref(&state.context, || answers(&state, directory, completions));
        let planted_is_reported = (state.diagnostics.all().iter())
            .any(|(uri, diagnostics)| uri.ends_with(PLANTED) && !diagnostics.is_empty());
        // (A model with errors of its own may end the analysis before)
        if valid && !planted_is_reported {
            failures.push(format!("{kind}: the planted error is not published"));
        }
        if valid {
            asked.valid_workspaces += 1;
        }
        *asked.compared.entry(kind.clone()).or_default() += found.len();
        if found.len() != expected.len() {
            failures.push(format!(
                "{kind}: {} answers, {} with the valid file",
                found.len(),
                expected.len()
            ));
        }
        let mut differ = 0;
        for (key, answer) in &found {
            if expected.get(key) != Some(answer) {
                differ += 1;
                if differ <= 3 {
                    let was = expected.get(key).map_or("", |answer| answer.as_str());
                    failures.push(format!(
                        "{kind}: {}:{} {}: {:.300}\n    with the valid file: {:.300}",
                        key.0, key.1, key.2, answer, was
                    ));
                }
            }
        }
        if differ > 3 {
            failures.push(format!("{kind}: {differ} answers differ"));
        }
    }
    asked
}

fn sweep_each(name: &str, models: &[PathBuf], completions: usize) -> (Asked, Vec<String>) {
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
                        let directory = scratch(&format!("unrelated-{name}/{index}"));
                        copy(model.parent().unwrap(), &directory, &|path| {
                            path.is_dir()
                                || (path.extension().is_some_and(|e| e == "fpp") && path != model)
                        });
                        let before = failures.len();
                        total.add(sweep(&directory, completions, &mut failures));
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
        "{} failures\n{}",
        failures.len(),
        failures[..failures.len().min(60)].join("\n")
    );
    assert_eq!(asked.compared.len(), kinds().len(), "{asked:?}");
    assert!(asked.valid_workspaces >= 8, "{asked:?}");
}

/// Every error is one: alone with what it needs, it is published in the
/// planted file, and the valid file has no diagnostic
#[test]
fn every_planted_error_is_one() {
    let directory = scratch("unrelated-alone");
    std::fs::copy(
        planted().join("fw.fpp"),
        directory.join("zz-planted-fw.fpp"),
    )
    .unwrap();
    std::fs::copy(planted().join("valid.fpp"), directory.join(PLANTED)).unwrap();
    let state = workspace(&directory);
    let all = state.diagnostics.all();
    assert!(
        all.values().all(|diagnostics| diagnostics.is_empty()),
        "{all:?}"
    );
    let kinds = kinds();
    assert!(kinds.len() >= 8);
    for (kind, text) in kinds {
        std::fs::write(directory.join(PLANTED), text).unwrap();
        let state = workspace(&directory);
        let all = state.diagnostics.all();
        let errors = (all.iter())
            .filter(|(uri, _)| uri.ends_with(PLANTED))
            .flat_map(|(_, diagnostics)| diagnostics)
            .count();
        // (More than one where a pass goes on after its error and reports
        // what follows from it, as before)
        assert!(errors >= 1, "{kind}: {all:?}");
        let others = all.values().flatten().count() - errors;
        assert_eq!(others, 0, "{kind}: {all:?}");
    }
}

/// The models of the twelfth external review, each directory one workspace
#[test]
fn the_reviewed_models() {
    let models = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/reviewed");
    let mut total = Asked::default();
    let mut failures = vec![];
    let mut directories: Vec<PathBuf> = (std::fs::read_dir(&models).unwrap().flatten())
        .map(|entry| entry.path())
        .collect();
    directories.sort();
    for model in directories {
        let name = model.file_name().unwrap().to_string_lossy().to_string();
        let directory = scratch(&format!("unrelated-reviewed/{name}"));
        copy(&model, &directory, &|_| false);
        let before = failures.len();
        total.add(sweep(&directory, EVERY, &mut failures));
        for failure in &mut failures[before..] {
            *failure = format!("{name}: {failure}");
        }
    }
    report(&failures, &total);
    // Ports of connections and of `match`, channels of packets: what an
    // error elsewhere took away
    for (request, least) in [
        ("definition", 500),
        ("hover", 500),
        ("references", 500),
        ("completion", 250),
        ("diagram elements", 10),
        ("diagram", 30),
    ] {
        let answered = total.answered.get(request).copied().unwrap_or(0);
        assert!(answered >= least, "{request}: {total:?}");
    }
}

/// Every `.fpp` file of the tools of the reference, each alone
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
    let (total, failures) = sweep_each("reference", &models, EVERY);
    report(&failures, &total);
    for (request, least) in [
        ("definition", 10_000),
        ("hover", 10_000),
        ("references", 10_000),
        ("completion", 9_000),
        ("diagram elements", 500),
        // (A definition with a member in error has no diagram: 1,000
        // before that)
        ("diagram", 650),
    ] {
        let answered = total.answered.get(request).copied().unwrap_or(0);
        assert!(answered >= least, "{request}: {total:?}");
    }
}

/// Every `.fpp` file of the supplemental tests, each alone.
///
/// Run time in a release build: 23 minutes measured on 8 cores (with the
/// narrowing of [`chosen`]); bound 45 minutes, the timeout of the step of
/// `devtools.yml` that runs it
#[test]
#[ignore = "takes 23 minutes in a release build: devtools.yml runs it"]
fn the_supplemental_models() {
    let tests = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/supplemental");
    let mut models = vec![];
    fpp_files(&tests, &mut models, false);
    models.retain(|model| {
        std::fs::metadata(model).is_ok_and(|data| data.len() <= SUPPLEMENTAL_BYTES)
            && std::fs::read_to_string(model).is_ok()
    });
    models.sort();
    let (total, failures) = sweep_each("supplemental", &models, SUPPLEMENTAL_COMPLETIONS);
    report(&failures, &total);
    assert!(total.workspaces > 10_000, "{total:?}");
}

/// The model of the Ref deployment of F Prime, as one workspace
#[test]
#[ignore = "needs a checkout of nasa/fprime: FPP_NAVIGATION_FPRIME"]
fn the_ref_deployment_of_f_prime() {
    let fprime = PathBuf::from(
        std::env::var_os("FPP_NAVIGATION_FPRIME").expect("FPP_NAVIGATION_FPRIME is not set"),
    );
    let directory = scratch("unrelated-fprime");
    for model in FPRIME_MODEL {
        copy(&fprime.join(model), &directory.join(model), &|path| {
            path.file_name().is_some_and(|name| name == "test")
        });
    }
    let mut failures = vec![];
    let asked = sweep(&directory, EVERY, &mut failures);
    report(&failures, &asked);
    assert!(asked.identifiers > 10_000, "{asked:?}");
    for (request, least) in [
        ("definition", 10_000),
        ("hover", 10_000),
        ("references", 10_000),
        ("completion", 5_000),
        // The files of the workspace that have an element with a diagram:
        // 97 at the pinned commit, without an error (101 before the pin left
        // out four components of Ref)
        ("diagram elements", 97),
        ("diagram", 100),
    ] {
        let answered = asked.answered.get(request).copied().unwrap_or(0);
        assert!(answered >= least, "{request}: {asked:?}");
    }
}

/// The diagnostics of the workspace as (file, line, message), in order
pub(crate) fn published(state: &GlobalState) -> Vec<(String, u32, String)> {
    let mut all: Vec<(String, u32, String)> = (state.diagnostics.all().iter())
        .flat_map(|(uri, diagnostics)| {
            let file = uri.rsplit('/').next().unwrap_or_default().to_string();
            (diagnostics.iter()).map(move |d| (file.clone(), d.range.start.line, d.message.clone()))
        })
        .collect();
    all.sort();
    all
}

fn reviewed14(name: &str) -> PathBuf {
    let model = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/reviewed14");
    let directory = scratch(&format!("reviewed14/{name}"));
    copy(&model.join(name), &directory, &|_| false);
    directory
}

/// Finding 1 of the fourteenth external review: a matching that fails
/// leaves the matchings that construct, so the matched ports of the
/// instances keep their numbers in the diagram of another file
#[test]
fn a_failed_matching_keeps_the_numbers_of_the_others() {
    let directory = reviewed14("fa");
    let diagram = |state: &GlobalState| {
        let params = crate::lsp_ext::DiagramParams {
            kind: crate::lsp_ext::DiagramKind::Topology,
            name: "T".to_string(),
            hide_unused_ports: false,
            transition_action_mode: Default::default(),
            topology_view: Default::default(),
            bundle_edges: false,
        };
        fpp_core::run_ref(&state.context, || shown(&handle_diagram(state, params)))
    };
    let state = workspace(&directory);
    assert_eq!(
        published(&state),
        [(
            "m.fpp".to_string(),
            9,
            "nosuchPort is not a port instance of component B".to_string()
        )]
    );
    let found = diagram(&state);
    let text = std::fs::read_to_string(directory.join("m.fpp")).unwrap();
    std::fs::write(
        directory.join("m.fpp"),
        text.replace("  match out with nosuchPort\n", ""),
    )
    .unwrap();
    let state = workspace(&directory);
    assert_eq!(published(&state), []);
    let valid = diagram(&state);
    assert!(valid.contains("b#in#2"), "{valid}");
    assert!(found == valid, "the diagram differs");
}

/// Finding 2: an expansion that fails is left out, and the other files
/// are analyzed
#[test]
fn a_failed_expansion_is_left_out() {
    let directory = reviewed14("fc");
    let state = workspace(&directory);
    assert_eq!(
        published(&state),
        [(
            "err.fpp".to_string(),
            1,
            "invalid use of symbol M: not a template symbol".to_string()
        )]
    );
    let found = fpp_core::run_ref(&state.context, || answers(&state, &directory, EVERY));
    std::fs::write(directory.join("err.fpp"), "module M { }\n").unwrap();
    let state = workspace(&directory);
    assert_eq!(published(&state), []);
    let valid = fpp_core::run_ref(&state.context, || answers(&state, &directory, EVERY));
    let of_a = |answers: &BTreeMap<(String, String, &'static str), String>| {
        let mut of_a = answers.clone();
        of_a.retain(|key, _| key.0 == "a.fpp");
        of_a
    };
    assert!(of_a(&valid).len() > 20);
    assert_eq!(of_a(&found), of_a(&valid));
}

/// Finding 3: one error in a member of a component is one diagnostic,
/// that of `fpp-check` (the reference stops at the first: each member is
/// alone in its component here)
#[test]
fn an_error_in_a_member_is_reported_once() {
    for (member, message) in [
        ("telemetry RvT: NoSuchT", "symbol NoSuchT is not defined"),
        (
            "sync command RvC(a: NoSuchT)",
            "symbol NoSuchT is not defined",
        ),
        (
            "event RvE(a: NoSuchT) severity activity high format \"{}\"",
            "symbol NoSuchT is not defined",
        ),
        (
            "param RvP: U32 default \"x\"",
            "cannot convert string to U32",
        ),
        (
            "product record RvR: NoSuchT id 1",
            "symbol NoSuchT is not defined",
        ),
    ] {
        let directory = scratch("reviewed14/fe-each");
        std::fs::write(
            directory.join("e.fpp"),
            format!("passive component C {{\n  {member}\n}}\n"),
        )
        .unwrap();
        let state = workspace(&directory);
        assert_eq!(
            published(&state),
            [("e.fpp".to_string(), 1, message.to_string())],
            "{member}"
        );
    }
}

/// A dictionary is of the topology as a whole: after an instance of an
/// undefined component, the packets that name its channels are not
/// reported (the one diagnostic is that of `fpp-check`)
#[test]
fn a_topology_without_an_instance_has_no_dictionary() {
    let directory = scratch("reviewed14/dictionary");
    std::fs::write(
        directory.join("t.fpp"),
        "module Fw { port Time; port Tlm }\npassive component C {\n  telemetry port tlmOut\n  time get port timeGetOut\n  \
         telemetry T: U32\n}\ninstance c: C base id 0x100\ninstance d: NoSuchC base id 0x200\n\
         deployment topology T {\n  instance c\n  instance d\n  \
         telemetry packets P {\n    packet A id 0 group 0 {\n      c.T\n      d.T\n    }\n  }\n}\n",
    )
    .unwrap();
    let state = workspace(&directory);
    assert_eq!(
        published(&state),
        [(
            "t.fpp".to_string(),
            7,
            "symbol NoSuchC is not defined".to_string()
        )]
    );
}

/// Fifteenth review, finding 1: the check of the identifier ranges is no
/// walk of members, and reported outside the rule, so the topology with
/// the two instances had its dictionary and a packet that named a channel
/// "not in the dictionary". The one diagnostic is that of `fpp-check`.
#[test]
fn an_instance_in_the_range_of_another_is_left_out() {
    let directory = scratch("reviewed15/id-ranges");
    for (file, text) in [
        ("fw.fpp", "module Fw {\n  port Tlm\n  port Time\n}\n"),
        (
            "m.fpp",
            "module M {\n  passive component C {\n    telemetry port tlmOut\n    \
             time get port timeGet\n    telemetry Ch: U32\n  }\n  \
             instance c1: C base id 0x100\n  instance c2: C base id 0x100\n}\n",
        ),
        (
            "top.fpp",
            "module M {\n  deployment topology Top {\n    instance c1\n    instance c2\n    \
             telemetry packets P {\n      packet A id 1 group 1 {\n        c1.Ch\n        \
             c2.Ch\n      }\n    }\n  }\n}\n",
        ),
    ] {
        std::fs::write(directory.join(file), text).unwrap();
    }
    let state = workspace(&directory);
    assert_eq!(
        published(&state),
        [(
            "m.fpp".to_string(),
            6,
            "base ID 256 for instance c1 lies inside the ID range [256, 256] for instance c2"
                .to_string()
        )]
    );
    assert_eq!(fpp_analysis::errors_outside_the_rule(&state.analysis), 0);
}

/// The analysis is older than the texts between an edit and the next
/// analysis: a definition that it left out, of a text read again since,
/// is asked about without the worker ending
#[test]
fn a_definition_left_out_is_asked_about_after_an_edit() {
    let directory = scratch("reviewed14/after-an-edit");
    let text = "struct S { a: NoSuch }\nstruct U { s: S }\n";
    std::fs::write(directory.join("t.fpp"), text).unwrap();
    std::fs::write(directory.join(".fpp-lsp"), "scanWorkspace: true\n").unwrap();
    let folder = WorkspaceFolder {
        uri: Uri::from_str(&crate::uri::from_file_path(&directory).unwrap()).unwrap(),
        name: "edited".to_string(),
    };
    // Kept: the notifications of progress are sent to it
    let (sender, _receiver) = crossbeam_channel::unbounded();
    let mut state = GlobalState::new(Some(vec![folder]), sender, Default::default());
    for task in [
        Task::ReloadWorkspace,
        Task::LoadFullWorkspace,
        Task::Analysis,
    ] {
        state.on_task(task);
    }
    state.run_pending_tasks_except_analysis();
    state.on_task(Task::Analysis);
    let uri = crate::uri::from_file_path(directory.join("t.fpp")).unwrap();
    let document = Uri::from_str(&uri).unwrap();
    state.vfs.did_open(DidOpenTextDocumentParams {
        text_document: TextDocumentItem {
            uri: document.clone(),
            language_id: "fpp".to_string(),
            version: 1,
            // Nothing is left of the text: no node of it is one again
            text: String::new(),
        },
    });
    state.on_task(Task::Update(document));
    state.run_pending_tasks_except_analysis();
    let left_out = fpp_core::run_ref(&state.context, || {
        (state.analysis.symbol_map.values())
            .filter(|symbol| state.analysis.is_by_what_is_left_out(symbol))
            .filter(|symbol| crate::util::symbol_to_completion_item(&state, symbol).is_some())
            .count()
    });
    // Both structs: the second is of the type of the first
    assert_eq!(left_out, 2);
}
