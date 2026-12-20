//! The server follows the files of the workspace, and reports what `fpp-check`
//! reports on them (findings 3 and 9 of the external review of unit F).

mod support;

use serde_json::{Value, json};
use support::{Client, Diagnostic, Workspace};

const A: &str = "constant a = 1\n";
const B: &str = "constant b = a\n";

fn undefined_a() -> Vec<Diagnostic> {
    vec![(0, 13, 0, 14, "symbol a is not defined".to_string())]
}

/// Deleting, creating and renaming files changes the analysis of the files
/// that depend on them.
#[test]
fn created_and_deleted_files() {
    let workspace = Workspace::new("created_and_deleted", &[("a.fpp", A), ("b.fpp", B)]);
    let (a, b) = (workspace.uri("a.fpp"), workspace.uri("b.fpp"));
    let (c, e) = (workspace.uri("c.fpp"), workspace.uri("e.fpp"));
    let mut client = Client::start(&workspace);
    client.open(&b, B);
    assert_eq!(client.diagnostics(&b), []);

    workspace.remove("a.fpp");
    client.watched(&[(&a, 3)]);
    assert_eq!(
        client.diagnostics_when(&b, |d| !d.is_empty()),
        undefined_a()
    );

    workspace.write("c.fpp", "constant a = 2\n");
    client.watched(&[(&c, 1)]);
    assert_eq!(client.diagnostics_when(&b, |d| d.is_empty()), []);

    // A rename is a deletion and a creation
    workspace.remove("c.fpp");
    workspace.write("e.fpp", "constant a = 2\nconstant b = 3\n");
    client.watched(&[(&c, 3), (&e, 1)]);
    // Which of the two definitions of `b` is the second one depends on the
    // order in which the directory lists the files
    let mut diagnostics = Vec::new();
    for _ in 0..150 {
        diagnostics = client.diagnostics(&b);
        diagnostics.extend(client.diagnostics(&e));
        if !diagnostics.is_empty() {
            break;
        }
    }
    assert_eq!(diagnostics.len(), 1, "{diagnostics:?}");
    assert_eq!(diagnostics[0].4, "redefinition of symbol b");

    // A change on disk of a file that is not open
    workspace.write("e.fpp", "constant z = 2\n");
    client.watched(&[(&e, 2)]);
    let undefined = undefined_a();
    assert_eq!(client.diagnostics_when(&b, |d| d == undefined), undefined);
    client.stop();
}

/// A file that the locs file does not name is checked while it is open, like
/// `fpp-check locs.fpp b.fpp`.
#[test]
fn open_file_outside_of_locs() {
    let workspace = Workspace::new(
        "outside_of_locs",
        &[
            (".fpp-lsp", "locs: locs.fpp\n"),
            ("locs.fpp", "locate constant a at \"a.fpp\"\n"),
            ("a.fpp", A),
        ],
    );
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, "constant b = \nconstant d = nosuch\n");
    // The syntax error, where `fpp-check` reports it, and what the analysis
    // says of the definition after it: `b` is read with a name at the
    // place of its value, so the line after it is not skipped with it
    assert_eq!(
        client.diagnostics(&b),
        [
            (1, 0, 1, 8, "expression expected".to_string()),
            (1, 13, 1, 19, "symbol nosuch is not defined".to_string())
        ]
    );

    client.change(&b, 2, "constant b = a + nosuch\n");
    assert_eq!(
        client.diagnostics(&b),
        [(0, 17, 0, 23, "symbol nosuch is not defined".to_string())]
    );
    client.stop();
}

/// `fpp-check locs.fpp a.fpp` accepts a location specifier for a file that
/// does not exist, as long as the symbol is not used.
#[test]
fn locs_names_a_missing_file() {
    let locs = "locate constant a at \"a.fpp\"\nlocate constant unused at \"missing.fpp\"\n";
    let workspace = Workspace::new(
        "locs_missing_file",
        &[
            (".fpp-lsp", "locs: locs.fpp\n"),
            ("locs.fpp", locs),
            ("a.fpp", A),
        ],
    );
    let mut client = Client::start(&workspace);
    client.open(&workspace.uri("a.fpp"), A);
    assert_eq!(client.diagnostics(&workspace.uri("a.fpp")), []);
    assert_eq!(client.diagnostics(&workspace.uri("locs.fpp")), []);
    client.stop();
}

