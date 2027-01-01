//! No request makes a handler panic (finding 1 of the eighth external review
//! of unit B): every kind of request the server registers, on every model of
//! the reference tests of `fpp-check`, `fpp-to-cpp`, `fpp-to-dict` and
//! `fpp-to-layout` (valid and erroneous ones) and on models that use a name
//! of the wrong kind, at positions spread over the text.
//!
//! A panic of a handler is the response `internal error: the request handler
//! panicked` (`dispatcher.rs`); a panic of the analysis ends the worker, which
//! the supervisor replaces. The test fails on either. The kinds of request
//! are read from `src/request.rs` and `src/notification.rs`, so a kind that
//! is added there fails the test until it is sent here.
#![cfg(unix)]

mod support;

use serde_json::{Value, json};
use std::collections::BTreeSet;
use std::path::{Path, PathBuf};
use support::{Client, Workspace};

/// The positions of a document at which the requests of a position are sent
const POSITIONS: usize = 8;

/// Uses of a name of another kind than the one the place asks for, and
/// members that are no model at all
const WRONG_KINDS: &[&str] = &[
    "constant c = 1\nexpand c {}\n",
    "module M { constant c = 1 }\nexpand M {}\ntopology T { instance M }\n",
    "port P\npassive component C { sync input port p: C }\ninstance i: P base id 1\n",
    "state machine S\ntopology T { instance S\n connections G { S.a -> S.b } }\n",
    "module template T(constant x: U32) { array A = [x] U32 }\nexpand T(A) {}\ntype X = T\n",
    "active component C { state machine instance s: C\n event e severity C }\n",
    "enum E { a }\nstruct S { x: E.a }\narray A = [E] S\nconstant k = S\n",
    "topology T { import T\n instance T\n connections G { T.T -> T.T } }\n",
    "state machine M { initial enter S\n state S { on s enter M }\n choice S { if g enter S else enter S } }\n",
    "interface I { import I }\npassive component C { import C\n import I }\n",
    "",
    "{{{{ ]]]] \"",
    "module",
];

fn fpp_files(directory: &Path, into: &mut Vec<PathBuf>) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            fpp_files(&path, into);
        } else if path.extension().is_some_and(|e| e == "fpp") {
            into.push(path);
        }
    }
}

/// (name, text) of every model
fn models() -> Vec<(String, String)> {
    let tools = Path::new(env!("CARGO_MANIFEST_DIR")).join("../reference/fpp/compiler/tools");
    let mut paths = Vec::new();
    for tool in ["fpp-check", "fpp-to-cpp", "fpp-to-dict", "fpp-to-layout"] {
        fpp_files(&tools.join(tool).join("test"), &mut paths);
    }
    paths.sort();
    assert!(paths.len() > 900, "the reference is not checked out");
    let mut models: Vec<(String, String)> = paths
        .iter()
        .filter_map(|path| {
            Some((
                path.display().to_string(),
                std::fs::read_to_string(path).ok()?,
            ))
        })
        .collect();
    // Ninth review, finding 3: the models on which the generator of the
    // reference ends with an exception, and each without one of its lines
    let crashes = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/supplemental/fpp-to-cpp");
    let mut paths = Vec::new();
    for entry in std::fs::read_dir(&crashes)
        .expect("the supplemental tests")
        .flatten()
    {
        if entry
            .file_name()
            .to_string_lossy()
            .starts_with("r5b_site_sm_dup_")
        {
            fpp_files(&entry.path(), &mut paths);
        }
    }
    paths.sort();
    assert_eq!(paths.len(), 9, "{paths:?}");
    for path in paths {
        let name = path.display().to_string();
        let text = std::fs::read_to_string(&path).expect("the model is read");
        let lines: Vec<&str> = text.lines().collect();
        for left_out in 0..lines.len() {
            let mut mutant = lines.clone();
            mutant.remove(left_out);
            models.push((
                format!("{name} without line {}", left_out + 1),
                mutant.join("\n"),
            ));
        }
        models.push((name, text));
    }
    for (index, text) in WRONG_KINDS.iter().enumerate() {
        models.push((format!("wrong kind {index}"), text.to_string()));
    }
    models
}

