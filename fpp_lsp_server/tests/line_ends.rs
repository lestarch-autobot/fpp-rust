//! The server counts lines as LSP 3.17 does: a carriage return alone ends a
//! line (finding 8 of the third external review of unit F). `fpp-check`,
//! like the reference, counts only line feeds: it rejects the carriage return
//! as a token of line 1, and has everything up to the line feed on line 1.

mod support;

use support::{Client, Workspace};

#[test]
fn a_lone_carriage_return_ends_a_line() {
    let text = "constant a = 1\rconstant b = zz\r\nconstant c = yy\n";
    let workspace = Workspace::new("lone_cr", &[("a.fpp", text)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, text);
    let diagnostics = client.diagnostics_when(&a, |d| d.len() == 3);
    assert_eq!(
        diagnostics,
        [
            // The carriage return itself: it ends line 0
            (
                0,
                14,
                1,
                0,
                "invalid token: unicode value 13, hex 0xd".to_string()
            ),
            // What follows it is on line 1 for the client
            (1, 0, 1, 8, "unexpected token".to_string()),
            (2, 13, 2, 15, "symbol yy is not defined".to_string()),
        ]
    );
    client.stop();
}

/// The reference stops reading a file at a lone `<` that no token precedes,
/// and `fpp-check` prints what it prints. The server goes on: it reports
/// every lexer error of the file.
#[test]
fn lexer_errors_after_the_one_that_stops_the_reference() {
    let text = "<\n<\n";
    let workspace = Workspace::new("two_lt", &[("a.fpp", text)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, text);
    let diagnostics = client.diagnostics_when(&a, |d| d.len() == 2);
    assert_eq!(
        diagnostics,
        [
            (0, 0, 0, 1, "invalid token: '<'".to_string()),
            (1, 0, 1, 1, "invalid token: '<'".to_string()),
        ]
    );
    client.stop();
}

/// A document can have a diagnostic per character. The server keeps the
/// first 10,000 of a document, in the order of the analysis, and one more
/// that says so: the same ones for the same text.
#[test]
fn the_diagnostics_of_a_document_are_kept_up_to_a_count() {
    let limit = 10_000;
    for errors in [limit - 1, limit, limit + 1, 3 * limit] {
        let text = "<\n".repeat(errors);
        let workspace = Workspace::new(&format!("many_lt_{errors}"), &[("a.fpp", &text)]);
        let a = workspace.uri("a.fpp");
        let mut client = Client::start(&workspace);
        client.open(&a, &text);
        let expected = errors.min(limit + 1);
        let diagnostics = client.diagnostics_when(&a, |d| d.len() >= expected);
        assert_eq!(diagnostics.len(), expected, "{errors} errors");
        for (line, diagnostic) in diagnostics.iter().take(limit).enumerate() {
            assert_eq!(
                *diagnostic,
                (
                    line as u64,
                    0,
                    line as u64,
                    1,
                    "invalid token: '<'".to_string()
                )
            );
        }
        if errors > limit {
            assert_eq!(
                diagnostics[limit],
                (
                    limit as u64,
                    0,
                    limit as u64,
                    1,
                    "the diagnostics of this document after the first 10000 are not shown"
                        .to_string()
                )
            );
        }
        client.stop();
    }
}

/// The refusal of a file that is nested too deep is shown although the
/// file has more diagnostics than are kept
#[test]
fn the_refusal_is_shown_beyond_the_count() {
    let limit = 10_000;
    let text = "<\n".repeat(limit + 5) + "constant a = " + &"[".repeat(100_001) + "\n";
    let workspace = Workspace::new("many_lt_deep", &[("a.fpp", &text)]);
    let a = workspace.uri("a.fpp");
    // The limit of memory of a user: a debug build takes more than the
    // limit of the tests for this depth
    let server = Client::spawn_with(&[], &[("FPP_LSP_MEMORY_LIMIT_MB", "4096")]);
    let mut client = Client::initialize(server, &workspace, serde_json::json!({}));
    client.open(&a, &text);
    let refused =
        |d: &[(u64, u64, u64, u64, String)]| d.iter().any(|d| d.4.ends_with(": not processed"));
    let diagnostics = client.diagnostics_when(&a, |d| refused(d));
    assert_eq!(diagnostics.len(), limit + 2);
    assert!(diagnostics[limit].4.contains("are not shown"));
    client.stop();
}
