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
