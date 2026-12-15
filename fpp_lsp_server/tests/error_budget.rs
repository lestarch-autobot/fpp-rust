//! What the editor shows beyond the first error of `fpp-check`
//! (`fpp_lsp_server/src/diagnostics.rs`, `WORK_AFTER_FIRST_ERROR`): the
//! errors the analysis reports until it has done a fixed amount of work
//! after the first one. The amount is counted in members of the topologies
//! and interfaces resolved, not in seconds, so the diagnostics of a model
//! do not depend on the speed of the machine.

mod support;

use support::{Client, Diagnostic, Workspace};

/// A model with two errors, in the order in which the analysis finds
/// them: one in the topology `Before`, which is where `fpp-check` stops,
/// and one in the connections of the topology `After`, which the pass
/// that resolves the topologies finds. Before `After` the analysis
/// resolves a diamond of `levels` levels of
/// imports, which is about three times the square of `levels` in units of
/// work.
fn model(levels: usize) -> String {
    let mut text = String::from(
        "type FwSizeStoreType = U16\nconstant FW_FIXED_LENGTH_STRING_SIZE = 16\nport P(a: U32)\n\
         passive component C { sync input port i: P\n output port o: P }\n",
    );
    for level in 0..=levels {
        text += &format!("instance i{level}: C base id {}\n", level * 16);
    }
    text += "topology Before { instance i0\n instance i0 }\n";
    text += "topology T0 { instance i0 }\n";
    for level in 1..=levels {
        let (a, b) = if level == 1 {
            ("T0".to_string(), "T0".to_string())
        } else {
            (format!("A{}", level - 1), format!("B{}", level - 1))
        };
        text += &format!("topology A{level} {{ import {a}\n import {b}\n instance i{level} }}\n");
        text += &format!("topology B{level} {{ import {a}\n import {b} }}\n");
    }
    text += &format!(
        "topology After {{ import A{levels}\n connections X {{ i0.o[0] -> i0.i\n i0.o[0] -> i0.i }} }}\n"
    );
    text.replace("import T0\n import T0", "import T0")
}

