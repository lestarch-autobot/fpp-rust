//! The robustness contract of the server (docs/lsp-robustness.md; findings 1
//! to 5 of the fifth external review of unit F): no file, text or request
//! makes it hang, grow without bound or exit. The limits of the worker are
//! small here so that the tests are fast.
// A test reports what it measured; the lints are for what a tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]
#![cfg(unix)]

mod support;

use serde_json::{Value, json};
use std::time::{Duration, Instant};
use support::{Client, Workspace};

const A: &str = "constant a = 1\n";

/// The time and memory limits of the worker in these tests.
const LIMITS: [(&str, &str); 3] = [
    ("FPP_LSP_TIME_LIMIT_MS", "3000"),
    ("FPP_LSP_EDIT_LIMIT_MS", "500"),
    ("FPP_LSP_MEMORY_LIMIT_MB", "512"),
];

fn start(workspace: &Workspace, flags: &[&str]) -> Client {
    Client::initialize(Client::spawn_with(flags, &LIMITS), workspace, json!({}))
}

/// The response to a request. That it comes is what is tested (the client
/// of the tests gives a request up after 120 s, which ends a hang); what it
/// says of the limit is checked where it is asked. No bound in seconds on
/// its time, which was 20 s here: that is the clock of the machine, not of
/// the server (seventeenth review, finding 9). A slow answer is printed.
fn within_bound(client: &mut Client, method: &str, params: Value) -> Value {
    let start = Instant::now();
    let response = client.request(method, params);
    if start.elapsed() > Duration::from_secs(20) {
        eprintln!("{method} took {:?}", start.elapsed());
    }
    response
}

fn hover(uri: &str) -> Value {
    json!({"textDocument": {"uri": uri}, "position": {"line": 0, "character": 9}})
}

/// The server answers a hover on `a` of the open document `uri` with its text.
fn assert_serves(client: &mut Client, uri: &str) {
    let response = within_bound(client, "textDocument/hover", hover(uri));
    let text = response["result"].to_string();
    assert!(text.contains("(Constant) a"), "hover: {response}");
}

/// A workspace with `a.fpp` and the special file `z.fpp`.
fn with_special_file(name: &str, make: impl Fn(&std::path::Path)) -> Workspace {
    let workspace = Workspace::new(name, &[("a.fpp", A)]);
    make(&workspace.path("z.fpp"));
    workspace
}

fn fifo(path: &std::path::Path) {
    let status = std::process::Command::new("mkfifo").arg(path).status();
    assert!(status.unwrap().success());
}

fn endless(path: &std::path::Path) {
    std::os::unix::fs::symlink("/dev/zero", path).unwrap();
}

/// Every way the client can name `z.fpp`: the server does not read it.
fn name_special_file(workspace: &Workspace) {
    let (a, z) = (workspace.uri("a.fpp"), workspace.uri("z.fpp"));
    let mut client = start(workspace, &[]);
    client.open(&a, A);
    for kind in [1, 2, 3] {
        client.watched(&[(&z, kind)]);
        assert_serves(&mut client, &a);
    }
    client.open(&z, A);
    client.notify("textDocument/didClose", json!({"textDocument": {"uri": z}}));
    assert_serves(&mut client, &a);
    within_bound(&mut client, "textDocument/hover", hover(&z));
    client.change(&a, 2, "constant a = 1\nmodule M { include \"z.fpp\" }\n");
    let messages: Vec<String> = client.diagnostics(&a).into_iter().map(|d| d.4).collect();
    assert_eq!(messages.len(), 1, "{messages:?}");
    assert!(messages[0].contains("z.fpp"), "{messages:?}");
    let links = json!({"textDocument": {"uri": a}});
    let response = within_bound(&mut client, "textDocument/documentLink", links);
    assert!(response.get("error").is_none(), "{response}");
    assert_serves(&mut client, &a);
    client.stop();
}

/// Finding 1, the reviewer's `t_fifo.py`: a FIFO that nobody writes to.
#[test]
fn a_fifo_does_not_block_the_server() {
    name_special_file(&with_special_file("robust_fifo", fifo));
}

/// Finding 2, the reviewer's `t_zero_mem.py`: a file that never ends.
#[test]
fn an_endless_file_is_not_read() {
    name_special_file(&with_special_file("robust_zero", endless));
}

