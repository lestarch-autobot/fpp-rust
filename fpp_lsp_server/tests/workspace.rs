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
/// does not exist, as long as the symbol is not used: nothing is wrong in
/// the model. The server does not read what is not there, and says so at
/// the specifier with a warning (seventeenth review, finding 2: a file
/// that is left out is not left out silently).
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
    let said = client.diagnostics(&workspace.uri("locs.fpp"));
    let missing = workspace.path("missing.fpp");
    let message = format!("cannot read the located file {}", missing.display());
    assert_eq!(said, [(1, 26, 1, 39, message)]);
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

/// The files that configure the project are documents too: a user opens,
/// edits and closes the locations file, `.fpp-lsp` and `settings.ini`. The
/// server reads the project again at most once for each of these, goes on
/// answering, and does nothing once it has (opening the locations file
/// made it read the project without end: the reload asked for an update of
/// every open document the locations do not name, the locations file was
/// one, and its update asked for a reload; thirteenth review, finding 3).
#[test]
fn configuration_files_are_opened_edited_and_closed() {
    let defs = "module Demo {\n  port Tick(count: U32)\n}\n";
    let locs = "locate port Demo.Tick at \"defs.fpp\"\n";
    let cache = "locate port Demo.Tick at \"../defs.fpp\"\n";
    let projects: [(&str, &str, &str); 3] = [
        ("locs", "locs: locs.fpp\n", "locs.fpp"),
        ("cache", "buildCache: build\n", "build/locs.fpp"),
        ("scan", "scanWorkspace: true\n", "locs.fpp"),
    ];
    for (name, configuration, locations) in projects {
        let workspace = Workspace::new(
            &format!("configuration_documents_{name}"),
            &[
                (".fpp-lsp", configuration),
                ("settings.ini", "[fprime]\nproject_root: .\n"),
                ("defs.fpp", defs),
                ("locs.fpp", locs),
                ("build/locs.fpp", cache),
            ],
        );
        let model = workspace.uri("defs.fpp");
        let mut client = Client::start(&workspace);
        client.open(&model, defs);
        let answer = |client: &mut Client, when: &str| {
            let hover = client.request(
                "textDocument/hover",
                json!({"textDocument": {"uri": model}, "position": {"line": 1, "character": 8}}),
            );
            let text = hover["result"]["contents"]["value"].as_str();
            assert!(
                text.is_some_and(|text| text.contains("Tick")),
                "{name}, {when}: {hover}"
            );
        };
        client.sync();
        answer(&mut client, "at the start");
        let files = [
            (
                locations,
                std::fs::read_to_string(workspace.path(locations)).unwrap(),
            ),
            (".fpp-lsp", configuration.to_string()),
            ("settings.ini", "[fprime]\nproject_root: .\n".to_string()),
        ];
        for (file, text) in files {
            let uri = workspace.uri(file);
            let steps: [(&str, Step); 4] = [
                ("opened", Box::new(|client| client.open(&uri, &text))),
                (
                    "edited",
                    Box::new(|client| client.change(&uri, 2, &format!("{text}\n"))),
                ),
                (
                    "edited back",
                    Box::new(|client| client.change(&uri, 3, &text)),
                ),
                ("closed", Box::new(|client| close(client, &uri))),
            ];
            for (step, act) in steps {
                let before = client.progress_begun;
                act(&mut client);
                client.sync();
                answer(&mut client, &format!("{file} {step}"));
                let read = client.progress_begun - before;
                assert!(
                    read <= 1,
                    "{name}, {file} {step}: the project was read {read} times"
                );
                // And it is at rest: nothing is read after the answer
                let before = client.progress_begun;
                std::thread::sleep(std::time::Duration::from_millis(600));
                client.sync();
                assert_eq!(
                    client.progress_begun, before,
                    "{name}, {file} {step}: the project is read again at rest"
                );
                // The configuration is not a model: nothing is reported in it
                assert_eq!(client.diagnostics(&uri), [], "{name}, {file} {step}");
            }
        }
        client.stop();
    }
}

