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
    let diagnostics = client.diagnostics_when(&a, |d| !d.is_empty());
    // As `fpp-check`, the first syntax error of the file and nothing after
    // it: the carriage return itself, which ends line 0 (the range ends
    // at the start of line 1)
    assert_eq!(
        diagnostics,
        [(
            0,
            14,
            1,
            0,
            "invalid token: unicode value 13, hex 0xd".to_string()
        )]
    );
    client.stop();
}

/// The reference stops reading a file at its first lexer error, and
/// `fpp-check` prints that one. So does the server: what it reads after
/// it is for the answers, not for the diagnostics.
#[test]
fn the_first_lexer_error_is_the_one_reported() {
    let text = "<\n<\n";
    let workspace = Workspace::new("two_lt", &[("a.fpp", text)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, text);
    let diagnostics = client.diagnostics_when(&a, |d| !d.is_empty());
    assert_eq!(
        diagnostics,
        [(0, 0, 0, 1, "invalid token: '<'".to_string())]
    );
    client.stop();
}

/// A document with an error of the analysis on every line gets one
/// diagnostic, the first, which is the one of `fpp-check`
/// (`docs/lsp-navigation.md`, "One error of the analysis is published").
/// The count that bounds the diagnostics of a document
/// (`DIAGNOSTICS_LIMIT`, 10,000) is not reached by the analysis: one below
/// it, at it, one above and three times it give the same diagnostic.
#[test]
fn of_an_error_on_every_line_the_first_is_published() {
    let limit = 10_000;
    for errors in [limit - 1, limit, limit + 1, 3 * limit] {
        // Each line but the first defines `a` again
        let text = "constant a = 0\n".repeat(errors + 1);
        let workspace = Workspace::new(&format!("many_lt_{errors}"), &[("a.fpp", &text)]);
        let a = workspace.uri("a.fpp");
        let mut client = Client::start(&workspace);
        client.open(&a, &text);
        let diagnostics = client.diagnostics_when(&a, |d| !d.is_empty());
        client.sync();
        assert_eq!(diagnostics, client.diagnostics(&a), "{errors} errors");
        assert_eq!(
            diagnostics,
            [(1, 0, 1, 14, "redefinition of symbol a".to_string())],
            "{errors} errors"
        );
        client.stop();
    }
}

/// The refusal of a file that is nested too deep is shown with the first
/// syntax error of the file, which is the only one reported
#[test]
fn the_refusal_is_shown_with_the_first_syntax_error() {
    let text = "<\n".repeat(10_005) + "constant a = " + &"[".repeat(100_001) + "\n";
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
    assert_eq!(diagnostics.len(), 2, "{diagnostics:?}");
    assert_eq!(
        diagnostics[0],
        (0, 0, 0, 1, "invalid token: '<'".to_string())
    );
    client.stop();
}
