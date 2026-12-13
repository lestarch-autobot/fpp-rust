//! No query panics (finding 1 of the eighth external review of unit B): the
//! tool with every rule file of `presets/`, with `--json` and with
//! `--fields`, on every model of the reference tests, valid and erroneous.

mod common;

use std::path::{Path, PathBuf};
use std::process::Command;

fn files(directory: &Path, extension: &str, into: &mut Vec<PathBuf>) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            files(&path, extension, into);
        } else if path.extension().is_some_and(|e| e == extension) {
            into.push(path);
        }
    }
}

/// The tool with `args`, in the directory of the model so that its
/// `include` specifiers are found: Some(what it wrote) if it panicked or was
/// ended by a signal
fn panicked(args: &[&str], directory: &Path) -> Option<String> {
    let mut tool = Command::new(common::bin());
    // An instrumented tool writes a coverage profile per process, more than
    // a megabyte each: these thousands of runs share a few, merged
    if let Ok(profile) = std::env::var("LLVM_PROFILE_FILE") {
        tool.env("LLVM_PROFILE_FILE", profile.replace("%p", "sweep"));
    }
    let output = tool.args(args).current_dir(directory).output().unwrap();
    let stderr = String::from_utf8_lossy(&output.stderr);
    let ordinary = matches!(output.status.code(), Some(0..=2));
    (!ordinary || stderr.contains("panicked"))
        .then(|| format!("{args:?}: {} {stderr}", output.status))
}

#[test]
fn no_query_of_any_model_panics() {
    let manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    let mut rules = Vec::new();
    files(&manifest.join("presets"), "toml", &mut rules);
    rules.sort();
    assert!(rules.len() >= 7, "{rules:?}");
    let mut models = Vec::new();
    for tool in [
        "fpp-check",
        "fpp-to-cpp",
        "fpp-to-dict",
        "fpp-to-layout",
        "fpp-syntax",
    ] {
        files(
            &manifest
                .join("../reference/fpp/compiler/tools")
                .join(tool)
                .join("test"),
            "fpp",
            &mut models,
        );
    }
    models.sort();
    assert!(models.len() > 900, "the reference is not checked out");

    let workers = std::thread::available_parallelism().map_or(4, |n| n.get());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let panics = std::sync::Mutex::new(Vec::new());
    std::thread::scope(|scope| {
        for _ in 0..workers {
            scope.spawn(|| {
                loop {
                    let index = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                    let Some(model) = models.get(index) else {
                        break;
                    };
                    let directory = model.parent().unwrap();
                    let name = model.file_name().unwrap().to_str().unwrap();
                    let mut runs: Vec<Vec<&str>> = vec![vec!["--json", name]];
                    for rule in &rules {
                        let rule = rule.to_str().unwrap();
                        runs.push(vec!["--rules", rule, name]);
                        runs.push(vec!["--rules", rule, "--json", name]);
                    }
                    for run in runs {
                        if let Some(what) = panicked(&run, directory) {
                            panics
                                .lock()
                                .unwrap()
                                .push(format!("{}: {what}", model.display()));
                        }
                    }
                }
            });
        }
    });
    let panics = panics.into_inner().unwrap();
    assert!(
        panics.is_empty(),
        "{} panics:\n{}",
        panics.len(),
        panics.join("\n")
    );

    // The fields of every kind the tool lists, and of one that is none
    let listed = Command::new(common::bin())
        .args(["--fields"])
        .output()
        .unwrap();
    let listed = String::from_utf8(listed.stdout).unwrap();
    let kinds: Vec<&str> = listed
        .lines()
        .filter_map(|line| line.strip_prefix("  "))
        .filter_map(|line| line.split_whitespace().next())
        .collect();
    assert!(kinds.len() > 10, "{listed}");
    for kind in kinds.iter().chain(&["NoSuchKind", ""]) {
        let args = format!("--fields={kind}");
        assert_eq!(panicked(&[&args], manifest), None);
    }
}
