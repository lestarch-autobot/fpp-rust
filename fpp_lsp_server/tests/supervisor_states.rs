//! The supervisor as a state machine: every kind of message of the client,
//! in every state of the session, while the worker ends in every way.
//!
//! Each combination is one run of the server, and in each the contract of
//! `docs/lsp-robustness.md` is checked from outside:
//!
//! - every request has exactly one answer, within the bound;
//! - no answer is made up (an identifier the client did not use);
//! - the server is there afterwards: it serves the current text, or it ends
//!   with the status the protocol asks for when the message ends it;
//! - no worker is left when the server has ended;
//! - before `initialized`, a worker is sent nothing but `initialize`: it
//!   would end over anything else, and no worker ends by itself there.
#![cfg(unix)]

mod support;

use serde_json::{Value, json};
use std::io::{BufRead, BufReader, Write};
use std::process::{Child, ChildStdin, Command, Stdio};
use std::sync::mpsc::{Receiver, channel};
use std::time::{Duration, Instant};
use support::Workspace;

/// The limits of the worker in these runs
const LIMITS: [(&str, &str); 3] = [
    ("FPP_LSP_TIME_LIMIT_MS", "1500"),
    ("FPP_LSP_EDIT_LIMIT_MS", "300"),
    ("FPP_LSP_MEMORY_LIMIT_MB", "256"),
];

/// What an answer may take: the time limit, the three starts of a worker
/// that keeps failing, and a machine that runs many of these at once.
const BOUND: Duration = Duration::from_secs(30);

/// The state of the session when the message arrives
#[derive(Clone, Copy, Debug, PartialEq)]
enum State {
    /// Before `initialize`
    Fresh,
    /// `initialize` is answered, `initialized` not sent
    Initializing,
    /// A document is open and served
    Serving,
    /// A worker was replaced: the analysis is off
    Restarted,
    /// The workers kept failing: there is none
    NoWorker,
    /// `shutdown` is answered
    ShuttingDown,
}

/// How the worker ends, just before the message arrives
#[derive(Clone, Copy, Debug, PartialEq)]
enum End {
    /// It does not
    None,
    /// A request never returns
    Hang,
    /// A request allocates without end
    Grow,
    /// A request panics
    Panic,
    /// A request ends the process
    Exit,
    /// The system ends the process (SIGKILL)
    Killed,
    /// The process is stopped (SIGSTOP): there, and silent
    Stopped,
}

#[derive(Clone, Copy, Debug, PartialEq)]
enum Kind {
    Initialize,
    Initialized,
    Request,
    UnknownRequest,
    DidOpen,
    DidChange,
    DidClose,
    Cancel,
    Response,
    Shutdown,
    Exit,
    EndOfInput,
    NotJson,
    RequestWithoutId,
}

const ENDS: [End; 7] = [
    End::None,
    End::Hang,
    End::Grow,
    End::Panic,
    End::Exit,
    End::Killed,
    End::Stopped,
];

const KINDS: [Kind; 14] = [
    Kind::Initialize,
    Kind::Initialized,
    Kind::Request,
    Kind::UnknownRequest,
    Kind::DidOpen,
    Kind::DidChange,
    Kind::DidClose,
    Kind::Cancel,
    Kind::Response,
    Kind::Shutdown,
    Kind::Exit,
    Kind::EndOfInput,
    Kind::NotJson,
    Kind::RequestWithoutId,
];

/// One run of the server
struct Session {
    name: String,
    workspace: Workspace,
    child: Child,
    stdin: Option<ChildStdin>,
    messages: Receiver<Value>,
    next_id: u64,
    /// The requests that have no answer yet, and when they were made
    open: Vec<(u64, Instant)>,
    /// The answers without an identifier
    rejected: usize,
    initialize_sent: bool,
    initialized_sent: bool,
    shutdown_answered: bool,
    a_is_open: bool,
    version: u64,
    /// Every worker that was seen
    workers: Vec<u32>,
}

