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

/// A model whose analysis takes more than the budget after its first error:
/// the errors up to the budget are shown and those after it are not, and a
/// server that is many times slower shows the same
#[test]
fn beyond_the_budget_a_slow_server_shows_what_a_fast_one_shows() {
    let text = model(700);
    let start = std::time::Instant::now();
    let found = diagnostics("error_budget_large", &text, 0);
    println!("as it is: {:.1} s", start.elapsed().as_secs_f64());
    assert_eq!(messages(&found), ["duplicate instance i0"], "{found:?}");
    let start = std::time::Instant::now();
    assert_eq!(found, diagnostics("error_budget_large_slow", &text, 2));
    println!("slowed: {:.1} s", start.elapsed().as_secs_f64());
}
