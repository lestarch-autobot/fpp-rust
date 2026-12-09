//! The process the client talks to. It enforces the robustness contract of
//! the language server (`docs/lsp-robustness.md`): every request is answered
//! within a bound, memory is bounded, and no input ends the server.
//!
//! The language server proper (the worker, `--worker`) is a child process of
//! the same executable. The supervisor passes the messages on in both
//! directions and watches the worker: when it does not answer in time, grows
//! beyond its memory limit or ends by itself, the supervisor stops it,
//! answers the requests it left open with an error, starts a new worker and
//! opens the documents of the client in it again.
//!
//! A thread cannot be stopped from outside, and an analysis pass is not
//! written to be interrupted; a process can always be stopped, whatever it
//! is doing. That is why the bound is enforced on a process.
//!
//! The supervisor obeys the contract itself:
//!
//! - **Its loop never waits.** It does not read a file, apply an edit
//!   (`documents`) or write to the client or the worker: threads do, and the
//!   loop hands them one message when they are ready for it. So the clock
//!   and the memory of the worker are looked at every [`TICK`], whatever the
//!   client and the worker do.
//! - **Its memory is bounded.** What the client or the worker has not taken
//!   waits in a queue that knows its weight (`queue`). While a queue is over
//!   its budget the supervisor does not read from the side that fills it:
//!   the worker waits while the client does not read its answers, and the
//!   client waits while the worker does not read or answer its requests.

mod documents;
mod limits;
mod queue;
mod wire;
mod worker;

use crate::lsp_ext::{SetAnalysis, SetAnalysisParams, SupervisorSync};
use crossbeam_channel::{Receiver, Select, Sender};
use documents::{Change, ClientEvent, Unread};
pub(crate) use limits::{Limits, set_hard_memory_limit};
use lsp_server::{ErrorCode, Message, Notification, Request, RequestId, Response};
use lsp_types::TextDocumentItem;
use lsp_types::notification::Notification as _;
use lsp_types::request::Request as _;
use queue::{Queue, ToWorker, Weight};
use rustc_hash::{FxHashMap, FxHashSet};
use std::collections::BTreeMap;
use std::sync::Arc;
use std::time::{Duration, Instant};
use wire::{FromWorker, ToClient};
use worker::Worker;
pub(crate) use worker::{WorkerOptions, running as running_worker};

/// How often the supervisor looks at the clock and at the memory of the worker
const TICK: Duration = Duration::from_millis(50);

/// How often the supervisor looks at the memory of a worker that holds more
/// than half of its limit. What a worker gets past the limit is what it
/// allocates between two looks; a worker far below the limit does not reach
/// it within a [`TICK`], and a supervisor that waits for the client is not
/// woken more often than that.
const NEAR_TICK: Duration = Duration::from_millis(5);

/// How long the worker may be left alone before it is asked whether it is
/// alive: an analysis that never ends is found even if the client is silent.
const IDLE_CHECK: Duration = Duration::from_secs(5);

/// After this many workers in a row ended without one answer, no new worker
/// is started until a document changes.
const MAX_FAILED_STARTS: u32 = 3;

/// The budget of a queue, in bytes. With more than this
///
/// - waiting for the client, nothing is read from the worker; with twice as
///   much (the answers of the supervisor itself), nothing from the client;
/// - waiting for the worker, or in requests it has not answered, nothing is
///   read from the client.
///
/// A queue is over its budget by at most the message that took it there.
const BUDGET: usize = 64 << 20;

/// The most requests of the worker that may wait for the client
const MAX_ASKED: usize = 1024;

/// Why a worker is stopped
#[derive(Clone, Copy, Debug, PartialEq)]
enum Stop {
    /// It did not answer within the time limit
    Time,
    /// It grew beyond the memory limit
    Memory,
    /// It ended by itself: a crash
    Ended,
    /// It wrote something that is no message, or one that is too long to
    /// be read
    Output,
    /// An edit arrived while it was busy for longer than the edit limit: what
    /// it computes is out of date
    Edit,
    /// The client asked for the shutdown while it was busy
    Shutdown,
}