fn children(process: u32) -> Vec<u32> {
    let output = Command::new("pgrep")
        .args(["-P", &process.to_string()])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&output.stdout);
    text.lines()
        .filter_map(|line| line.trim().parse().ok())
        .collect()
}

fn signal(process: u32, name: &str) {
    let _ = Command::new("kill")
        .args([name, &process.to_string()])
        .stderr(Stdio::null())
        .status();
}

/// Whether a process is there and not a zombie
fn is_running(process: u32) -> bool {
    let output = Command::new("ps")
        .args(["-o", "stat=", "-p", &process.to_string()])
        .output()
        .unwrap();
    let state = String::from_utf8_lossy(&output.stdout);
    !state.trim().is_empty() && !state.trim().starts_with('Z')
}

impl Session {
    fn start(name: String) -> Session {
        let workspace = Workspace::new(&name, &[("a.fpp", "constant a = 1\n")]);
        let stderr = std::fs::File::create(workspace.path("stderr")).unwrap();
        let mut child = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_server"))
            .args(["--stdio", "--fault-injection"])
            .envs(LIMITS)
            .env("FPP_LSP_FAULT_NO_WORKER", workspace.path("no-worker"))
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(stderr)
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
        Session {
            name,
            workspace,
            child,
            stdin,
            messages,
            next_id: 0,
            open: vec![],
            rejected: 0,
            initialize_sent: false,
            initialized_sent: false,
            shutdown_answered: false,
            a_is_open: false,
            version: 1,
            workers: vec![],
        }
    }

    fn stderr(&self) -> String {
        std::fs::read_to_string(self.workspace.path("stderr")).unwrap_or_default()
    }

    fn fail(&self, what: &str) -> ! {
        panic!("{}: {what}\nstderr:\n{}", self.name, self.stderr())
    }

    fn raw(&mut self, bytes: &[u8]) {
        if let Some(stdin) = &mut self.stdin {
            // A server that has ended is found by what follows
            let _ = stdin.write_all(bytes).and_then(|()| stdin.flush());
        }
    }

    fn send(&mut self, message: Value) {
        let body = message.to_string();
        self.raw(format!("Content-Length: {}\r\n\r\n{body}", body.len()).as_bytes());
    }

    fn notify(&mut self, method: &str, params: Value) {
        self.send(json!({"jsonrpc": "2.0", "method": method, "params": params}));
    }

    /// Makes a request; its answer is owed from now on
    fn ask(&mut self, method: &str, params: Value) -> u64 {
        self.next_id += 1;
        let id = self.next_id;
        self.open.push((id, Instant::now()));
        self.send(json!({"jsonrpc": "2.0", "id": id, "method": method, "params": params}));
        id
    }

    /// Takes what the server wrote: an answer closes its request, and there
    /// is no answer to anything else.
    fn take(&mut self, message: Value) -> Option<(u64, Value)> {
        if message.get("method").is_some() {
            if let Some(id) = message.get("id") {
                // A request of the server (a progress token, a registration)
                self.send(json!({"jsonrpc": "2.0", "id": id, "result": null}));
            }
            return None;
        }
        if message["id"].is_null() {
            self.rejected += 1;
            return None;
        }
        let id = message["id"].as_u64();
        let at = id.and_then(|id| self.open.iter().position(|(open, _)| *open == id));
        let Some(at) = at else {
            self.fail(&format!("an answer to no open request: {message}"));
        };
        let (id, since) = self.open.remove(at);
        if since.elapsed() > BOUND {
            self.fail(&format!(
                "request {id} was answered after {:?}",
                since.elapsed()
            ));
        }
        Some((id, message))
    }

    /// The answer to the request `id`
    fn answer(&mut self, id: u64) -> Value {
        loop {
            let Ok(message) = self.messages.recv_timeout(BOUND) else {
                self.fail(&format!("no answer to request {id}"));
            };
            if let Some((answered, message)) = self.take(message)
                && answered == id
            {
                return message;
            }
        }
    }

