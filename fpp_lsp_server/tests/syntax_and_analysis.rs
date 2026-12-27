//! What is published of a model with a syntax error and more errors
//! (finding 4 of the sixteenth external review of unit F;
//! `docs/lsp-navigation.md`, "Syntax errors").
//!
//! The models are those of the review that published more than one error
//! (`p1b`, 214) and its five of a lexer error beside another error
//! (`lex`). `expected` of each is what the reference says
//! (`scripts/server-fixtures.py`): the syntax error of each file by
//! `fpp-syntax`, and the one error of `fpp-check`.
//!
//! Published are the syntax error of each file, exactly as `fpp-syntax`
//! reports it, and one error of the analysis at most; the error of
//! `fpp-check` is one of them. That the error of the analysis beside a
//! syntax error is a true one has no oracle here: `fpp-check` ends at the
//! syntax error.

mod support;

use std::collections::BTreeMap;
use support::{Client, Workspace};

/// File, line and column from 1 (0 and 0: the end of input), message
type Error = (String, u64, u64, String);

fn error(text: &str) -> Error {
    let (place, message) = text.split_once(": ").expect("a place and a message");
    let (file, place) = place.split_once(':').expect("a file and a place");
    let (line, column) = place.split_once('.').expect("a line and a column");
    (
        file.to_string(),
        line.parse().unwrap(),
        column.parse().unwrap(),
        message.to_string(),
    )
}

/// The same error. The reference gives no line of the end of input, and
/// column 0 of the next line for the end of a line, which the server
/// gives as that end.
fn same(published: &Error, expected: &Error) -> bool {
    let place = match (expected.1, expected.2) {
        (0, _) => true,
        (line, 0) => published.1 + 1 == line,
        place => (published.1, published.2) == place,
    };
    published.0 == expected.0 && published.3 == expected.3 && place
}

struct Outcome {
    /// The messages of the syntax errors beside a published error of the
    /// analysis
    beside_analysis: Vec<String>,
    published: usize,
}

fn case(directory: &std::path::Path) -> Outcome {
    let name = directory.file_name().unwrap().to_str().unwrap();
    let read = |file: &str| std::fs::read_to_string(directory.join(file)).unwrap();
    let args = read("args");
    let texts: Vec<(&str, String)> = args.split_whitespace().map(|f| (f, read(f))).collect();
    let (mut syntax, mut check) = (Vec::new(), Vec::new());
    for line in read("expected").lines() {
        match line.split_once(' ').expect("a kind and an error") {
            ("syntax", text) => syntax.push(error(text)),
            ("check", text) => check.push(error(text)),
            _ => panic!("{name}: {line}"),
        }
    }
    let mut files: Vec<(&str, &str)> = texts.iter().map(|(f, t)| (*f, t.as_str())).collect();
    files.push((".fpp-lsp", "scanWorkspace: true\n"));
    let workspace = Workspace::new(&format!("syntax_and_analysis_{name}"), &files);
    let mut client = Client::start(&workspace);
    for (file, text) in &texts {
        client.open(&workspace.uri(file), text);
    }
    let uris: BTreeMap<String, &str> = texts.iter().map(|(f, _)| (workspace.uri(f), *f)).collect();
    let mut published: Vec<Error> = Vec::new();
    for (uri, diagnostics) in client.all_diagnostics() {
        let file = uris.get(&uri).unwrap_or_else(|| panic!("{name}: {uri}"));
        for (line, column, _, _, message) in diagnostics {
            let message = message.lines().next().unwrap_or_default().to_string();
            published.push((file.to_string(), line + 1, column + 1, message));
        }
    }
    client.stop();

    // Of each file with a syntax error, that error, as `fpp-syntax`
    let mut analysis = published.clone();
    for expected in &syntax {
        let at = analysis.iter().position(|error| same(error, expected));
        let at = at.unwrap_or_else(|| {
            panic!("{name}: {expected:?} of fpp-syntax is not published: {published:?}")
        });
        analysis.remove(at);
    }
    // Of the analysis one error at most
    assert!(analysis.len() <= 1, "{name}: {published:?}");
    // The error of `fpp-check`, in one order of the files or the other,
    // is among them
    assert!(
        check
            .iter()
            .any(|expected| published.iter().any(|error| same(error, expected))),
        "{name}: {check:?} of fpp-check is not published: {published:?}"
    );
    let messages: Vec<String> = syntax.iter().map(|e| e.3.clone()).collect();
    Outcome {
        beside_analysis: if analysis.is_empty() {
            Vec::new()
        } else {
            messages
        },
        published: published.len(),
    }
}

#[test]
fn the_syntax_error_of_each_file_and_the_first_of_the_analysis() {
    let models =
        std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/syntax-and-analysis");
    let mut cases: Vec<_> = std::fs::read_dir(&models)
        .unwrap()
        .map(|entry| entry.unwrap().path())
        .filter(|path| path.is_dir())
        .collect();
    cases.sort();
    assert!(cases.len() >= 219, "{} models", cases.len());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let outcomes: Vec<Outcome> = std::thread::scope(|scope| {
        let workers: Vec<_> = (0..4)
            .map(|_| {
                scope.spawn(|| {
                    let mut outcomes = Vec::new();
                    loop {
                        let at = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                        match cases.get(at) {
                            Some(directory) => outcomes.push(case(directory)),
                            None => return outcomes,
                        }
                    }
                })
            })
            .collect();
        workers
            .into_iter()
            .flat_map(|worker| worker.join().unwrap())
            .collect()
    });
    let several = outcomes.iter().filter(|o| o.published > 1).count();
    let beside: Vec<_> = outcomes
        .iter()
        .filter(|o| !o.beside_analysis.is_empty())
        .collect();
    let mut kinds: BTreeMap<&str, usize> = BTreeMap::new();
    for message in beside.iter().flat_map(|o| &o.beside_analysis) {
        *kinds.entry(message).or_default() += 1;
    }
    println!(
        "{} models: {several} publish more than one error, {} an error of the analysis beside a \
         syntax error: {kinds:?}",
        outcomes.len(),
        beside.len()
    );
    // The test is of the models that publish more than one error
    assert!(
        several >= 200 && beside.len() >= 10,
        "{several} {}",
        beside.len()
    );
}