/// Something the worker has not answered yet
struct Open {
    id: RequestId,
    /// The request of the client, if it is not a question of the supervisor
    request: Option<Arc<Request>>,
    /// The number of edits before it: a request for the current text is
    /// asked again when the worker is stopped over an older one
    edits: u64,
    /// On the clock of the worker
    deadline: Duration,
}

/// The time the worker had to work. It stands still while the worker waits
/// for the supervisor to take its output, which the supervisor does not do
/// while the client does not read: that time is the client's.
struct Clock {
    start: Instant,
    stood: Duration,
    standing_since: Option<Instant>,
}

impl Clock {
    fn new() -> Clock {
        Clock {
            start: Instant::now(),
            stood: Duration::ZERO,
            standing_since: None,
        }
    }

    fn now(&self) -> Duration {
        let standing = self
            .standing_since
            .map_or(Duration::ZERO, |at| at.elapsed());
        self.start.elapsed().saturating_sub(self.stood + standing)
    }

    fn stand(&mut self, still: bool) {
        match (still, self.standing_since) {
            (true, None) => self.standing_since = Some(Instant::now()),
            (false, Some(since)) => {
                self.stood += since.elapsed();
                self.standing_since = None;
            }
            _ => {}
        }
    }
}

pub(crate) struct Supervisor {
    limits: Limits,
    options: WorkerOptions,
    clock: Clock,

    /// For the client, until the thread that writes to it takes them
    to_client: Queue<ToClient>,
    /// The client does not take what is written to it any more
    client_gone: bool,

    worker: Option<Worker>,
    /// For the worker, until the thread that writes to it takes them
    to_worker: Queue<ToWorker>,
    /// The worker has answered nothing since it started
    starting: bool,
    failed_starts: u32,
    /// The semantic analysis is on in the current worker
    analysis: bool,
    last_contact: Duration,

    /// The parameters of the `initialize` of the client, for the next worker
    initialize: Option<serde_json::Value>,
    /// The client has sent `initialized`. Until then a worker is sent its
    /// `initialize` and nothing else: it expects `initialized` next.
    initialized: bool,
    /// The open documents as the worker is to see them, and why it does not
    /// see their text if it does not
    documents: BTreeMap<String, (Arc<TextDocumentItem>, Option<Unread>)>,
    /// The documents the worker reported diagnostics for
    reported: FxHashSet<String>,

    /// What the worker owes an answer for, in the order it was asked
    open: BTreeMap<u64, Open>,
    open_ids: FxHashMap<RequestId, u64>,
    /// The weight of the requests of the client in `open`
    open_weight: usize,
    next_open: u64,
    /// An edit or the shutdown made what the worker is doing out of date:
    /// what was asked up to this one is due at this time
    hurry: Option<(u64, Duration)>,
    /// The requests of the worker the client has not answered: the
    /// identifier the client knows, and the one of the worker it stands for
    asked: FxHashMap<RequestId, RequestId>,
    next_id: u64,
    /// Counts the edits of the client
    edits: u64,

    shutdown: bool,
    /// What the last worker that was stopped for its memory held, in bytes
    over_memory: u64,
    /// Whether the worker held more than half of its memory limit at the
    /// last look: its memory is looked at every [`NEAR_TICK`] then
    near_limit: bool,
    hunt_last: Option<Instant>,
}

impl Supervisor {
    pub(crate) fn new(limits: Limits, options: WorkerOptions) -> Self {
        Supervisor {
            limits,
            options,
            clock: Clock::new(),
            to_client: Queue::default(),
            client_gone: false,
            worker: None,
            to_worker: Queue::default(),
            starting: true,
            failed_starts: 0,
            analysis: true,
            last_contact: Duration::ZERO,
            initialize: None,
            initialized: false,
            documents: BTreeMap::new(),
            reported: FxHashSet::default(),
            open: BTreeMap::new(),
            open_ids: FxHashMap::default(),
            open_weight: 0,
            next_open: 0,
            hurry: None,
            asked: FxHashMap::default(),
            next_id: 0,
            edits: 0,
            shutdown: false,
            over_memory: 0,
            near_limit: false,
            hunt_last: None,
        }
    }