    /// Every request made so far is answered
    fn settle(&mut self) {
        while let Some((id, _)) = self.open.first().copied() {
            self.answer(id);
        }
    }

    fn a(&self) -> String {
        self.workspace.uri("a.fpp")
    }

    fn hover(&mut self) -> u64 {
        let position = json!({"line": 0, "character": 9});
        let document = json!({"uri": self.a()});
        self.ask(
            "textDocument/hover",
            json!({"textDocument": document, "position": position}),
        )
    }

    fn initialize(&mut self) -> u64 {
        self.initialize_sent = true;
        let root = self.workspace.root_uri();
        self.ask(
            "initialize",
            json!({"processId": null, "rootUri": root, "capabilities": {}}),
        )
    }

    fn open_or_change_a(&mut self) {
        self.version += 1;
        let text = format!("constant a = {}\n", self.version);
        let (uri, version) = (self.a(), self.version);
        if self.a_is_open {
            let document = json!({"uri": uri, "version": version});
            let changes = json!([{"text": text}]);
            let params = json!({"textDocument": document, "contentChanges": changes});
            self.notify("textDocument/didChange", params);
        } else {
            let document =
                json!({"uri": uri, "languageId": "fpp", "version": version, "text": text});
            self.notify("textDocument/didOpen", json!({"textDocument": document}));
            self.a_is_open = true;
        }
    }

    /// The workers there are now; each is remembered
    fn worker(&mut self) -> Vec<u32> {
        let now = children(self.child.id());
        for worker in &now {
            if !self.workers.contains(worker) {
                self.workers.push(*worker);
            }
        }
        now
    }

    /// The server serves the current text of `a.fpp`: a hover has its
    /// result. After the worker was made to end, up to `refusals` hovers
    /// may be refused on the way: the worker they are for may just be
    /// ending.
    fn serve(&mut self, refusals: usize) {
        for _ in 0..=refusals {
            self.open_or_change_a();
            let id = self.hover();
            let answer = self.answer(id);
            if answer["result"].to_string().contains("(Constant) a") {
                return;
            }
            if answer.get("error").is_none() {
                self.fail(&format!("the document is not served: {answer}"));
            }
            self.worker();
            std::thread::sleep(Duration::from_millis(50));
        }
        self.fail(&format!(
            "the document is not served after {refusals} refusals"
        ));
    }

    /// Brings the session to `state`
    fn reach(&mut self, state: State) {
        if state == State::Fresh {
            return;
        }
        let id = self.initialize();
        let answer = self.answer(id);
        if answer.get("result").is_none() {
            self.fail(&format!("initialize: {answer}"));
        }
        if state == State::Initializing {
            return;
        }
        self.notify("initialized", json!({}));
        self.initialized_sent = true;
        // Nothing has gone wrong so far: no request is refused
        self.serve(0);
        match state {
            State::Restarted => {
                let id = self.ask("$/fpp/fault", json!({"kind": "exit"}));
                let answer = self.answer(id);
                if answer.get("error").is_none() {
                    self.fail(&format!("the fault was answered: {answer}"));
                }
            }
            State::NoWorker => {
                // No worker starts while this file is there
                self.workspace.write("no-worker", "");
                for worker in self.worker() {
                    signal(worker, "-KILL");
                }
                let start = Instant::now();
                while !self.stderr().contains("keeps failing") {
                    if start.elapsed() > BOUND {
                        self.fail("the supervisor keeps starting workers that end at once");
                    }
                    std::thread::sleep(Duration::from_millis(5));
                }
                self.workspace.remove("no-worker");
            }
            State::ShuttingDown => {
                let id = self.ask("shutdown", Value::Null);
                let answer = self.answer(id);
                if answer.get("error").is_some() {
                    self.fail(&format!("shutdown: {answer}"));
                }
                self.shutdown_answered = true;
            }
            _ => {}
        }
        self.settle();
    }

