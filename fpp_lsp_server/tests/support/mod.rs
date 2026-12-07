//! A minimal LSP client that drives the `fpp_lsp_server` binary over stdio.
#![allow(dead_code)]

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, Command, ExitStatus, Stdio};
use std::sync::mpsc::{Receiver, RecvTimeoutError, channel};
use std::time::{Duration, Instant};

use serde_json::{Value, json};

const TIMEOUT: Duration = Duration::from_secs(120);

/// A scratch workspace; removed when dropped.
pub struct Workspace(PathBuf);

impl Workspace {
    /// A new directory with `files` (path relative to the root, content).
    /// A `.fpp-lsp` that scans the whole workspace is added unless given.
    pub fn new(name: &str, files: &[(&str, &str)]) -> Workspace {
        let root = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
        let _ = std::fs::remove_dir_all(&root);
        std::fs::create_dir_all(&root).unwrap();
        // The server reports the paths it resolved
        let workspace = Workspace(root.canonicalize().unwrap());
        if !files.iter().any(|(name, _)| *name == ".fpp-lsp") {
            workspace.write(".fpp-lsp", "scanWorkspace: true\n");
        }
        for (name, text) in files {
            workspace.write(name, text);
        }
        workspace
    }

    pub fn path(&self, name: &str) -> PathBuf {
        self.0.join(name)
    }

    pub fn root_uri(&self) -> String {
        format!("file://{}", self.0.display())
    }

    pub fn uri(&self, name: &str) -> String {
        format!("{}/{name}", self.root_uri())
    }

    pub fn write(&self, name: &str, text: &str) {
        let path = self.path(name);
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(path, text).unwrap();
    }

    pub fn remove(&self, name: &str) {
        std::fs::remove_file(self.path(name)).unwrap();
    }
}

impl Drop for Workspace {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

/// One diagnostic: (start line, start column, end line, end column, message).
pub type Diagnostic = (u64, u64, u64, u64, String);

/// A running server. Killed when dropped, so a failed test leaves no process.
pub struct Client {
    child: Child,
    stdin: Option<ChildStdin>,
    messages: Receiver<Value>,
    next_id: u64,
    /// The latest diagnostics published for each URI
    diagnostics: HashMap<String, Vec<Diagnostic>>,
    /// The texts of the `window/showMessage` notifications
    shown: Vec<String>,
    /// The errors that answer no request (their `id` is null)
    rejected: Vec<Value>,
}

impl Client {
    /// Start the server without initializing it.
    pub fn spawn() -> Client {
        Client::spawn_with(&[], &[])
    }

    /// Start the server with more `flags` and `variables` of the environment.
    pub fn spawn_with(flags: &[&str], variables: &[(&str, &str)]) -> Client {
        let mut child = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_server"))
            .arg("--stdio")
            .args(flags)
            .envs(variables.iter().copied())
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .spawn()
            .unwrap();
        let stdin = child.stdin.take();
        let mut stdout = BufReader::new(child.stdout.take().unwrap());
        let (sender, messages) = channel();
        std::thread::spawn(move || {
            while let Some(message) = read_message(&mut stdout) {
                if sender.send(message).is_err() {
                    break;
                }
            }
        });
        Client {
            child,
            stdin,
            messages,
            next_id: 0,
            diagnostics: HashMap::new(),
            shown: vec![],
            rejected: vec![],
        }
    }

    /// Start the server on `workspace` and wait until it has indexed it.
    pub fn start(workspace: &Workspace) -> Client {
        Client::start_with(workspace, json!({}))
    }

    /// Start the server on `workspace` for a client with `capabilities`, and
    /// wait until it has indexed the workspace.
    pub fn start_with(workspace: &Workspace, capabilities: Value) -> Client {
        Client::initialize(Client::spawn(), workspace, capabilities)
    }

