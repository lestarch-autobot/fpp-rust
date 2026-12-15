//! Every early return of a pass that records nothing is reached by a model
//! (`docs/CRASH-REACHABILITY.md`, "Early returns of a pass that record
//! nothing").
//!
//! `docs/rust-early-returns.tsv` names, for each such return, a model of
//! `tests/early_returns`. Each return tells its place to
//! [`Analysis::early`]; here the semantic check runs on the model, as the
//! language server runs it (it goes on after an error), and the place of
//! the return must be among those told.

use fpp_analysis::passes::ComputeDependencies;
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::{DiagnosticData, DiagnosticEmitter, SourceFile};
use std::cell::RefCell;
use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};

thread_local! {
    /// (file, line) of the early returns taken so far
    static REACHED: RefCell<BTreeSet<(String, u32)>> = const { RefCell::new(BTreeSet::new()) };
}

struct Silent;

impl DiagnosticEmitter for Silent {
    fn emit(&mut self, _: DiagnosticData) {}
}

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn told(place: &'static std::panic::Location<'static>) {
    let file = place.file().replace('\\', "/");
    let file = file
        .split("src/passes/")
        .nth(1)
        .unwrap_or(&file)
        .to_string();
    REACHED.with_borrow_mut(|reached| reached.insert((file, place.line())));
}

/// The places (file below `src/passes`, line of the call of `early`) of
/// the early returns that the semantic check takes on the model
fn reached(model: &Path) -> BTreeSet<(String, u32)> {
    let text = std::fs::read_to_string(model).unwrap_or_else(|e| panic!("{model:?}: {e}"));
    let mut ctx = fpp_core::CompilerContext::new(Silent);
    REACHED.take();
    fpp_core::run(&mut ctx, || {
        let ast = fpp_parser::parse(SourceFile::new("model.fpp", text), |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        a.trace_early_returns(told);
        let _ = CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, &mut [ast]);
    });
    // The dependencies, as fpp-depend computes them: the model is the
    // input file, under its own path
    let path = model.to_string_lossy().into_owned();
    let text = std::fs::read_to_string(model).expect("the model");
    let mut ctx = fpp_core::CompilerContext::new(Silent);
    fpp_core::run(&mut ctx, || {
        let ast = fpp_parser::parse(SourceFile::new(&path, text), |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        a.trace_early_returns(told);
        a.input_file_set = [path.clone()].into();
        let _ = ComputeDependencies::tu_list(&mut a, &fpp_fs::FsReader {}, &mut [ast]);
    });
    REACHED.take()
}

/// `(file, condition)` of every early return with the line of its call of
/// `early`, as `scripts/scala-crash-sites.py` names them: the condition is
/// the nearest line above the call that is no comment, with a number when
/// a file has the same one twice
fn returns() -> BTreeMap<(String, String), u32> {
    let passes = root().join("fpp_analysis/src/passes");
    let mut files = vec![];
    let mut directories = vec![passes.clone()];
    while let Some(directory) = directories.pop() {
        for entry in std::fs::read_dir(directory).expect("a directory of passes") {
            let path = entry.expect("an entry").path();
            if path.is_dir() {
                directories.push(path);
            } else if path.extension().is_some_and(|e| e == "rs") {
                files.push(path);
            }
        }
    }
    let mut found = BTreeMap::new();
    for path in files {
        let name = path
            .strip_prefix(&passes)
            .expect("below the passes")
            .to_string_lossy()
            .replace('\\', "/");
        let source = std::fs::read_to_string(&path).expect("a pass");
        let lines: Vec<&str> = source.lines().collect();
        let mut seen: BTreeMap<&str, u32> = BTreeMap::new();
        for (index, line) in lines.iter().enumerate() {
            if line.trim() != "a.early();" {
                continue;
            }
            let condition = lines[..index]
                .iter()
                .rev()
                .map(|above| above.trim())
                .find(|above| !above.is_empty() && !above.starts_with("//"))
                .unwrap_or("");
            let count = seen.entry(condition).or_default();
            *count += 1;
            let key = match *count {
                1 => condition.to_string(),
                n => format!("{condition} #{n}"),
            };
            found.insert((name.clone(), key), index as u32 + 1);
        }
    }
    found
}

/// `(file, condition) -> model` of `docs/rust-early-returns.tsv`
fn table() -> BTreeMap<(String, String), String> {
    let text =
        std::fs::read_to_string(root().join("docs/rust-early-returns.tsv")).expect("the table");
    text.lines()
        .filter(|row| !row.is_empty() && !row.starts_with('#'))
        .map(|row| {
            let fields: Vec<&str> = row.split('\t').collect();
            assert_eq!(fields.len(), 4, "file, condition, reason, model: {row}");
            (
                (fields[0].to_string(), fields[1].to_string()),
                fields[3].to_string(),
            )
        })
        .collect()
}

#[test]
fn every_early_return_is_reached_by_its_model() {
    let returns = returns();
    let table = table();
    assert_eq!(
        returns.keys().collect::<Vec<_>>(),
        table.keys().collect::<Vec<_>>(),
        "the early returns of the passes and the rows of docs/rust-early-returns.tsv"
    );
    let models = std::fs::canonicalize(root())
        .expect("the root")
        .join("fpp_analysis/tests/early_returns");
    let mut by_model: BTreeMap<&String, BTreeSet<(String, u32)>> = BTreeMap::new();
    let mut unreached = vec![];
    for (key, model) in &table {
        let reached = by_model
            .entry(model)
            .or_insert_with(|| reached(&models.join(model)));
        if !reached.contains(&(key.0.clone(), returns[key])) {
            unreached.push(format!("{}:{} ({}) by {model}", key.0, returns[key], key.1));
        }
    }
    assert_eq!(
        unreached, [""; 0],
        "early returns that their model does not reach"
    );
    // No model that no row names
    let used: BTreeSet<String> = table.values().cloned().collect();
    let shipped: BTreeSet<String> = std::fs::read_dir(models)
        .expect("the models")
        .map(|entry| entry.expect("an entry"))
        .filter(|entry| entry.path().is_file())
        .map(|entry| entry.file_name().to_string_lossy().into_owned())
        .collect();
    assert_eq!(used, shipped);
}

/// `EARLY_RETURNS_SEARCH=<file of paths> cargo test -p fpp_analysis --test
/// early_returns -- --ignored --nocapture` prints, for each early return,
/// the smallest of the models that reaches it
#[test]
#[ignore = "a search for models, run by hand"]
fn search() {
    let Ok(list) = std::env::var("EARLY_RETURNS_SEARCH") else {
        return;
    };
    let returns = returns();
    let mut best: BTreeMap<(String, u32), (u64, String)> = BTreeMap::new();
    for path in std::fs::read_to_string(list).expect("the list").lines() {
        let Ok(size) = std::fs::metadata(path).map(|m| m.len()) else {
            continue;
        };
        if size > 200_000 || std::fs::read_to_string(path).is_err() {
            continue;
        }
        for place in reached(Path::new(path)) {
            let entry = best.entry(place).or_insert((size, path.to_string()));
            if size < entry.0 {
                *entry = (size, path.to_string());
            }
        }
    }
    for ((file, key), line) in returns {
        match best.get(&(file.clone(), line)) {
            Some((size, path)) => println!("{file}\t{key}\t{size}\t{path}"),
            None => println!("{file}\t{key}\tUNREACHED"),
        }
    }
}
