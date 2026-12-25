//! Every edit that the server writes is applied, and the text with the
//! edit is a valid model (fifteenth review, finding 2).
//!
//! The requests that answer with an edit are the code action ("Omit N
//! telemetry channels", the only one) and `textDocument/formatting`; the
//! server has no rename, no range or on-type formatting, and a completion
//! item carries the name to insert only. `docs/lsp-navigation.md`, "The
//! edits of the server", has the list.
//!
//! Each case of `tests/models/edits` is a workspace `before` that
//! `fpp-check` refuses for an uncovered channel, and a `request` (file,
//! line, character, from zero). The code action asked there is applied,
//! and the files are those of `after`, byte for byte; then every file of
//! `after` is formatted and the edit applied, and the files are those of
//! `formatted`. The server reports nothing on `after` nor on `formatted`.
//! That the reference accepts them is not taken from the server:
//! `scripts/server-fixtures.py` runs the Scala `fpp-check` on the three
//! directories of each case (`before` refused, the other two accepted).
//! `FPP_EDITS_UPDATE=1` writes `after` and `formatted`.
#![cfg(test)]

use crate::global_state::GlobalState;
use crate::navigation_sweep_tests::{FPRIME_MODEL, copy, scratch, workspace};
use lsp_types::{CodeActionOrCommand, CodeActionParams, Position, Range, TextEdit, Uri};
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::str::FromStr;

fn cases() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/edits")
}

fn uri(path: &Path) -> Uri {
    Uri::from_str(&crate::uri::from_file_path(path).unwrap()).unwrap()
}

/// `text` with `edits`, which do not overlap, as a client applies them:
/// positions are lines and UTF-16 units of `text`
pub(crate) fn applied(text: &str, edits: &[TextEdit]) -> String {
    let offset = |position: &Position| {
        let mut line_start = 0;
        for _ in 0..position.line {
            line_start += text[line_start..]
                .find('\n')
                .map_or(text.len() - line_start, |at| at + 1);
        }
        let mut units = 0;
        for (at, c) in text[line_start..].char_indices() {
            if units >= position.character as usize || c == '\n' {
                return line_start + at;
            }
            units += c.len_utf16();
        }
        text.len()
    };
    let mut ranges: Vec<(usize, usize, &str)> = (edits.iter())
        .map(|edit| {
            (
                offset(&edit.range.start),
                offset(&edit.range.end),
                edit.new_text.as_str(),
            )
        })
        .collect();
    ranges.sort();
    let mut out = String::new();
    let mut at = 0;
    for (start, end, new) in ranges {
        assert!(at <= start && start <= end, "the edits overlap: {edits:?}");
        out.push_str(&text[at..start]);
        out.push_str(new);
        at = end;
    }
    out.push_str(&text[at..]);
    out
}

/// The code actions at the position of `request`
pub(crate) fn code_actions(
    state: &GlobalState,
    file: &Path,
    line: u32,
    character: u32,
) -> Vec<CodeActionOrCommand> {
    let position = Position { line, character };
    let params = CodeActionParams {
        text_document: lsp_types::TextDocumentIdentifier { uri: uri(file) },
        range: Range {
            start: position,
            end: position,
        },
        context: Default::default(),
        work_done_progress_params: Default::default(),
        partial_result_params: Default::default(),
    };
    fpp_core::run_ref(&state.context, || {
        crate::handlers::handle_code_action(state, params)
    })
    .expect("the code action request fails")
    .unwrap_or_default()
}

/// The edits of the one code action, by file
pub(crate) fn edits_of(actions: &[CodeActionOrCommand]) -> BTreeMap<String, Vec<TextEdit>> {
    let [CodeActionOrCommand::CodeAction(action)] = actions else {
        panic!("not one code action: {actions:?}");
    };
    let changes = action.edit.clone().and_then(|edit| edit.changes);
    (changes.expect("the action has no edit").into_iter())
        .map(|(uri, edits)| (uri.as_str().to_string(), edits))
        .collect()
}

