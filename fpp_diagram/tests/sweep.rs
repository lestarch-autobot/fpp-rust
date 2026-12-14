//! No diagram request panics (finding 1 of the eighth external review of
//! unit B): every entry point of the crate, for every kind of diagram, on
//! every component, topology, connection group and state machine of every
//! model of the reference tests (valid and erroneous ones, analyzed as the
//! language server does, to the end), under its own kind and under each
//! other kind, and on names that are no element.

use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::SourceFile;
use fpp_diagram::{DiagramKind, TransitionActionMode};
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::path::{Path, PathBuf};

const KINDS: [DiagramKind; 4] = [
    DiagramKind::Component,
    DiagramKind::Topology,
    DiagramKind::ConnectionGroup,
    DiagramKind::StateMachine,
];

const MODES: [TransitionActionMode; 2] =
    [TransitionActionMode::Uml, TransitionActionMode::Flattened];

fn fpp_files(directory: &Path, into: &mut Vec<PathBuf>) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            fpp_files(&path, into);
        } else if path.extension().is_some_and(|e| e == "fpp") {
            into.push(path);
        }
    }
}

/// The names of everything in `a` that the language server offers a
/// diagram of, and of the state machines it leaves out
fn names(a: &Analysis) -> Vec<String> {
    let mut names = vec![String::new(), ".".into(), "no.such".into(), "T.".into()];
    for topology in a.topology_map.values() {
        names.push(topology.qualified_name.clone());
        for graph in &topology.raw_direct_graphs {
            names.push(format!("{}.{}", topology.qualified_name, graph.name.data));
        }
    }
    for component in a.component_map.values() {
        names.push(a.get_qualified_name(&component.symbol));
    }
    for machine in a.state_machine_map.values() {
        names.push(a.get_qualified_name(&machine.get_symbol()));
    }
    names
}

/// The number of requests made on the model and the ones that panicked
fn sweep(path: &str, text: String) -> (usize, Vec<String>) {
    let mut sink = Vec::new();
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut sink));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new(path, text);
        let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        let _ =
            CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, std::slice::from_mut(&mut ast));
        let mut requests = 0;
        let mut panics = Vec::new();
        for name in names(&a) {
            for kind in KINDS {
                for mode in MODES {
                    let outcome = catch_unwind(AssertUnwindSafe(|| {
                        let _ = fpp_diagram::lower(&a, kind, &name);
                        let _ = fpp_diagram::lower_to_smodel(&a, kind, &name, false, mode);
                        let _ = fpp_diagram::lower_to_smodel(&a, kind, &name, true, mode);
                        let _ = fpp_diagram::lower_state_machine(&a, &name, mode);
                        let _ = fpp_diagram::lower_state_machine_to_mermaid(&a, &name, mode);
                    }));
                    requests += 5;
                    if outcome.is_err() {
                        panics.push(format!("{path}: {kind:?} {name:?} {mode:?}"));
                    }
                }
            }
        }
        (requests, panics)
    })
}

/// The models on which the reference passes its check and its generator
/// ends with an exception (`tests/supplemental/fpp-to-cpp/r5b_site_sm_dup_*`:
/// a state with two entry specifiers, exit specifiers or initial
/// transitions), and each with one of its lines left out
fn generator_crashes() -> Vec<(String, String)> {
    let tests = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/supplemental/fpp-to-cpp");
    let mut paths = Vec::new();
    for entry in std::fs::read_dir(&tests)
        .expect("the supplemental tests")
        .flatten()
    {
        if entry
            .file_name()
            .to_string_lossy()
            .starts_with("r5b_site_sm_dup_")
        {
            fpp_files(&entry.path(), &mut paths);
        }
    }
    paths.sort();
    assert_eq!(paths.len(), 9, "{paths:?}");
    let mut models = Vec::new();
    for path in paths {
        let name = path.display().to_string();
        let text = std::fs::read_to_string(&path).expect("the model is read");
        let lines: Vec<&str> = text.lines().collect();
        for left_out in 0..lines.len() {
            let mut mutant = lines.clone();
            mutant.remove(left_out);
            models.push((
                format!("{name} without line {}", left_out + 1),
                mutant.join("\n"),
            ));
        }
        models.push((name, text));
    }
    models
}

/// Ninth review, finding 3: the diagram of a state machine on which the
/// generator of the reference ends is an error with the reason, not a panic
#[test]
fn a_state_machine_that_the_generator_refuses_has_an_error_for_a_diagram() {
    let (mut refused, mut incomplete) = (0, 0);
    for (name, text) in generator_crashes() {
        if name.contains(" without line ") {
            continue;
        }
        let mut sink = Vec::new();
        let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut sink));
        fpp_core::run(&mut ctx, || {
            let mut ast = fpp_parser::parse(SourceFile::new(&name, text), |p| p.trans_unit(), None);
            let mut a = Analysis::new();
            let _ = CheckSemantics::tu_list(
                &mut a,
                fpp_fs::FsReader {},
                std::slice::from_mut(&mut ast),
            );
            for machine in a.state_machine_map.values() {
                let machine = a.get_qualified_name(&machine.get_symbol());
                for mode in MODES {
                    match fpp_diagram::lower_state_machine(&a, &machine, mode) {
                        Err(fpp_diagram::LowerError::Invalid { reason, .. }) => {
                            assert!(
                                reason
                                    .starts_with("internal error: state should have at most one "),
                                "{name}: {reason}"
                            );
                            refused += 1;
                        }
                        // The check of the model itself refuses two initial
                        // transitions (of a state machine or of a state)
                        Err(fpp_diagram::LowerError::Incomplete { .. }) => incomplete += 1,
                        other => panic!("{name}: {:?}", other.map(|_| "a diagram")),
                    }
                }
            }
        });
    }
    assert_eq!((refused, incomplete), (14, 4));
}

#[test]
fn no_diagram_of_any_model_panics() {
    let tools = Path::new(env!("CARGO_MANIFEST_DIR")).join("../reference/fpp/compiler/tools");
    let mut paths = Vec::new();
    for tool in ["fpp-check", "fpp-to-cpp", "fpp-to-dict", "fpp-to-layout"] {
        fpp_files(&tools.join(tool).join("test"), &mut paths);
    }
    paths.sort();
    assert!(paths.len() > 900, "the reference is not checked out");
    let (mut requests, mut panics) = (0, Vec::new());
    let models = paths
        .iter()
        .filter_map(|path| {
            Some((
                path.display().to_string(),
                std::fs::read_to_string(path).ok()?,
            ))
        })
        .chain(generator_crashes());
    for (name, text) in models {
        let (made, panicked) = sweep(&name, text);
        requests += made;
        panics.extend(panicked);
    }
    assert!(
        panics.is_empty(),
        "{} panics:\n{}",
        panics.len(),
        panics.join("\n")
    );
    assert!(requests > 50_000, "{requests}");
    println!("{requests} requests");
}
