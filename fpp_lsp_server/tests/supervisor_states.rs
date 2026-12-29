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
//!
//! Each combination is run with a client that reads and with one that has
//! stopped reading ([`Client`]). To the one that does not read the answers
//! cannot get: the server takes its message all the same, ends when the
//! message ends it, and has every answer once the client reads again.
//!
//! The states are those of the supervisor itself (`src/supervisor/state.rs`,
//! included here): the server says its state under `--fault-injection`, each
//! run checks that it is in the state it is meant to be in, and
//! `every_state_is_reached` requires every value of every part of the state.
// A test reports what it measured; the lints are for what a tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]
#![cfg(unix)]

#[allow(dead_code)]
#[path = "../src/supervisor/state.rs"]
mod state;
mod support;

use state::Client;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};

use serde_json::{Value, json};
use std::io::{BufRead, BufReader, Write};
use std::process::{Child, ChildStdin, Command, Stdio};
use std::sync::mpsc::{Receiver, channel};
use std::time::{Duration, Instant};
use support::{Watched, Workspace, children, limits, signal, watch};

/// The limits of the worker in these runs
const LIMITS: [(&str, &str); 3] = [
    ("FPP_LSP_TIME_LIMIT_MS", "1500"),
    ("FPP_LSP_EDIT_LIMIT_MS", "300"),
    ("FPP_LSP_MEMORY_LIMIT_MB", "256"),
];

/// The most memory (resident, MiB) of the supervisor in these runs
const SUPERVISOR_MB: u64 = 256;

thread_local! {
    /// The fault planted in the servers this thread starts
    /// (`FPP_LSP_FAULT_PLANT`): a run on such a server must fail
    static PLANT: std::cell::Cell<Option<&'static str>> = const { std::cell::Cell::new(None) };
}

/// How long the test waits for the next thing the server owes it before it
/// says that the server is not alive. It is no bound on the time of an
/// answer: the runs of three of these tests at once put a load of 30 to 57
/// on the three processors of the macOS runner, where an answer behind the
/// 4,000 rejections of a stalled client then came after 30 to 32 s
/// (`after_a_restart`, twice on one pull request). What the runs test is
/// that every request gets exactly one answer and that the
/// server ends; the time limits of the server are tested with its own
/// clock (`FPP_LSP_TIME_LIMIT_MS`, "within the time limit" in its log).
/// A run on a planted fault waits for an answer that never comes: it waits
/// for a shorter time.
fn bound() -> Duration {
    match PLANT.get() {
        Some(_) => limits::guard(30),
        None => limits::guard(300),
    }
}

/// How long the test waits for what the system does "at once" (a worker is
/// started, a process is gone after its signal). It ends a test that would
/// hang and is no claim of speed: these waits were 3 and 5 s, which a
/// machine under load can take (seventeenth review, finding 9).
fn soon() -> Duration {
    limits::guard(60)
}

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

