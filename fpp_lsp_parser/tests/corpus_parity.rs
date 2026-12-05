//! The lossless parser and the compiler parser agree on a corpus.
//!
//! Every `.fpp` file below the corpus directories is parsed as a translation
//! unit by both `fpp_lsp_parser` and `fpp_parser`; the two must agree on
//! whether the file has a syntax error and, if it has none, on its expression
//! trees (`parity/mod.rs`). The same holds for ten random edits of each file. The corpus is the reference checkout
//! (`reference/fpp`, a submodule), the supplemental tests
//! (`tests/supplemental`), the inputs of the reviews (`tests/corpus`) plus the directories listed in
//! `FPP_PARITY_CORPUS` (separated like `PATH`), e.g. a checkout of F Prime.
//!
//! Ignored by default because the submodule may be absent:
//! `cargo test -p fpp_lsp_parser --test corpus_parity -- --ignored`.

use std::path::{Path, PathBuf};
use std::{env, fs};

mod parity;

/// All `.fpp` files below `dir`, sorted.
fn fpp_files(dir: &Path, files: &mut Vec<PathBuf>) {
    let mut entries: Vec<_> = fs::read_dir(dir)
        .unwrap_or_else(|err| panic!("cannot read {}: {err}", dir.display()))
        .map(|entry| entry.unwrap().path())
        .collect();
    entries.sort();
    for path in entries {
        if path.is_dir() && !path.is_symlink() {
            fpp_files(&path, files);
        } else if path.extension().is_some_and(|ext| ext == "fpp") {
            files.push(path);
        }
    }
}

/// A small deterministic random number generator (an LCG), so that a failure
/// can be reproduced from the name of the file.
struct Random(u64);

impl Random {
    fn below(&mut self, bound: usize) -> usize {
        self.0 = self
            .0
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        ((self.0 >> 33) as usize) % bound
    }
}

/// Text to insert or to put in the place of a token.
const INSERTIONS: [&str; 28] = [
    ",", ";", "\n", "{", "}", "(", ")", "[", "]", ":", "=", ".", "->", "-", "+", "*", "/", "@ a",
    "@< b", "\\\n", "# c\n", "\"s\"", "1", "x", "$type", "type", "\r\n", " ",
];

/// Splits `text` into words, numbers, white space and single characters.
fn pieces(text: &str) -> Vec<&str> {
    let class = |c: char| match c {
        '\n' => 0,
        c if c.is_alphanumeric() || c == '_' || c == '$' => 1,
        ' ' | '\t' => 2,
        _ => 3,
    };
    let mut pieces = vec![];
    let mut start = 0;
    let mut previous = None;
    for (index, c) in text.char_indices() {
        let class = class(c);
        if index > start && (previous != Some(class) || class == 0 || class == 3) {
            pieces.push(&text[start..index]);
            start = index;
        }
        previous = Some(class);
    }
    pieces.push(&text[start..]);
    pieces
}

/// One edit of `text`: a piece deleted, doubled, swapped with another,
/// replaced or preceded by an insertion, or everything after it cut off.
fn mutate(text: &str, random: &mut Random) -> String {
    let mut pieces = pieces(text);
    let at = random.below(pieces.len());
    match random.below(6) {
        0 => drop(pieces.remove(at)),
        1 => {
            let piece = pieces[at];
            pieces.insert(at, piece);
        }
        2 => {
            let other = random.below(pieces.len());
            pieces.swap(at, other);
        }
        3 => pieces.insert(at, INSERTIONS[random.below(INSERTIONS.len())]),
        4 => pieces[at] = INSERTIONS[random.below(INSERTIONS.len())],
        _ => pieces.truncate(at),
    }
    pieces.concat()
}

/// The files of the corpus as text. Files that are not UTF-8 never reach
/// either parser.
fn corpus() -> Vec<(PathBuf, String)> {
    let workspace = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("..");
    let mut roots = vec![
        workspace.join("reference/fpp"),
        workspace.join("tests/supplemental"),
        workspace.join("tests/corpus"),
    ];
    if let Some(extra) = env::var_os("FPP_PARITY_CORPUS") {
        roots.extend(env::split_paths(&extra));
    }
    let mut files = vec![];
    for root in &roots {
        fpp_files(root, &mut files);
    }
    assert!(
        files.len() > 1000,
        "only {} files: is the reference submodule checked out?",
        files.len()
    );
    files
        .into_iter()
        .filter_map(|file| fs::read_to_string(&file).ok().map(|text| (file, text)))
        .collect()
}

/// Fails with the disagreements, if there are any.
fn report(inputs: usize, disagreements: &[String]) {
    assert!(
        disagreements.is_empty(),
        "the parsers disagree on {} of {inputs} inputs:\n{}",
        disagreements.len(),
        disagreements.join("\n")
    );
}

/// Runs `test` on the stack that the tools parse on: the corpus has input
/// nested thousands of levels deep.
fn on_large_stack(test: impl FnOnce() + Send) {
    if let Err(panic) = fpp_core::stack::with_large_stack(test) {
        std::panic::resume_unwind(panic);
    }
}

#[test]
#[ignore = "needs the reference submodule"]
fn both_parsers_agree_on_the_corpus() {
    on_large_stack(agree_on_the_corpus);
}

fn agree_on_the_corpus() {
    let corpus = corpus();
    let (mut accepted, mut disagreements) = (0, vec![]);
    for (file, text) in &corpus {
        accepted += usize::from(parity::compiler_parser_accepts(text));
        if let Some(disagreement) = parity::disagreement(text) {
            disagreements.push(format!("{}: {disagreement}", file.display()));
        }
    }
    println!(
        "{accepted} files accepted, {} rejected",
        corpus.len() - accepted
    );
    report(corpus.len(), &disagreements);
}

/// Mutations of each file of the corpus: mostly texts with a syntax error,
/// and texts that are valid in another way than the author meant.
#[test]
#[ignore = "needs the reference submodule"]
fn both_parsers_agree_on_mutations_of_the_corpus() {
    on_large_stack(agree_on_mutations_of_the_corpus);
}

fn agree_on_mutations_of_the_corpus() {
    const MUTATIONS_PER_FILE: usize = 10;
    let (mut inputs, mut accepted, mut disagreements) = (0, 0, vec![]);
    for (index, (file, text)) in corpus().iter().enumerate() {
        if text.is_empty() || text.len() > 6000 {
            continue;
        }
        let mut random = Random(index as u64);
        for mutation in 0..MUTATIONS_PER_FILE {
            let mut mutated = mutate(text, &mut random);
            if random.below(3) == 0 && !mutated.is_empty() {
                mutated = mutate(&mutated, &mut random);
            }
            inputs += 1;
            accepted += usize::from(parity::compiler_parser_accepts(&mutated));
            if let Some(disagreement) = parity::disagreement(&mutated) {
                disagreements.push(format!(
                    "{} mutation {mutation}: {disagreement}\n{mutated}",
                    file.display()
                ));
            }
        }
    }
    println!(
        "{accepted} mutations accepted, {} rejected",
        inputs - accepted
    );
    assert!(inputs > 10_000, "only {inputs} mutations");
    report(inputs, &disagreements);
}