fn formatting(state: &GlobalState, file: &Path) -> Vec<TextEdit> {
    let params = lsp_types::DocumentFormattingParams {
        text_document: lsp_types::TextDocumentIdentifier { uri: uri(file) },
        options: lsp_types::FormattingOptions {
            tab_size: 2,
            insert_spaces: true,
            ..Default::default()
        },
        work_done_progress_params: Default::default(),
    };
    fpp_core::run_ref(&state.context, || {
        crate::handlers::handle_formatting(state, params)
    })
    .expect("the formatting request fails")
    .expect("the file is not formatted")
}

fn published(state: &GlobalState) -> Vec<(String, u32, String)> {
    (state.diagnostics.all().iter())
        .flat_map(|(uri, diagnostics)| {
            (diagnostics.iter())
                .map(move |d| (uri.to_string(), d.range.start.line, d.message.clone()))
        })
        .collect()
}

fn models(directory: &Path) -> Vec<PathBuf> {
    let mut files: Vec<PathBuf> = (std::fs::read_dir(directory).unwrap().flatten())
        .map(|entry| entry.path())
        .filter(|path| path.extension().is_some_and(|e| e == "fpp" || e == "fppi"))
        .collect();
    files.sort();
    files
}

/// The files of `directory` are those of `expected` (or are written
/// there, to update)
fn same_files(case: &str, directory: &Path, expected: &Path, failures: &mut Vec<String>) {
    if std::env::var_os("FPP_EDITS_UPDATE").is_some() {
        let _ = std::fs::create_dir_all(expected);
        for file in models(directory) {
            std::fs::copy(&file, expected.join(file.file_name().unwrap())).unwrap();
        }
    }
    let names = |d: &Path| -> Vec<_> {
        models(d)
            .iter()
            .map(|f| f.file_name().unwrap().to_owned())
            .collect()
    };
    if names(directory) != names(expected) {
        failures.push(format!(
            "{case}: the files of {} differ",
            expected.display()
        ));
        return;
    }
    for file in models(directory) {
        let name = file.file_name().unwrap();
        let (is, want) = (
            std::fs::read(&file).unwrap(),
            std::fs::read(expected.join(name)).unwrap(),
        );
        if is != want {
            failures.push(format!(
                "{case}: {} is\n{:?}\nand not\n{:?}",
                expected.join(name).display(),
                String::from_utf8_lossy(&is),
                String::from_utf8_lossy(&want)
            ));
        }
    }
}

#[test]
fn every_edit_applied_is_a_valid_model() {
    let mut failures = vec![];
    let mut names: Vec<String> = (std::fs::read_dir(cases()).unwrap().flatten())
        .filter(|entry| entry.path().is_dir())
        .map(|entry| entry.file_name().to_string_lossy().into_owned())
        .collect();
    names.sort();
    assert!(names.len() >= 6, "the cases are not there: {names:?}");
    for case in &names {
        let model = cases().join(case);
        let request = std::fs::read_to_string(model.join("request")).unwrap();
        let [file, line, character] = request.split_whitespace().collect::<Vec<_>>()[..] else {
            panic!("{case}: the request is not a file, a line and a character");
        };
        // The code action
        let after = scratch(&format!("edits/{case}/after"));
        copy(&model.join("before"), &after, &|_| false);
        let state = workspace(&after);
        let actions = code_actions(
            &state,
            &after.join(file),
            line.parse().unwrap(),
            character.parse().unwrap(),
        );
        drop(state);
        for (uri, edits) in edits_of(&actions) {
            let path = crate::uri::to_file_path(&uri).unwrap();
            let text = std::fs::read_to_string(&path).unwrap();
            std::fs::write(&path, applied(&text, &edits)).unwrap();
        }
        same_files(case, &after, &model.join("after"), &mut failures);
        let state = workspace(&after);
        for diagnostic in published(&state) {
            failures.push(format!("{case}: after the code action: {diagnostic:?}"));
        }
        // The formatting of each file
        let formatted = scratch(&format!("edits/{case}/formatted"));
        copy(&after, &formatted, &|path| path.ends_with(".fpp-lsp"));
        for file in models(&after) {
            let text = std::fs::read_to_string(&file).unwrap();
            let text = applied(&text, &formatting(&state, &file));
            std::fs::write(formatted.join(file.file_name().unwrap()), text).unwrap();
        }
        drop(state);
        same_files(case, &formatted, &model.join("formatted"), &mut failures);
        let state = workspace(&formatted);
        for diagnostic in published(&state) {
            failures.push(format!("{case}: after the formatting: {diagnostic:?}"));
        }
        assert_eq!(state.analysis.errors_outside_the_rule(), 0);
    }
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}