    /// Ends the worker the way `end` says, without waiting for it
    fn end_worker(&mut self, end: End) -> Option<u64> {
        let kind = match end {
            End::None => return None,
            End::Hang => "hang",
            End::Grow => "grow",
            End::Panic => "panic",
            End::Exit => "exit",
            End::Killed | End::Stopped => {
                let name = if end == End::Killed { "-KILL" } else { "-STOP" };
                for worker in self.worker() {
                    signal(worker, name);
                }
                return None;
            }
        };
        Some(self.ask("$/fpp/fault", json!({"kind": kind})))
    }

    /// Sends the message. Returns whether it ends the server.
    fn message(&mut self, kind: Kind, fault: Option<u64>) -> bool {
        match kind {
            Kind::Initialize => {
                self.initialize();
            }
            Kind::Initialized => {
                self.notify("initialized", json!({}));
                self.initialized_sent |= self.initialize_sent;
            }
            Kind::Request => {
                self.hover();
            }
            Kind::UnknownRequest => {
                self.ask("fpp/noSuchMethod", json!({"a": [1, 2, 3]}));
            }
            Kind::DidOpen => {
                let uri = self.workspace.uri("b.fpp");
                let text = "constant b = a\n";
                let document = json!({"uri": uri, "languageId": "fpp", "version": 1, "text": text});
                self.notify("textDocument/didOpen", json!({"textDocument": document}));
            }
            Kind::DidChange => {
                // Also for a document that is not open
                let document = json!({"uri": self.a(), "version": 99});
                let range = json!({"start": {"line": 0, "character": 13},
                                   "end": {"line": 0, "character": 14}});
                let changes = json!([{"range": range, "text": "7"}]);
                let params = json!({"textDocument": document, "contentChanges": changes});
                self.notify("textDocument/didChange", params);
            }
            Kind::DidClose => {
                let document = json!({"uri": self.a()});
                self.notify("textDocument/didClose", json!({"textDocument": document}));
                self.a_is_open = false;
            }
            Kind::Cancel => {
                let id = fault.unwrap_or(self.next_id);
                self.notify("$/cancelRequest", json!({"id": id}));
            }
            Kind::Response => {
                self.send(json!({"jsonrpc": "2.0", "id": "nobody-asked", "result": {"a": 1}}));
                self.send(json!({"jsonrpc": "2.0", "id": "fpp-supervisor/1", "result": null}));
            }
            Kind::Shutdown => {
                let id = self.ask("shutdown", Value::Null);
                let answer = self.answer(id);
                // Refused before `initialize`: the session has not begun
                let refused = answer["error"]["code"] == -32002 && !self.initialize_sent;
                if answer.get("error").is_some() && !refused {
                    self.fail(&format!("shutdown: {answer}"));
                }
                self.shutdown_answered = !refused;
            }
            Kind::Exit => {
                self.notify("exit", Value::Null);
                return true;
            }
            Kind::EndOfInput => {
                self.stdin = None;
                return true;
            }
            Kind::NotJson => {
                let before = self.rejected;
                self.raw(b"Content-Length: 5\r\n\r\n{{{{{");
                self.rejection_after(before);
            }
            Kind::RequestWithoutId => {
                let before = self.rejected;
                self.send(json!({"jsonrpc": "2.0", "id": null, "method": "textDocument/hover"}));
                self.rejection_after(before);
            }
        }
        false
    }

    /// The message that is no request is answered with an error
    fn rejection_after(&mut self, before: usize) {
        while self.rejected == before {
            let Ok(message) = self.messages.recv_timeout(BOUND) else {
                self.fail("a message that is no request was not answered");
            };
            self.take(message);
        }
    }

