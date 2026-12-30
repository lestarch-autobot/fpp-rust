//! The server survives what editors really send: positions of a text that has
//! since changed, documents it does not know, edits inside a character,
//! parameters it cannot read. These are the inputs of the external review of
//! unit F (findings 2 and 8); each of them used to end the process.

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

const A: &str = "constant a = 1\n";

fn position(uri: &str, line: u32, character: u32) -> Value {
    json!({"textDocument": {"uri": uri}, "position": {"line": line, "character": character}})
}

/// A request that the server may answer with a result or with an error, as
/// long as it answers.
fn answered(client: &mut Client, method: &str, params: Value) -> Value {
    let response = client.answer(method, params);
    assert!(
        response.get("result").is_some() || response.get("error").is_some(),
        "{method}: {response}"
    );
    response
}

/// Every request of a text document that takes a position or a range.
const METHODS: [&str; 14] = [
    "hover",
    "definition",
    "references",
    "completion",
    "rename",
    "prepareRename",
    "documentHighlight",
    "semanticTokens/full",
    "formatting",
    "foldingRange",
    "documentSymbol",
    "codeAction",
    "signatureHelp",
    "inlayHint",
];

#[test]
fn stale_and_out_of_range_positions() {
    let workspace = Workspace::new("stale_positions", &[("a.fpp", A)]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    let text = "constant a = 1\n".repeat(50);
    client.open(&uri, &text);
    client.sync();
    // The editor still has the cursor on line 40 of the text it replaced
    client.change(&uri, 2, A);
    let hover = client.request("textDocument/hover", position(&uri, 40, 3));
    assert_eq!(hover["result"], Value::Null, "{hover}");

    let far = json!({
        "textDocument": {"uri": uri},
        "position": {"line": 99, "character": 99999},
        "range": {"start": {"line": 50, "character": 0}, "end": {"line": 99, "character": 5}},
        "context": {"includeDeclaration": true, "diagnostics": []},
        "newName": "b",
        "options": {"tabSize": 4, "insertSpaces": true},
    });
    for method in METHODS {
        answered(&mut client, &format!("textDocument/{method}"), far.clone());
    }
    // A column past the end of a line, and the line after the last one (the
    // reviewer's `completion_past_end.fpp`, which has no final newline)
    let past_end = workspace.uri("past_end.fpp");
    client.open(&past_end, "module M {\n  constant a = 1\n}");
    client.sync();
    for (line, character) in [(2, 2), (2, u32::MAX), (0, u32::MAX), (3, 0), (3, u32::MAX)] {
        let mut params = far.clone();
        params["textDocument"]["uri"] = json!(past_end);
        params["position"] = json!({"line": line, "character": character});
        params["range"] = json!({"start": params["position"], "end": params["position"]});
        for method in METHODS {
            answered(
                &mut client,
                &format!("textDocument/{method}"),
                params.clone(),
            );
        }
    }
    let completion = client.request("textDocument/completion", position(&past_end, 2, 2));
    assert!(completion.get("error").is_none(), "{completion}");
    // A column past the end of the line is the end of the line
    let hover = client.request("textDocument/hover", position(&uri, 0, 99999));
    assert!(hover.get("error").is_none(), "{hover}");
    client.stop();
}

#[test]
fn unknown_documents() {
    let workspace = Workspace::new("unknown_documents", &[("a.fpp", A), ("sub/x.txt", "x\n")]);
    let mut client = Client::start(&workspace);
    for uri in [
        workspace.uri("sub/x.txt"),
        workspace.uri("zz.fpp"),
        "untitled:Untitled-1".to_string(),
        "git:/x/a.fpp?ref".to_string(),
        "file:///c%3A/x%20y/a.fpp".to_string(),
        "not a uri".to_string(),
    ] {
        for method in ["hover", "definition", "references"] {
            let mut params = position(&uri, 0, 10);
            params["context"] = json!({"includeDeclaration": true});
            answered(&mut client, &format!("textDocument/{method}"), params);
        }
        client.open(&uri, "constant q = zz\n");
        answered(&mut client, "textDocument/hover", position(&uri, 0, 10));
    }
    // Notifications for documents that were never opened
    client.change(&workspace.uri("never.fpp"), 2, "constant b = c\n");
    client.notify(
        "textDocument/didClose",
        json!({"textDocument": {"uri": workspace.uri("never.fpp")}}),
    );
    client.stop();
}

#[test]
fn invalid_parameters() {
    let workspace = Workspace::new("invalid_parameters", &[("a.fpp", A)]);
    let mut client = Client::start(&workspace);
    client.notify("textDocument/didOpen", json!({"textDocument": 7}));
    client.notify("textDocument/didChange", json!("nonsense"));
    client.notify("workspace/didChangeWatchedFiles", json!({"changes": "all"}));
    client.notify("$/cancelRequest", json!({"id": 1}));
    client.notify("no/suchNotification", json!({}));
    let response = client.answer("textDocument/hover", json!({"textDocument": 7}));
    assert_eq!(response["error"]["code"], -32602, "{response}");
    let response = client.answer("no/suchRequest", json!({}));
    assert_eq!(response["error"]["code"], -32601, "{response}");
    client.stop();
}

/// An edit is applied even if its range is odd: the editor has applied it
/// already, so dropping it would leave two different texts.
#[test]
fn odd_edit_ranges() {
    let rocket = "@ \u{1F680}\u{1F680} rocket\nconstant a = undefined_sym\n";
    let workspace = Workspace::new("odd_edit_ranges", &[("a.fpp", rocket)]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, rocket);
    assert_eq!(
        client.diagnostics(&uri),
        [(
            1,
            13,
            1,
            26,
            "symbol undefined_sym is not defined".to_string()
        )]
    );

    // Inside the first rocket (UTF-16 units 2 and 3): its start
    client.edit(&uri, 2, (0, 3, 0, 3), "X");
    client.sync();
    answered(&mut client, "textDocument/hover", position(&uri, 0, 3));
    // Reversed: replaces `undefined_sym` all the same
    client.edit(&uri, 3, (1, 26, 1, 13), "1");
    assert_eq!(client.diagnostics(&uri), []);
    // Past the end of the text: appended
    client.edit(&uri, 4, (50, 0, 99, 5), "constant b = nope\n");
    assert_eq!(
        client.diagnostics(&uri),
        [(2, 13, 2, 17, "symbol nope is not defined".to_string())]
    );
    client.stop();
}

/// Requests keep being answered, in order, while edits and cancellations
/// arrive (300 edits; every seventh request is cancelled after it was sent).
#[test]
fn requests_between_edits() {
    let workspace = Workspace::new(
        "requests_between_edits",
        &[("a.fpp", A), ("b.fpp", "constant b = a\n")],
    );
    let (a, b) = (workspace.uri("a.fpp"), workspace.uri("b.fpp"));
    // The worker is not stopped over the time it takes: rule 2 of
    // `docs/lsp-robustness.md` gives it 5 s on the clock of the wall from
    // the first edit that finds it busy to answer all that was asked
    // before the last one, and on a machine that runs much else it takes
    // longer over 300 edits. The server then answers `ContentModified`
    // (-32801) to what was asked before an edit, as it must, and this test
    // failed that way on macOS in a run of every test binary at once.
    // With a limit of 20 ms it fails so on any machine. (The limit itself
    // is tested in `robustness.rs` and `supervisor_states.rs`.)
    let server = Client::spawn_with(&[], &[("FPP_LSP_EDIT_LIMIT_MS", "600000")]);
    let mut client = Client::initialize(server, &workspace, json!({}));
    client.open(&a, A);
    client.open(&b, "constant b = a\n");
    let mut ids = vec![];
    for i in 0..300 {
        let text = if i % 3 == 0 {
            "constant a = \n".to_string()
        } else {
            format!("constant a{} = {i}\n", if i % 2 == 0 { "" } else { "1" })
        };
        client.change(&a, i + 2, &text);
        ids.push(client.request_async("textDocument/hover", position(&b, 0, 13)));
        let id = client.request_async("textDocument/definition", position(&b, 0, 13));
        if i % 7 == 0 {
            client.notify("$/cancelRequest", json!({"id": id}));
        }
        ids.push(id);
    }
    client.change(&a, 999, "constant a = 5\n");
    for id in ids {
        let response = client.wait(id);
        assert!(response.get("error").is_none(), "{response}");
    }
    assert_eq!(client.diagnostics(&a), []);
    assert_eq!(client.diagnostics(&b), []);
    client.stop();
}

#[test]
fn request_after_shutdown_is_invalid() {
    let workspace = Workspace::new("after_shutdown", &[("a.fpp", A)]);
    let mut client = Client::start(&workspace);
    client.request("shutdown", Value::Null);
    let response = client.answer(
        "textDocument/hover",
        position(&workspace.uri("a.fpp"), 0, 9),
    );
    assert_eq!(response["error"]["code"], -32600, "{response}");
    client.notify("exit", Value::Null);
    assert!(client.wait_exit().expect("no exit").success());
}

/// Without `shutdown` the server still ends, with status 1 (LSP "exit").
#[test]
fn connection_ends_without_shutdown() {
    type End = fn(&mut Client);
    let ends: [(&str, End); 3] = [
        ("end_of_input", |client| client.close_stdin()),
        ("exit_only", |client| client.notify("exit", Value::Null)),
        // The stream ends inside a frame
        ("truncated_frame", |client| {
            client.send_raw(b"Content-Length: 50\r\n\r\n{");
            client.close_stdin()
        }),
    ];
    for (name, end) in ends {
        let workspace = Workspace::new(name, &[("a.fpp", A)]);
        let mut client = Client::start(&workspace);
        end(&mut client);
        let status = client
            .wait_exit()
            .unwrap_or_else(|| panic!("{name}: still running"));
        assert_eq!(status.code(), Some(1), "{name}");
    }
}

/// The editor may die at any time: the server also ends when its input ends
/// before or during `initialize`.
#[test]
fn connection_ends_while_starting() {
    let mut client = Client::spawn();
    client.close_stdin();
    assert!(client.wait_exit().is_some(), "before initialize");

    let mut client = Client::spawn();
    client.request_async("initialize", serde_json::json!({"capabilities": {}}));
    client.close_stdin();
    assert!(client.wait_exit().is_some(), "after initialize");
}

/// A frame that holds no message is answered with a JSON-RPC error, and the
/// server goes on (third review of unit F, finding 5); so is a header block
/// that cannot be read (fourth review, finding 3).
#[test]
fn frames_that_hold_no_message() {
    let workspace = Workspace::new("bad_frames", &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, A);
    // The header of a frame, the length of the content that follows it, and
    // the error that answers it
    let frames: [(&[u8], usize, i64); 9] = [
        (b"Content-Length: abc\r\n\r\n", 0, -32700),
        (b"Content-Length: -1\r\n\r\n", 0, -32700),
        (b"Content-Type: x\r\n\r\n", 0, -32700),
        (b"garbage\r\n\r\n", 0, -32700),
        (b"Content-Length: 2\r\nContent-Length: 3\r\n\r\n", 0, -32700),
        // Line feeds alone end the lines of a header
        (b"Content-Length: 2\n\n{}", 0, -32600),
        (b"Content-Length: 5\r\n\r\n{bad}", 0, -32700),
        (b"Content-Length: 2\r\n\r\n[]", 0, -32600),
        // Longer than the server reads: it skips the content
        (b"Content-Length: 1073741825\r\n\r\n", 1_073_741_825, -32600),
    ];
    for (header, content, code) in frames {
        client.send_raw(header);
        client.send_raw(&vec![b' '; content]);
        let rejected = client.rejected();
        assert_eq!(rejected.len(), 1, "{rejected:?}");
        assert_eq!(rejected[0]["code"], code, "{rejected:?}");
    }
    assert_eq!(client.diagnostics(&a), []);
    client.stop();
}

/// A diagram of something that does not exist is an error of the request, not
/// of the server (fourth review of unit F, finding 9).
#[test]
fn diagram_of_an_unknown_element_is_invalid_parameters() {
    let model = "topology T { }\nstate machine Bad { state S }\n";
    let workspace = Workspace::new("unknown_diagram", &[("a.fpp", model)]);
    let mut client = Client::start(&workspace);
    client.open(&workspace.uri("a.fpp"), model);
    for (kind, name) in [
        ("topology", "Nope"),
        ("component", "Nope"),
        ("connectionGroup", "T.Nope"),
        ("stateMachine", "Nope"),
        ("stateMachine", "Bad"),
    ] {
        let response = client.answer("fpp/diagram", json!({"kind": kind, "name": name}));
        assert_eq!(
            response["error"]["code"], -32602,
            "{kind} {name}: {response}"
        );
    }
    let response = client.request("fpp/diagram", json!({"kind": "topology", "name": "T"}));
    assert!(response["error"].is_null(), "{response}");
    client.stop();
}

/// `fpp/diagram` and `fpp-diagram` list the connections in one order
/// (eleventh review, finding 8): the graphs by name, and those of a graph by
/// where they are written. The analysis meets the graphs of imported
/// topologies in the order of the reference, which is that of the hash
/// codes of their symbols once there are more than four, and so of the
/// order of the files: the server reads `a.fpp`, `b.fpp`, `c.fpp`, and the
/// library that `fpp-diagram` calls is given them from the last to the
/// first.
#[test]
fn the_diagram_of_the_server_has_the_edges_of_fpp_diagram_in_its_order() {
    const IMPORTED: usize = 12;
    let topology = |n: usize| {
        format!(
            "topology T{n} {{\n  instance x\n  instance y\n  \
             connections G{n} {{ x.o[{n}] -> y.i[{n}] }}\n  \
             connections Shared {{ y.o[{n}] -> x.i[{n}] }}\n}}\n"
        )
    };
    let first = format!(
        "port P\npassive component C {{\n  output port o: [16] P\n  \
         sync input port i: [16] P\n}}\ninstance x: C base id 0x100\n\
         instance y: C base id 0x200\n{}",
        (0..IMPORTED / 2).map(topology).collect::<String>()
    );
    let imports: String = (0..IMPORTED).map(|n| format!("  import T{n}\n")).collect();
    let second = format!(
        "topology U {{\n{imports}  instance x\n  instance y\n  \
         connections Alpha {{ y.o[13] -> x.i[13]\n x.o[12] -> y.i[12] }}\n  \
         connections Shared {{ y.o[14] -> x.i[14] }}\n}}\n"
    );
    let third: String = (IMPORTED / 2..IMPORTED).map(topology).collect();
    let files = [
        ("a.fpp", first.as_str()),
        ("b.fpp", second.as_str()),
        ("c.fpp", third.as_str()),
    ];
    let workspace = Workspace::new("edge_order", &files);
    let mut client = Client::start(&workspace);
    client.open(&workspace.uri("a.fpp"), &first);

    let mut sink = Vec::new();
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut sink));
    fpp_core::run(&mut ctx, || {
        let mut units: Vec<_> = (files.iter().rev())
            .map(|(name, text)| {
                let path = workspace.path(name);
                let source = fpp_core::SourceFile::new(path.to_str().unwrap(), text.to_string());
                fpp_parser::parse(source, |p| p.trans_unit(), None)
            })
            .collect();
        let mut a = fpp_analysis::Analysis::new();
        let _ = fpp_analysis::CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, &mut units);
        let mut edges = 0;
        for (kind, name, ours) in [
            ("topology", "T3", fpp_diagram::DiagramKind::Topology),
            ("topology", "U", fpp_diagram::DiagramKind::Topology),
            (
                "connectionGroup",
                "U.Shared",
                fpp_diagram::DiagramKind::ConnectionGroup,
            ),
            (
                "connectionGroup",
                "U.Alpha",
                fpp_diagram::DiagramKind::ConnectionGroup,
            ),
        ] {
            let mode = fpp_diagram::TransitionActionMode::Uml;
            let expected = fpp_diagram::lower_to_smodel(&a, ours, name, false, mode).unwrap();
            let response = client.request("fpp/diagram", json!({"kind": kind, "name": name}));
            assert!(response["error"].is_null(), "{kind} {name}: {response}");
            assert_eq!(response["result"], expected, "{kind} {name}");
            edges += fpp_diagram::lower(&a, ours, name).unwrap().edges.len();
        }
        // An imported topology has 2 connections, U those of each and 3 of
        // its own, its group `Shared` one of each and its own, `Alpha` 2
        assert_eq!(edges, 2 + (2 * IMPORTED + 3) + (IMPORTED + 1) + 2);
    });
    client.stop();
}