/// The names `X` of `.on…::<…X>(` in a source file of the server
fn registered(source: &str) -> BTreeSet<String> {
    let mut kinds = BTreeSet::new();
    for line in source.lines() {
        let line = line.trim();
        if !line.starts_with(".on") {
            continue;
        }
        let (Some(start), Some(end)) = (line.find("::<"), line.find(">(")) else {
            panic!("{line}")
        };
        let kind = &line[start + 3..end];
        kinds.insert(kind.rsplit("::").next().unwrap().to_string());
    }
    kinds
}

/// Up to [`POSITIONS`] positions (line, UTF-16 column) spread over `text`,
/// with its end and a position after it
fn positions(text: &str) -> Vec<(u32, u32)> {
    let mut all = vec![(0, 0)];
    let (mut line, mut column) = (0, 0);
    for c in text.chars() {
        if c == '\n' {
            line += 1;
            column = 0;
        } else {
            column += c.len_utf16() as u32;
        }
        all.push((line, column));
    }
    let step = all.len().div_ceil(POSITIONS).max(1);
    let mut chosen: Vec<(u32, u32)> = all.iter().copied().step_by(step).collect();
    chosen.push(*all.last().unwrap());
    chosen.push((line + 5, 80));
    chosen
}

struct Sweep {
    client: Client,
    sent: BTreeSet<&'static str>,
    requests: usize,
    panics: Vec<String>,
}

impl Sweep {
    /// Send the request of `kind` and return its result
    fn request(&mut self, model: &str, kind: &'static str, method: &str, params: Value) -> Value {
        self.sent.insert(kind);
        self.requests += 1;
        let response = self.client.answer(method, params.clone());
        // A panic of a handler is the internal error of the protocol
        // (`dispatcher.rs`); an element that has no diagram is refused with
        // a message that may hold the words of the reference
        if response["error"]["code"] == json!(-32603)
            || response["error"]["message"]
                .to_string()
                .contains("panicked")
        {
            self.panics
                .push(format!("{model}: {method} {params}: {}", response["error"]));
        }
        response["result"].clone()
    }

    fn notify(&mut self, kind: &'static str, method: &str, params: Value) {
        self.sent.insert(kind);
        self.client.notify(method, params);
    }

    fn model(&mut self, uri: &str, name: &str, text: &str) {
        let document = json!({"uri": uri});
        self.notify(
            "DidOpenTextDocument",
            "textDocument/didOpen",
            json!({"textDocument": {"uri": uri, "languageId": "fpp", "version": 1, "text": text}}),
        );
        let whole = json!({"textDocument": document});
        let tokens = self.request(
            name,
            "SemanticTokensFullRequest",
            "textDocument/semanticTokens/full",
            whole.clone(),
        );
        self.request(
            name,
            "SemanticTokensFullDeltaRequest",
            "textDocument/semanticTokens/full/delta",
            json!({"textDocument": document, "previousResultId": tokens["resultId"].as_str().unwrap_or("0")}),
        );
        self.request(
            name,
            "FoldingRangeRequest",
            "textDocument/foldingRange",
            whole.clone(),
        );
        let links = self.request(
            name,
            "DocumentLinkRequest",
            "textDocument/documentLink",
            whole.clone(),
        );
        for link in links.as_array().into_iter().flatten() {
            self.request(
                name,
                "DocumentLinkResolve",
                "documentLink/resolve",
                link.clone(),
            );
        }
        let options = json!({"tabSize": 2, "insertSpaces": true});
        self.request(
            name,
            "Formatting",
            "textDocument/formatting",
            json!({"textDocument": document, "options": options}),
        );
        self.notify("DumpSyntaxTree", "fpp/dumpSyntaxTree", document.clone());

        let elements = self.request(
            name,
            "DiagramElements",
            "fpp/diagramElements",
            document.clone(),
        );
        let mut names: Vec<Value> = elements
            .as_array()
            .into_iter()
            .flatten()
            .map(|element| element["name"].clone())
            .collect();
        // Names that are no element, and one of another kind
        names.extend([json!(""), json!("."), json!("no.such.element"), json!("T.")]);
        for element in &names {
            for kind in ["component", "topology", "connectionGroup", "stateMachine"] {
                for (hide, mode) in [(false, "uml"), (true, "flattened")] {
                    self.request(
                        name,
                        "Diagram",
                        "fpp/diagram",
                        json!({"kind": kind, "name": element, "hideUnusedPorts": hide, "transitionActionMode": mode}),
                    );
                }
            }
        }

        let positions = positions(text);
        for (index, &(line, character)) in positions.iter().enumerate() {
            let position = json!({"line": line, "character": character});
            let at = json!({"textDocument": document, "position": position});
            self.request(name, "HoverRequest", "textDocument/hover", at.clone());
            self.request(
                name,
                "GotoDefinition",
                "textDocument/definition",
                at.clone(),
            );
            self.request(name, "Completion", "textDocument/completion", at.clone());
            self.request(
                name,
                "References",
                "textDocument/references",
                json!({"textDocument": document, "position": position, "context": {"includeDeclaration": index % 2 == 0}}),
            );
            let (end_line, end_character) = positions[(index + 1).min(positions.len() - 1)];
            let range =
                json!({"start": position, "end": {"line": end_line, "character": end_character}});
            self.request(
                name,
                "SemanticTokensRangeRequest",
                "textDocument/semanticTokens/range",
                json!({"textDocument": document, "range": range}),
            );
            self.request(
                name,
                "CodeActionRequest",
                "textDocument/codeAction",
                json!({"textDocument": document, "range": range, "context": {"diagnostics": []}}),
            );
        }
        // The text cut in the middle: a model with a syntax error
        let half = text
            .char_indices()
            .nth(text.chars().count() / 2)
            .map_or(0, |(at, _)| at);
        self.notify(
            "DidChangeTextDocument",
            "textDocument/didChange",
            json!({"textDocument": {"uri": uri, "version": 2}, "contentChanges": [{"text": &text[..half]}]}),
        );
        self.request(
            name,
            "SemanticTokensFullRequest",
            "textDocument/semanticTokens/full",
            whole.clone(),
        );
        self.request(
            name,
            "DiagramElements",
            "fpp/diagramElements",
            document.clone(),
        );
        self.notify("DidCloseTextDocument", "textDocument/didClose", whole);
    }
}