    /// Serves the client until its stream ends: reads its messages from
    /// `messages` and writes to `client`. Returns false if the stream ended
    /// without a `shutdown` request.
    pub(crate) fn run(mut self, client: Sender<ToClient>, messages: Receiver<Message>) -> bool {
        // The edits of the client are applied on a thread of their own
        let messages = documents::follow(messages);
        self.start_worker(None);
        let ticks = crossbeam_channel::tick(TICK);
        let near_ticks = crossbeam_channel::tick(NEAR_TICK);
        let mut client_done = false;
        let mut done_since = None;
        loop {
            if client_done && self.open.values().all(|open| open.request.is_none()) {
                // A client may send all it has to say at once, `exit`
                // included: the requests it made were answered first, each
                // within its bound. Now it gets the edit limit to take
                // the answers.
                let since = *done_since.get_or_insert_with(Instant::now);
                if self.to_client.is_empty() || since.elapsed() >= self.limits.edit {
                    break;
                }
            }
            let for_client = self.to_client.weight();
            let take_worker = for_client < BUDGET;
            let take_client = !client_done
                && for_client < 2 * BUDGET
                && self.to_worker.weight() < BUDGET
                && self.open_weight < BUDGET;
            let worker = self.worker.as_ref();
            let output = worker.map(|worker| worker.output().clone());
            let input = worker.map(|worker| worker.input().clone());
            let has_output = output.as_ref().is_some_and(|output| !output.is_empty());
            self.clock.stand(!take_worker && has_output);

            let mut select = Select::new();
            let tick = select.recv(&ticks);
            let near_tick = self.near_limit.then(|| select.recv(&near_ticks));
            let from_client = take_client.then(|| select.recv(&messages));
            let from_worker = output
                .as_ref()
                .filter(|_| take_worker)
                .map(|output| select.recv(output));
            let write_client = (!self.to_client.is_empty()).then(|| select.send(&client));
            let to_worker = input
                .as_ref()
                .filter(|_| !self.to_worker.is_empty())
                .map(|input| select.send(input));
            let ready = select.select();
            let index = Some(ready.index());
            if index == Some(tick) {
                let _ = ready.recv(&ticks);
                self.check();
            } else if index == near_tick {
                let _ = ready.recv(&near_ticks);
                self.check_memory();
            } else if index == from_client {
                match ready.recv(&messages) {
                    Ok(event) => self.on_client(event),
                    Err(_) => client_done = true,
                }
            } else if let Some(output) = output.as_ref().filter(|_| index == from_worker) {
                let message = ready.recv(output).ok();
                self.on_worker(message);
            } else if index == write_client {
                // There is one: the queue was not empty
                if let Some(message) = self.to_client.pop()
                    && ready.send(&client, message).is_err()
                {
                    // The client does not read any more; its input ends too
                    self.client_gone = true;
                    self.to_client.clear();
                }
            } else if let Some(input) = input.as_ref().filter(|_| index == to_worker)
                && let Some(message) = self.to_worker.pop()
            {
                // A worker that has ended takes nothing: its output ends too
                let _ = ready.send(input, message);
            }
        }
        if let Some(mut worker) = self.worker.take() {
            worker.stop_after(Duration::from_secs(1));
        }
        self.shutdown
    }

    fn send_client(&mut self, message: impl Into<Message>) {
        self.pass_client(ToClient::Message(message.into()));
    }

    fn pass_client(&mut self, message: ToClient) {
        if !self.client_gone {
            self.to_client.push(message);
        }
    }

    fn fresh_id(&mut self) -> RequestId {
        self.next_id += 1;
        // Not an identifier a worker makes up for its own requests
        RequestId::from(format!("fpp-supervisor/{}", self.next_id))
    }

    // ---- the worker -------------------------------------------------------

    /// Starts a worker and tells it what the client has said so far.
    /// `initialize` is the request of the client, if the worker before this
    /// one ended over it.
    fn start_worker(&mut self, initialize: Option<Arc<Request>>) {
        self.starting = true;
        self.last_contact = self.clock.now();
        let options = WorkerOptions {
            analysis: self.analysis,
            memory: self.limits.memory,
            ..self.options.clone()
        };
        match Worker::start(&options) {
            Ok(worker) => self.worker = Some(worker),
            Err(error) => {
                eprintln!("fpp_lsp_server: cannot start the worker: {error}");
                self.failed_starts = MAX_FAILED_STARTS;
                if let Some(request) = initialize {
                    self.initialize = None;
                    self.refuse(request.id.clone(), ErrorCode::RequestFailed, NO_WORKER);
                }
                return;
            }
        }
        if let Some(request) = initialize {
            self.forward(request);
        } else if let Some(params) = self.initialize.clone() {
            let id = self.fresh_id();
            self.ask(id, lsp_types::request::Initialize::METHOD, params);
        }
        if self.initialized {
            self.serve();
        }
    }