/// Locations in files with odd names. A name that the client sends is
/// refused where it is not a URI; a file found on disk gets a name that is
/// one, whatever its path (a space, `%`, and `[`, `^`, `|`, which RFC 3986
/// does not allow in a path). Every request is answered by the worker that
/// got it: no worker ends.
#[test]
fn locations_in_files_with_odd_names() {
    let host = "module M {\n  include \"x y/[i^|%zz.fppi\"\n}\nconstant b = M.a\n";
    let files = [
        ("d e/a.fpp", host),
        ("d e/x y/[i^|%zz.fppi", "constant a = 1\n"),
    ];
    let workspace = Workspace::new("locations_in_files_with_odd_names", &files);
    let uri = workspace.uri("d%20e/a.fpp");
    let included = workspace.uri("d%20e/x%20y/%5Bi%5E%7C%25zz.fppi");
    let mut client = Client::start(&workspace);
    client.open(&uri, host);
    assert_eq!(client.diagnostics(&uri), []);
    let workers = client.workers();
    let references = |uri: &str, line, character| {
        let mut params = position(uri, line, character);
        params["context"] = json!({"includeDeclaration": true});
        params
    };

    let definition = client.request("textDocument/definition", position(&uri, 3, 15));
    assert_eq!(definition["result"]["uri"], included, "{definition}");
    let uses = client.request("textDocument/references", references(&included, 0, 9));
    assert_eq!(uses["result"][0]["uri"], uri, "{uses}");
    let hover = client.request("textDocument/hover", position(&uri, 3, 15));
    assert_eq!(hover["result"]["contents"]["value"], "(Constant) M.a = 1");
    let elements = client.request("fpp/diagramElements", json!({"uri": included}));
    assert!(elements.get("error").is_none(), "{elements}");

    for name in [
        "not a uri",
        "file:///a b/x.fpp",
        "file:///a/[x^|].fpp",
        "file:///a/%zz.fpp",
        "http://[::1/x.fpp",
        "%",
    ] {
        client.open(name, host);
        for (method, params) in [
            ("textDocument/definition", position(name, 3, 15)),
            ("textDocument/references", references(name, 3, 9)),
            ("textDocument/hover", position(name, 3, 15)),
            ("fpp/diagramElements", json!({"uri": name})),
        ] {
            let response = client.answer(method, params);
            assert_eq!(
                response["error"]["code"], -32602,
                "{name} {method}: {response}"
            );
        }
    }
    // Names that are URI references, with no file behind them
    for name in [
        "",
        "x.fpp",
        "untitled:Untitled-1",
        "file:///no/such/a%20b.fpp",
    ] {
        client.open(name, host);
        for (method, params) in [
            ("textDocument/definition", position(name, 3, 13)),
            ("textDocument/references", references(name, 3, 9)),
            ("textDocument/hover", position(name, 3, 9)),
            ("fpp/diagramElements", json!({"uri": name})),
        ] {
            let response = client.request(method, params);
            assert!(
                response.get("error").is_none(),
                "{name:?} {method}: {response}"
            );
        }
    }
    assert_eq!(client.workers(), workers, "a worker ended");
    client.stop();
}