impl State {
    /// The part of the state of the supervisor that this is
    fn session(self) -> &'static str {
        match self {
            State::Fresh => "session: Fresh",
            State::Initializing => "session: Initializing",
            State::Serving => "session: Serving, work: Answering, analysis: On",
            State::Restarted => "session: Serving, work: Answering, analysis: Off",
            State::NoWorker => "session: Serving, work: Absent",
            State::ShuttingDown => "session: ShuttingDown, work: Absent",
        }
    }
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
    /// Ends the tests if this server is still there much later
    _watched: Watched,
    child: Child,
    stdin: Option<ChildStdin>,
    messages: Receiver<Value>,
    next_id: u64,
    /// The requests that have no answer yet, and when they were made
    open: Vec<(u64, Instant)>,
    /// The answers without an identifier
    rejected: usize,
    /// The answers that arrived while the rejections owed were awaited
    answered: Vec<(u64, Value)>,
    initialize_sent: bool,
    initialized_sent: bool,
    shutdown_answered: bool,
    a_is_open: bool,
    version: u64,
    /// Every worker that was seen
    workers: Vec<u32>,
    /// The client does not read while this is set
    paused: Arc<AtomicBool>,
    /// The rejections that are owed for the messages that filled the pipe
    flood: usize,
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
        Session::start_with(name, LIMITS)
    }

    fn start_with(name: String, limits: [(&str, &str); 3]) -> Session {
        Session::start_as(name, limits, None)
    }

    /// With `ignoring`, the server is started to ignore that signal (`HUP`
    /// as `nohup` starts it, `INT` as a shell without job control starts a
    /// job in the background)
    fn start_as(name: String, limits: [(&str, &str); 3], ignoring: Option<&str>) -> Session {
        let program = env!("CARGO_BIN_EXE_fpp_lsp_server");
        let mut server = if let Some(ignored) = ignoring {
            // `exec` keeps the process, so the child is the supervisor
            let mut shell = Command::new("sh");
            let script = format!("trap '' {ignored}; exec \"$0\" \"$@\"");
            shell.args(["-c", &script, program]);
            shell
        } else {
            Command::new(program)
        };
        let workspace = Workspace::new(&name, &[("a.fpp", "constant a = 1\n")]);
        let stderr = std::fs::File::create(workspace.path("stderr")).unwrap();
        let mut child = server
            .args(["--stdio", "--fault-injection"])
            .envs(limits)
            .env("FPP_LSP_FAULT_NO_WORKER", workspace.path("no-worker"))
            .env("FPP_LSP_FAULT_PLANT", PLANT.get().unwrap_or("none"))
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(stderr)
            .spawn()
            .unwrap();
        let stdin = child.stdin.take();
        let mut stdout = BufReader::new(child.stdout.take().unwrap());
        let (sender, messages) = channel();
        let paused = Arc::new(AtomicBool::new(false));
        let reader_paused = Arc::clone(&paused);
        let process = child.id();
        std::thread::spawn(move || {
            loop {
                while reader_paused.load(Ordering::SeqCst) {
                    std::thread::sleep(Duration::from_millis(5));
                }
                let Some(message) = read_message(&mut stdout) else {
                    break;
                };
                support::heard(process);
                if sender.send(message).is_err() {
                    break;
                }
            }
        });
        Session {
            _watched: watch(&name, child.id()),
            name,
            workspace,
            child,
            stdin,
            messages,
            next_id: 0,
            open: vec![],
            rejected: 0,
            answered: vec![],
            initialize_sent: false,
            initialized_sent: false,
            shutdown_answered: false,
            a_is_open: false,
            version: 1,
            workers: vec![],
            paused,
            flood: 0,
        }
    }

    /// The last state the server said
    fn state(&self) -> String {
        let stderr = self.stderr();
        let line = stderr.lines().rev().find(|line| line.contains(" state "));
        line.unwrap_or_default().to_string()
    }

    /// Waits until the server says a state with `part` in it
    fn in_state(&self, part: &str) {
        let start = Instant::now();
        while !self.state().contains(part) {
            if start.elapsed() > bound() {
                self.fail(&format!("the server is not in a state with {part}"));
            }
            std::thread::sleep(Duration::from_millis(5));
        }
    }

    /// The client stops reading, and the server finds that it has: more
    /// is written for the client than the pipe holds.
    fn stall(&mut self) {
        const FLOOD: usize = 4000;
        self.paused.store(true, Ordering::SeqCst);
        for _ in 0..FLOOD {
            self.raw(b"Content-Length: 5\r\n\r\n{{{{{");
        }
        self.flood = self.rejected + FLOOD;
        self.in_state(&format!("client: {:?}", Client::Stalled));
    }

    /// The client reads again, if it had stopped: first the server is
    /// given the time to take what was sent to it meanwhile. Everything
    /// that was written for the client arrives.
    fn resume(&mut self) {
        if !self.paused.load(Ordering::SeqCst) {
            return;
        }
        std::thread::sleep(Duration::from_millis(600));
        self.paused.store(false, Ordering::SeqCst);
        while self.rejected < self.flood {
            let Ok(message) = self.messages.recv_timeout(bound()) else {
                self.fail(&format!(
                    "{} of the rejections did not arrive",
                    self.flood - self.rejected
                ));
            };
            if let Some(answer) = self.take(message) {
                self.answered.push(answer);
            }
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
        if method == "exit" {
            // The processes of a server are looked at while it is their
            // parent: after it has ended they are the children of another
            self.worker();
        }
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
        if since.elapsed() > Duration::from_secs(30) {
            // No failure (see `bound`), but the log of the job says it
            eprintln!(
                "{}: request {id} was answered after {:?}",
                self.name,
                since.elapsed()
            );
        }
        Some((id, message))
    }

    /// The answer to the request `id`
    fn answer(&mut self, id: u64) -> Value {
        self.resume();
        if let Some(at) = self
            .answered
            .iter()
            .position(|(answered, _)| *answered == id)
        {
            return self.answered.remove(at).1;
        }
        loop {
            let Ok(message) = self.messages.recv_timeout(bound()) else {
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
        self.resume();
        self.answered.clear();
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

    /// The supervisor holds no more than it may
    fn holds_little(&self) {
        let process = self.child.id().to_string();
        let listed = Command::new("ps")
            .args(["-o", "rss=", "-p", &process])
            .output();
        let listed = listed.map(|listed| String::from_utf8_lossy(&listed.stdout).into_owned());
        let held = listed
            .ok()
            .and_then(|listed| listed.trim().parse::<u64>().ok());
        if let Some(held) = held
            .map(|kib| kib / 1024)
            .filter(|held| *held > SUPERVISOR_MB)
        {
            self.fail(&format!(
                "the supervisor holds {held} MiB, above {SUPERVISOR_MB} MiB"
            ));
        }
    }

    /// The server serves the current text of `a.fpp`: a hover has its
    /// result. After the worker was made to end, up to `refusals` hovers
    /// may be refused on the way: the worker they are for may just be
    /// ending.
    ///
    /// A refusal for the limits of time is not one of them. The runs set
    /// these limits low (`LIMITS`: 1.5 s and 0.3 s on the clock of the
    /// wall), so that a worker that hangs is found soon; on a machine that
    /// runs much else a worker that does not hang is over them too, and
    /// the server then answers as it must. Such a hover is asked again,
    /// until `bound()`. (On macOS, in runs of every test binary at once,
    /// `after_a_restart` failed here with no refusal allowed.)
    fn serve(&mut self, refusals: usize) {
        const FOR_TIME: [&str; 3] = [
            "within the time limit",
            "a document changed while it was busy",
            "the document changed before the request was answered",
        ];
        let start = Instant::now();
        let mut refused = vec![];
        while refused.len() <= refusals {
            self.open_or_change_a();
            let id = self.hover();
            let answer = self.answer(id);
            self.holds_little();
            if answer["result"].to_string().contains("(Constant) a") {
                return;
            }
            let Some(error) = answer.get("error") else {
                self.fail(&format!("the document is not served: {answer}"));
            };
            let message = error["message"].as_str().unwrap_or_default();
            let for_time = FOR_TIME.iter().any(|reason| message.contains(reason));
            if !for_time || start.elapsed() > bound() {
                refused.push(error.to_string());
            }
            self.worker();
            std::thread::sleep(Duration::from_millis(50));
        }
        self.fail(&format!(
            "the document is not served after {refusals} refusals: {refused:?}"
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
                    if start.elapsed() > bound() {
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
        let before = match self.paused.load(Ordering::SeqCst) {
            true => self.flood,
            false => before,
        };
        self.resume();
        while self.rejected == before {
            let Ok(message) = self.messages.recv_timeout(bound()) else {
                self.fail("a message that is no request was not answered");
            };
            self.take(message);
        }
    }

    /// The server has ended, with the status the protocol asks for, and
    /// has answered every request first. No worker is left.
    fn ended(mut self, expect_clean: bool) -> String {
        self.worker();
        let stalled = self.paused.load(Ordering::SeqCst);
        let start = Instant::now();
        let status = loop {
            // The answers on the way are taken, or the server could not write
            while let Ok(message) = self.messages.try_recv() {
                self.take(message);
            }
            if let Some(status) = self.child.try_wait().unwrap() {
                break status;
            }
            if start.elapsed() > bound() {
                self.fail("the server did not end");
            }
            std::thread::sleep(Duration::from_millis(10));
        };
        while let Ok(message) = self.messages.recv_timeout(Duration::from_secs(5)) {
            self.take(message);
        }
        self.paused.store(false, Ordering::SeqCst);
        while let Ok(message) = self.messages.recv_timeout(Duration::from_secs(1)) {
            self.take(message);
        }
        // To a client that does not read the answers could not get
        if !self.open.is_empty() && !stalled {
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
        self.stderr()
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

fn run(state: State, end: End, kind: Kind, client: Client) {
    let planted = PLANT.get().map(|fault| format!("_planted_{fault}"));
    let planted = planted.unwrap_or_default();
    let name = format!("states{planted}_{state:?}_{end:?}_{kind:?}_{client:?}");
    // One run alone: `FPP_STATES_ONLY=Serving_Hang_Exit_Stalled`
    if std::env::var("FPP_STATES_ONLY").is_ok_and(|only| !name.ends_with(&only)) {
        return;
    }
    // The last name on the output is the run that did not end
    eprintln!("run {name}");
    let mut session = Session::start(name);
    session.reach(state);
    session.in_state(state.session());
    if client == Client::Stalled {
        session.stall();
    }
    let ended = |session: &Session| session.stderr().matches("it ended unexpectedly").count();
    let ended_before = ended(&session);
    let fault = session.end_worker(end);
    let ends = session.message(kind, fault);
    if ends {
        let clean = session.shutdown_answered;
        session.ended(clean);
        return;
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
        session.ended(true);
        return;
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
        .flat_map(|end| KINDS.iter().map(move |kind| (*end, *kind)))
        .flat_map(|(end, kind)| Client::ALL.map(|client| (end, kind, client)));
    let runs = std::sync::Mutex::new(runs.collect::<Vec<_>>());
    std::thread::scope(|scope| {
        let threads = (0..6).map(|_| {
            scope.spawn(|| {
                loop {
                    let next = runs.lock().unwrap().pop();
                    let Some((end, kind, client)) = next else {
                        return;
                    };
                    run(state, end, kind, client);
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

/// The runs fail on a supervisor with a planted fault, each for the reason
/// planted, and pass on one without (seventh review of unit F, finding 7):
/// a state test that passes on a supervisor that leaks, answers twice or
/// not at all, panics, leaves a process behind or hangs tests nothing.
#[test]
fn planted_faults_are_found() {
    const FAULTS: [(&str, &str); 7] = [
        ("none", ""),
        ("leak", "the supervisor holds"),
        ("duplicate", "an answer to no open request"),
        ("drop", "no answer to request"),
        ("panic", "a planted panic"),
        ("orphan", "outlive the server"),
        ("hang", "no answer to request"),
    ];
    std::thread::scope(|scope| {
        let runs = FAULTS.map(|(fault, reason)| {
            let run = scope.spawn(move || {
                PLANT.set(Some(fault));
                run(State::Serving, End::None, Kind::Request, Client::Reading);
            });
            (fault, reason, run)
        });
        for (fault, reason, run) in runs {
            let said = match run.join() {
                Ok(()) => None,
                Err(panic) => Some(match panic.downcast::<String>() {
                    Ok(said) => *said,
                    Err(_) => String::new(),
                }),
            };
            match said {
                None => assert_eq!(fault, "none", "the run passes with the fault {fault}"),
                Some(said) => assert!(
                    fault != "none" && said.contains(reason),
                    "the fault {fault} is not found for its reason: {said}"
                ),
            }
        }
    });
}

/// Every value of every part of the state of the supervisor is reached,
/// as the supervisor itself says: a value that is added to
/// `src/supervisor/state.rs` fails this test until a session here reaches it
/// (seventh review of unit F, findings 3 and 12).
#[test]
fn every_state_is_reached() {
    use state::{Analysis, Flow, Session as Step, Work};
    let mut said = String::new();

    // A worker ends, the client stops reading, and leaves in good order
    let mut session = Session::start("states_reached_stalled".to_string());
    session.reach(State::Restarted);
    session.stall();
    session.ask("shutdown", Value::Null);
    session.in_state("session: ShuttingDown");
    session.notify("exit", Value::Null);
    said += &session.ended(true);

    // The input ends over a request that does not return
    let mut session = Session::start("states_reached_hang".to_string());
    session.reach(State::Serving);
    session.end_worker(End::Hang);
    session.stdin = None;
    session.in_state("Draining");
    said += &session.ended(false);

    // A client that reads leaves in good order
    let mut session = Session::start("states_reached_clean".to_string());
    session.reach(State::ShuttingDown);
    session.notify("exit", Value::Null);
    said += &session.ended(true);

    // The workers keep failing
    let mut session = Session::start("states_reached_no_worker".to_string());
    session.reach(State::NoWorker);
    said += &session.stderr();
    drop(session);

    // The worker takes nothing, and the client sends more than the
    // supervisor holds for it
    // (and has the time for it: the worker is not stopped over its silence)
    let mut limits = LIMITS;
    limits[0].1 = "25000";
    limits[1].1 = "25000";
    let mut session = Session::start_with("states_reached_held".to_string(), limits);
    session.reach(State::Serving);
    for worker in session.worker() {
        signal(worker, "-STOP");
    }
    let text = "#".repeat(8 << 20);
    for number in 0..12 {
        let uri = session.workspace.uri(&format!("large{number}.fpp"));
        let document = json!({"uri": uri, "languageId": "fpp", "version": 1, "text": text});
        session.notify("textDocument/didOpen", json!({"textDocument": document}));
    }
    let start = Instant::now();
    while !session.stderr().contains("work: Behind") {
        if start.elapsed() > bound() {
            session.fail("the worker was not stopped over what the supervisor holds");
        }
        std::thread::sleep(Duration::from_millis(5));
    }
    said += &session.stderr();
    for worker in session.worker() {
        signal(worker, "-KILL");
    }
    drop(session);

    let mut missing = vec![];
    let mut need = |part: String| {
        if !said.contains(&part) {
            missing.push(part);
        }
    };
    for step in Step::ALL {
        need(format!("session: {step:?}, work:"));
    }
    for work in Work::ALL {
        need(format!("work: {work:?},"));
    }
    for analysis in Analysis::ALL {
        need(format!("analysis: {analysis:?},"));
    }
    for client in Client::ALL {
        need(format!("client: {client:?},"));
    }
    for flow in Flow::ALL {
        need(format!("flow: {flow:?},"));
    }
    assert!(missing.is_empty(), "not reached: {missing:?}\n{said}");
}

/// Whether this process, and so every server it starts, ignores the signal
/// `name` (`-HUP`: the tests run under `nohup`; `-INT`: they are a job in
/// the background of a shell without job control): a shell that inherits
/// that cannot undo it
fn is_ignored(name: &str) -> bool {
    let script = format!("kill {name} $$; echo ignored");
    let shell = Command::new("sh").args(["-c", &script]).output().unwrap();
    String::from_utf8_lossy(&shell.stdout).contains("ignored")
}

/// The workers of a `session` in the state `end`, once there is one
fn workers_of(session: &mut Session, name: &str, end: End) -> Vec<u32> {
    session.reach(State::Serving);
    session.end_worker(end);
    std::thread::sleep(Duration::from_millis(100));
    // A worker that grew may just have been stopped: the next one
    // is started at once, and is there a moment later
    let since = Instant::now();
    loop {
        let workers = session.worker();
        if !workers.is_empty() {
            break workers;
        }
        let late = since.elapsed() > soon();
        assert!(!late, "{name} {end:?}: there is no worker");
        std::thread::sleep(Duration::from_millis(5));
    }
}

/// None of `workers` runs a moment after its supervisor ended
fn none_is_left(workers: &[u32], name: &str, end: End) {
    let start = Instant::now();
    while workers.iter().any(|worker| is_running(*worker)) {
        let late = start.elapsed() > soon();
        assert!(
            !late,
            "{name} {end:?}: workers {workers:?} outlive the supervisor"
        );
        std::thread::sleep(Duration::from_millis(20));
    }
}

/// A supervisor that ignores the signal it was just sent ends with the
/// status `code` of that signal where the system keeps an ignored signal
/// for the thread that waits for it (Linux). Where the system drops it
/// (macOS), the supervisor goes on, which is said, and is ended by SIGTERM.
fn ended_though_ignored(session: &mut Session, code: i32, what: &str, end: End) {
    let since = Instant::now();
    let status = loop {
        if let Some(status) = session.child.try_wait().unwrap() {
            break Some(status);
        }
        // Where the system drops the signal nothing comes, and the wait is
        // the whole of the case
        let wait = if cfg!(target_os = "linux") {
            soon()
        } else {
            Duration::from_secs(3)
        };
        if since.elapsed() > wait {
            break None;
        }
        std::thread::sleep(Duration::from_millis(20));
    };
    match status {
        Some(status) => {
            assert!(status.code() == Some(code), "{what} {end:?}: {status}");
        }
        None => {
            if cfg!(target_os = "linux") {
                panic!("{what} {end:?}: the supervisor goes on");
            }
            eprintln!("{what} {end:?}: the system dropped the signal");
            signal(session.child.id(), "-TERM");
            let status = session.child.wait().unwrap();
            assert!(status.code().is_none(), "-TERM {end:?}: {status}");
        }
    }
}

/// No worker outlives a supervisor that is ended from outside, whether the
/// worker is idle, busy or stopped (sixth review of unit F, finding 3).
#[test]
fn no_worker_outlives_the_supervisor() {
    for name in ["-TERM", "-HUP", "-INT", "-KILL"] {
        // The servers inherit what the tests ignore (`nohup cargo test`),
        // and a test cannot undo that without `unsafe`: such a signal is
        // then the case of the next test
        let ignored = match name {
            "-HUP" if is_ignored(name) => Some(129),
            "-INT" if is_ignored(name) => Some(130),
            _ => None,
        };
        for end in [End::None, End::Hang, End::Grow] {
            let mut session = Session::start(format!("states_signal{name}_{end:?}"));
            let workers = workers_of(&mut session, name, end);
            signal(session.child.id(), name);
            match ignored {
                // The tests themselves were started to ignore the signal
                Some(code) => ended_though_ignored(&mut session, code, name, end),
                None => {
                    let status = session.child.wait().unwrap();
                    // As the signal ends a process that does not handle it
                    assert!(status.code().is_none(), "{name} {end:?}: {status}");
                }
            }
            none_is_left(&workers, name, end);
        }
    }
}

/// A supervisor that was started to ignore SIGHUP (`nohup`) or SIGINT (a
/// job in the background of a shell without job control) leaves no worker
/// either. Where the system keeps an ignored signal for the thread that
/// waits for it (Linux), the supervisor ends with the status of the signal,
/// 129 or 130; where it drops the signal, the supervisor goes on and is
/// ended by SIGTERM.
#[test]
fn no_worker_outlives_a_supervisor_that_ignores_the_signal() {
    for (ignored, code) in [("HUP", 129), ("INT", 130)] {
        for end in [End::None, End::Hang, End::Grow] {
            let what = format!("-{ignored} ignored");
            let name = format!("states_ignored_{ignored}_{end:?}");
            let mut session = Session::start_as(name, LIMITS, Some(ignored));
            let workers = workers_of(&mut session, &what, end);
            signal(session.child.id(), &format!("-{ignored}"));
            ended_though_ignored(&mut session, code, &what, end);
            none_is_left(&workers, &what, end);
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
            if since.elapsed() > soon() {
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
