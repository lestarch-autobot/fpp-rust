//! A syntax error is published alone: no error of the analysis follows
//! from it (finding 4 of the seventeenth external review of unit F;
//! `docs/lsp-navigation.md`, "Syntax errors").
//!
//! Each model of `tests/models/lost-name` is a valid model and one edit of
//! it that is one syntax error, for most of them a name that is not
//! written: of a definition, of a member, of a state. The reference
//! accepts the valid model and `expected` is what its `fpp-syntax` says of
//! the edit (`scripts/server-fixtures.py`). `fpp-check` prints that error
//! and no other, and so does the server: the definition without its name
//! is left out for its uses (`Analysis::names_not_written`).

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

/// Line and column from 1 (0 and 0: the end of input), message
fn expected(text: &str) -> (u64, u64, String) {
    let (place, message) = text.trim_end().split_once(": ").expect("a place");
    let (line, column) = place.split_once('.').expect("a line and a column");
    (
        line.parse().unwrap(),
        column.parse().unwrap(),
        message.to_string(),
    )
}

/// The reference gives no line of the end of input, and column 0 of the
/// next line for the end of a line, which the server gives as that end
fn same(published: &(u64, u64, String), expected: &(u64, u64, String)) -> bool {
    let place = match (expected.0, expected.1) {
        (0, _) => true,
        (line, 0) => published.0 + 1 == line,
        place => (published.0, published.1) == place,
    };
    published.2 == expected.2 && place
}

/// Every error published: file name, line and column from 1, first line
/// of the message
fn published(client: &mut Client) -> Vec<(String, (u64, u64, String))> {
    let mut errors = Vec::new();
    for (uri, diagnostics) in client.all_diagnostics() {
        let file = uri.rsplit('/').next().unwrap().to_string();
        for (line, column, _, _, message) in diagnostics {
            let message = message.lines().next().unwrap_or_default().to_string();
            errors.push((file.clone(), (line + 1, column + 1, message)));
        }
    }
    errors
}

/// Where each identifier of `text` is defined: file name of the first
/// answer and the name at its place (which an edit elsewhere does not
/// change, as it does the line and column), `None` for no answer. `edited` is the file whose text is not
/// the one on disk, and its text.
fn definitions(
    client: &mut Client,
    workspace: &Workspace,
    text: &str,
    edited: (&str, &str),
) -> Vec<Option<(String, String)>> {
    let uri = &workspace.uri("b.fpp");
    let mut answers = Vec::new();
    for (line, content) in text.lines().enumerate() {
        let mut before = ' ';
        for (column, character) in content.char_indices() {
            let starts = (character.is_ascii_alphabetic() || character == '_')
                && !(before.is_ascii_alphanumeric() || before == '_');
            before = character;
            if !starts {
                continue;
            }
            let answer = client.request(
                "textDocument/definition",
                json!({"textDocument": {"uri": uri},
                       "position": {"line": line, "character": column}}),
            );
            let first = match &answer["result"] {
                Value::Array(locations) => locations.first().cloned(),
                Value::Null => None,
                one => Some(one.clone()),
            };
            answers.push(first.map(|location| {
                let uri = location["uri"].as_str().or(location["targetUri"].as_str());
                let range = (location.get("targetSelectionRange"))
                    .or(location.get("range"))
                    .expect("a range");
                let file = uri.unwrap().rsplit('/').next().unwrap().to_string();
                let on_disk;
                let text = match file == edited.0 {
                    true => edited.1,
                    false => {
                        on_disk = std::fs::read_to_string(workspace.path(&file)).unwrap();
                        &on_disk
                    }
                };
                let line = range["start"]["line"].as_u64().unwrap() as usize;
                let character = range["start"]["character"].as_u64().unwrap() as usize;
                let line = text.lines().nth(line).unwrap_or_default();
                let name = line.get(character..).unwrap_or_default();
                let end = name
                    .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_' || c == '$'))
                    .unwrap_or(name.len());
                (file, name[..end].to_string())
            }));
        }
    }
    answers
}

/// The number of answers of the edited model that are absent
fn case(directory: &std::path::Path, edited: &str) -> usize {
    let name = directory.file_name().unwrap().to_str().unwrap();
    let read = |file: &str| std::fs::read_to_string(directory.join(file)).unwrap();
    let (broken, repaired, b, fw) = (
        read("a.fpp"),
        read("repaired/a.fpp"),
        read("b.fpp"),
        read("fw.fpp"),
    );
    let syntax = expected(&read("expected"));
    let workspace = Workspace::new(
        &format!("lost_name_{name}_{edited}"),
        &[
            (edited, &broken),
            ("b.fpp", &b),
            ("fw.fpp", &fw),
            (".fpp-lsp", "scanWorkspace: true\n"),
        ],
    );
    let mut client = Client::start(&workspace);
    let alone = |client: &mut Client, when: &str| {
        let errors = published(client);
        assert!(
            errors.len() == 1 && errors[0].0 == edited && same(&errors[0].1, &syntax),
            "{name} ({edited}, {when}): {syntax:?} of fpp-syntax and nothing else is to be \
             published: {errors:?}"
        );
    };
    alone(&mut client, "scanned");
    client.open(&workspace.uri(edited), &broken);
    client.open(&workspace.uri("b.fpp"), &b);
    alone(&mut client, "open");
    let with_error = definitions(&mut client, &workspace, &b, (edited, &broken));
    client.change(&workspace.uri(edited), 2, &repaired);
    let errors = published(&mut client);
    assert!(errors.is_empty(), "{name} ({edited}, repaired): {errors:?}");
    let valid = definitions(&mut client, &workspace, &b, (edited, &repaired));
    client.stop();
    // An answer elsewhere is the one of the valid model, or absent
    assert_eq!(with_error.len(), valid.len());
    for (at, (with_error, valid)) in with_error.iter().zip(&valid).enumerate() {
        assert!(
            with_error.is_none() || with_error == valid,
            "{name} ({edited}): identifier {at} of b.fpp is defined at {with_error:?}, in the \
             valid model at {valid:?}"
        );
    }
    (with_error.iter().zip(&valid))
        .filter(|(with_error, valid)| with_error.is_none() && valid.is_some())
        .count()
}

#[test]
fn a_syntax_error_is_published_alone() {
    let models = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/lost-name");
    let mut cases: Vec<_> = std::fs::read_dir(&models)
        .unwrap()
        .map(|entry| entry.unwrap().path())
        .filter(|path| path.is_dir())
        .collect();
    cases.sort();
    assert!(cases.len() >= 55, "{} models", cases.len());
    // The file with the error is read before `b.fpp`, and after it
    let runs: Vec<_> = (cases.iter())
        .flat_map(|case| [(case, "a.fpp"), (case, "z.fpp")])
        .collect();
    let next = std::sync::atomic::AtomicUsize::new(0);
    let absent: usize = std::thread::scope(|scope| {
        let workers: Vec<_> = (0..4)
            .map(|_| {
                scope.spawn(|| {
                    let mut absent = 0;
                    loop {
                        let at = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                        match runs.get(at) {
                            Some((directory, edited)) => absent += case(directory, edited),
                            None => return absent,
                        }
                    }
                })
            })
            .collect();
        workers.into_iter().map(|w| w.join().unwrap()).sum()
    });
    println!(
        "{} runs: {absent} answers are absent for the error",
        runs.len()
    );
}