/// Every element of a file to draw comes with the range of its whole
/// definition, so that an editor finds the innermost one at the cursor.
#[test]
fn the_elements_to_draw_have_the_range_of_their_definition() {
    let text = "\
module M {
  passive component Whole {
    state machine Inner {
      initial enter Off
      state Off
    }
  }
  instance a: Whole base id 0x100
  topology Top {
    instance a
    connections Group {
    }
  }
}
";
    let workspace = Workspace::new(
        "the_elements_to_draw_have_the_range_of_their_definition",
        &[("a.fpp", text)],
    );
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, text);
    assert_eq!(client.diagnostics(&uri), []);
    let elements = client.request("fpp/diagramElements", json!({"uri": uri}));
    let found: Vec<_> = (elements["result"].as_array().unwrap().iter())
        .map(|element| {
            let at = |end: &str| {
                let position = &element["definitionRange"][end];
                (position["line"].as_u64(), position["character"].as_u64())
            };
            (element["name"].as_str().unwrap(), at("start"), at("end"))
        })
        .collect();
    let at = |line, character| (Some(line), Some(character));
    assert_eq!(
        found,
        [
            ("M.Top", at(8, 2), at(12, 3)),
            ("M.Top.Group", at(10, 4), at(11, 5)),
            ("M.Whole", at(1, 2), at(6, 3)),
            ("M.Whole.Inner", at(2, 4), at(5, 5)),
        ]
    );
}
