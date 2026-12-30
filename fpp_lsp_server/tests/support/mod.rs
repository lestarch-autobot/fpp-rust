//! A minimal LSP client that drives the `fpp_lsp_server` binary over stdio.
#![allow(dead_code)]

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, Command, ExitStatus, Stdio};
use std::sync::mpsc::{Receiver, RecvTimeoutError, channel};
use std::sync::{Mutex, Once};
use std::time::{Duration, Instant};

use serde_json::{Value, json};

pub mod limits;

/// How long a client waits for the next message of the server it expects
/// (a hang guard, `limits::guard`)
const TIMEOUT_SECONDS: u64 = 120;

/// How long a server under test may send nothing. It is no bound on the
/// time of a test: the sweep of every model uses one server for more than
/// 300 s on a machine with a load of 25 (seventeenth review, finding 9,
/// where the limit was on the life of the server). A server that is there
/// and has sent nothing for this long hangs, or the test that uses it does.
const SERVER_LIMIT_SECONDS: u64 = 300;

/// The servers of the running tests: name of the test, process, time of
/// its start or of the last message read from it
static SERVERS: Mutex<Vec<(String, u32, Instant)>> = Mutex::new(Vec::new());

/// A server under watch, from its start until this is dropped. One that is
/// there for longer than [`SERVER_LIMIT_SECONDS`] ends the test program, which says
/// which test it was and kills the servers and workers of all its tests: a
/// hang is a failure with a name, not a job that runs into the limit of the
/// machine.
pub struct Watched(u32);

/// A message was read from the server `process`: it does not hang.
pub fn heard(process: u32) {
    let mut servers = SERVERS
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    if let Some(entry) = servers.iter_mut().find(|(_, server, _)| *server == process) {
        entry.2 = Instant::now();
    }
}

/// Puts the server `process` of the test `name` under watch.
pub fn watch(name: &str, process: u32) -> Watched {
    static WATCHDOG: Once = Once::new();
    let entry = (name.to_string(), process, Instant::now());
    SERVERS.lock().unwrap().push(entry);
    WATCHDOG.call_once(|| {
        std::thread::spawn(|| {
            loop {
                std::thread::sleep(Duration::from_secs(1));
                let servers = SERVERS.lock().unwrap();
                let limit = limits::guard(SERVER_LIMIT_SECONDS);
                let late = servers.iter().find(|(_, _, start)| start.elapsed() > limit);
                let Some((name, process, _)) = late else {
                    continue;
                };
                // The program ends, so every server of it goes
                for (_, server, _) in servers.iter() {
                    for process in children(*server).into_iter().chain([*server]) {
                        signal(process, "-KILL");
                    }
                }
                // Written to the stream itself: the output of a test is
                // held back, and lost when the program ends
                let limit = limit.as_secs();
                let _ = writeln!(
                    std::io::stderr(),
                    "\nfpp_lsp_server tests: the server of `{name}` (process {process}) has sent \
                     nothing for more than {limit} s; all servers and their workers are killed. \
                     Tests that were running: {:?}",
                    servers.iter().map(|(name, _, _)| name).collect::<Vec<_>>()
                );
                std::process::exit(1);
            }
        });
    });
    Watched(process)
}

impl Drop for Watched {
    fn drop(&mut self) {
        SERVERS
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
            .retain(|(_, process, _)| *process != self.0);
    }
}

/// The name of the running test, which is the name of its thread
fn test_name() -> String {
    let thread = std::thread::current();
    thread.name().unwrap_or("a test").to_string()
}

/// The processes that `process` has started
pub fn children(process: u32) -> Vec<u32> {
    let output = Command::new("pgrep")
        .args(["-P", &process.to_string()])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&output.stdout);
    text.lines()
        .filter_map(|line| line.trim().parse().ok())
        .collect()
}

/// Sends the signal `name` (as `kill` takes it) to `process`
pub fn signal(process: u32, name: &str) {
    let _ = Command::new("kill")
        .args([name, &process.to_string()])
        .stderr(Stdio::null())
        .status();
}

/// A scratch workspace; removed when dropped.
pub struct Workspace(PathBuf);