#[test]
fn no_request_on_any_model_panics() {
    let workspace = Workspace::new("sweep", &[("a.fpp", "constant a = 1\n")]);
    // An instrumented server writes a coverage profile per process, more
    // than a megabyte each, and the sweep starts thousands of workers: they
    // share a few profiles, merged
    let profile = std::env::var("LLVM_PROFILE_FILE").map(|file| file.replace("%p", "sweep"));
    let variables: Vec<(&str, &str)> = profile
        .iter()
        .map(|file| ("LLVM_PROFILE_FILE", file.as_str()))
        .collect();
    let client = Client::initialize(Client::spawn_with(&[], &variables), &workspace, json!({}));
    let workers = client.workers();
    let mut sweep = Sweep {
        client,
        sent: BTreeSet::new(),
        requests: 0,
        panics: Vec::new(),
    };
    let models = models();
    for (index, (name, text)) in models.iter().enumerate() {
        let uri = workspace.uri(&format!("m{index}.fpp"));
        sweep.model(&uri, name, text);
    }

    // The requests and notifications that are about no document
    let a = workspace.uri("a.fpp");
    sweep.request("", "ReloadWorkspace", "fpp/reloadWorkspace", Value::Null);
    sweep.request("", "SupervisorSync", "$/fpp/sync", Value::Null);
    // Refused: the server was started without --fault-injection
    let refused = sweep.client.answer("$/fpp/fault", json!({"kind": "panic"}));
    assert!(refused["error"]["code"].is_i64(), "{refused}");
    sweep.sent.insert("Fault");
    sweep.notify("SetAnalysis", "$/fpp/analysis", json!({"enabled": false}));
    sweep.notify("SetAnalysis", "$/fpp/analysis", json!({"enabled": true}));
    sweep.notify(
        "DidChangeWatchedFiles",
        "workspace/didChangeWatchedFiles",
        json!({"changes": [{"uri": a, "type": 2}]}),
    );
    sweep.request(
        "",
        "HoverRequest",
        "textDocument/hover",
        json!({"textDocument": {"uri": a}, "position": {"line": 0, "character": 9}}),
    );

    assert!(
        sweep.panics.is_empty(),
        "{} of {} requests panicked:\n{}",
        sweep.panics.len(),
        sweep.requests,
        sweep.panics.join("\n")
    );
    assert_eq!(sweep.client.workers(), workers, "the worker was replaced");
    assert!(sweep.client.messages_shown().is_empty());

    let source = |name: &str| {
        std::fs::read_to_string(Path::new(env!("CARGO_MANIFEST_DIR")).join("src").join(name))
            .unwrap()
    };
    let mut kinds = registered(&source("request.rs"));
    kinds.extend(registered(&source("notification.rs")));
    // They end the server
    kinds.remove("Shutdown");
    kinds.remove("Exit");
    let sent: BTreeSet<String> = sweep.sent.iter().map(|kind| kind.to_string()).collect();
    assert_eq!(kinds, sent, "registered (left) and sent (right)");
    println!("{} requests on {} models", sweep.requests, models.len());
    sweep.client.stop();
}