/// The diagnostics of `text`, from a server that waits `slow` milliseconds
/// wherever its analysis asks whether to stop
fn diagnostics(name: &str, text: &str, slow: u32) -> Vec<Diagnostic> {
    let workspace = Workspace::new(name, &[("a.fpp", text)]);
    let slow = slow.to_string();
    let client = Client::spawn_with(
        &["--fault-injection"],
        &[
            ("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", &slow),
            // The slowed analysis is not what is tested for its time
            ("FPP_LSP_TIME_LIMIT_MS", "600000"),
            ("FPP_LSP_EDIT_LIMIT_MS", "600000"),
        ],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let uri = workspace.uri("a.fpp");
    client.open(&uri, text);
    let diagnostics = client.diagnostics_when(&uri, |found| !found.is_empty());
    client.stop();
    diagnostics
}

fn messages(diagnostics: &[Diagnostic]) -> Vec<&str> {
    let messages = diagnostics.iter().map(|d| d.4.as_str());
    messages
        .map(|m| m.split(" (").next().unwrap_or(m))
        .collect()
}

/// A model whose analysis is within the budget: every error is shown
#[test]
fn within_the_budget_every_error_is_shown() {
    let text = model(20);
    let found = diagnostics("error_budget_small", &text, 0);
    assert_eq!(
        messages(&found),
        ["duplicate instance i0", "too many ports connected here"],
        "{found:?}"
    );
    assert_eq!(found, diagnostics("error_budget_small_slow", &text, 2));
}

/// The greatest number of levels of [`model`] whose analysis after the
/// first error is within the budget (`WORK_AFTER_FIRST_ERROR`). It is a
/// property of the model and of the budget, not of the machine: change it
/// with the budget or with what counts as work, and with nothing else.
const LEVELS_WITHIN_BUDGET: usize = 576;

/// The least time that the slowed server of
/// [`the_budget_is_counted_work`] must take: more than any time after
/// which a server that read a clock would plausibly stop (the rule before
/// this one stopped after 5 s)
const SLOWED_AT_LEAST: std::time::Duration = std::time::Duration::from_secs(12);

/// The stop is at a count of work and nowhere else. One level of imports
/// decides whether the second error is shown, and it decides the same in a
/// server that is slowed to many seconds between its first error and the
/// stop. A server that stops after a time fails one of the four: slowed, it
/// stops before the second error of the smaller model (a limit under
/// [`SLOWED_AT_LEAST`]), or as it is, it goes on to the second error of the
/// larger one (a limit over the time of the analysis).
#[test]
fn the_budget_is_counted_work() {
    let both = ["duplicate instance i0", "too many ports connected here"];
    let first = ["duplicate instance i0"];
    for (levels, expected) in [
        (LEVELS_WITHIN_BUDGET, &both[..]),
        (LEVELS_WITHIN_BUDGET + 1, &first[..]),
    ] {
        let text = model(levels);
        let found = diagnostics("error_budget_count", &text, 0);
        assert_eq!(messages(&found), expected, "{levels} levels: {found:?}");
        let start = std::time::Instant::now();
        let slowed = diagnostics("error_budget_count_slow", &text, 3);
        let took = start.elapsed();
        println!("{levels} levels, slowed: {:.1} s", took.as_secs_f64());
        assert_eq!(found, slowed, "{levels} levels");
        assert!(
            took >= SLOWED_AT_LEAST,
            "{levels} levels: the slowed server took {took:?}, which tests no limit of time"
        );
    }
}

/// The limit of time on a request fails the request and nothing else: a
/// server whose analysis takes many times the limit, with a request waiting
/// for it, answers the request with an error, is not stopped, shows no
/// message, and publishes the diagnostics that a server with no limit to
/// speak of publishes for the text.
#[test]
fn a_late_request_fails_and_the_diagnostics_are_those_of_the_text() {
    let text = model(LEVELS_WITHIN_BUDGET);
    let expected = diagnostics("error_budget_unloaded", &text, 0);
    assert_eq!(expected.len(), 2, "{expected:?}");

    let workspace = Workspace::new("error_budget_late", &[("a.fpp", &text)]);
    let client = Client::spawn_with(
        &["--fault-injection"],
        &[
            ("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", "2"),
            ("FPP_LSP_TIME_LIMIT_MS", "1000"),
            ("FPP_LSP_EDIT_LIMIT_MS", "600000"),
        ],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let workers = client.workers();
    let uri = workspace.uri("a.fpp");
    let start = std::time::Instant::now();
    client.open(&uri, &text);
    let hover = client.request(
        "textDocument/hover",
        serde_json::json!({"textDocument": {"uri": uri}, "position": {"line": 2, "character": 6}}),
    );
    let failed = start.elapsed();
    assert!(hover.get("error").is_some(), "{hover}");
    let found = client.diagnostics_when(&uri, |found| !found.is_empty());
    let took = start.elapsed();
    println!("the request failed after {failed:?}, the diagnostics came after {took:?}");
    assert_eq!(found, expected);
    assert!(
        took >= std::time::Duration::from_secs(5) && failed < took / 2,
        "the request failed after {failed:?} and the analysis took {took:?}: no limit was tested"
    );
    assert_eq!(client.workers(), workers, "the server was stopped");
    assert_eq!(client.messages_shown(), Vec::<String>::new());
    // The analysis is on. The workspace is analysed once more after the
    // file is opened, and a request that waits for that fails as the first
    // one did; once the server is idle a request is answered.
    let answered = (0..120).any(|_| {
        let hover = client.request(
            "textDocument/hover",
            serde_json::json!({"textDocument": {"uri": uri}, "position": {"line": 2, "character": 6}}),
        );
        hover.get("error").is_none()
    });
    assert!(answered, "no request was answered after the analysis");
    assert_eq!(client.diagnostics(&uri), expected);
    assert_eq!(client.workers(), workers, "the server was stopped");
    assert_eq!(client.messages_shown(), Vec::<String>::new());
    client.stop();
}

/// An edit ends the analysis of the text before it, whether or not a
/// request waits: the request that failed over its time before the edit is
/// no longer open, and the worker that is still in the analysis of the old
/// text is stopped after the edit limit. Without that, every request after
/// the edit fails until the analysis of a text that is no longer there ends.
#[test]
fn an_edit_ends_the_analysis_of_the_text_before_it() {
    let text = model(LEVELS_WITHIN_BUDGET);
    // The text is in the editor only: a new worker does not read it
    let workspace = Workspace::new("error_budget_edit", &[("a.fpp", "")]);
    let client = Client::spawn_with(
        &["--fault-injection"],
        &[
            ("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", "20"),
            ("FPP_LSP_TIME_LIMIT_MS", "1000"),
            ("FPP_LSP_EDIT_LIMIT_MS", "300"),
        ],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let workers = client.workers();
    let uri = workspace.uri("a.fpp");
    let hover =
        serde_json::json!({"textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}});
    client.open(&uri, &text);
    // No request is open at the edit
    let late = client.request("textDocument/hover", hover.clone());
    assert!(late.get("error").is_some(), "{late}");
    assert_eq!(client.workers(), workers, "the server was stopped");
    client.change(&uri, 2, "constant probe = 1\n");
    // The slowed analysis of the old text takes a minute. A request that
    // is open while the next worker starts may fail as the first one did
    // (a slow machine); the fifth is sent 5 s after the edit at the latest.
    let answer = (0..5)
        .map(|_| client.request("textDocument/hover", hover.clone()))
        .find(|answer| answer.get("error").is_none())
        .expect("no request was answered after the edit");
    assert!(answer.to_string().contains("probe"), "{answer}");
    assert_ne!(
        client.workers(),
        workers,
        "the analysis of the old text went on"
    );
    assert_eq!(client.diagnostics(&uri), Vec::new());
    client.stop();
}
