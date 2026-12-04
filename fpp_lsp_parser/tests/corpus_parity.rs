//! The lossless parser and the compiler parser accept the same language.
//!
//! Every `.fpp` file below the corpus directories is parsed as a translation
//! unit by both `fpp_lsp_parser` and `fpp_parser`; the two must agree on
//! whether the file has a syntax error. The corpus is the reference checkout
//! (`reference/fpp`, a submodule), the supplemental tests
//! (`tests/supplemental`) plus the directories listed in
//! `FPP_PARITY_CORPUS` (separated like `PATH`), e.g. a checkout of F Prime.
//!
//! Ignored by default because the submodule may be absent:
//! `cargo test -p fpp_lsp_parser --test corpus_parity -- --ignored`.

use std::path::{Path, PathBuf};
use std::{env, fs};

use fpp_lsp_parser::{TopEntryPoint, parse};

/// Counts the diagnostics that `fpp_parser` reports.
struct CountingEmitter<'a>(&'a mut usize);

impl fpp_core::DiagnosticEmitter for CountingEmitter<'_> {
    fn emit(&mut self, _: fpp_core::DiagnosticData) {
        *self.0 += 1;
    }
}

/// Whether `fpp_parser` parses `text` as a translation unit without error.
fn compiler_parser_accepts(text: &str) -> bool {
    let mut errors = 0;
    let mut ctx = fpp_core::CompilerContext::new(CountingEmitter(&mut errors));
    fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        fpp_parser::parse(src, |p| p.trans_unit(), None);
    });
    drop(ctx);
    errors == 0
}

/// Whether `fpp_lsp_parser` parses `text` as a translation unit without error.
fn lossless_parser_accepts(text: &str) -> bool {
    parse(text, TopEntryPoint::Module).errors().is_empty()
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

#[test]
#[ignore = "needs the reference submodule"]
fn both_parsers_accept_the_same_files() {
    let workspace = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("..");
    let mut roots = vec![
        workspace.join("reference/fpp"),
        workspace.join("tests/supplemental"),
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

    let (mut accepted, mut rejected, mut disagreements) = (0, 0, vec![]);
    for file in &files {
        // Files that are not UTF-8 never reach either parser
        let Ok(text) = fs::read_to_string(file) else {
            continue;
        };
        let compiler = compiler_parser_accepts(&text);
        if compiler {
            accepted += 1;
        } else {
            rejected += 1;
        }
        if compiler != lossless_parser_accepts(&text) {
            disagreements.push(format!(
                "{}: fpp_parser {}, fpp_lsp_parser {}",
                file.display(),
                if compiler { "accepts" } else { "rejects" },
                if compiler { "rejects" } else { "accepts" },
            ));
        }
    }

    println!("{accepted} files accepted and {rejected} rejected by both parsers");
    assert!(
        disagreements.is_empty(),
        "the parsers disagree on {} of {} files:\n{}",
        disagreements.len(),
        files.len(),
        disagreements.join("\n")
    );
}