    /// Initialize the spawned `client` on `workspace` and wait until the
    /// server has indexed it.
    pub fn initialize(mut client: Client, workspace: &Workspace, capabilities: Value) -> Client {
        let root = workspace.root_uri();
        let result = client.request(
            "initialize",
            json!({
                "processId": null,
                "rootUri": root,
                "workspaceFolders": [{"uri": root, "name": "test"}],
                "capabilities": capabilities,
            }),
        );
        assert!(
            result.get("result").is_some(),
            "initialize failed: {result}"
        );
        client.notify("initialized", json!({}));
        client.sync();
        client
    }

    /// Write bytes to the server as they are.
    pub fn send_raw(&mut self, bytes: &[u8]) {
        let stdin = self.stdin.as_mut().expect("stdin is closed");
        // The server may have exited already, which the test then observes
        let _ = stdin.write_all(bytes).and_then(|()| stdin.flush());
    }

    fn send(&mut self, message: Value) {
        let body = message.to_string();
        self.send_raw(format!("Content-Length: {}\r\n\r\n{body}", body.len()).as_bytes());
    }

    pub fn notify(&mut self, method: &str, params: Value) {
        self.send(json!({"jsonrpc": "2.0", "method": method, "params": params}));
    }

    /// Send a request without waiting for the response; returns its id.
    pub fn request_async(&mut self, method: &str, params: Value) -> u64 {
        self.next_id += 1;
        self.send(
            json!({"jsonrpc": "2.0", "id": self.next_id, "method": method, "params": params}),
        );
        self.next_id
    }

    /// The response to request `id`. Panics if the server exits or is silent.
    pub fn wait(&mut self, id: u64) -> Value {
        let deadline = Instant::now() + TIMEOUT;
        loop {
            let left = deadline.saturating_duration_since(Instant::now());
            let message = match self.messages.recv_timeout(left) {
                Ok(message) => message,
                Err(RecvTimeoutError::Timeout) => panic!("no response to request {id}"),
                Err(RecvTimeoutError::Disconnected) => {
                    panic!("the server exited before answering request {id}")
                }
            };
            if message.get("method").is_none() {
                if message["id"] == json!(id) {
                    return message;
                }
                if message["id"].is_null() {
                    self.rejected.push(message["error"].clone());
                }
            } else if let Some(request) = message.get("id") {
                // A request of the server (progress token, configuration)
                self.send(json!({"jsonrpc": "2.0", "id": request, "result": null}));
            } else if message["method"] == "window/showMessage" {
                let text = message["params"]["message"].as_str().unwrap();
                self.shown.push(text.to_string());
            } else if message["method"] == "textDocument/publishDiagnostics" {
                let params = &message["params"];
                let diagnostics = params["diagnostics"]
                    .as_array()
                    .unwrap()
                    .iter()
                    .map(|d| {
                        let at = |end: &str, field: &str| d["range"][end][field].as_u64().unwrap();
                        (
                            at("start", "line"),
                            at("start", "character"),
                            at("end", "line"),
                            at("end", "character"),
                            d["message"].as_str().unwrap().to_string(),
                        )
                    })
                    .collect();
                self.diagnostics
                    .insert(params["uri"].as_str().unwrap().to_string(), diagnostics);
            }
        }
    }

    /// Send a request and return the whole response (`result` or `error`).
    pub fn request(&mut self, method: &str, params: Value) -> Value {
        let id = self.request_async(method, params);
        self.wait(id)
    }

    /// Wait until the server has done everything it was sent before: let the
    /// queued workspace tasks run, then make a round trip, which brings the
    /// analysis up to date before it is answered.
    pub fn sync(&mut self) {
        std::thread::sleep(Duration::from_millis(400));
        self.request(
            "textDocument/documentSymbol",
            json!({"textDocument": {"uri": "file:///nonexistent.fpp"}}),
        );
    }

    /// The diagnostics of the file `uri` after everything sent so far.
    pub fn diagnostics(&mut self, uri: &str) -> Vec<Diagnostic> {
        self.sync();
        self.diagnostics.get(uri).cloned().unwrap_or_default()
    }