/// The message names the file as `fpp-check` does: by path, not by URI.
#[test]
fn missing_include_names_the_path() {
    let text = "passive component C {\n  include \"nope.fppi\"\n}\n";
    let workspace = Workspace::new("missing_include", &[("a.fpp", text)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, text);
    let diagnostics = client.diagnostics(&a);
    assert_eq!(diagnostics.len(), 1, "{diagnostics:?}");
    let message = &diagnostics[0].4;
    let path = workspace.path("nope.fppi");
    assert!(message.contains(&path.display().to_string()), "{message}");
    assert!(!message.contains("file://"), "{message}");
    client.stop();
}

/// Without a `.fpp-lsp` nothing is analyzed; the server says so once.
#[test]
fn no_project_configuration() {
    let workspace = Workspace::new("no_project", &[("a.fpp", "constant a = nosuch\n")]);
    workspace.remove(".fpp-lsp");
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, "constant a = nosuch\n");
    assert_eq!(client.diagnostics(&a), []);
    let notices = client.messages_shown();
    assert_eq!(notices.len(), 1, "{notices:?}");
    assert!(notices[0].contains(".fpp-lsp"), "{notices:?}");
    client.stop();
}

/// A project that is closed (its `.fpp-lsp` names nothing any more, as the
/// VS Code command `fpp.close` leaves it) takes its diagnostics and its
/// answers with it.
#[test]
fn closed_project_reports_nothing() {
    let workspace = Workspace::new(
        "closed_project",
        &[("a.fpp", A), ("b.fpp", "constant b = c\n")],
    );
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, "constant b = c\n");
    assert_eq!(client.diagnostics_when(&b, |d| d.len() == 1).len(), 1);
    workspace.write(".fpp-lsp", "{}\n");
    client.request("fpp/reloadWorkspace", Value::Null);
    assert_eq!(client.diagnostics_when(&b, |d| d.is_empty()), []);
    let hover = client.request(
        "textDocument/hover",
        json!({"textDocument": {"uri": b}, "position": {"line": 0, "character": 9}}),
    );
    assert_eq!(hover["result"], Value::Null, "{hover}");
    // and it comes back
    workspace.write(".fpp-lsp", "scanWorkspace: true\n");
    client.request("fpp/reloadWorkspace", Value::Null);
    assert_eq!(client.diagnostics_when(&b, |d| d.len() == 1).len(), 1);
    client.stop();
}

/// Several workspace folders (twelfth review, U6): the server analyzes one
/// project, the one of the first folder with a `.fpp-lsp`. It tells the user
/// once which configuration it does not use, rather than leaving it unused
/// in silence.
#[test]
fn second_folder_configuration_is_reported_unused() {
    let first = Workspace::new("several_roots_1", &[("a.fpp", A)]);
    let second = Workspace::new("several_roots_2", &[("b.fpp", "constant b = nosuch\n")]);
    let mut client = Client::spawn();
    let result = client.request(
        "initialize",
        json!({
            "processId": null,
            "rootUri": first.root_uri(),
            "workspaceFolders": [
                {"uri": first.root_uri(), "name": "first"},
                {"uri": second.root_uri(), "name": "second"},
            ],
            "capabilities": {},
        }),
    );
    assert!(result.get("result").is_some(), "{result}");
    client.notify("initialized", json!({}));
    client.sync();
    let notices = client.messages_shown();
    assert_eq!(notices.len(), 1, "{notices:?}");
    let unused = second.path(".fpp-lsp").display().to_string();
    assert!(notices[0].contains(&unused), "{notices:?}");
    assert!(
        !notices[0].contains(&first.path(".fpp-lsp").display().to_string()),
        "{notices:?}"
    );
    // Said once: a reload with the same folders does not repeat it
    client.request("fpp/reloadWorkspace", Value::Null);
    client.sync();
    assert_eq!(client.messages_shown().len(), 1);
    client.stop();
}