/// The line ends of a file are those it had: no edit of a file with
/// `\r\n` writes a `\n` alone (fifteenth review, finding 5)
#[test]
fn an_edit_keeps_the_line_ends() {
    let mut seen = 0;
    for case in ["crlf", "crlf-new-block", "crlf-empty-block"] {
        for directory in ["after", "formatted"] {
            let text =
                std::fs::read_to_string(cases().join(case).join(directory).join("topology.fpp"))
                    .unwrap();
            let alone = text
                .match_indices('\n')
                .filter(|(at, _)| !text[..*at].ends_with('\r'));
            assert_eq!(alone.count(), 0, "{case}/{directory}: {text:?}");
            seen += text.matches("\r\n").count();
        }
    }
    assert!(seen > 50, "{seen} line ends");
}

/// The Ref deployment of F Prime, whose module and topology have one name
/// (`Ref.Ref`): with an entry of its `omit` list removed, the code action
/// at the diagnostic of the channel is applied, and the file has the lines
/// that it had in F Prime (the entry as F Prime writes it, which the
/// reference accepts; at the end of the list, so the lines are compared
/// in order of text), and the server reports nothing. The entries: of an
/// instance of the module of the topology, of another module, and the
/// last one.
#[test]
#[ignore = "needs a checkout of nasa/fprime: FPP_NAVIGATION_FPRIME"]
fn the_omit_action_on_the_ref_deployment_of_f_prime() {
    const PACKETS: &str = "TestDeploymentsProject/Ref/Top/RefPackets.fppi";
    let fprime = PathBuf::from(
        std::env::var_os("FPP_NAVIGATION_FPRIME").expect("FPP_NAVIGATION_FPRIME is not set"),
    );
    let directory = scratch("edits/fprime");
    for model in FPRIME_MODEL {
        copy(&fprime.join(model), &directory.join(model), &|path| {
            path.file_name().is_some_and(|name| name == "test")
        });
    }
    let packets = directory.join(PACKETS);
    let valid = std::fs::read_to_string(&packets).unwrap();
    let sorted = |text: &str| -> Vec<String> {
        let mut lines: Vec<String> = text.lines().map(str::to_string).collect();
        lines.sort();
        lines
    };
    for entry in [
        "  cmdSeq.CS_CurrentSequence\n",
        "  CdhCore.cmdDisp.CommandErrors\n",
        "  wasmSeq.SeqName\n",
    ] {
        assert_eq!(valid.matches(entry).count(), 1, "{entry:?} in {PACKETS}");
        std::fs::write(&packets, valid.replacen(entry, "", 1)).unwrap();
        let state = workspace(&directory);
        let reported = published(&state);
        let [(file, line, message)] = &reported[..] else {
            panic!("without {entry:?}: not one diagnostic: {reported:?}");
        };
        assert!(message.contains("RefPackets"), "{message}");
        let file = crate::uri::to_file_path(file).unwrap();
        let character = (state.diagnostics.all().values().flatten().next())
            .unwrap()
            .range
            .start
            .character;
        let actions = code_actions(&state, &file, *line, character);
        drop(state);
        for (uri, edits) in edits_of(&actions) {
            let path = crate::uri::to_file_path(&uri).unwrap();
            let text = std::fs::read_to_string(&path).unwrap();
            std::fs::write(&path, applied(&text, &edits)).unwrap();
        }
        let after = std::fs::read_to_string(&packets).unwrap();
        assert_eq!(sorted(&after), sorted(&valid), "without {entry:?}");
        let state = workspace(&directory);
        assert_eq!(published(&state), vec![], "without {entry:?}");
        assert_eq!(state.analysis.errors_outside_the_rule(), 0);
    }
}