/// No number of a model decides the memory of a request: the worker has
/// 512 MiB on every model of `tests/model-sizes` (`docs/MODEL-SIZES.md`)
#[test]
fn no_number_of_a_model_ends_the_worker() {
    let directory = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/model-sizes");
    let mut paths = Vec::new();
    fpp_files(&directory, &mut paths);
    paths.sort();
    // The values of `fpp_python/tests/test_model_sizes.py`
    let accepted = std::fs::read_to_string(directory.join("accepted.txt")).expect("the list");
    let largest: BTreeSet<String> = accepted
        .lines()
        .map(|line| format!("{}.fpp", line.replace(' ', "_")))
        .collect();
    paths.retain(|path| {
        let name = path.file_name().unwrap().to_string_lossy().into_owned();
        let value = name.trim_end_matches(".fpp").rsplit('_').next().unwrap();
        largest.contains(&name)
            || !value.bytes().all(|b| b.is_ascii_digit())
            || ["0", "1", "65536", "2147483647"].contains(&value)
    });
    assert!(paths.len() > 180, "{} models", paths.len());
    let workspace = Workspace::new("sweep_sizes", &[("a.fpp", "constant a = 1\n")]);
    let profile = std::env::var("LLVM_PROFILE_FILE").map(|file| file.replace("%p", "sweep"));
    let mut variables: Vec<(&str, &str)> = profile
        .iter()
        .map(|file| ("LLVM_PROFILE_FILE", file.as_str()))
        .collect();
    variables.push(("FPP_LSP_MEMORY_LIMIT_MB", "512"));
    let mut requests = 0;
    let mut diagrams = false;
    // A server per 25 models: a test may use a server for 300 s
    for (chunk, paths) in paths.chunks(25).enumerate() {
        let client = Client::initialize(Client::spawn_with(&[], &variables), &workspace, json!({}));
        let workers = client.workers();
        let mut sweep = Sweep {
            client,
            sent: BTreeSet::new(),
            requests: 0,
            panics: Vec::new(),
        };
        for (index, path) in paths.iter().enumerate() {
            let name = path.file_name().unwrap().to_string_lossy().into_owned();
            let text = std::fs::read_to_string(path).expect("the model is read");
            let uri = workspace.uri(&format!("m{chunk}_{index}.fpp"));
            sweep.model(&uri, &name, &text);
            assert_eq!(
                sweep.client.workers(),
                workers,
                "the worker ended on {name}"
            );
        }
        assert!(
            sweep.panics.is_empty(),
            "{} of {} requests panicked:\n{}",
            sweep.panics.len(),
            sweep.requests,
            sweep.panics.join("\n")
        );
        assert_eq!(sweep.client.messages_shown(), Vec::<String>::new());
        requests += sweep.requests;
        diagrams |= sweep.sent.contains("Diagram");
        sweep.client.stop();
    }
    assert!(diagrams);
    println!("{requests} requests on {} models", paths.len());
}

