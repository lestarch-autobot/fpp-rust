//! The events of the client for a folder and for `.fpp-lsp`, and the two
//! links of one file (review of area 2, the tests of the path plants
//! m06, m08 and m16 of `tests/plants/paths`).

mod support;

use support::{Client, Diagnostic, Workspace};

const B: &str = "constant b = a\n";

fn undefined_a() -> Vec<Diagnostic> {
    vec![(0, 13, 0, 14, "symbol a is not defined".to_string())]
}

/// An event for a folder is an event for every file below it, whatever
/// its type: a client says `Changed` for a folder whose files were
/// replaced.
#[test]
fn a_changed_folder_is_read_again() {
    let workspace = Workspace::new(
        "watched_folder",
        &[("d/a.fpp", "constant a = 1\n"), ("b.fpp", B)],
    );
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, B);
    assert_eq!(client.diagnostics(&b), []);

    workspace.remove("d/a.fpp");
    workspace.write("d/c.fpp", "constant c = 1\n");
    client.watched(&[(&workspace.uri("d"), 2)]);
    let undefined = undefined_a();
    assert_eq!(client.diagnostics_when(&b, |d| d == undefined), undefined);

    // A folder that is new, with the file
    workspace.write("e/a.fpp", "constant a = 1\n");
    client.watched(&[(&workspace.uri("e"), 2)]);
    assert_eq!(client.diagnostics_when(&b, |d| d.is_empty()), []);
    client.stop();
}

/// A change of `.fpp-lsp` is a change of what the workspace is, whatever
/// the type of the event.
#[test]
fn a_changed_configuration_is_read_again() {
    let workspace = Workspace::new(
        "watched_configuration",
        &[
            ("a.fpp", "constant a = 1\n"),
            ("b.fpp", B),
            ("locs.fpp", "locate constant a at \"a.fpp\"\n"),
            ("none.fpp", ""),
            (".fpp-lsp", "locs: locs.fpp\n"),
        ],
    );
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, B);
    assert_eq!(client.diagnostics(&b), []);

    workspace.write(".fpp-lsp", "locs: none.fpp\n");
    client.watched(&[(&workspace.uri(".fpp-lsp"), 2)]);
    let undefined = undefined_a();
    assert_eq!(client.diagnostics_when(&b, |d| d == undefined), undefined);
    client.stop();
}

/// Two links of one file are two files, as they are to `fpp-check`: the
/// second defines again what the first defines.
#[cfg(unix)]
#[test]
fn two_links_of_a_file_are_two_files() {
    let workspace = Workspace::new("watched_links", &[("a.fpp", "constant a = 1\n")]);
    std::fs::hard_link(workspace.path("a.fpp"), workspace.path("b.fpp")).unwrap();
    let mut client = Client::start(&workspace);
    client.sync();
    let found: Vec<String> = client
        .all_diagnostics()
        .into_iter()
        .flat_map(|(_, found)| found)
        .map(|found| found.4)
        .collect();
    assert_eq!(found, ["redefinition of symbol a"]);
    client.stop();
}