    /// The server has ended, with the status the protocol asks for, and
    /// has answered every request first. No worker is left.
    fn ended(mut self, expect_clean: bool) {
        self.worker();
        let start = Instant::now();
        let status = loop {
            // The answers on the way are taken, or the server could not write
            while let Ok(message) = self.messages.try_recv() {
                self.take(message);
            }
            if let Some(status) = self.child.try_wait().unwrap() {
                break status;
            }
            if start.elapsed() > BOUND {
                self.fail("the server did not end");
            }
            std::thread::sleep(Duration::from_millis(10));
        };
        while let Ok(message) = self.messages.recv_timeout(Duration::from_secs(5)) {
            self.take(message);
        }
        if !self.open.is_empty() {
            self.fail(&format!(
                "the server ended without answering {:?}",
                self.open
            ));
        }
        let expected = if expect_clean { 0 } else { 1 };
        if status.code() != Some(expected) {
            self.fail(&format!("the server ended with {status}, not {expected}"));
        }
        // A worker has a moment to find that its parent is gone
        std::thread::sleep(Duration::from_millis(100));
        let left = self
            .workers
            .iter()
            .copied()
            .filter(|worker| is_running(*worker));
        let left = left.collect::<Vec<_>>();
        if !left.is_empty() {
            for worker in &left {
                signal(*worker, "-KILL");
            }
            self.fail(&format!("workers outlive the server: {left:?}"));
        }
    }
}