/// Of two definitions of one name, the one in the file that sorts later is
/// the redefinition, like `fpp-check a.fpp b.fpp` (finding 4 of the re-review
/// of unit F, `inputs/lsp/dup_a.fpp` and `dup_b.fpp`): the order of the
/// analysis was that of a hash map of the absolute paths. The names of the
/// directories give those paths different hashes.
#[test]
fn redefinition_is_in_the_later_file() {
    for name in ["dup", "dup_1", "dup_22", "dup_333", "dup_4444", "dup_55555"] {
        let files = [
            ("dup_a.fpp", "constant a = 1\n"),
            ("dup_b.fpp", "constant a = 2\n"),
        ];
        let workspace = Workspace::new(name, &files);
        let (a, b) = (workspace.uri("dup_a.fpp"), workspace.uri("dup_b.fpp"));
        let mut client = Client::start(&workspace);
        client.open(&a, files[0].1);
        let redefinition = client.diagnostics_when(&b, |d| !d.is_empty());
        assert_eq!(
            redefinition,
            [(0, 0, 0, 14, "redefinition of symbol a".to_string())],
            "{name}"
        );
        assert_eq!(client.diagnostics(&a), [], "{name}");
        client.stop();
    }
}

/// A hexadecimal literal passes through `0x` while it is typed: the server
/// reports what `fpp-check` reports and goes on (blocker of the third review).
#[test]
fn half_typed_hexadecimal_literal() {
    let workspace = Workspace::new("half_typed_hex", &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, A);
    for (version, literal) in ["0x", "0X", "0xg"].into_iter().enumerate() {
        let text = format!("module M {{\n constant a = {literal}\n}}\n");
        client.change(&a, version as u64 + 2, &text);
        let diagnostics = client.diagnostics_when(&a, |d| !d.is_empty());
        assert_eq!(
            diagnostics[0],
            (
                1,
                14,
                1,
                16,
                "invalid token: invalid literal number".to_string()
            ),
            "{literal}"
        );
    }
    client.change(&a, 5, "module M {\n constant a = 0x1F\n}\n");
    assert_eq!(client.diagnostics_when(&a, |d| d.is_empty()), []);
    client.stop();
}

/// Closes `uri`.
fn close(client: &mut Client, uri: &str) {
    client.notify(
        "textDocument/didClose",
        json!({"textDocument": {"uri": uri}}),
    );
}