    /// After the `initialize` of a worker, once the client has sent
    /// `initialized`: the rest of what the client has said so far.
    fn serve(&mut self) {
        self.tell(
            lsp_types::notification::Initialized::METHOD,
            serde_json::json!({}),
        );
        let open = self.documents.values();
        let open = open.map(|(document, _)| ToWorker::Open(Arc::clone(document)));
        for open in open.collect::<Vec<_>>() {
            self.send_worker(open);
        }
        self.sync();
    }

    /// Notes that the worker owes an answer
    fn expect(&mut self, id: RequestId, request: Option<Arc<Request>>, limit: Duration) {
        let at = self.next_open;
        self.next_open += 1;
        self.open_weight += request.as_ref().map_or(0, |request| request.weight());
        if let Some(replaced) = self.open_ids.insert(id.clone(), at) {
            // The client used the identifier of a request that is open: the
            // answer of the worker goes to the later one
            self.forget(replaced);
        }
        let open = Open {
            id,
            request,
            edits: self.edits,
            deadline: self.clock.now() + limit,
        };
        self.open.insert(at, open);
    }

    fn forget(&mut self, at: u64) -> Option<Open> {
        let open = self.open.remove(&at)?;
        self.open_weight -= open.request.as_ref().map_or(0, |request| request.weight());
        Some(open)
    }

    /// A question of the supervisor to the worker; the answer is dropped
    fn ask(&mut self, id: RequestId, method: &str, params: serde_json::Value) {
        self.expect(id.clone(), None, self.limits.time);
        self.send_worker(Message::Request(Request::new(
            id,
            method.to_string(),
            params,
        )));
    }

    fn tell(&mut self, method: &str, params: impl serde::Serialize) {
        self.send_worker(Message::Notification(Notification::new(
            method.to_string(),
            params,
        )));
    }

    /// Asks the worker to answer once it has handled everything sent so far
    fn sync(&mut self) {
        let id = self.fresh_id();
        self.ask(id, SupervisorSync::METHOD, serde_json::Value::Null);
    }

    fn send_worker(&mut self, message: impl Into<ToWorker>) {
        if self.worker.is_some() {
            self.to_worker.push(message.into());
        }
    }

    /// Stops the worker and answers what it left open. A new one is started
    /// unless the client is leaving or the workers keep failing.
    fn stop_worker(&mut self, why: Stop) {
        let Some(mut worker) = self.worker.take() else {
            return;
        };
        let status = worker.stop_after(Duration::ZERO);
        let reason = self.reason(why, &status);
        eprintln!("fpp_lsp_server: the worker was stopped: {reason}");
        self.to_worker.clear();
        self.open_ids.clear();
        self.open_weight = 0;
        self.hurry = None;
        self.asked.clear();
        if self.starting && why != Stop::Shutdown {
            self.failed_starts += 1;
        }
        let restart = why != Stop::Shutdown && self.failed_starts < MAX_FAILED_STARTS;
        let mut initialize = None;
        let mut again = Vec::new();
        for open in std::mem::take(&mut self.open).into_values() {
            let Some(request) = open.request else {
                continue;
            };
            if request.method == lsp_types::request::Shutdown::METHOD {
                self.send_client(Response::new_ok(open.id, ()));
            } else if request.method == lsp_types::request::Initialize::METHOD {
                // The next worker is asked: the client knows nothing of
                // workers, and its session starts with this answer
                if restart {
                    initialize = Some(request);
                } else {
                    self.initialize = None;
                    self.refuse(open.id, ErrorCode::RequestFailed, &not_answered(&reason));
                }
            } else if why == Stop::Edit && open.edits == self.edits && !self.shutdown {
                again.push(request);
            } else if why == Stop::Edit {
                let message = "the document changed before the request was answered";
                self.refuse(open.id, ErrorCode::ContentModified, message);
            } else {
                self.refuse(open.id, ErrorCode::RequestFailed, &not_answered(&reason));
            }
        }
        // The diagnostics of the stopped worker are no longer backed by one
        for uri in std::mem::take(&mut self.reported) {
            self.publish(&uri, vec![]);
        }
        if why == Stop::Shutdown {
            return;
        }
        if why != Stop::Edit {
            // Most likely the analysis of the current text; do not repeat it
            self.analysis = false;
            self.send_client(Notification::new(
                lsp_types::notification::ShowMessage::METHOD.to_string(),
                lsp_types::ShowMessageParams {
                    typ: lsp_types::MessageType::WARNING,
                    message: format!(
                        "FPP: the language server was restarted: {reason}. Semantic checks are \
                         off until a document changes."
                    ),
                },
            ));
        }
        if restart {
            self.start_worker(initialize);
        } else {
            eprintln!("fpp_lsp_server: the worker keeps failing; waiting for a change");
        }
        for request in again {
            self.request(request);
        }
    }