impl Drop for Session {
    fn drop(&mut self) {
        for worker in children(self.child.id()) {
            // A stopped worker ends when it is continued
            signal(worker, "-KILL");
        }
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

fn run(state: State, end: End, kind: Kind) {
    let name = format!("states_{state:?}_{end:?}_{kind:?}");
    let mut session = Session::start(name);
    session.reach(state);
    let ended = |session: &Session| session.stderr().matches("it ended unexpectedly").count();
    let ended_before = ended(&session);
    let fault = session.end_worker(end);
    let ends = session.message(kind, fault);
    if ends {
        let clean = session.shutdown_answered;
        return session.ended(clean);
    }
    session.settle();
    // Before `initialized` a worker has its `initialize` and nothing else:
    // it would end over anything else. `Initialized` opens the gate.
    let gated = matches!(state, State::Fresh | State::Initializing)
        && !session.initialized_sent
        && !matches!(end, End::Killed | End::Stopped);
    if gated && ended(&session) != ended_before {
        session.fail("a worker ended before `initialized`");
    }
    if session.shutdown_answered {
        // The session is over: nothing is served, and `exit` ends it
        let id = session.hover();
        let answer = session.answer(id);
        if answer["error"]["code"] != -32600 {
            session.fail(&format!("a request after shutdown: {answer}"));
        }
        session.notify("exit", Value::Null);
        return session.ended(true);
    }
    // The session goes on, as if nothing had happened
    if !session.initialize_sent {
        let id = session.initialize();
        let answer = session.answer(id);
        if answer.get("result").is_none() {
            session.fail(&format!("initialize: {answer}"));
        }
    }
    if !session.initialized_sent {
        session.notify("initialized", json!({}));
        session.initialized_sent = true;
    }
    session.serve(if end == End::None { 0 } else { 3 });
    let id = session.ask("shutdown", Value::Null);
    let answer = session.answer(id);
    if answer.get("error").is_some() {
        session.fail(&format!("shutdown: {answer}"));
    }
    session.notify("exit", Value::Null);
    session.ended(true);
}

/// Every message and every end of the worker in one state. The runs of a
/// state are spread over a few threads: each is mostly waiting.
fn all_of(state: State) {
    let runs = ENDS
        .iter()
        .flat_map(|end| KINDS.iter().map(move |kind| (*end, *kind)));
    let runs = std::sync::Mutex::new(runs.collect::<Vec<_>>());
    std::thread::scope(|scope| {
        let threads = (0..4).map(|_| {
            scope.spawn(|| {
                loop {
                    let next = runs.lock().unwrap().pop();
                    let Some((end, kind)) = next else {
                        return;
                    };
                    run(state, end, kind);
                }
            })
        });
        let failed = threads
            .collect::<Vec<_>>()
            .into_iter()
            .filter_map(|thread| thread.join().err());
        if let Some(panic) = failed.into_iter().next() {
            std::panic::resume_unwind(panic);
        }
    });
}

#[test]
fn before_initialize() {
    all_of(State::Fresh);
}

#[test]
fn before_initialized() {
    all_of(State::Initializing);
}

#[test]
fn serving() {
    all_of(State::Serving);
}

#[test]
fn after_a_restart() {
    all_of(State::Restarted);
}

#[test]
fn without_a_worker() {
    all_of(State::NoWorker);
}

#[test]
fn shutting_down() {
    all_of(State::ShuttingDown);
}

/// No worker outlives a supervisor that is ended from outside, whether the
/// worker is idle, busy or stopped (sixth review of unit F, finding 3).
#[test]
fn no_worker_outlives_the_supervisor() {
    for name in ["-TERM", "-HUP", "-INT", "-KILL"] {
        for end in [End::None, End::Hang, End::Grow] {
            let mut session = Session::start(format!("states_signal{name}_{end:?}"));
            session.reach(State::Serving);
            session.end_worker(end);
            std::thread::sleep(Duration::from_millis(100));
            // A worker that grew may just have been stopped: the next one
            // is started at once, and is there a moment later
            let since = Instant::now();
            let workers = loop {
                let workers = session.worker();
                if !workers.is_empty() {
                    break workers;
                }
                let late = since.elapsed() > Duration::from_secs(5);
                assert!(!late, "{name} {end:?}: there is no worker");
                std::thread::sleep(Duration::from_millis(5));
            };
            signal(session.child.id(), name);
            let status = session.child.wait().unwrap();
            // As the signal ends a process that does not handle it
            assert!(status.code().is_none(), "{name} {end:?}: {status}");
            let start = Instant::now();
            while workers.iter().any(|worker| is_running(*worker)) {
                let late = start.elapsed() > Duration::from_secs(3);
                assert!(
                    !late,
                    "{name} {end:?}: workers {workers:?} outlive the supervisor"
                );
                std::thread::sleep(Duration::from_millis(20));
            }
        }
    }
}

/// A process that is stopped before it runs the program of the worker holds
/// the thread that started it. That thread is not the supervisor's: the
/// `initialize` is answered by the worker after it.
#[cfg(target_os = "linux")]
#[test]
fn a_worker_that_is_stopped_before_it_runs() {
    use nix::sys::signal::{Signal, kill};
    use nix::unistd::Pid;
    let children = |process: u32| -> Vec<i32> {
        let tasks = std::fs::read_dir(format!("/proc/{process}/task"));
        let tasks = tasks.into_iter().flatten().flatten();
        tasks
            .filter_map(|task| std::fs::read_to_string(task.path().join("children")).ok())
            .flat_map(|children| {
                let children = children.split_whitespace();
                children
                    .filter_map(|child| child.parse().ok())
                    .collect::<Vec<_>>()
            })
            .collect()
    };
    for trial in 0..200 {
        let mut session = Session::start(format!("states_stopped_before_it_runs_{trial}"));
        let since = Instant::now();
        let stopped_before = loop {
            if let Some(child) = children(session.child.id()).first() {
                let _ = kill(Pid::from_raw(*child), Signal::SIGSTOP);
                let command = std::fs::read(format!("/proc/{child}/cmdline")).unwrap_or_default();
                break !String::from_utf8_lossy(&command).contains("--worker");
            }
            if since.elapsed() > Duration::from_secs(5) {
                session.fail("no worker is started");
            }
        };
        if stopped_before {
            let id = session.initialize();
            let answer = session.answer(id);
            if answer.get("result").is_none() {
                session.fail(&format!("initialize: {answer}"));
            }
            return;
        }
    }
    panic!("no worker was stopped before it ran its program");
}