/// The states of a file, each with its name and text
type States = [(&'static str, String)];

/// What a client does to a document
type Step<'a> = Box<dyn Fn(&mut Client) + 'a>;

/// The texts of a file of a project by what is wrong with them: nothing, the
/// syntax, or what one pass of the analysis refuses (the pass is named)
const MODEL_STATES: [(&str, &str); 9] = [
    ("valid", "module M {\n  constant m = 1\n}\n"),
    ("syntax error", "module M {\n  constant m =\n}\n"),
    (
        "enter_symbols: redefinition",
        "module M {\n  constant m = 1\n  constant m = 2\n}\n",
    ),
    (
        "check_uses: undefined symbol",
        "module M {\n  constant m = nosuch\n}\n",
    ),
    (
        "check_use_def_cycles: cycle",
        "module M {\n  constant m = n\n  constant n = m\n}\n",
    ),
    (
        "check_expr_types: operand type",
        "module M {\n  constant m = \"a\" + 1\n}\n",
    ),
    (
        "eval_constant_exprs: division by zero",
        "module M {\n  constant m = 1 / 0\n}\n",
    ),
    (
        "finalize_type_defs: array size",
        "module M {\n  constant m = 1\n  array A = [0] U8\n}\n",
    ),
    (
        "check_component_defs: duplicate port",
        "module M {\n  constant m = 1\n  port P\n  passive component C {\n    sync input port p: P\n    sync input port p: P\n  }\n}\n",
    ),
];

/// Every state of a file of a project (thirteenth review: "each round
/// finds the state the sweeps never put the server in"): the file is the
/// model, a file that the model includes, the locations file or `.fpp-lsp`;
/// it is valid, has a syntax error, or an error of one pass of the analysis
/// (for the two files of configuration: of what reads them); and it is an
/// open document with that text, a file on the disk with it, or deleted.
///
/// In each state the server answers a hover in another file, reads the
/// project a bounded number of times and then rests; when the state is of
/// the model or of its included file, the answer is the one of the valid
/// project. Back in the valid state it answers that again.
#[test]
fn every_state_of_a_file_of_the_project() {
    let defs = "module Demo {\n  port Tick(count: U32)\n}\n";
    let includes = "module I {\n  include \"inc.fppi\"\n}\n";
    let locs = "locate port Demo.Tick at \"defs.fpp\"\nlocate constant M.m at \"model.fpp\"\nlocate constant I.M.m at \"includes.fpp\"\n";
    let locs_states = [
        ("valid", locs.to_string()),
        ("syntax error", format!("{locs}locate port at\n")),
        (
            "a file that is not there",
            format!("{locs}locate port Demo.Nope at \"nope.fpp\"\n"),
        ),
        (
            "check_spec_locs: two locations",
            format!("{locs}locate port Demo.Tick at \"model.fpp\"\n"),
        ),
        ("not a text", "\u{0}\u{1}\u{fffd}".to_string()),
    ];
    let mut asked = 0;
    for (project, configuration) in [
        ("locs", "locs: locs.fpp\n"),
        ("scan", "scanWorkspace: true\n"),
    ] {
        let configuration_states = [
            ("valid", configuration.to_string()),
            ("syntax error", "locs: [\n".to_string()),
            ("a key that is not one", "nosuch: 1\n".to_string()),
            (
                "a locations file that is not there",
                "locs: nosuch.fpp\n".to_string(),
            ),
            ("empty", String::new()),
        ];
        let model_states: Vec<(&str, String)> = (MODEL_STATES.iter())
            .map(|(name, text)| (*name, text.to_string()))
            .collect();
        let roles: [(&str, &str, &States); 4] = [
            ("model", "model.fpp", &model_states),
            ("included", "inc.fppi", &model_states),
            ("locations", "locs.fpp", &locs_states),
            ("configuration", ".fpp-lsp", &configuration_states),
        ];
        let workspace = Workspace::new(
            &format!("every_state_{project}"),
            &[
                (".fpp-lsp", configuration),
                ("defs.fpp", defs),
                ("model.fpp", MODEL_STATES[0].1),
                ("includes.fpp", includes),
                ("inc.fppi", MODEL_STATES[0].1),
                ("locs.fpp", locs),
            ],
        );
        let unaffected = workspace.uri("defs.fpp");
        let mut client = Client::start(&workspace);
        client.open(&unaffected, defs);
        client.sync();
        let hover = |client: &mut Client| {
            let answer = client.request(
                "textDocument/hover",
                json!({"textDocument": {"uri": unaffected}, "position": {"line": 1, "character": 8}}),
            );
            assert!(answer.get("error").is_none(), "{project}: {answer}");
            answer["result"].clone()
        };
        let clean = hover(&mut client);
        assert!(clean.to_string().contains("Tick"), "{project}: {clean}");
        // The project is read a bounded number of times, and then no more
        let rests = |client: &mut Client, before: usize, state: &str| {
            let read = client.progress_begun - before;
            assert!(
                read <= 2,
                "{project}, {state}: the project was read {read} times"
            );
            let before = client.progress_begun;
            std::thread::sleep(std::time::Duration::from_millis(250));
            client.sync();
            assert_eq!(
                client.progress_begun, before,
                "{project}, {state}: the project is read again at rest"
            );
        };
        for (role, file, states) in roles {
            let uri = workspace.uri(file);
            let valid = states[0].1.clone();
            let is_model = matches!(role, "model" | "included");
            // (state, text or deleted, open)
            let mut steps: Vec<(String, Option<&str>, bool)> = vec![];
            for (name, text) in states {
                steps.push((format!("{role} {name}, open"), Some(text), true));
                steps.push((format!("{role} {name}, on the disk"), Some(text), false));
            }
            steps.push((format!("{role} deleted"), None, false));
            steps.push((format!("{role} deleted, open as it was"), None, true));
            for (state, text, open) in steps {
                let before = client.progress_begun;
                match (text, open) {
                    (Some(text), true) => client.open(&uri, text),
                    (Some(text), false) => {
                        workspace.write(file, text);
                        client.watched(&[(&uri, 2)]);
                    }
                    (None, open) => {
                        if open {
                            client.open(&uri, &valid);
                        }
                        workspace.remove(file);
                        client.watched(&[(&uri, 3)]);
                    }
                }
                client.sync();
                let answer = hover(&mut client);
                asked += 1;
                if is_model {
                    assert_eq!(answer, clean, "{project}, {state}");
                }
                rests(&mut client, before, &state);
                // Back to the valid project
                let before = client.progress_begun;
                if open {
                    close(&mut client, &uri);
                }
                workspace.write(file, &valid);
                client.watched(&[(&uri, if text.is_some() { 2 } else { 1 })]);
                client.sync();
                assert_eq!(hover(&mut client), clean, "{project}, after {state}");
                assert_eq!(
                    client.diagnostics(&unaffected),
                    [],
                    "{project}, after {state}"
                );
                rests(&mut client, before, &format!("after {state}"));
            }
        }
        client.stop();
    }
    assert_eq!(asked, 2 * (2 * (2 * 9 + 2) + (2 * 5 + 2) * 2));
}

/// A topology imports one whose instances are refused: the analysis of the
/// editor goes on past that error, and the importing topology finds the
/// imported one not entered (it took that for impossible and the worker
/// died: found by the navigation sweep of the supplemental models).
#[test]
fn a_topology_that_imports_one_in_error_is_analyzed() {
    let text = "port P\ninterface I { sync input port i: P\n output port o: P }\npassive component C { import I }\ninstance c: C base id 1\ninstance d: C base id 0x100\nmodule template T(instance x: I) { topology Top implements I { instance x\n port o = Z.o\n port i = x.i } }\nmodule O { expand T(instance c) }\nmodule O2 { expand T(instance O.Top) }\nmodule O3 { expand T(instance O2.Top) }\ntopology Z { instance O3.Top\n instance d\n connections K { O3.Top.o -> d.i\n d.o -> O3.Top.i } }\n";
    let workspace = Workspace::new("import_in_error", &[("a.fpp", text)]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, text);
    let diagnostics = client.diagnostics_when(&uri, |d| !d.is_empty());
    assert_eq!(diagnostics.len(), 1, "{diagnostics:?}");
    let answer = client.request(
        "textDocument/hover",
        json!({"textDocument": {"uri": uri}, "position": {"line": 4, "character": 9}}),
    );
    assert!(answer.get("error").is_none(), "{answer}");
    assert!(answer["result"].to_string().contains("c"), "{answer}");
    assert_eq!(client.messages_shown(), Vec::<String>::new());
    client.stop();
}

/// `fpp/reloadWorkspace` reads the project again from the disk: the
/// configuration, the locations file and every model (fourteenth review,
/// finding 4: the locations file and the models were taken from the texts
/// read before, so that nothing was reloaded). The files change on the disk
/// only: no `didChangeWatchedFiles`, no document is open, edited or closed,
/// and the reload is the one request sent. It is the one request of the
/// server that says it reloads (`lsp_ext.rs`); an editor without a file
/// watcher has no other way to say that the disk changed.
#[test]
fn reload_reads_the_changed_files_from_the_disk() {
    let defs = "module Demo {\n  port Tick(count: U32)\n}\n";
    let uses = "module Demo {\n  passive component Counter {\n    sync input port tick: Demo.Tick\n  }\n}\n";
    let locs =
        "locate port Demo.Tick at \"defs.fpp\"\nlocate component Demo.Counter at \"uses.fpp\"\n";
    let cache = "locate port Demo.Tick at \"../defs.fpp\"\nlocate component Demo.Counter at \"../uses.fpp\"\n";
    let projects: [(&str, &str, &str); 3] = [
        ("locs", "locs: locs.fpp\n", "locs.fpp"),
        ("cache", "buildCache: build\n", "build/locs.fpp"),
        ("scan", "scanWorkspace: true\n", "locs.fpp"),
    ];
    let undefined = |name: &str| vec![(2, 31, 2, 35, format!("symbol {name} is not defined"))];
    for (name, configuration, locations) in projects {
        let workspace = Workspace::new(
            &format!("reload_from_disk_{name}"),
            &[
                (".fpp-lsp", configuration),
                ("defs.fpp", defs),
                ("uses.fpp", uses),
                ("locs.fpp", locs),
                ("build/locs.fpp", cache),
            ],
        );
        let uri = workspace.uri("uses.fpp");
        let mut client = Client::start(&workspace);
        client.sync();
        assert_eq!(client.diagnostics(&uri), [], "{name}: at the start");
        // The line of the definition of the port, as the server answers it
        let defined = |client: &mut Client| {
            let answer = client.request(
                "textDocument/definition",
                json!({"textDocument": {"uri": uri}, "position": {"line": 2, "character": 32}}),
            );
            let at = &answer["result"];
            let at = if at.is_array() { &at[0] } else { at };
            at.pointer("/range/start/line")
                .or(at.pointer("/targetSelectionRange/start/line"))
                .and_then(Value::as_u64)
        };
        assert_eq!(defined(&mut client), Some(1), "{name}: at the start");

        // A model changes: the answers are those of the new text
        workspace.write("defs.fpp", &format!("\n\n{defs}"));
        client.request("fpp/reloadWorkspace", Value::Null);
        client.sync();
        assert_eq!(defined(&mut client), Some(3), "{name}: model changed");

        // A model gets an error: it is reported
        workspace.write("defs.fpp", &defs.replace("Tick", "Tock"));
        client.request("fpp/reloadWorkspace", Value::Null);
        assert_eq!(
            client.diagnostics_when(&uri, |d| !d.is_empty()),
            undefined("Tick"),
            "{name}: model in error"
        );
        workspace.write("defs.fpp", defs);
        client.request("fpp/reloadWorkspace", Value::Null);
        assert_eq!(
            client.diagnostics_when(&uri, |d| d.is_empty()),
            [],
            "{name}: model restored"
        );

        // The locations file changes (a project that scans does not read it)
        if name != "scan" {
            let text = std::fs::read_to_string(workspace.path(locations)).unwrap();
            workspace.write(locations, &text.replace("defs.fpp", "nowhere.fpp"));
            client.request("fpp/reloadWorkspace", Value::Null);
            let reported = client.diagnostics_when(&uri, |d| !d.is_empty());
            assert_eq!(reported.len(), 1, "{name}: locations: {reported:?}");
            workspace.write(locations, &text);
            client.request("fpp/reloadWorkspace", Value::Null);
            assert_eq!(
                client.diagnostics_when(&uri, |d| d.is_empty()),
                [],
                "{name}: locations restored"
            );
        }

        // A model that the project did not have is read
        if name == "scan" {
            workspace.write("more.fpp", "constant c = nosuch\n");
            let more = workspace.uri("more.fpp");
            client.request("fpp/reloadWorkspace", Value::Null);
            let reported = client.diagnostics_when(&more, |d| !d.is_empty());
            assert_eq!(reported.len(), 1, "{name}: new model: {reported:?}");
        }
        client.stop();
    }
}

/// Two runs of one test at the same time, each in its process, do not share
/// a workspace: the one that ends first removed the `.fpp-lsp` of the other,
/// which then reported a workspace without a project (review of area 6, H1;
/// found by repeating `no_request_on_any_model_panics` under load).
#[test]
fn the_workspace_is_of_this_process() {
    let name = "the_workspace_is_of_this_process";
    let mine = Workspace::new(name, &[("a.fpp", "constant a = 1\n")]);
    let root = mine.path("");
    let own = format!("{name}.{}", std::process::id());
    assert_eq!(
        root.components().next_back().unwrap().as_os_str().to_str(),
        Some(own.as_str())
    );
    // The workspace of a process with another number, made and dropped as
    // that process does
    let other = root.parent().unwrap().join(format!("{name}.0"));
    std::fs::create_dir_all(&other).unwrap();
    std::fs::write(other.join(".fpp-lsp"), "").unwrap();
    drop(Workspace::new(name, &[]));
    assert!(other.join(".fpp-lsp").exists(), "{other:?} was emptied");
    let _ = std::fs::remove_dir_all(&other);
}
