//! The developer tools (language server, diagrams, Python bindings) analyze
//! what the parser recovers from a file with errors, while the user types.
//! No such input may panic: this test mutates the sources of the analysis
//! tests the way an editor session does (cut-off files, half-typed tokens,
//! deleted and swapped words) and analyzes each mutant.
//!
//! `FPP_FUZZ_SEED` and `FPP_FUZZ_COUNT` choose the mutants; a failure prints
//! the seed and the index of the mutant and the mutant itself.

use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::{CompilerContext, DiagnosticData, DiagnosticEmitter, SourceFile};
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::path::{Path, PathBuf};
use std::{env, fs};

/// Text that an editor holds while a token is being typed
const FRAGMENTS: &[&str] = &[
    "0x",
    "0X",
    "0xg",
    "1e",
    "1.",
    "1.5e+",
    ".5",
    "\"",
    "\"\"\"",
    "\\",
    "$",
    "@",
    "@<",
    "#",
    "\t",
    "\r",
    "é",
    "😀",
    ";",
    ",",
    "\n",
    "{",
    "}",
    "(",
    ")",
    "[",
    "]",
    ".",
    "-",
    "->",
    "=",
    ":",
    " ",
    "0",
    "99999999999999999999999999",
    "/",
    "*",
    "+",
    "state",
    "instance",
    "import",
    "include \"x.fppi\"",
    "locate",
    "constant",
    "module",
    "topology",
    "component",
];

/// Diagnostics are not looked at: only panics fail the test
struct Discard;

impl DiagnosticEmitter for Discard {
    fn emit(&mut self, _: DiagnosticData) {}
}

/// xorshift64*: the mutants depend on the seed only
struct Rng(u64);

impl Rng {
    fn below(&mut self, bound: usize) -> usize {
        self.0 ^= self.0 >> 12;
        self.0 ^= self.0 << 25;
        self.0 ^= self.0 >> 27;
        (self.0.wrapping_mul(0x2545_F491_4F6C_DD1D) >> 33) as usize % bound.max(1)
    }
}

/// The `.fpp` files below `dir`, in path order
fn sources(dir: &Path, found: &mut Vec<PathBuf>) {
    let mut entries: Vec<PathBuf> = fs::read_dir(dir)
        .unwrap()
        .map(|entry| entry.unwrap().path())
        .collect();
    entries.sort();
    for path in entries {
        if path.is_dir() {
            sources(&path, found);
        } else if path.extension().is_some_and(|ext| ext == "fpp") {
            found.push(path);
        }
    }
}

/// The byte offset of a character boundary of `text`
fn offset(rng: &mut Rng, text: &str) -> usize {
    let mut at = rng.below(text.len() + 1);
    while !text.is_char_boundary(at) {
        at -= 1;
    }
    at
}

/// `text` after one to three edits
fn mutate(rng: &mut Rng, mut text: String) -> String {
    for _ in 0..[1, 1, 2, 3][rng.below(4)] {
        let at = offset(rng, &text);
        match rng.below(4) {
            0 => text.insert_str(at, FRAGMENTS[rng.below(FRAGMENTS.len())]),
            1 => {
                let end = (at + 1 + rng.below(5)).min(text.len());
                let end = (end..=text.len())
                    .find(|&end| text.is_char_boundary(end))
                    .unwrap();
                text.replace_range(at..end, "");
            }
            2 => text.truncate(at),
            _ => {
                let words: Vec<&str> = text
                    .split(|c: char| !c.is_alphanumeric() && c != '_')
                    .filter(|word| !word.is_empty())
                    .collect();
                if !words.is_empty() {
                    let from = words[rng.below(words.len())].to_string();
                    let to = words[rng.below(words.len())].to_string();
                    text = text.replacen(&from, &to, 1);
                }
            }
        }
    }
    text
}

/// Parse and analyze `text` as the developer tools do
fn analyze(text: &str) {
    let emitter = Discard;
    let mut ctx = CompilerContext::new(emitter);
    fpp_core::run(&mut ctx, || {
        let file = SourceFile::new("mutant.fpp", text.to_string());
        let mut units = vec![fpp_parser::parse(file, |p| p.trans_unit(), None)];
        let mut analysis = Analysis::new();
        let _ = CheckSemantics::tu_list(&mut analysis, fpp_fs::FsReader {}, &mut units);
    });
}

/// The message of a panic
fn message(panic: Box<dyn std::any::Any + Send>) -> String {
    match panic.downcast::<String>() {
        Ok(text) => *text,
        Err(panic) => panic
            .downcast::<&str>()
            .map_or("panic".to_string(), |text| text.to_string()),
    }
}

fn setting(name: &str, default: u64) -> u64 {
    env::var(name).map_or(default, |value| value.parse().unwrap())
}

#[test]
fn half_typed_literals_do_not_panic() {
    for literal in [
        "0x",
        "0X",
        "0xg",
        "1e",
        "1.5e+",
        "99999999999999999999e99999",
    ] {
        analyze(&format!("module M {{\n constant a = {literal}\n}}\n"));
        analyze(&format!(
            "constant a = [ {literal}, 1 ]\narray A = [{literal}] U32"
        ));
    }
}

#[test]
fn mutated_sources_do_not_panic() {
    let seed = setting("FPP_FUZZ_SEED", 1);
    let count = setting("FPP_FUZZ_COUNT", 2000);
    let mut files = Vec::new();
    sources(
        &Path::new(env!("CARGO_MANIFEST_DIR")).join("tests"),
        &mut files,
    );
    let mut rng = Rng(seed.wrapping_mul(0x9E37_79B9_7F4A_7C15) | 1);
    let hook = std::panic::take_hook();
    std::panic::set_hook(Box::new(|_| {}));
    let mut failures = Vec::new();
    for index in 0..count {
        let path = &files[rng.below(files.len())];
        let mutant = mutate(&mut rng, fs::read_to_string(path).unwrap());
        if let Err(panic) = catch_unwind(AssertUnwindSafe(|| analyze(&mutant))) {
            failures.push((index, path.clone(), message(panic), mutant));
        }
    }
    std::panic::set_hook(hook);
    let mut seen = std::collections::BTreeSet::new();
    for (index, path, message, mutant) in &failures {
        if seen.insert(message.clone()) {
            eprintln!(
                "seed {seed}, mutant {index} of {}: {message}\n{mutant}\n----",
                path.display()
            );
        }
    }
    assert!(
        failures.is_empty(),
        "{} of {count} mutants panic, with {} distinct messages",
        failures.len(),
        seen.len()
    );
}