impl Workspace {
    /// A new directory with `files` (path relative to the root, content).
    /// A `.fpp-lsp` that scans the whole workspace is added unless given.
    pub fn new(name: &str, files: &[(&str, &str)]) -> Workspace {
        // `FPP_TEST_TREES`: another directory for the trees, one of a
        // file system with a property to test (names that fold)
        let trees = std::env::var_os("FPP_TEST_TREES");
        let trees = trees.as_deref().map(Path::new);
        // The directory is of this process: a second run of the test in
        // another process, at the same time, has its own, and neither
        // empties nor removes this one
        let root = trees
            .unwrap_or(Path::new(env!("CARGO_TARGET_TMPDIR")))
            .join(format!("{name}.{}", std::process::id()));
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
    /// Ends the tests if this server is still there much later
    watched: Watched,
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
    /// The `$/progress` notifications that begin a piece of work: one for
    /// each time the server has read the project
    pub progress_begun: usize,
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
            // A test does not get the memory a user gets: the machine that
            // runs the tests is small. `variables` may set less.
            .env("FPP_LSP_MEMORY_LIMIT_MB", "1024")
            // Nor does it meet the clock of the product, unless it is about
            // it and sets the limits in `variables`
            .env("FPP_LSP_TIME_LIMIT_MS", limits::none_of_the_product())
            .env("FPP_LSP_EDIT_LIMIT_MS", limits::none_of_the_product())
            .envs(variables.iter().copied())
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .spawn()
            .unwrap();
        let stdin = child.stdin.take();
        let mut stdout = BufReader::new(child.stdout.take().unwrap());
        let (sender, messages) = channel();
        let process = child.id();
        std::thread::spawn(move || {
            while let Some(message) = read_message(&mut stdout) {
                heard(process);
                if sender.send(message).is_err() {
                    break;
                }
            }
        });
        Client {
            watched: watch(&test_name(), child.id()),
            child,
            stdin,
            messages,
            next_id: 0,
            diagnostics: HashMap::new(),
            shown: vec![],
            rejected: vec![],
            progress_begun: 0,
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
    pub fn initialize(client: Client, workspace: &Workspace, capabilities: Value) -> Client {
        Client::initialize_at(client, &workspace.root_uri(), capabilities)
    }

    /// Start the server on the folder that the client names `root`, which
    /// may be another name of the folder than its real path
    #[allow(dead_code)]
    pub fn start_at(root: &str) -> Client {
        Client::initialize_at(Client::spawn(), root, json!({}))
    }

    pub fn initialize_at(mut client: Client, root: &str, capabilities: Value) -> Client {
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
        let deadline = Instant::now() + limits::guard(TIMEOUT_SECONDS);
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
            } else if message["method"] == "$/progress" {
                if message["params"]["value"]["kind"] == "begin" {
                    self.progress_begun += 1;
                }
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

    /// Send a request and return the whole response, which is not an
    /// error: a test that goes on after a request that the server refused
    /// has not done what it says. [`Client::answer`] is for a test that
    /// is about the error.
    #[track_caller]
    pub fn request(&mut self, method: &str, params: Value) -> Value {
        let response = self.answer(method, params.clone());
        assert!(
            response.get("error").is_none(),
            "{method} {params} is refused: {response}"
        );
        response
    }

    /// Send a request that has no member `params`, and return the whole
    /// response
    #[allow(dead_code)]
    pub fn request_without_parameters(&mut self, method: &str) -> Value {
        self.next_id += 1;
        self.send(json!({"jsonrpc": "2.0", "id": self.next_id, "method": method}));
        self.wait(self.next_id)
    }

    /// Send a request and return the whole response (`result` or `error`).
    #[allow(dead_code)]
    pub fn answer(&mut self, method: &str, params: Value) -> Value {
        let id = self.request_async(method, params);
        self.wait(id)
    }

    /// Wait until the server has done everything it was sent before, by a
    /// request and not by a time: the supervisor passes what the client
    /// sends on in its order, and the worker takes a message only when no
    /// task is left that an earlier one queued, and brings the analysis up
    /// to date before it answers a request (`GlobalState::main_loop`,
    /// `on_message`). So the answer comes after every event before it.
    pub fn sync(&mut self) {
        // A request that the server does not have: its answer, an error,
        // comes after everything before it
        self.answer(
            "textDocument/documentSymbol",
            json!({"textDocument": {"uri": "file:///nonexistent.fpp"}}),
        );
    }

    /// The editor closes the document `uri` and drops what it was told of
    /// it, as an editor does that keeps diagnostics by buffer (Neovim)
    #[allow(dead_code)]
    pub fn close_and_forget(&mut self, uri: &str) {
        self.notify(
            "textDocument/didClose",
            json!({"textDocument": {"uri": uri}}),
        );
        self.sync();
        self.diagnostics.remove(uri);
    }

    /// The diagnostics of the file `uri` after everything sent so far.
    pub fn diagnostics(&mut self, uri: &str) -> Vec<Diagnostic> {
        self.sync();
        self.diagnostics.get(uri).cloned().unwrap_or_default()
    }

    /// Every URI that the server published a list of diagnostics for, empty
    /// or not, after everything sent so far.
    #[allow(dead_code)]
    pub fn published_uris(&mut self) -> Vec<String> {
        self.sync();
        let mut all: Vec<_> = self.diagnostics.keys().cloned().collect();
        all.sort();
        all
    }

    /// Every URI that has diagnostics after everything sent so far, with them.
    #[allow(dead_code)]
    pub fn all_diagnostics(&mut self) -> Vec<(String, Vec<Diagnostic>)> {
        self.sync();
        let mut all: Vec<_> = self
            .diagnostics
            .iter()
            .filter(|(_, diagnostics)| !diagnostics.is_empty())
            .map(|(uri, diagnostics)| (uri.clone(), diagnostics.clone()))
            .collect();
        all.sort();
        all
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
        let deadline = Instant::now() + limits::guard(20);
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

    /// The worker processes of the server.
    pub fn workers(&self) -> Vec<u32> {
        children(self.child.id())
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
