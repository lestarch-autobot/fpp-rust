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

mod documents;
mod limits;
mod worker;

use crate::lsp_ext::{SetAnalysis, SetAnalysisParams, SupervisorSync};
use crossbeam_channel::{Receiver, Sender};
use documents::Documents;
pub(crate) use limits::Limits;
use lsp_server::{ErrorCode, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::Notification as _;
use lsp_types::request::Request as _;
use rustc_hash::{FxHashMap, FxHashSet};
use std::time::{Duration, Instant};
pub(crate) use worker::WorkerOptions;
use worker::{Worker, WorkerEvent};

/// How often the supervisor looks at the clock and at the memory of the worker
const TICK: Duration = Duration::from_millis(50);

/// How long the worker may be left alone before it is asked whether it is
/// alive: an analysis that never ends is found even if the client is silent.
const IDLE_CHECK: Duration = Duration::from_secs(5);

/// After this many workers in a row ended without one answer, no new worker
/// is started until a document changes.
const MAX_FAILED_STARTS: u32 = 3;

/// Why a worker is stopped
#[derive(Clone, Copy, Debug, PartialEq)]
enum Stop {
    /// It did not answer within the time limit
    Time,
    /// It grew beyond the memory limit
    Memory,
    /// It ended by itself: a crash
    Ended,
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
    request: Option<Request>,
    /// The number of edits before it: a request for the current text is
    /// asked again when the worker is stopped over an older one
    edits: u64,
    deadline: Instant,
    /// The deadline was moved up by an edit or by the shutdown
    hurried: bool,
}

pub(crate) struct Supervisor {
    client: Sender<Message>,
    limits: Limits,
    options: WorkerOptions,
    events: (Sender<WorkerEvent>, Receiver<WorkerEvent>),

    worker: Option<Worker>,
    /// Counts the workers: the events of a stopped one are dropped
    generation: u64,
    /// The worker has answered nothing since it started
    starting: bool,
    failed_starts: u32,
    /// The semantic analysis is on in the current worker
    analysis: bool,
    last_contact: Instant,

    /// `initialize` and `initialized` of the client, for the next worker
    initialize: Option<serde_json::Value>,
    initialized: bool,
    documents: Documents,
    /// The documents the worker reported diagnostics for
    reported: FxHashSet<String>,

    /// What the worker owes an answer for, oldest first
    open: Vec<Open>,
    /// The requests of the worker the client has not answered: the identifier
    /// the client knows, and the worker and identifier it stands for
    asked: FxHashMap<RequestId, (u64, RequestId)>,
    next_id: u64,
    /// Counts the edits of the client
    edits: u64,

    shutdown: bool,
}

impl Supervisor {
    pub(crate) fn new(client: Sender<Message>, limits: Limits, options: WorkerOptions) -> Self {
        Supervisor {
            client,
            limits,
            options,
            events: crossbeam_channel::unbounded(),
            worker: None,
            generation: 0,
            starting: true,
            failed_starts: 0,
            analysis: true,
            last_contact: Instant::now(),
            initialize: None,
            initialized: false,
            documents: Documents::default(),
            reported: FxHashSet::default(),
            open: Vec::new(),
            asked: FxHashMap::default(),
            next_id: 0,
            edits: 0,
            shutdown: false,
        }
    }

    /// Serves the client until its stream ends. Returns false if it ended
    /// without a `shutdown` request.
    pub(crate) fn run(mut self, messages: Receiver<Message>) -> bool {
        self.start_worker();
        let ticks = crossbeam_channel::tick(TICK);
        let mut messages = messages;
        let mut client_done = false;
        // A client may send all it has to say at once, `exit` included: the
        // requests it made are answered first, each within its bound.
        while !(client_done && self.open.iter().all(|open| open.request.is_none())) {
            crossbeam_channel::select! {
                recv(messages) -> message => match message {
                    Ok(message) => self.on_client(message),
                    Err(_) => {
                        client_done = true;
                        messages = crossbeam_channel::never();
                    }
                },
                recv(self.events.1) -> event => {
                    if let Ok(event) = event {
                        self.on_worker(event);
                    }
                }
                recv(ticks) -> _ => self.check(),
            }
        }
        if let Some(mut worker) = self.worker.take() {
            worker.stop_after(Duration::from_secs(1));
        }
        self.shutdown
    }

    fn send_client(&self, message: impl Into<Message>) {
        // The client may be gone; the loop notices that itself
        let _ = self.client.send(message.into());
    }

    fn fresh_id(&mut self) -> RequestId {
        self.next_id += 1;
        RequestId::from(format!("fpp-supervisor/{}", self.next_id))
    }

    // ---- the worker -------------------------------------------------------

    fn start_worker(&mut self) {
        self.generation += 1;
        self.starting = true;
        self.last_contact = Instant::now();
        let options = WorkerOptions {
            analysis: self.analysis,
            ..self.options.clone()
        };
        match Worker::start(&options, self.generation, self.events.0.clone()) {
            Ok(worker) => self.worker = Some(worker),
            Err(error) => {
                eprintln!("fpp_lsp_server: cannot start the worker: {error}");
                self.failed_starts = MAX_FAILED_STARTS;
                return;
            }
        }
        // What the client has said so far, for a worker that replaces another
        let Some(initialize) = self.initialize.clone() else {
            return;
        };
        let id = self.fresh_id();
        self.ask(id, "initialize", initialize);
        if self.initialized {
            self.tell("initialized", serde_json::json!({}));
        }
        for open in self.documents.open_notifications() {
            self.tell(lsp_types::notification::DidOpenTextDocument::METHOD, open);
        }
        self.sync();
    }

    /// A question of the supervisor to the worker; the answer is dropped
    fn ask(&mut self, id: RequestId, method: &str, params: serde_json::Value) {
        self.open.push(Open {
            id: id.clone(),
            request: None,
            edits: self.edits,
            deadline: Instant::now() + self.limits.time,
            hurried: false,
        });
        self.send_worker(Request::new(id, method.to_string(), params).into());
    }

    fn tell(&mut self, method: &str, params: impl serde::Serialize) {
        self.send_worker(Notification::new(method.to_string(), params).into());
    }

    /// Asks the worker to answer once it has handled everything sent so far
    fn sync(&mut self) {
        let id = self.fresh_id();
        self.ask(id, SupervisorSync::METHOD, serde_json::Value::Null);
    }

    fn send_worker(&mut self, message: Message) {
        if let Some(worker) = &self.worker {
            worker.send(message);
        }
    }

    /// Stops the worker and answers what it left open. A new one is started
    /// unless the client is leaving or the workers keep failing.
    fn stop_worker(&mut self, why: Stop) {
        let Some(mut worker) = self.worker.take() else {
            return;
        };
        worker.stop_after(Duration::ZERO);
        eprintln!(
            "fpp_lsp_server: the worker was stopped: {}",
            self.reason(why)
        );
        let mut again = Vec::new();
        for open in std::mem::take(&mut self.open) {
            let Some(request) = open.request else {
                continue;
            };
            let response = if request.method == lsp_types::request::Shutdown::METHOD {
                Response::new_ok(open.id, ())
            } else if why == Stop::Edit && open.edits == self.edits && !self.shutdown {
                again.push(request);
                continue;
            } else if why == Stop::Edit {
                Response::new_err(
                    open.id,
                    ErrorCode::ContentModified as i32,
                    "the document changed before the request was answered".to_string(),
                )
            } else {
                Response::new_err(
                    open.id,
                    ErrorCode::RequestFailed as i32,
                    format!("the request was not answered: {}", self.reason(why)),
                )
            };
            self.send_client(response);
        }
        self.asked.clear();
        // The diagnostics of the stopped worker are no longer backed by one
        for uri in std::mem::take(&mut self.reported) {
            self.send_client(Notification::new(
                lsp_types::notification::PublishDiagnostics::METHOD.to_string(),
                serde_json::json!({ "uri": uri, "diagnostics": [] }),
            ));
        }
        if why == Stop::Shutdown {
            return;
        }
        if self.starting {
            self.failed_starts += 1;
        }
        if why != Stop::Edit {
            // Most likely the analysis of the current text; do not repeat it
            self.analysis = false;
            self.send_client(Notification::new(
                lsp_types::notification::ShowMessage::METHOD.to_string(),
                lsp_types::ShowMessageParams {
                    typ: lsp_types::MessageType::WARNING,
                    message: format!(
                        "FPP: the language server was restarted: {}. Semantic checks are off \
                         until a document changes.",
                        self.reason(why)
                    ),
                },
            ));
        }
        if self.failed_starts < MAX_FAILED_STARTS {
            self.start_worker();
        } else {
            eprintln!("fpp_lsp_server: the worker keeps failing; waiting for a change");
        }
        for request in again {
            self.request(request);
        }
    }

    fn reason(&self, why: Stop) -> String {
        match why {
            Stop::Time => format!(
                "it did not answer within the time limit of {} ms",
                self.limits.time.as_millis()
            ),
            Stop::Memory => format!(
                "it used more than the memory limit of {} MiB",
                self.limits.memory >> 20
            ),
            Stop::Ended => "it ended unexpectedly".to_string(),
            Stop::Edit => "a document changed while it was busy".to_string(),
            Stop::Shutdown => "the client asked for the shutdown while it was busy".to_string(),
        }
    }

    // ---- messages of the client -------------------------------------------

    fn on_client(&mut self, message: Message) {
        match message {
            Message::Request(request) => self.request(request),
            Message::Response(response) => {
                // An answer to a worker that is gone is dropped
                if let Some((generation, id)) = self.asked.remove(&response.id)
                    && generation == self.generation
                {
                    self.send_worker(Response { id, ..response }.into());
                }
            }
            Message::Notification(notification) => self.notification(notification),
        }
    }

    fn request(&mut self, request: Request) {
        let is_shutdown = request.method == lsp_types::request::Shutdown::METHOD;
        if request.method == lsp_types::request::Initialize::METHOD && self.initialize.is_none() {
            self.documents.set_encoding(&request.params);
            self.initialize = Some(request.params.clone());
        }
        if self.worker.is_none() {
            let response = if is_shutdown {
                Response::new_ok(request.id, ())
            } else if self.shutdown {
                Response::new_err(
                    request.id,
                    ErrorCode::InvalidRequest as i32,
                    "the server is shutting down".to_string(),
                )
            } else {
                Response::new_err(
                    request.id,
                    ErrorCode::RequestFailed as i32,
                    "the language server keeps failing on this project; it starts again when a \
                     document changes"
                        .to_string(),
                )
            };
            self.shutdown |= is_shutdown;
            self.send_client(response);
            return;
        }
        if is_shutdown {
            self.shutdown = true;
            self.hurry();
        }
        let limit = if is_shutdown {
            self.limits.edit
        } else {
            self.limits.time
        };
        self.open.push(Open {
            id: request.id.clone(),
            request: Some(request.clone()),
            edits: self.edits,
            deadline: Instant::now() + limit,
            hurried: is_shutdown,
        });
        self.send_worker(request.into());
    }

    fn notification(&mut self, notification: Notification) {
        if notification.method == lsp_types::notification::Initialized::METHOD {
            self.initialized = true;
        }
        let is_edit = self.documents.track(&notification)
            || notification.method == lsp_types::notification::DidChangeWatchedFiles::METHOD;
        let (notification, size) = self.documents.for_worker(notification);
        if let Some((uri, too_large)) = size {
            self.report_size(&uri, too_large);
        }
        if is_edit {
            self.edits += 1;
        }
        if is_edit && !self.shutdown {
            if self.worker.is_none() {
                // One more attempt on the new text, still without the analysis
                self.start_worker();
                return;
            }
            self.hurry();
        }
        let is_cancel = notification.method == lsp_types::notification::Cancel::METHOD;
        self.send_worker(notification.into());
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

    /// Tells the client that a document is too large to be analyzed, or
    /// that it no longer is. The worker has such a document with an empty
    /// text, and its diagnostics for it are dropped.
    fn report_size(&mut self, uri: &str, too_large: bool) {
        let start = lsp_types::Position::new(0, 0);
        let diagnostic = lsp_types::Diagnostic {
            range: lsp_types::Range::new(start, start),
            severity: Some(lsp_types::DiagnosticSeverity::ERROR),
            source: Some("fpp".to_string()),
            message: format!(
                "the document is larger than {} bytes: it is not analyzed",
                self.documents.limit()
            ),
            ..Default::default()
        };
        let diagnostics = if too_large { vec![diagnostic] } else { vec![] };
        self.send_client(Notification::new(
            lsp_types::notification::PublishDiagnostics::METHOD.to_string(),
            serde_json::json!({ "uri": uri, "diagnostics": diagnostics }),
        ));
    }

    /// An edit or the shutdown makes what the worker is doing out of date:
    /// it gets the edit limit to finish it. A worker that is starting is
    /// reading the project and is left to do so.
    fn hurry(&mut self) {
        if self.starting {
            return;
        }
        let deadline = Instant::now() + self.limits.edit;
        for open in &mut self.open {
            if deadline < open.deadline {
                open.deadline = deadline;
                open.hurried = true;
            }
        }
    }

    // ---- messages of the worker -------------------------------------------

    fn on_worker(&mut self, event: WorkerEvent) {
        if event.generation != self.generation || self.worker.is_none() {
            return;
        }
        let Some(message) = event.message else {
            // After `exit` the worker ends as it should
            if !self.shutdown {
                self.stop_worker(Stop::Ended);
            }
            return;
        };
        self.last_contact = Instant::now();
        match message {
            Message::Response(response) => {
                let Some(at) = self.open.iter().position(|open| open.id == response.id) else {
                    return;
                };
                self.starting = false;
                self.failed_starts = 0;
                if self.open.remove(at).request.is_some() {
                    // A `null` result is read as no result; it is written
                    // back as `null`, which the protocol requires
                    let result = match response.error {
                        None => response.result.or(Some(serde_json::Value::Null)),
                        Some(_) => None,
                    };
                    self.send_client(Response { result, ..response });
                }
            }
            Message::Request(request) => {
                let id = self.fresh_id();
                self.asked
                    .insert(id.clone(), (self.generation, request.id.clone()));
                self.send_client(Request { id, ..request });
            }
            Message::Notification(notification) => {
                if notification.method == lsp_types::notification::PublishDiagnostics::METHOD
                    && let Some(uri) = notification.params.get("uri").and_then(|uri| uri.as_str())
                {
                    if self.documents.is_blank(uri) {
                        return;
                    }
                    let empty = notification
                        .params
                        .get("diagnostics")
                        .and_then(|list| list.as_array())
                        .is_none_or(|list| list.is_empty());
                    if empty {
                        self.reported.remove(uri);
                    } else {
                        self.reported.insert(uri.to_string());
                    }
                }
                self.send_client(notification);
            }
        }
    }

    // ---- the limits -------------------------------------------------------

    fn check(&mut self) {
        let Some(worker) = &mut self.worker else {
            return;
        };
        let now = Instant::now();
        if worker
            .memory()
            .is_some_and(|used| used > self.limits.memory)
        {
            return self.stop_worker(Stop::Memory);
        }
        if let Some(late) = self.open.iter().find(|open| open.deadline <= now) {
            let why = match (self.shutdown, late.hurried) {
                (true, _) => Stop::Shutdown,
                (false, true) => Stop::Edit,
                (false, false) => Stop::Time,
            };
            return self.stop_worker(why);
        }
        if self.open.is_empty() && now.duration_since(self.last_contact) >= IDLE_CHECK {
            self.last_contact = now;
            self.sync();
        }
    }
}