/// `fpp/diagram` draws the cap of ports of `fpp-diagram` and refuses one
/// more with an ordinary error; the worker stays (`docs/MODEL-SIZES.md`)
#[test]
fn a_diagram_request_draws_the_cap_of_ports_and_not_one_more() {
    let workspace = Workspace::new("sweep_cap", &[("a.fpp", "constant a = 1\n")]);
    let variables = [("FPP_LSP_MEMORY_LIMIT_MB", "512")];
    let mut client = Client::initialize(Client::spawn_with(&[], &variables), &workspace, json!({}));
    let workers = client.workers();
    let cap = 1 << 16;
    for (size, drawn) in [(cap - 1, true), (cap, true), (cap + 1, false)] {
        let uri = workspace.uri(&format!("cap{size}.fpp"));
        let text = format!(
            "port P{size}\npassive component C{size} {{\n  output port o: [{size}] P{size}\n}}\n"
        );
        client.notify(
            "textDocument/didOpen",
            json!({"textDocument": {"uri": uri, "languageId": "fpp", "version": 1, "text": text}}),
        );
        let response = client.answer(
            "fpp/diagram",
            json!({"kind": "component", "name": format!("C{size}"), "hideUnusedPorts": false, "transitionActionMode": "uml"}),
        );
        let error = response["error"]["message"].as_str().unwrap_or_default();
        if drawn {
            assert_eq!(response["error"], Value::Null, "{size}");
            assert!(response["result"].to_string().len() > 1 << 20, "{size}");
        } else {
            assert_ne!(response["error"]["code"], json!(-32603), "{size}: {error}");
            assert!(
                error.ends_with(&format!(
                    "has {size} ports with every port array counted by its size: a diagram draws at most {cap}"
                )),
                "{size}: {response}"
            );
        }
        assert_eq!(client.workers(), workers, "the worker ended at {size}");
    }
    assert_eq!(client.messages_shown(), Vec::<String>::new());
    client.stop();
}

/// A valid model with an array of 2^31 - 1 equal elements in the
/// instances of a matched port: their order, by a hash of one step per
/// element, matters only when two connections are unmatched, so no request
/// of the server waits for it (`docs/MODEL-SIZES.md`)
#[test]
fn no_request_waits_for_the_hash_of_a_filled_array() {
    let mut text = String::from(
        "module Fw {\n  port Cmd\n  port CmdReg\n  port CmdResponse\n  port PrmGet\n  port PrmSet\n}\n\
         array A = [2147483647] U8\nport P\npassive component C {\n  param p: A\n  \
         command recv port cmdIn\n  command reg port cmdRegOut\n  command resp port cmdResponseOut\n  \
         param get port prmGet\n  param set port prmSet\n  output port o: [8] P\n  \
         sync input port i: [8] P\n  match o with i\n}\n",
    );
    for k in 0..6 {
        text.push_str(&format!("instance c{k}: C base id {}\n", 0x1000 * (k + 1)));
    }
    text.push_str("topology T {\n");
    for k in 0..6 {
        text.push_str(&format!("  instance c{k}\n"));
    }
    text.push_str("  connections X {\n");
    for k in 1..6 {
        text.push_str(&format!("    c0.o -> c{k}.i\n    c{k}.o -> c0.i\n"));
    }
    text.push_str("  }\n}\n");
    let workspace = Workspace::new("sweep_hash", &[("a.fpp", "constant a = 1\n")]);
    let variables = [("FPP_LSP_MEMORY_LIMIT_MB", "512")];
    let client = Client::initialize(Client::spawn_with(&[], &variables), &workspace, json!({}));
    let workers = client.workers();
    let mut sweep = Sweep {
        client,
        sent: BTreeSet::new(),
        requests: 0,
        panics: Vec::new(),
    };
    // The same model with an array of two elements, before and after: the
    // longer of the two is what the sweep takes with no hash to wait for
    let small = text.replace("[2147483647]", "[2]");
    let mut time = |name: &str, text: &str| {
        let start = std::time::Instant::now();
        sweep.model(&workspace.uri(name), name, text);
        start.elapsed()
    };
    let before = time("small.fpp", &small);
    let taken = time("hash.fpp", &text);
    let without = before.max(time("small.fpp", &small));
    assert!(sweep.sent.contains("Diagram") && sweep.sent.contains("HoverRequest"));
    assert_eq!(sweep.panics, Vec::<String>::new());
    assert_eq!(sweep.client.workers(), workers);
    println!("{} requests in {taken:?}", sweep.requests);
    // One hash of the array alone takes more than two seconds in a
    // release build and more than twenty in a debug build. No bound in
    // seconds (sixteenth review, finding 6): three times the sweep of the
    // small array, and half that hash at least.
    let hash = std::time::Duration::from_secs(if cfg!(debug_assertions) { 20 } else { 2 });
    println!("{without:?} with an array of two elements");
    assert!(
        taken < without.max(hash / 6) * 3,
        "{} requests took {taken:?}, and {without:?} with an array of two elements",
        sweep.requests
    );
    sweep.client.stop();
}