    fn reason(&self, why: Stop, status: &str) -> String {
        match why {
            Stop::Time => format!(
                "it did not answer within the time limit of {} ms",
                self.limits.time.as_millis()
            ),
            Stop::Memory => format!(
                "it held {} MiB, more than the memory limit of {} MiB",
                self.over_memory >> 20,
                self.limits.memory >> 20
            ),
            Stop::Ended => format!("it ended unexpectedly ({status})"),
            Stop::Output => format!(
                "it wrote something that is not a message of at most {} bytes",
                crate::transport::MAX_WORKER_CONTENT_LENGTH
            ),
            Stop::Edit => "a document changed while it was busy".to_string(),
            Stop::Shutdown => "the client asked for the shutdown while it was busy".to_string(),
        }
    }

    // ---- messages of the client -------------------------------------------

    fn on_client(&mut self, event: ClientEvent) {
        match event.message {
            Message::Request(request) => self.request(Arc::new(request)),
            Message::Response(response) => {
                // An answer to a worker that is gone is dropped
                if let Some(id) = self.asked.remove(&response.id) {
                    self.send_worker(Message::Response(Response {
                        id,
                        ..with_result(response)
                    }));
                }
            }
            Message::Notification(notification) => self.notification(notification, event.document),
        }
    }

    fn refuse(&mut self, id: RequestId, code: ErrorCode, message: &str) {
        self.send_client(Response::new_err(id, code as i32, message.to_string()));
    }

    /// A request of the client: answered here, or by the worker
    fn request(&mut self, request: Arc<Request>) {
        let id = request.id.clone();
        let is_shutdown = request.method == lsp_types::request::Shutdown::METHOD;
        if request.method == lsp_types::request::Initialize::METHOD {
            if self.initialize.is_some() {
                let message = "initialize was sent before";
                return self.refuse(id, ErrorCode::InvalidRequest, message);
            }
            self.initialize = Some(request.params.clone());
            return match self.worker {
                Some(_) => self.forward(request),
                None => {
                    // One more attempt, for a client that tries again
                    self.failed_starts = MAX_FAILED_STARTS - 1;
                    self.start_worker(Some(request));
                }
            };
        }
        if self.initialize.is_none() {
            let message = "initialize has not been sent";
            return self.refuse(id, ErrorCode::ServerNotInitialized, message);
        }
        if is_shutdown {
            let first = !self.shutdown;
            self.shutdown = true;
            if self.worker.is_none() || !first {
                return self.send_client(Response::new_ok(id, ()));
            }
            if !self.initialized {
                // The worker waits for `initialized` and takes nothing else
                self.send_client(Response::new_ok(id, ()));
                return self.stop_worker(Stop::Shutdown);
            }
            self.forward(request);
            return self.hurry();
        }
        if self.shutdown {
            let message = "the server is shutting down";
            return self.refuse(id, ErrorCode::InvalidRequest, message);
        }
        if !self.initialized {
            let message = "initialized has not been sent";
            return self.refuse(id, ErrorCode::ServerNotInitialized, message);
        }
        if self.worker.is_none() {
            return self.refuse(id, ErrorCode::RequestFailed, NO_WORKER);
        }
        self.forward(request);
    }

