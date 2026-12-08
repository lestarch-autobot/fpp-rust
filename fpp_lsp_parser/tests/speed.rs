//! A guard on the speed of the parser that does not depend on the machine
//! or on the reference: the time to parse the reference test sources
//! against the time to only lex them.
//!
//! Lexing does the same reading of the text on every machine, so the ratio
//! moves little between runners; a parser that becomes three times slower
//! triples it. `scripts/bench-syntax.py` compares with the reference native
//! build as well.
//!
//! Run in release mode: `cargo test --release -p fpp_lsp_parser --test speed -- --ignored --nocapture`

use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};

/// The ratio measured on Linux x86-64 is 14; the test prints the one of the
/// machine it runs on. The bound lets a parser lose half its speed and
/// fails one that is three times slower.
const MAX_PARSE_TIME_PER_LEX_TIME: f64 = 30.0;

struct Ignore;

impl fpp_core::DiagnosticEmitter for Ignore {
    fn emit(&mut self, _diagnostic: fpp_core::DiagnosticData) {}
}

fn sources(dir: &Path, into: &mut Vec<PathBuf>) {
    let mut entries: Vec<PathBuf> = std::fs::read_dir(dir)
        .unwrap()
        .map(|entry| entry.unwrap().path())
        .collect();
    entries.sort();
    for path in entries {
        if path.is_dir() {
            sources(&path, into);
        } else if path.extension().is_some_and(|extension| extension == "fpp") {
            into.push(path);
        }
    }
}

fn lex(texts: &[String]) -> usize {
    texts
        .iter()
        .map(|text| fpp_lexer::Lexer::new(text).count())
        .sum()
}

fn parse(texts: &[String]) {
    let mut ctx = fpp_core::CompilerContext::new(Ignore);
    fpp_core::run(&mut ctx, || {
        for text in texts {
            let src = fpp_core::SourceFile::new("input.fpp", text.clone());
            std::hint::black_box(fpp_parser::parse(src, |p| p.trans_unit(), None));
        }
    });
}

fn time(work: impl FnOnce()) -> Duration {
    let start = Instant::now();
    work();
    start.elapsed()
}

#[test]
#[ignore = "a timing: run it in release mode"]
fn parsing_takes_a_bounded_multiple_of_lexing() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../reference/fpp/compiler/tools");
    let mut files = vec![];
    sources(&root, &mut files);
    let texts: Vec<String> = files
        .iter()
        .filter_map(|file| std::fs::read_to_string(file).ok())
        .collect();
    assert!(texts.len() > 1000, "the reference sources are missing");

    // The two are measured in turn, so that a slow moment of the machine
    // meets both; the best time of each is the one least disturbed
    let (mut lexing, mut parsing) = (Duration::MAX, Duration::MAX);
    for _ in 0..15 {
        lexing = lexing.min(time(|| {
            std::hint::black_box(lex(&texts));
        }));
        parsing = parsing.min(time(|| parse(&texts)));
    }
    let ratio = parsing.as_secs_f64() / lexing.as_secs_f64();
    println!(
        "{} files: lexing {lexing:.1?}, parsing {parsing:.1?}, ratio {ratio:.1}",
        texts.len()
    );
    assert!(
        ratio <= MAX_PARSE_TIME_PER_LEX_TIME,
        "parsing takes {ratio:.1} times as long as lexing; the bound is {MAX_PARSE_TIME_PER_LEX_TIME}"
    );
}
