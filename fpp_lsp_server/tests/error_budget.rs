//! How far the analysis of the editor goes beyond the first error of
//! `fpp-check` (`fpp_lsp_server/src/diagnostics.rs`,
//! `WORK_AFTER_FIRST_ERROR`): until it has done a fixed amount of work
//! after that error. The error is the one diagnostic of the analysis
//! (`docs/lsp-navigation.md`, "One error of the analysis is published");
//! what the analysis reaches after it is what the editor answers. The amount is counted in members of the topologies
//! and interfaces resolved, not in seconds, so the diagnostics of a model
//! do not depend on the speed of the machine.

mod support;

use support::{Client, Diagnostic, Workspace, limits};

/// A model with one error, in the topology `Before`, which is where
/// `fpp-check` stops, and a valid topology `After`, which the pass that
/// resolves the topologies reaches after it. Before `After` the analysis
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
    text +=
        &format!("topology After {{ import A{levels}\n connections X {{ i0.o[0] -> i0.i }} }}\n");
    text.replace("import T0\n import T0", "import T0")
}

/// The diagnostics of `text`, from a server that waits `slow` milliseconds
/// wherever its analysis asks whether to stop
fn diagnostics(name: &str, text: &str, slow: u32) -> Vec<Diagnostic> {
    analysis(name, text, slow).0
}