    /// Passes a request of the client on to the worker
    fn forward(&mut self, request: Arc<Request>) {
        let is_shutdown = request.method == lsp_types::request::Shutdown::METHOD;
        let limit = match is_shutdown {
            true => self.limits.edit,
            false => self.limits.time,
        };
        self.expect(request.id.clone(), Some(Arc::clone(&request)), limit);
        self.send_worker(ToWorker::Request(request));
    }

    fn notification(&mut self, notification: Notification, document: Option<Change>) {
        let method = notification.method.as_str();
        let is_edit =
            document.is_some() || method == lsp_types::notification::DidChangeWatchedFiles::METHOD;
        // The document as the worker is to see it, where it still is open
        let seen = document.and_then(|change| self.follow(change));
        if method == lsp_types::notification::Initialized::METHOD {
            if self.initialize.is_some() && !self.initialized {
                self.initialized = true;
                self.serve();
            }
            return;
        }
        if !self.initialized {
            // Before `initialized` the worker takes nothing. What is said of
            // the documents is kept, the rest has no meaning yet. `exit`
            // ends the input, and with it the worker.
            return;
        }
        if is_edit {
            self.edits += 1;
        }
        if is_edit && !self.shutdown {
            if self.worker.is_none() {
                // One more attempt on the new text, still without the analysis
                self.start_worker(None);
                return;
            }
            // A worker that is starting is reading the project and is left
            // to do so
            if !self.starting {
                self.hurry();
            }
        }
        let is_cancel = method == lsp_types::notification::Cancel::METHOD;
        match seen {
            Some(document) if method == lsp_types::notification::DidOpenTextDocument::METHOD => {
                self.send_worker(ToWorker::Open(document))
            }
            Some(document) => self.send_worker(ToWorker::Change(document)),
            None => self.send_worker(Message::Notification(notification)),
        }
        // After the edit: the analysis is for the new text, not for the one
        // it was switched off over
        if is_edit && !self.shutdown && !self.analysis {
            self.analysis = true;
            self.tell(SetAnalysis::METHOD, SetAnalysisParams { enabled: true });
        }
        if self.worker.is_some() && !is_cancel {
            self.sync();
        }
    }

    /// Keeps what a message of the client did to a document, and tells the
    /// client when the document is not analyzed, or is again. The worker has
    /// such a document with an empty text, and its diagnostics for it are
    /// dropped.
    fn follow(&mut self, change: Change) -> Option<Arc<TextDocumentItem>> {
        let Change {
            uri,
            document,
            unread,
        } = change;
        let before = match &document {
            Some(document) => self
                .documents
                .insert(uri.clone(), (Arc::clone(document), unread)),
            None => self.documents.remove(&uri),
        };
        let was_unread = before.is_some_and(|(_, unread)| unread.is_some());
        if let Some(unread) = unread {
            let start = lsp_types::Position::new(0, 0);
            let diagnostic = lsp_types::Diagnostic {
                range: lsp_types::Range::new(start, start),
                severity: Some(lsp_types::DiagnosticSeverity::ERROR),
                source: Some("fpp".to_string()),
                message: unread.message(),
                ..Default::default()
            };
            self.publish(&uri, vec![diagnostic]);
        } else if was_unread {
            self.publish(&uri, vec![]);
        }
        document
    }

    fn publish(&mut self, uri: &str, diagnostics: Vec<lsp_types::Diagnostic>) {
        self.send_client(Notification::new(
            lsp_types::notification::PublishDiagnostics::METHOD.to_string(),
            serde_json::json!({ "uri": uri, "diagnostics": diagnostics }),
        ));
    }

    /// An edit or the shutdown makes what the worker is doing out of date:
    /// it gets the edit limit to finish what it was asked so far.
    fn hurry(&mut self) {
        let last = self.next_open.saturating_sub(1);
        let due = match self.hurry {
            // Something of the hurry before this one is still open
            Some((until, due)) if self.open.range(..=until).next().is_some() => due,
            _ => self.clock.now() + self.limits.edit,
        };
        self.hurry = Some((last, due));
    }