    /// The diagnostics of the file `uri` once they satisfy `accept`. Reloading
    /// a workspace takes several tasks of the server, so its outcome is
    /// awaited; this gives up after a minute and returns what there is.
    pub fn diagnostics_when(
        &mut self,
        uri: &str,
        accept: impl Fn(&[Diagnostic]) -> bool,
    ) -> Vec<Diagnostic> {
        for _ in 0..150 {
            let diagnostics = self.diagnostics(uri);
            if accept(&diagnostics) {
                return diagnostics;
            }
        }
        self.diagnostics(uri)
    }

    /// The messages the server asked the editor to show so far.
    pub fn messages_shown(&mut self) -> Vec<String> {
        self.sync();
        self.shown.clone()
    }

    /// The errors received so far that answer no request: what the server
    /// says to a frame that it cannot read as a message.
    pub fn rejected(&mut self) -> Vec<Value> {
        self.sync();
        std::mem::take(&mut self.rejected)
    }

    pub fn open(&mut self, uri: &str, text: &str) {
        self.notify(
            "textDocument/didOpen",
            json!({"textDocument": {"uri": uri, "languageId": "fpp", "version": 1, "text": text}}),
        );
    }

    /// Replace the whole text of an open document.
    pub fn change(&mut self, uri: &str, version: u64, text: &str) {
        self.notify(
            "textDocument/didChange",
            json!({"textDocument": {"uri": uri, "version": version}, "contentChanges": [{"text": text}]}),
        );
    }

    /// Replace the range (start line, start column, end line, end column).
    pub fn edit(&mut self, uri: &str, version: u64, range: (u32, u32, u32, u32), text: &str) {
        let (start_line, start_col, end_line, end_col) = range;
        self.notify(
            "textDocument/didChange",
            json!({"textDocument": {"uri": uri, "version": version}, "contentChanges": [{
                "range": {
                    "start": {"line": start_line, "character": start_col},
                    "end": {"line": end_line, "character": end_col},
                },
                "text": text,
            }]}),
        );
    }

    /// Tell the server that files were created (1), changed (2) or deleted (3).
    pub fn watched(&mut self, changes: &[(&str, u8)]) {
        let changes: Vec<Value> = changes
            .iter()
            .map(|(uri, kind)| json!({"uri": uri, "type": kind}))
            .collect();
        self.notify(
            "workspace/didChangeWatchedFiles",
            json!({"changes": changes}),
        );
    }

    /// Close the input of the server.
    pub fn close_stdin(&mut self) {
        self.stdin = None;
    }

    /// The exit status, or `None` if the server is still running after 20 s.
    pub fn wait_exit(&mut self) -> Option<ExitStatus> {
        let deadline = Instant::now() + Duration::from_secs(20);
        while Instant::now() < deadline {
            if let Some(status) = self.child.try_wait().unwrap() {
                return Some(status);
            }
            std::thread::sleep(Duration::from_millis(20));
        }
        None
    }

    /// `shutdown` and `exit`; asserts that the server exits with status 0.
    pub fn stop(mut self) {
        let response = self.request("shutdown", Value::Null);
        assert!(
            response.get("error").is_none(),
            "shutdown failed: {response}"
        );
        self.notify("exit", Value::Null);
        let status = self.wait_exit().expect("the server did not exit");
        assert!(status.success(), "the server exited with {status}");
    }

    /// The resident memory of the server in kilobytes (Linux only).
    pub fn rss_kb(&self) -> Option<u64> {
        let status = std::fs::read_to_string(format!("/proc/{}/status", self.child.id())).ok()?;
        let line = status.lines().find(|line| line.starts_with("VmRSS:"))?;
        line.split_whitespace().nth(1)?.parse().ok()
    }
}

impl Drop for Client {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

fn read_message(input: &mut impl BufRead) -> Option<Value> {
    let mut length = None;
    loop {
        let mut line = String::new();
        if input.read_line(&mut line).ok()? == 0 {
            return None;
        }
        let line = line.trim();
        if line.is_empty() {
            break;
        }
        if let Some(value) = line.strip_prefix("Content-Length:") {
            length = value.trim().parse::<usize>().ok();
        }
    }
    let mut body = vec![0; length?];
    input.read_exact(&mut body).ok()?;
    serde_json::from_slice(&body).ok()
}