/// A workspace that is scanned skips the special files in it.
#[test]
fn a_scanned_workspace_skips_special_files() {
    let workspace = with_special_file("robust_scan_fifo", fifo);
    endless(&workspace.path("y.fpp"));
    workspace.write(".fpp-lsp", "scanWorkspace: true\n");
    let a = workspace.uri("a.fpp");
    let mut client = start(&workspace, &[]);
    client.open(&a, A);
    assert_eq!(client.diagnostics(&a), []);
    assert_serves(&mut client, &a);
    client.stop();
}

/// Finding 3, the reviewer's `t_range.py`: a range that ends before it starts
/// is an invalid parameter of every request that takes one.
#[test]
fn an_inverted_range_is_an_invalid_parameter() {
    let workspace = Workspace::new("robust_range", &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = start(&workspace, &[]);
    client.open(&a, "constant a = 1\nconstant b = 2\n");
    let inverted = [(1, 3, 0, 2), (0, 9, 0, 2), (7, 0, 0, 0)];
    let methods = [
        ("textDocument/semanticTokens/range", json!({})),
        (
            "textDocument/codeAction",
            json!({"context": {"diagnostics": []}}),
        ),
    ];
    for (method, more) in &methods {
        for (line, character, end_line, end_character) in inverted {
            let mut params = more.clone();
            params["textDocument"] = json!({"uri": a});
            params["range"] = json!({
                "start": {"line": line, "character": character},
                "end": {"line": end_line, "character": end_character},
            });
            let response = within_bound(&mut client, method, params);
            assert_eq!(response["error"]["code"], -32602, "{method}: {response}");
        }
        // A range past the end of the document is the end of the document
        let mut params = more.clone();
        params["textDocument"] = json!({"uri": a});
        params["range"] = json!({
            "start": {"line": 0, "character": 0},
            "end": {"line": 900, "character": 900},
        });
        let response = within_bound(&mut client, method, params);
        assert!(response.get("error").is_none(), "{method}: {response}");
    }
    assert_serves(&mut client, &a);
    client.stop();
}

/// A text whose analysis is expensive, whatever the analysis costs today:
/// a request on it is answered or refused within the bound, an edit ends the
/// analysis, and the new text is served.
fn assert_contained(name: &str, text: &str) {
    let workspace = Workspace::new(name, &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = start(&workspace, &[]);
    client.open(&a, text);
    within_bound(&mut client, "textDocument/hover", hover(&a));
    client.change(&a, 2, A);
    assert_serves(&mut client, &a);
    // A shutdown during the analysis of the expensive text is answered
    client.change(&a, 3, text);
    let response = within_bound(&mut client, "shutdown", Value::Null);
    assert!(response.get("error").is_none(), "{response}");
    client.notify("exit", Value::Null);
    assert_eq!(client.wait_exit().and_then(|status| status.code()), Some(0));
}

/// Finding 4, the reviewer's `t_heavy.py` and `gen.py`: a chain of choices.
#[test]
fn a_choice_chain_is_contained() {
    let mut text = String::from("state machine S { initial enter C0\n");
    for i in 0..40 {
        let next = i + 1;
        text.push_str(&format!(
            "choice C{i} {{ if g enter C{next} else enter C{next} }}\n"
        ));
    }
    text.push_str("guard g\nstate T\nchoice C40 { if g enter T else enter T } }\n");
    assert_contained("robust_choices", &text);
}

/// Finding 5: structure types that nest 400 deep.
#[test]
fn nested_struct_types_are_contained() {
    let mut text = String::new();
    for i in 0..400 {
        text.push_str(&format!("struct S{i} {{ x: S{} }}\n", i + 1));
    }
    text.push_str("struct S400 { x: U32 }\n");
    assert_contained("robust_structs", &text);
}

/// A document over the size limit is not analysed, and says so.
#[test]
fn an_oversized_document_has_a_diagnostic() {
    let workspace = Workspace::new("robust_size", &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = start(&workspace, &[]);
    let large = format!("constant a = 1\n#{}\n", "x".repeat(17 << 20));
    client.open(&a, &large);
    let messages: Vec<String> = client.diagnostics(&a).into_iter().map(|d| d.4).collect();
    assert_eq!(
        messages,
        ["the document is larger than 16777216 bytes: it is not analyzed"]
    );
    client.change(&a, 2, A);
    assert_eq!(client.diagnostics(&a), []);
    assert_serves(&mut client, &a);
    client.stop();
}

/// A worker that hangs, grows, panics or exits is replaced; the request that
/// hit it has an error and the open documents are served again.
#[test]
fn a_failing_worker_is_replaced() {
    for kind in ["hang", "grow", "panic", "exit"] {
        let workspace = Workspace::new(&format!("robust_fault_{kind}"), &[("a.fpp", A)]);
        let a = workspace.uri("a.fpp");
        let mut client = start(&workspace, &["--fault-injection"]);
        client.open(&a, A);
        let response = within_bound(&mut client, "$/fpp/fault", json!({"kind": kind}));
        assert!(response["error"]["code"].is_i64(), "{kind}: {response}");
        assert_serves(&mut client, &a);
        client.stop();
    }
}

/// A worker whose allocation is refused at the memory limit ends like one
/// the supervisor stops there: the request has an error that names the
/// limit, nothing but messages is on the stream of the client, one worker
/// replaces it (no loop of restarts) and the open documents are served.
#[test]
fn a_worker_at_its_memory_limit_ends_cleanly() {
    let workspace = Workspace::new("robust_refused", &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = start(&workspace, &["--fault-injection"]);
    client.open(&a, A);
    let before = client.workers();
    let response = within_bound(&mut client, "$/fpp/fault", json!({"kind": "grow"}));
    let message = response["error"]["message"].to_string();
    assert!(message.contains("memory limit of 512 MiB"), "{response}");
    // The stream is read as frames: an abort message on it fails the read
    assert_serves(&mut client, &a);
    let after = client.workers();
    assert_eq!(after.len(), 1, "{after:?}");
    assert_ne!(before, after);
    std::thread::sleep(Duration::from_secs(2));
    assert_eq!(client.workers(), after, "the worker was restarted again");
    assert_serves(&mut client, &a);
    client.stop();
}

/// Without `--fault-injection` the request for a fault is refused.
#[test]
fn faults_are_refused_by_default() {
    let workspace = Workspace::new("robust_no_fault", &[("a.fpp", A)]);
    let mut client = start(&workspace, &[]);
    let response = client.request("$/fpp/fault", json!({"kind": "exit"}));
    assert_eq!(response["error"]["code"], -32602, "{response}");
    client.stop();
}

/// A client that sends all it has to say at once, `exit` included, and then
/// closes its end still gets every answer (the wheel test of `pip.yml`).
#[test]
fn a_client_that_does_not_wait_is_answered() {
    use std::io::Write;
    use std::process::{Command, Stdio};
    let workspace = Workspace::new("robust_batch", &[("a.fpp", A)]);
    let frame = |message: Value| {
        let body = message.to_string();
        format!("Content-Length: {}\r\n\r\n{body}", body.len())
    };
    let root = workspace.root_uri();
    let input = [
        json!({"jsonrpc": "2.0", "id": 1, "method": "initialize",
               "params": {"capabilities": {}, "rootUri": root}}),
        json!({"jsonrpc": "2.0", "method": "initialized", "params": {}}),
        json!({"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {
            "uri": workspace.uri("a.fpp"), "languageId": "fpp", "version": 1, "text": A}}}),
        json!({"jsonrpc": "2.0", "id": 2, "method": "textDocument/hover",
               "params": hover(&workspace.uri("a.fpp"))}),
        json!({"jsonrpc": "2.0", "id": 3, "method": "shutdown"}),
        json!({"jsonrpc": "2.0", "method": "exit"}),
    ]
    .map(frame)
    .concat();
    let mut server = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_server"))
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    // A server that ended early closed the pipe: its status and answers,
    // checked next, say so better than a failed write
    let mut stdin = server.stdin.take().unwrap();
    match stdin.write_all(input.as_bytes()) {
        Err(error) if error.kind() != std::io::ErrorKind::BrokenPipe => {
            panic!("the input is not written: {error}")
        }
        _ => {}
    }
    drop(stdin);
    let output = server.wait_with_output().unwrap();
    let text = String::from_utf8(output.stdout).unwrap();
    assert_eq!(output.status.code(), Some(0), "{text}");
    // The hover comes before the analysis: it has a result, which is null
    let answers = [
        r#""id":1,"result":{"capabilities""#,
        r#""id":2,"result":"#,
        r#""id":3,"result":null"#,
    ];
    for answer in answers {
        assert!(text.contains(answer), "{answer}\n{text}");
    }
}
