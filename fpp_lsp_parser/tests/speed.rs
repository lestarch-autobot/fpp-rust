//! Guards on the speed of the lexer and of the parser that do not depend on
//! the machine or on the reference.
//!
//! - The parser: the time to parse the reference test sources against the
//!   time to only lex them. Lexing does the same reading of the text on every
//!   machine, so the ratio moves little between runners; a parser that
//!   becomes three times slower triples it.
//! - The lexer, which that ratio cannot see (a slower lexer improves it): the
//!   time to lex the sources against the time of a fixed scan of the same
//!   bytes, which looks at every byte once as a lexer must.
//!
//! `scripts/bench-syntax.py` compares with the reference native build as
//! well.
//!
//! Run in release mode: `cargo test --release -p fpp_lsp_parser --test speed -- --ignored --nocapture`

use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};

/// The ratio measured on Linux x86-64 is 14; the test prints the one of the
/// machine it runs on. The bound lets a parser lose half its speed and
/// fails one that is three times slower.
const MAX_PARSE_TIME_PER_LEX_TIME: f64 = 30.0;

/// The ratio measured on Linux x86-64 is 16; the test prints the one of
/// the machine it runs on. The bound lets a lexer lose half its speed and
/// fails one that is three times slower.
const MAX_LEX_TIME_PER_SCAN_TIME: f64 = 35.0;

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

/// The fixed scan: a sum over the bytes that depends on each of them and on
/// their order, so that it cannot be done on several bytes at once. Its time
/// per byte is that of the machine and nothing else.
fn scan(texts: &[String]) -> u32 {
    texts
        .iter()
        .flat_map(|text| text.bytes())
        .fold(0u32, |sum, byte| sum.rotate_left(5) ^ u32::from(byte))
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

fn reference_sources() -> Vec<String> {
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../reference/fpp/compiler/tools");
    let mut files = vec![];
    sources(&root, &mut files);
    let texts: Vec<String> = files
        .iter()
        .filter_map(|file| std::fs::read_to_string(file).ok())
        .collect();
    assert!(texts.len() > 1000, "the reference sources are missing");
    texts
}

#[test]
#[ignore = "a timing: run it in release mode"]
fn lexing_takes_a_bounded_multiple_of_a_scan_of_the_bytes() {
    let texts = reference_sources();
    let bytes: usize = texts.iter().map(String::len).sum();
    let (mut scanning, mut lexing) = (Duration::MAX, Duration::MAX);
    for _ in 0..25 {
        scanning = scanning.min(time(|| {
            std::hint::black_box(scan(std::hint::black_box(&texts)));
        }));
        lexing = lexing.min(time(|| {
            std::hint::black_box(lex(std::hint::black_box(&texts)));
        }));
    }
    let ratio = lexing.as_secs_f64() / scanning.as_secs_f64();
    let rate = bytes as f64 / 1e6 / lexing.as_secs_f64();
    println!(
        "{bytes} bytes: scanning {scanning:.1?}, lexing {lexing:.1?} ({rate:.0} MB/s), ratio {ratio:.1}"
    );
    assert!(
        ratio <= MAX_LEX_TIME_PER_SCAN_TIME,
        "lexing takes {ratio:.1} times as long as scanning; the bound is {MAX_LEX_TIME_PER_SCAN_TIME}"
    );
}

#[test]
#[ignore = "a timing: run it in release mode"]
fn parsing_takes_a_bounded_multiple_of_lexing() {
    let texts = reference_sources();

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