    // ---- messages of the worker -------------------------------------------

    /// A message of the worker; `None` when its output has ended
    fn on_worker(&mut self, message: Option<FromWorker>) {
        let Some(message) = message else {
            // After `shutdown` the worker ends as it should
            let why = match self.shutdown {
                true => Stop::Shutdown,
                false => Stop::Ended,
            };
            return self.stop_worker(why);
        };
        self.last_contact = self.clock.now();
        match message {
            FromWorker::Response { id, frame } => {
                let Some(at) = self.open_ids.remove(&id) else {
                    return;
                };
                self.starting = false;
                self.failed_starts = 0;
                if self.forget(at).is_some_and(|open| open.request.is_some()) {
                    self.pass_client(ToClient::Frame(frame));
                }
            }
            FromWorker::Request { id, method, params } => {
                if self.asked.len() >= MAX_ASKED {
                    let message = "the client has not answered the requests before this one";
                    let code = ErrorCode::RequestFailed as i32;
                    let refused = Response::new_err(id, code, message.to_string());
                    return self.send_worker(Message::Response(refused));
                }
                let known = self.fresh_id();
                self.pass_client(wire::request(&known, &method, params.as_deref()));
                self.asked.insert(known, id);
            }
            FromWorker::Notification { diagnostics, frame } => {
                if let Some((uri, empty)) = diagnostics {
                    let unread = self.documents.get(&uri);
                    if unread.is_some_and(|(_, unread)| unread.is_some()) {
                        return;
                    }
                    if empty {
                        self.reported.remove(&uri);
                    } else {
                        self.reported.insert(uri);
                    }
                }
                self.pass_client(ToClient::Frame(frame));
            }
            FromWorker::Problem(problem) => {
                eprintln!("fpp_lsp_server: the worker wrote no message: {problem}");
                self.stop_worker(Stop::Output);
            }
        }
    }

    // ---- the limits -------------------------------------------------------

    /// Stops a worker that holds more than its memory limit. Returns whether
    /// there is a worker after it.
    fn check_memory(&mut self) -> bool {
        let used = self.worker.as_mut().map(|worker| worker.memory());
        let since = self.hunt_last.replace(Instant::now());
        if let Some(late) = since.map(|since| since.elapsed())
            && late > Duration::from_millis(250)
        {
            crate::hunt(&format!("supervisor looked after {} ms", late.as_millis()));
        }
        if let Some(Some(used)) = used
            && used > self.limits.memory
        {
            crate::hunt(&format!("stop at {} MiB", used >> 20));
        }
        self.near_limit = used.flatten().unwrap_or(0) > self.limits.memory / 2;
        match used {
            Some(Some(used)) if used > self.limits.memory => {
                self.over_memory = used;
                self.near_limit = false;
                self.stop_worker(Stop::Memory);
                false
            }
            Some(_) => true,
            None => false,
        }
    }

    fn check(&mut self) {
        if !self.check_memory() {
            return;
        }
        let now = self.clock.now();
        let hurried = self
            .hurry
            .is_some_and(|(until, due)| due <= now && self.open.range(..=until).next().is_some());
        // The oldest is due first: all but the shutdown have the same limit,
        // and the shutdown hurries
        let late = self
            .open
            .values()
            .next()
            .is_some_and(|open| open.deadline <= now);
        if hurried || late {
            let why = match (self.shutdown, hurried) {
                (true, _) => Stop::Shutdown,
                (false, true) => Stop::Edit,
                (false, false) => Stop::Time,
            };
            return self.stop_worker(why);
        }
        let idle = now.saturating_sub(self.last_contact) >= IDLE_CHECK;
        if self.initialized && self.open.is_empty() && idle {
            self.last_contact = now;
            self.sync();
        }
    }
}

const NO_WORKER: &str =
    "the language server keeps failing on this project; it starts again when a document changes";

fn not_answered(reason: &str) -> String {
    format!("the request was not answered: {reason}")
}

/// A `null` result is read as no result; it is written back as `null`,
/// which the protocol requires of a response without an error
fn with_result(response: Response) -> Response {
    let result = match response.error {
        None => response.result.or(Some(serde_json::Value::Null)),
        Some(_) => None,
    };
    Response { result, ..response }
}