/// The diagnostics of `text` and whether the analysis reached the topology
/// `After` (the server draws it), from a server that waits `slow`
/// milliseconds wherever its analysis asks whether to stop
fn analysis(name: &str, text: &str, slow: u32) -> (Vec<Diagnostic>, bool) {
    let workspace = Workspace::new(name, &[("a.fpp", text)]);
    let slow = slow.to_string();
    let client = Client::spawn_with(
        &["--fault-injection"],
        &[
            ("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", &slow),
            // The slowed analysis is not what is tested for its time
            ("FPP_LSP_TIME_LIMIT_MS", &limits::none_of_the_product()),
            ("FPP_LSP_EDIT_LIMIT_MS", &limits::none_of_the_product()),
        ],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let uri = workspace.uri("a.fpp");
    client.open(&uri, text);
    let diagnostics = client.diagnostics_when(&uri, |found| !found.is_empty());
    let after = client.answer(
        "fpp/diagram",
        serde_json::json!({"kind": "topology", "name": "After"}),
    );
    client.stop();
    (diagnostics, after.get("result").is_some())
}

fn messages(diagnostics: &[Diagnostic]) -> Vec<&str> {
    let messages = diagnostics.iter().map(|d| d.4.as_str());
    messages
        .map(|m| m.split(" (").next().unwrap_or(m))
        .collect()
}

/// A model whose analysis is within the budget: the error of `fpp-check`
/// is shown and the analysis goes on to its end
#[test]
fn within_the_budget_the_analysis_goes_on_to_its_end() {
    let text = model(20);
    let (found, after) = analysis("error_budget_small", &text, 0);
    assert_eq!(messages(&found), ["duplicate instance i0"], "{found:?}");
    assert!(after, "the topology after the error is not analyzed");
    assert_eq!(
        (found, after),
        analysis("error_budget_small_slow", &text, 2)
    );
}

/// A component is kept without the member that failed, for its other
/// members to be looked up: what the analysis reports of it from there on
/// may be a consequence of that member and is not shown (here the type of
/// the record and of a channel, the missing record of the container, the
/// channel of the packet): the one error is that of `fpp-check`, the type
/// that is not defined (finding 3 of the fourteenth external review).
#[test]
fn what_follows_from_a_member_left_out_of_a_component_is_not_shown() {
    let text = "module Fw { port Time\n port DpRequest\n port DpResponse\n port DpSend\n \
                port Tlm\n port DpGet }\n\
                struct S { a: NoSuchType, b: U32 }\n\
                passive component C {\n time get port timeCaller\n telemetry port tlmOut\n \
                product get port productGetOut\n product send port productSendOut\n \
                product record R: S id 0\n \
                product container K id 0 default priority 10\n \
                telemetry Info: S id 5\n telemetry Other: U32 id 6\n}\n\
                instance c: C base id 0x100\n\
                topology T { instance c\n telemetry packets P {\n \
                packet A id 0 group 0 { c.Info\n c.Other }\n } }\n";
    let found = diagnostics("error_budget_component", text, 0);
    assert_eq!(
        messages(&found),
        ["symbol NoSuchType is not defined"],
        "{found:?}"
    );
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
/// decides whether the topology after the error is reached, and it decides
/// the same in a server that is slowed to many seconds between its first
/// error and the stop. A server that stops after a time fails one of the
/// four: slowed, it stops before that topology of the smaller model (a
/// limit under [`SLOWED_AT_LEAST`]), or as it is, it goes on to that of the
/// larger one (a limit over the time of the analysis).
#[test]
fn the_budget_is_counted_work() {
    for (levels, reached) in [
        (LEVELS_WITHIN_BUDGET, true),
        (LEVELS_WITHIN_BUDGET + 1, false),
    ] {
        let text = model(levels);
        let found = analysis("error_budget_count", &text, 0);
        assert_eq!(messages(&found.0), ["duplicate instance i0"], "{levels}");
        assert_eq!(found.1, reached, "{levels} levels: {found:?}");
        let start = std::time::Instant::now();
        // 10 ms at each of the about 1,500 questions whether to stop: the
        // waits alone take the time, in a build of any speed
        let slowed = analysis("error_budget_count_slow", &text, 10);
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
    assert_eq!(expected.len(), 1, "{expected:?}");

    let workspace = Workspace::new("error_budget_late", &[("a.fpp", &text)]);
    let client = Client::spawn_with(
        &["--fault-injection"],
        &[
            // The waits alone take over 5 s, in a build of any speed
            // Each time of the product by the one factor: the limit stays
            // a fifth of the waits
            ("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", &limits::milliseconds(5)),
            ("FPP_LSP_TIME_LIMIT_MS", &limits::milliseconds(1000)),
            ("FPP_LSP_EDIT_LIMIT_MS", &limits::none_of_the_product()),
        ],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let workers = client.workers();
    let uri = workspace.uri("a.fpp");
    let start = std::time::Instant::now();
    client.open(&uri, &text);
    let hover = client.answer(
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
            ("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", &limits::milliseconds(20)),
            ("FPP_LSP_TIME_LIMIT_MS", &limits::milliseconds(1000)),
            ("FPP_LSP_EDIT_LIMIT_MS", &limits::milliseconds(300)),
        ],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let workers = client.workers();
    let uri = workspace.uri("a.fpp");
    let hover =
        serde_json::json!({"textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}});
    client.open(&uri, &text);
    // No request is open at the edit
    let late = client.answer("textDocument/hover", hover.clone());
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

/// A server that a test starts without naming a limit does not meet the
/// clock of the product (review of area 6, A1): an analysis that is slowed
/// past the edit limit of a user (5 s) goes on after an edit, and the
/// worker that began it answers. With the limits of a user the worker is
/// stopped there, as it is for every test on a machine that is busy enough.
/// The slowness is a planted one, a wait at every step of the analysis: the
/// time from the edit to the answer is at least the steps of one analysis
/// times the wait, on any machine, and the wait is chosen so that this is
/// twice the limit. (With a wait of half that, the analysis of the text
/// after the edit alone took 5.8 s to 6 s, and the test asked for 6 s since
/// the text was opened: it failed whenever the server read the edit before
/// it began the analysis of the text before it, 6 of 60 runs.)
#[test]
fn a_test_that_names_no_limit_does_not_meet_the_clock_of_the_product() {
    let text = model(LEVELS_WITHIN_BUDGET);
    let workspace = Workspace::new("error_budget_no_limit", &[("a.fpp", "")]);
    let client = Client::spawn_with(
        &["--fault-injection"],
        &[("FPP_LSP_FAULT_SLOW_ANALYSIS_MS", "6")],
    );
    let mut client = Client::initialize(client, &workspace, serde_json::json!({}));
    let workers = client.workers();
    let uri = workspace.uri("a.fpp");
    let hover =
        serde_json::json!({"textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}});
    client.open(&uri, &text);
    // A request, so that the analysis of the text is under way at the edit
    // when the server has begun it
    client.request_async("textDocument/hover", hover.clone());
    let edit = std::time::Instant::now();
    client.change(&uri, 2, "constant probe = 1\n");
    let answer = client.request("textDocument/hover", hover);
    assert!(answer.to_string().contains("probe"), "{answer}");
    // The test is about a server that was busy past the edit limit of a
    // user after the edit: the waits of one analysis are twice that
    assert!(
        edit.elapsed() > std::time::Duration::from_secs(5),
        "the analysis was not slowed past the edit limit: {:?}",
        edit.elapsed()
    );
    assert_eq!(client.workers(), workers, "the worker was stopped");
    assert_eq!(client.messages_shown(), Vec::<String>::new());
    client.stop();
}

/// Six instances at a matched port of `c0`, four of them without the
/// matching connection, and a parameter whose default value is an array of
/// `size` equal elements: the first of the four is the first in the order
/// of the hashes of the instances, which takes one step per element.
fn unmatched(size: u64) -> String {
    let mut text = format!(
        "module Fw {{\n port Cmd\n port CmdReg\n port CmdResponse\n port PrmGet\n port PrmSet\n}}\n\
         array A = [{size}] U8\nport P\npassive component C {{\n param p: A\n\
         command recv port cmdIn\n command reg port cmdRegOut\n command resp port cmdResponseOut\n\
         param get port prmGet\n param set port prmSet\n output port o: [8] P\n\
         sync input port i: [8] P\n match o with i\n}}\n"
    );
    for instance in 0..7 {
        text += &format!(
            "instance c{instance}: C base id {}\n",
            4096 * (instance + 1)
        );
    }
    text += "topology T {\n";
    for instance in 0..7 {
        text += &format!(" instance c{instance}\n");
    }
    text += " connections X {\n";
    for instance in 1..7 {
        text += &format!("  c0.o -> c{instance}.i\n");
    }
    text + "  c2.o -> c0.i\n  c5.o -> c0.i\n }\n}\n"
}

/// `fpp-check` of this build, made if this test runs without it
fn fpp_check() -> std::path::PathBuf {
    let server = std::path::Path::new(env!("CARGO_BIN_EXE_fpp_lsp_server"));
    let tool = server.with_file_name(format!("fpp-check{}", std::env::consts::EXE_SUFFIX));
    if !tool.exists() {
        let mut build = std::process::Command::new(env!("CARGO"));
        build.args(["build", "-p", "fpp", "--bin", "fpp-check"]);
        if !cfg!(debug_assertions) {
            build.arg("--release");
        }
        let status = build.status().expect("cargo runs");
        assert!(status.success() && tool.exists(), "no {tool:?}");
    }
    tool
}

/// The error of `fpp-check` on `text`: (line, column, message), counted
/// from 0 as the editor counts
fn first_error_of_fpp_check(name: &str, text: &str) -> (u64, u64, String) {
    let workspace = Workspace::new(name, &[("a.fpp", text)]);
    let out = std::process::Command::new(fpp_check())
        .arg(workspace.path("a.fpp"))
        .output()
        .expect("fpp-check runs");
    assert_eq!(out.status.code(), Some(1));
    let errors = String::from_utf8(out.stderr).expect("UTF-8");
    let mut lines = errors.lines();
    // The name of the tool, then the place of the error
    assert_eq!(lines.next(), Some("fpp-check"));
    let place = lines.next().expect("a location");
    let (line, column) = place
        .rsplit_once(':')
        .and_then(|(_, place)| place.split_once('.'))
        .expect("line.column");
    let message = lines
        .find_map(|line| line.strip_prefix("error: "))
        .expect("an error");
    let number = |text: &str| text.parse::<u64>().expect("a number") - 1;
    (number(line), number(column), message.to_string())
}

/// The editor names the missing connection that `fpp-check` names, also
/// when naming it takes the hash of a large array
/// (`Analysis::bound_hash_work`, `docs/MODEL-SIZES.md`)
#[test]
fn the_first_of_several_missing_connections_is_the_one_of_fpp_check() {
    // The last size is the bound: WORK_AFTER_FIRST_ERROR units of 1,024 elements
    for size in [65_535, 65_536, 65_537, 1 << 20, 1_024_000_000] {
        let text = unmatched(size);
        let expected = first_error_of_fpp_check(&format!("hash_check_{size}"), &text);
        assert_eq!(expected.2, "no match for this connection");
        let found = diagnostics(&format!("hash_{size}"), &text, 0);
        let found: Vec<_> = found
            .iter()
            .map(|d| (d.0, d.1, messages(std::slice::from_ref(d))[0].to_string()))
            .collect();
        assert_eq!(found, [expected], "{size}");
    }
}

/// One element beyond the bound the editor names no connection: it says
/// that there are four and that it does not order them, at the port
/// matching, on every machine alike
#[test]
fn beyond_the_bound_on_hashing_no_connection_is_named() {
    let text = unmatched(1_024_000_001);
    let found = diagnostics("hash_beyond", &text, 0);
    assert_eq!(
        messages(&found),
        [
            "4 connections at this port matching have no match; fpp-check names the first of \
          them, which the editor does not compute: the model has arrays too large to hash here"
        ]
    );
    let matching = text.lines().position(|line| line == " match o with i");
    assert_eq!(Some(found[0].0 as usize), matching);
    assert_eq!(found, diagnostics("hash_beyond_slow", &text, 2));
}
