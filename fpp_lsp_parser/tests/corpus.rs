//! The lossless syntax tree on a corpus.
//!
//! The tree is made from what the parser of the compiler tools, `fpp_parser`,
//! records while it parses (`src/shared.rs`). For every `.fpp` file below the
//! corpus directories, and for ten random edits of each file:
//!
//! - the text of the tree is the text of the file, byte for byte;
//! - the tree has an error if and only if the compiler tools report a syntax
//!   error for the file, and its first error then is that error, message and
//!   place: recording the tree does not change what is accepted or reported.
//!
//! The corpus is the reference checkout (`reference/fpp`, a submodule), the
//! supplemental tests (`tests/supplemental`), the inputs of the reviews
//! (`tests/corpus`) plus the directories listed in
//! `FPP_SYNTAX_CORPUS` (separated like `PATH`), e.g. a checkout of F Prime.
//!
//! Ignored by default because the submodule may be absent:
//! `cargo test -p fpp_lsp_parser --test corpus -- --ignored`.

// A test reports what it measured; the lints are for what a tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp_lsp_parser::{TopEntryPoint, parse};
use std::path::{Path, PathBuf};
use std::{env, fs};

/// The message, with its notes, and the offset of each diagnostic of the
/// compiler parser.
struct Collector<'a>(&'a mut Vec<(String, u32)>);

impl fpp_core::DiagnosticEmitter for Collector<'_> {
    fn emit(&mut self, diagnostic: fpp_core::DiagnosticData) {
        let mut message = diagnostic.message;
        for child in diagnostic.children {
            message.push_str("\nnote: ");
            message.push_str(&child.message);
        }
        self.0.push((message, diagnostic.span.start));
    }
}

/// The syntax error that the compiler tools report for `text` as a
/// translation unit, if they report one.
fn compiler_error(text: &str) -> Option<(String, u32)> {
    let mut errors = vec![];
    let mut ctx = fpp_core::CompilerContext::new(Collector(&mut errors));
    fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        fpp_parser::parse(src, |p| p.trans_unit(), None);
    });
    drop(ctx);
    errors.into_iter().next()
}

/// Whether `fpp_parser` parses `text` as a translation unit without error.
fn compiler_parser_accepts(text: &str) -> bool {
    compiler_error(text).is_none()
}

/// The tokens of the grammar that the compiler parser reads in `text`
fn grammar_tokens(text: &str) -> Vec<fpp_parser::GrammarToken> {
    let mut errors = vec![];
    let mut ctx = fpp_core::CompilerContext::new(Collector(&mut errors));
    fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        fpp_parser::parse_syntax(src, |p| p.trans_unit()).tokens
    })
}

/// The token of the grammar that the tree does not hold as the parser read
/// it, if there is one: the tree has no rule of its own for what a token is
/// and what an end of line absorbs.
fn misplaced_token(tree: &fpp_lsp_parser::Parse, text: &str) -> Option<String> {
    use fpp_lsp_parser::SyntaxKind::{COMMENT, EOL, WHITESPACE};
    let leaves: Vec<_> = tree
        .syntax_node()
        .descendants_with_tokens()
        .filter_map(|element| element.into_token())
        .map(|leaf| (u32::from(leaf.text_range().start()), leaf.kind()))
        .collect();
    let leaves_from = |offset| leaves[leaves.partition_point(|leaf| leaf.0 < offset)..].iter();
    grammar_tokens(text).into_iter().find_map(|token| {
        let kind = fpp_lsp_parser::SyntaxKind::from(token.kind);
        let agrees = if kind == EOL {
            leaves_from(token.first)
                .take_while(|leaf| leaf.0 < token.end)
                .all(|leaf| matches!(leaf.1, EOL | WHITESPACE | COMMENT))
        } else {
            leaves_from(token.first).next() == Some(&(token.first, kind))
        };
        (!agrees).then(|| format!("the tree does not hold the token {token:?}"))
    })
}

/// What is wrong with the lossless tree of `text`, if anything.
fn disagreement(text: &str) -> Option<String> {
    let tree = parse(text, TopEntryPoint::Module);
    if tree.syntax_node().text() != text {
        return Some("the text of the tree is not the text parsed".to_string());
    }
    if let Some(misplaced) = misplaced_token(&tree, text) {
        return Some(misplaced);
    }
    let errors = tree.errors();
    let first = errors
        .first()
        .map(|error| (error.to_string(), u32::from(error.range().start())));
    let compiler = compiler_error(text);
    (first != compiler).then(|| {
        format!("the compiler tools report {compiler:?}, the first error of the tree is {first:?}")
    })
}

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
    if let Some(extra) = env::var_os("FPP_SYNTAX_CORPUS") {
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
        "the tree is wrong for {} of {inputs} inputs:\n{}",
        disagreements.len(),
        disagreements.join("\n")
    );
}

/// Invalid tokens around newlines, which the grammar skips (the sweeps of the
/// corpus below run in CI only)
#[test]
fn the_tree_holds_the_invalid_tokens_around_newlines() {
    for text in [
        "# c\n$\n",
        "constant a = 1\n?\n\n  ? # c\nconstant b = a\n",
        "constant a = [1,\n?\n2, ?\n3]\nconstant b = a + ?\nconstant c = a\n",
    ] {
        assert_eq!(disagreement(text), None, "{text:?}");
    }
}

/// Ends of line in every position where the parser absorbs or keeps them
#[test]
fn the_tree_holds_the_tokens_of_the_parser() {
    for text in [
        "constant a = 1\r\nconstant b =\r\n  2\r\n",
        "constant a = 1 \\\n + 2\nconstant b = [\n 1,\n 2\n]\n",
        "module M {\n\n  # c\n  @ a\n  constant a = 1 @< b\n\x0c\n}\n",
        "constant a = 1;;\n ; constant b = (\n1\n)\n",
        "module M { \\ \n }\rconstant c = 1 # c\n\n\n",
        "module templ \n ate T() {\n }\n",
        "",
        "\n\n# only\n",
    ] {
        assert_eq!(disagreement(text), None, "{text:?}");
    }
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
fn the_tree_of_each_file_is_lossless_and_has_the_errors_of_the_compiler() {
    on_large_stack(check_each_file);
}

fn check_each_file() {
    let corpus = corpus();
    let (mut accepted, mut disagreements) = (0, vec![]);
    for (file, text) in &corpus {
        accepted += usize::from(compiler_parser_accepts(text));
        if let Some(disagreement) = disagreement(text) {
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
fn the_tree_of_each_mutation_is_lossless_and_has_the_errors_of_the_compiler() {
    on_large_stack(check_each_mutation);
}

fn check_each_mutation() {
    // More with `FPP_SYNTAX_MUTATIONS`, for a longer run by hand
    let mutations_per_file = env::var("FPP_SYNTAX_MUTATIONS")
        .ok()
        .and_then(|count| count.parse().ok())
        .unwrap_or(10);
    let (mut inputs, mut accepted, mut disagreements) = (0, 0, vec![]);
    for (index, (file, text)) in corpus().iter().enumerate() {
        if text.is_empty() || text.len() > 6000 {
            continue;
        }
        let mut random = Random(index as u64);
        for mutation in 0..mutations_per_file {
            let mut mutated = mutate(text, &mut random);
            if random.below(3) == 0 && !mutated.is_empty() {
                mutated = mutate(&mutated, &mut random);
            }
            inputs += 1;
            accepted += usize::from(compiler_parser_accepts(&mutated));
            if let Some(disagreement) = disagreement(&mutated) {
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