/// The hover text at the start of the name in `constant <name> = ...`.
fn hover(client: &mut Client, uri: &str) -> Value {
    client.request(
        "textDocument/hover",
        json!({"textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}}),
    )
}

/// A file that is open in the editor disappears from the disk (a branch
/// switch, a file never saved): closing it, reopening it and editing another
/// file leave the server running, with or without a watcher event (first
/// blocker of the fourth review).
#[test]
fn deleted_file_is_closed_and_reopened() {
    type Step = fn(&Workspace, &mut Client, &str, &str);
    let open_a: Step = |_, client, a, _| client.open(a, A);
    let open_b: Step = |_, client, _, b| client.open(b, B);
    let remove_a: Step = |workspace, _, _, _| workspace.remove("a.fpp");
    let watch_a: Step = |_, client, a, _| client.watched(&[(a, 3)]);
    let close_a: Step = |_, client, a, _| close(client, a);
    let edit_a: Step = |_, client, a, _| client.change(a, 9, "constant a = 3\n");
    let edit_b: Step = |_, client, _, b| client.change(b, 9, "constant b = a + 1\n");
    let sequences: [&[Step]; 7] = [
        &[open_a, close_a, open_a],
        &[open_a, remove_a, close_a, open_a],
        &[open_b, open_a, remove_a, close_a, edit_b],
        &[open_b, open_a, remove_a, watch_a, close_a, edit_b],
        &[open_a, remove_a, watch_a, close_a, open_a],
        &[open_a, remove_a, edit_a, edit_a],
        &[
            open_b, open_a, remove_a, watch_a, edit_a, close_a, edit_b, open_a, edit_a,
        ],
    ];
    for (number, steps) in sequences.iter().enumerate() {
        // The first sequence is the reviewer's: the file never was on disk
        let files: &[(&str, &str)] = if number == 0 {
            &[("b.fpp", B)]
        } else {
            &[("a.fpp", A), ("b.fpp", B)]
        };
        let workspace = Workspace::new(&format!("deleted_reopened_{number}"), files);
        let (a, b) = (workspace.uri("a.fpp"), workspace.uri("b.fpp"));
        let mut client = Client::start(&workspace);
        for step in *steps {
            step(&workspace, &mut client, &a, &b);
            client.sync();
        }
        // Still answering, and from the documents that are open
        client.open(&b, B);
        let answer = hover(&mut client, &b);
        // With its value where `a` is defined: the name of a definition
        // shows what a use of it shows
        assert!(
            answer["result"]["contents"]["value"]
                .as_str()
                .is_some_and(|text| text == "(Constant) b" || text.starts_with("(Constant) b = ")),
            "sequence {number}: {answer}"
        );
        client.stop();
    }
}

/// Documents that the project does not name are found by their URI, not by
/// a look at every unit of the analysis: opening thousands of them took a
/// time with the square of their number, each step a copy of a URI
/// (`memory long-uris` of the robustness soak: 5 s for 5,300 documents on
/// Linux, no answer within 11 s on macOS). The server answers after 3,000
/// of them with URIs of 1,200 bytes. No time is required here: a limit
/// that a loaded runner keeps (77 s for 12,000 on macOS, 3 s on Linux) is
/// above what the look at every unit took (36 s on Linux). The time is
/// that of the soak.
#[test]
fn the_server_answers_after_many_open_documents_outside_the_project() {
    let workspace = Workspace::new("many_outside", &[("a.fpp", "constant a = 1\n")]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, "constant a = 1\n");
    assert!(hover(&mut client, &a)["result"].is_object());
    let long = "d".repeat(1200);
    let start = std::time::Instant::now();
    for k in 0..3_000 {
        client.open(&workspace.uri(&format!("{long}/{k}.fpp")), "");
    }
    // A request that is open while the worker is given up over the edits
    // fails over its time limit: the next one is answered
    let answered = (0..20).any(|_| hover(&mut client, &a)["result"].is_object());
    println!("3,000 documents: {:.1?}", start.elapsed());
    assert!(answered, "no hover after the documents");
    client.stop();
}

/// A reload to a project of a locations file goes on reporting an open
/// document that the locations do not name (it was reported again only
/// after its next edit; found by the VS Code command `fpp.load`).
#[test]
fn reload_keeps_open_file_outside_of_locs() {
    let defs = "module Demo {\n  port Tick(count: U32)\n}\n";
    let uses = "module Demo {\n  passive component Counter {\n    sync input port tick: Demo.Tick\n    sync input port bad: Demo.Missing\n  }\n}\n";
    let locs = "locate port Demo.Tick at \"defs.fpp\"\n";
    let workspace = Workspace::new(
        "reload_open_outside_locs",
        &[("defs.fpp", defs), ("uses.fpp", uses), ("locs.fpp", locs)],
    );
    let uri = workspace.uri("uses.fpp");
    let missing = vec![(3, 30, 3, 37, "symbol Missing is not defined".to_string())];
    let mut client = Client::start(&workspace);
    client.open(&uri, uses);
    assert_eq!(client.diagnostics_when(&uri, |d| !d.is_empty()), missing);
    workspace.write(".fpp-lsp", "{}\n");
    client.request("fpp/reloadWorkspace", Value::Null);
    assert_eq!(client.diagnostics_when(&uri, |d| d.is_empty()), []);
    workspace.write(".fpp-lsp", "locs: locs.fpp\n");
    client.request("fpp/reloadWorkspace", Value::Null);
    assert_eq!(client.diagnostics_when(&uri, |d| !d.is_empty()), missing);
    client.stop();
}
