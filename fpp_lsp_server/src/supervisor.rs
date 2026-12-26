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
//!   waits in a queue that knows its weight (`queue`), and the allocator
//!   counts every byte the process holds (`crate::memory`). While the
//!   supervisor holds its budget ([`Flow::Held`]) it takes nothing from the
//!   worker for a client that does not read, and it refuses what the client
//!   asks. Beyond [`MOST`] it ends the session.
//! - **The client is always read.** `shutdown`, `exit`, `$/cancelRequest`
//!   and the end of the input are acted on whatever the supervisor holds,
//!   and what follows them is bounded on the wall clock, which never stands
//!   still.
//! - **Its state is explicit** (`state`): the session, the worker, the flow.

mod documents;
mod limits;
mod plant;
mod queue;
mod state;
mod wire;
mod worker;

use crate::lsp_ext::{SetAnalysis, SetAnalysisParams, SupervisorSync};
use crossbeam_channel::{Receiver, Select, Sender};
use documents::{Change, ClientEvent, FromClient, Unread};
pub(crate) use limits::{Limits, set_hard_memory_limit};
use lsp_server::{ErrorCode, Message, Notification, Request, RequestId, Response};
use lsp_types::TextDocumentItem;
use lsp_types::notification::Notification as _;
use lsp_types::request::Request as _;
use queue::{Queue, ToWorker, Weight};
use rustc_hash::{FxHashMap, FxHashSet};
use state::{
    Action, Analysis, Client, Event, Flow, Grace, Late, Refusal, Session, State, Stop, Work,
};
use std::collections::BTreeMap;
use std::sync::Arc;
use std::time::{Duration, Instant};
use wire::{FromWorker, ToClient};
use worker::Worker;
pub(crate) use worker::{WorkerOptions, end_starting, running as running_worker};

/// How often the supervisor looks at the clock and at the memory of the worker
const TICK: Duration = Duration::from_millis(50);

/// How long the worker may be left alone before it is asked whether it is
/// alive: an analysis that never ends is found even if the client is silent.
const IDLE_CHECK: Duration = Duration::from_secs(5);

/// The budget of a queue, in bytes. With more than this
///
/// - waiting for the client, nothing is read from the worker; with twice as
///   much (the answers of the supervisor itself), the flow is held;
/// - waiting for the worker, or in requests it has not answered, the flow
///   is held.
///
/// A queue is over its budget by at most the message that took it there.
const BUDGET: usize = 64 << 20;

/// With this much waiting for the client, the client does not read: the
/// session ends. Only the answers of the supervisor itself get a queue
/// there, each to a request the client made without reading.
const CLIENT_GONE: usize = 4 * BUDGET;

/// The bytes the supervisor may hold in all, by the count of the allocator,
/// before the flow is held: the open documents (`documents`), the queues
/// and the messages that are being read.
const HELD_AT: usize = 768 << 20;

/// The bytes the supervisor holds at most, by the count of the allocator:
/// with more it ends the session. On top of it comes only what the threads
/// that read are reading: one message of the client and one of the worker,
/// each of a bounded length.
const MOST: usize = 1 << 30;

/// The most requests of the worker that may wait for the client
const MAX_ASKED: usize = 1024;

/// Something the worker has not answered yet
/// What an event is about: the data that its actions use
enum Subject {
    None,
    /// The request of the client
    Request(Arc<Request>),
    /// The notification of the client, and the document it changed as the
    /// worker is to see it
    Notification {
        notification: Notification,
        seen: Option<Arc<TextDocumentItem>>,
    },
    /// The answer of the client, under the identifier of the worker
    Answer(Response),
    /// Why the worker was stopped
    Stopped {
        why: Stop,
        reason: String,
    },
}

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

    /// How far the session with the client is
    session: Session,
    /// What there is of a worker; `worker` is one unless this is
    /// [`Work::Absent`] or [`Work::Behind`]
    work: Work,
    /// On the wall clock: when a worker that has not answered `shutdown` is
    /// stopped, and when the supervisor ends after the input of the client
    shutdown_by: Option<Instant>,
    leave_by: Option<Instant>,
    /// When the client last took something, or was first given something
    /// after it had taken all
    client_took: Instant,
    /// The `initialize` the supervisor sent to the current worker itself
    worker_initialize: Option<RequestId>,
    /// The state that was last reported (`--fault-injection`)
    said: Option<State>,

    worker: Option<Worker>,
    /// For the worker, until the thread that writes to it takes them
    to_worker: Queue<ToWorker>,
    failed_starts: u8,
    /// The `initialize` of the client that the stopped worker owed, for the
    /// next one, and the requests to ask again ([`Action::AnswerOpen`])
    carried: Option<Arc<Request>>,
    again: Vec<Arc<Request>>,
    /// [`Action::End`] was taken
    ended: bool,
    /// Whether the semantic analysis is on in the current worker
    analysis: Analysis,
    last_contact: Duration,

    /// The parameters of the `initialize` of the client, for the next worker
    initialize: Option<serde_json::Value>,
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
    /// The worker is in a task (`crate::lsp_ext::Working`): it is not
    /// stopped over the time of a request
    working: bool,
    /// The task the worker was in when a document changed is out of date:
    /// it is due to end at this time, whether or not a request waits for it
    outdated_task: Option<Duration>,
    /// The requests of the worker the client has not answered: the
    /// identifier the client knows, and the one of the worker it stands for
    asked: FxHashMap<RequestId, RequestId>,
    next_id: u64,
    /// Counts the edits of the client
    edits: u64,

    /// What the last worker that was stopped for its memory held, in bytes
    over_memory: u64,
    /// The resident memory of the worker when it was last read, if the
    /// system tells it
    resident: Option<u64>,

    /// The fault planted for the tests of the tests, and how many answers
    /// of the worker went to the client
    plant: Option<plant::Plant>,
    answers: u64,
}

impl Supervisor {
    pub(crate) fn new(limits: Limits, options: WorkerOptions) -> Self {
        Supervisor {
            plant: plant::Plant::from_environment(options.fault_injection),
            answers: 0,
            limits,
            options,
            clock: Clock::new(),
            to_client: Queue::default(),
            session: Session::Fresh,
            work: Work::Absent,
            shutdown_by: None,
            leave_by: None,
            client_took: Instant::now(),
            said: None,
            worker_initialize: None,
            worker: None,
            to_worker: Queue::default(),
            failed_starts: 0,
            carried: None,
            again: Vec::new(),
            ended: false,
            analysis: Analysis::On,
            last_contact: Duration::ZERO,
            initialize: None,
            documents: BTreeMap::new(),
            reported: FxHashSet::default(),
            open: BTreeMap::new(),
            open_ids: FxHashMap::default(),
            open_weight: 0,
            next_open: 0,
            hurry: None,
            working: false,
            outdated_task: None,
            asked: FxHashMap::default(),
            next_id: 0,
            edits: 0,
            over_memory: 0,
            resident: None,
        }
    }

    /// Serves the client until its stream ends: reads its messages from
    /// `messages` and writes to `client`. Returns false if the stream ended
    /// without a `shutdown` request, an error if the system refuses the
    /// thread that follows the client.
    pub(crate) fn run(
        mut self,
        client: Sender<ToClient>,
        messages: Receiver<FromClient>,
    ) -> std::io::Result<bool> {
        // The edits of the client are applied on a thread of their own
        let messages = documents::follow(messages)?;
        self.handle(Event::Begin, &Subject::None);
        let ticks = crossbeam_channel::tick(TICK);
        loop {
            let leaves = self.may_leave();
            self.say_state();
            if leaves {
                break;
            }
            let for_client = self.to_client.weight();
            if for_client >= CLIENT_GONE || crate::memory::allocated() >= MOST {
                fpp_core::error_line!(
                    "fpp_lsp_server: the client does not read: {for_client} bytes wait for it"
                );
                break;
            }
            self.handle(Event::Turn, &Subject::None);
            let take_worker = for_client < BUDGET && crate::memory::allocated() < HELD_AT;
            // The client is always read: what it says ends the session
            // or a request, whatever the supervisor holds
            let take_client = !matches!(
                self.session,
                Session::Leaving { .. } | Session::Draining { .. }
            );
            let worker = self.worker.as_ref();
            let output = worker.map(|worker| worker.output().clone());
            let input = worker.map(|worker| worker.input().clone());
            let has_output = output.as_ref().is_some_and(|output| !output.is_empty());
            self.clock.stand(!take_worker && has_output);

            let mut select = Select::new();
            let tick = select.recv(&ticks);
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
            } else if index == from_client {
                match ready.recv(&messages) {
                    Ok(event) => self.on_client(event),
                    Err(_) => self.leave(),
                }
            } else if let Some(output) = output.as_ref().filter(|_| index == from_worker) {
                let message = ready.recv(output).ok();
                self.on_worker(message);
            } else if index == write_client {
                // There is one: the queue was not empty
                if let Some(message) = self.to_client.pop()
                    && ready.send(&client, message).is_err()
                {
                    // The client does not take what is written to it any more
                    break;
                }
                self.client_took = Instant::now();
            } else if let Some(input) = input.as_ref().filter(|_| index == to_worker)
                && let Some(message) = self.to_worker.pop()
            {
                // A worker that has ended takes nothing: its output ends too
                let _ = ready.send(input, message);
            }
        }
        if self.options.fault_injection {
            // For the soak: resident memory above its bound is told apart
            // from memory that the supervisor holds
            let most = crate::memory::most_allocated() >> 20;
            fpp_core::error_line!("fpp_lsp_server: counted at most {most} MiB");
        }
        if let Some(mut worker) = self.worker.take() {
            worker.stop_after(Duration::from_secs(1));
        }
        Ok(self.session.is_shut_down())
    }

    /// Whether the supervisor can hold more
    fn flow(&self) -> Flow {
        let held = self.to_client.weight() >= 2 * BUDGET
            || self.to_worker.weight() >= BUDGET
            || self.open_weight >= BUDGET
            || crate::memory::allocated() >= HELD_AT;
        match held {
            true => Flow::Held,
            false => Flow::Free,
        }
    }

    /// Whether the client takes what is written to it: nothing waits for
    /// it, or it took something within the edit limit of the wall clock
    fn client(&self) -> Client {
        match self.to_client.is_empty() || self.client_took.elapsed() < self.limits.edit {
            true => Client::Reading,
            false => Client::Stalled,
        }
    }

    /// The state of the supervisor
    fn state(&self) -> State {
        State {
            session: self.session,
            work: self.work,
            analysis: self.analysis,
            client: self.client(),
            flow: self.flow(),
            failed_starts: self.failed_starts,
        }
    }

    /// Says the state when it has changed, for the test of the states
    fn say_state(&mut self) {
        let state = self.state();
        if self.options.fault_injection && self.said != Some(state) {
            fpp_core::error_line!("{}", state.line());
            self.said = Some(state);
        }
    }

    /// The input of the client has ended. What it asked is still answered,
    /// each request within its bound; a client that does not read gets
    /// nothing more, and the supervisor ends once it has not read for the
    /// edit limit.
    fn leave(&mut self) {
        self.handle(Event::InputEnded, &Subject::None);
    }

    /// Whether the supervisor ends now: the input of the client has ended,
    /// and its requests are answered and written, or their time is over.
    /// A client may send all it has to say at once, `exit` included: once
    /// its requests are answered it gets the edit limit to take the answers.
    fn may_leave(&mut self) -> bool {
        let Some(leave_by) = self.leave_by else {
            return false;
        };
        let answered = self.open.values().all(|open| open.request.is_none());
        let event = match answered && self.to_client.is_empty() {
            true => Event::Written,
            false => Event::Leave {
                answered,
                late: Instant::now() >= leave_by,
            },
        };
        self.handle(event, &Subject::None);
        self.ended
    }

    // ---- the transitions --------------------------------------------------

    /// The one place where the state changes: asks [`state::next`] what
    /// `event` does in the current state, takes the state it gives and
    /// carries out its actions. `subject` is what the event is about.
    fn handle(&mut self, event: Event, subject: &Subject) {
        let (to, actions) = state::next(self.state(), event);
        self.session = to.session;
        self.work = to.work;
        self.analysis = to.analysis;
        self.failed_starts = to.failed_starts;
        for action in actions {
            self.perform(action, subject);
        }
    }

    fn perform(&mut self, action: Action, subject: &Subject) {
        let request = match subject {
            Subject::Request(request) => Some(request),
            _ => None,
        };
        match action {
            Action::StartWorker => {
                let is_initialize = |request: &&Arc<Request>| {
                    request.method == lsp_types::request::Initialize::METHOD
                };
                let initialize = request.filter(is_initialize).cloned();
                let initialize = initialize.or_else(|| self.carried.take());
                self.start_worker(initialize);
            }
            Action::StopWorker(why) => self.stop_worker(why),
            Action::FailLate => self.fail_late(),
            Action::Refuse(refusal) => {
                let Some(request) = request else { return };
                let (code, message) = match refusal {
                    Refusal::InitializedBefore => {
                        (ErrorCode::InvalidRequest, "initialize was sent before")
                    }
                    Refusal::NotInitialized => (
                        ErrorCode::ServerNotInitialized,
                        "initialize has not been sent",
                    ),
                    Refusal::NotServing => (
                        ErrorCode::ServerNotInitialized,
                        "initialized has not been sent",
                    ),
                    Refusal::ShuttingDown => {
                        (ErrorCode::InvalidRequest, "the server is shutting down")
                    }
                    Refusal::Held => (ErrorCode::RequestFailed, HELD),
                    Refusal::NoWorker => (ErrorCode::RequestFailed, NO_WORKER),
                };
                self.refuse(request.id.clone(), code, message);
            }
            Action::KeepInitialize => {
                self.initialize = request.map(|request| request.params.clone());
            }
            Action::ForgetInitialize => self.initialize = None,
            Action::Forward => {
                if let Some(request) = request {
                    self.forward(Arc::clone(request));
                }
            }
            Action::AnswerShutdown => {
                if let Some(request) = request {
                    self.send_client(Response::new_ok(request.id.clone(), ()));
                }
            }
            // Its own clock stands still while the client does not read
            Action::ShutdownBy => self.shutdown_by = Some(Instant::now() + self.limits.edit),
            Action::Hurry => self.hurry(),
            Action::Initialize => {
                if let Some(request) = request {
                    self.forward(Arc::clone(request));
                } else if let Some(params) = self.initialize.clone() {
                    let id = self.fresh_id();
                    self.worker_initialize = Some(id.clone());
                    self.ask(id, lsp_types::request::Initialize::METHOD, params);
                }
            }
            Action::Serve => self.serve(),
            Action::AnswerCancel => {
                if let Subject::Notification { notification, .. } = subject {
                    self.cancel(notification.params.clone());
                }
            }
            Action::CountEdit => self.edits += 1,
            Action::Tell => {
                let Subject::Notification { notification, seen } = subject else {
                    return;
                };
                let is_open =
                    notification.method == lsp_types::notification::DidOpenTextDocument::METHOD;
                match seen {
                    Some(document) if is_open => {
                        self.send_worker(ToWorker::Open(Arc::clone(document)))
                    }
                    Some(document) => self.send_worker(ToWorker::Change(Arc::clone(document))),
                    None => self.send_worker(Message::Notification(notification.clone())),
                }
            }
            Action::PassAnswer => {
                if let Subject::Answer(response) = subject {
                    self.send_worker(Message::Response(response.clone()));
                }
            }
            Action::EnableAnalysis => {
                self.tell(SetAnalysis::METHOD, SetAnalysisParams { enabled: true })
            }
            Action::Sync => self.sync(),
            Action::AnswerOpen { restart } => {
                if let Subject::Stopped { why, reason } = subject {
                    self.answer_open(*why, reason, restart);
                }
            }
            Action::ClearDiagnostics => {
                // The diagnostics of the stopped worker are no longer backed
                // by one
                for uri in std::mem::take(&mut self.reported) {
                    self.publish(&uri, vec![]);
                }
            }
            Action::Warn => {
                let Subject::Stopped { reason, .. } = subject else {
                    return;
                };
                self.send_client(Notification::new(
                    lsp_types::notification::ShowMessage::METHOD.to_string(),
                    lsp_types::ShowMessageParams {
                        typ: lsp_types::MessageType::WARNING,
                        message: format!(
                            "FPP: the language server was restarted: {reason}. Semantic checks \
                             are off until a document changes."
                        ),
                    },
                ));
            }
            Action::SayWaiting => {
                fpp_core::error_line!(
                    "fpp_lsp_server: the worker keeps failing; waiting for a change"
                );
            }
            Action::AskAgain => {
                for request in std::mem::take(&mut self.again) {
                    self.request(request);
                }
            }
            Action::LeaveBy(grace) => {
                let grace = match grace {
                    Grace::Requests => self.limits.time,
                    Grace::Answers => self.limits.edit,
                };
                self.leave_by = Some(Instant::now() + grace);
            }
            Action::End => self.ended = true,
        }
    }

    fn send_client(&mut self, message: impl Into<Message>) {
        self.pass_client(ToClient::Message(message.into()));
    }

    fn pass_client(&mut self, message: ToClient) {
        if self.to_client.is_empty() {
            // The time the client has for it starts now
            self.client_took = Instant::now();
        }
        self.to_client.push(message);
    }

    fn fresh_id(&mut self) -> RequestId {
        self.next_id += 1;
        // Not an identifier a worker makes up for its own requests
        RequestId::from(format!("fpp-supervisor/{}", self.next_id))
    }

    // ---- the worker -------------------------------------------------------

    /// Starts a worker ([`Action::StartWorker`]). `initialize` is the
    /// request of the client, if the worker is started for it.
    fn start_worker(&mut self, initialize: Option<Arc<Request>>) {
        self.last_contact = self.clock.now();
        self.resident = None;
        let options = WorkerOptions {
            analysis: self.analysis == Analysis::On,
            memory: self.limits.memory,
            ..self.options.clone()
        };
        let for_initialize = initialize.is_some();
        let subject = initialize.map_or(Subject::None, Subject::Request);
        match Worker::start(&options) {
            Ok(worker) => {
                self.worker = Some(worker);
                self.handle(Event::Started, &subject);
            }
            Err(error) => {
                fpp_core::error_line!("fpp_lsp_server: cannot start the worker: {error}");
                self.handle(Event::StartFailed { for_initialize }, &subject);
            }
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

    /// Stops the worker ([`Action::StopWorker`]), if there is one
    fn stop_worker(&mut self, why: Stop) {
        let Some(mut worker) = self.worker.take() else {
            return;
        };
        let (status, out_of_memory) = worker.stop_after(Duration::ZERO);
        let why = match why {
            Stop::Ended if out_of_memory => Stop::OutOfMemory,
            why => why,
        };
        let reason = self.reason(why, &status);
        fpp_core::error_line!("fpp_lsp_server: the worker was stopped: {reason}");
        self.to_worker.clear();
        self.open_ids.clear();
        self.open_weight = 0;
        self.hurry = None;
        self.working = false;
        self.outdated_task = None;
        self.asked.clear();
        let owed_initialize = self.open.values().any(|open| {
            let request = open.request.as_ref();
            request.is_some_and(|request| request.method == lsp_types::request::Initialize::METHOD)
        });
        let event = Event::Stopped {
            why,
            owed_initialize,
        };
        self.handle(event, &Subject::Stopped { why, reason });
    }

    fn is_initialize(&self, open: &Open) -> bool {
        let request = open.request.as_ref();
        self.worker_initialize.as_ref() == Some(&open.id)
            || request
                .is_some_and(|request| request.method == lsp_types::request::Initialize::METHOD)
    }

    /// Answers the requests that are over their time with an error
    /// ([`Action::FailLate`]). The worker goes on: it may be in the
    /// analysis of the text, whose diagnostics must not depend on how fast
    /// the machine is. What it answers to these requests later is dropped.
    fn fail_late(&mut self) {
        let now = self.clock.now();
        let late = self.open.iter();
        let late = late.take_while(|(_, open)| open.deadline <= now);
        let late: Vec<u64> = late
            .filter(|(_, open)| !self.is_initialize(open) && !is_shutdown(open))
            .map(|(at, _)| *at)
            .collect();
        let reason = self.reason(Stop::Time, "");
        for at in late {
            let Some(open) = self.forget(at) else {
                continue;
            };
            self.open_ids.remove(&open.id);
            if open.request.is_some() {
                self.refuse(open.id, ErrorCode::RequestFailed, &not_answered(&reason));
            }
        }
    }

    /// Answers what the stopped worker left open ([`Action::AnswerOpen`])
    fn answer_open(&mut self, why: Stop, reason: &str, restart: bool) {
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
                    self.carried = Some(request);
                } else {
                    self.initialize = None;
                    self.refuse(open.id, ErrorCode::RequestFailed, &not_answered(reason));
                }
            } else if why == Stop::Edit && open.edits == self.edits && !self.session.is_closing() {
                self.again.push(request);
            } else if why == Stop::Edit {
                let message = "the document changed before the request was answered";
                self.refuse(open.id, ErrorCode::ContentModified, message);
            } else {
                self.refuse(open.id, ErrorCode::RequestFailed, &not_answered(reason));
            }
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
            Stop::OutOfMemory => {
                let limit = self.limits.memory >> 20;
                // What the system counted against what the allocator did
                match self.resident {
                    Some(resident) => format!(
                        "it reached the memory limit of {limit} MiB (resident memory last read: {} MiB)",
                        resident >> 20
                    ),
                    None => format!("it reached the memory limit of {limit} MiB"),
                }
            }
            Stop::Ended => format!("it ended unexpectedly ({status})"),
            Stop::Output => format!(
                "it wrote something that is not a message of at most {} bytes",
                crate::transport::MAX_WORKER_CONTENT_LENGTH
            ),
            Stop::Edit => "a document changed while it was busy".to_string(),
            Stop::Shutdown => "the client asked for the shutdown while it was busy".to_string(),
            Stop::Held => HELD.to_string(),
        }
    }

    // ---- messages of the client -------------------------------------------

    fn on_client(&mut self, event: ClientEvent) {
        if let Some(answer) = event.rejection {
            return self.pass_client(ToClient::Frame(answer.into()));
        }
        match event.message {
            Message::Request(request) => self.request(Arc::new(request)),
            Message::Response(response) => {
                // An answer to a worker that is gone is dropped
                if let Some(id) = self.asked.remove(&response.id) {
                    let answer = Response {
                        id,
                        ..with_result(response)
                    };
                    self.handle(Event::Answer, &Subject::Answer(answer));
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
        let event = match request.method.as_str() {
            lsp_types::request::Initialize::METHOD => Event::Initialize,
            lsp_types::request::Shutdown::METHOD => Event::Shutdown,
            _ => Event::Request,
        };
        self.handle(event, &Subject::Request(request));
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
        let event = match method {
            lsp_types::notification::Initialized::METHOD => Event::Initialized,
            lsp_types::notification::Cancel::METHOD => Event::Cancel,
            _ if is_edit => Event::Edit,
            _ => Event::Notification,
        };
        // The document as the worker is to see it, where it still is open
        let seen = document.and_then(|change| self.follow(change));
        self.handle(event, &Subject::Notification { notification, seen });
    }

    /// With the flow held: the request the client cancels is answered as
    /// cancelled here, and what the worker answers to it later is dropped.
    /// The worker is not told. `initialize` and `shutdown` are not
    /// cancelled: the session depends on their answers.
    fn cancel(&mut self, params: serde_json::Value) {
        let Ok(params) = serde_json::from_value::<lsp_types::CancelParams>(params) else {
            return;
        };
        let id = match params.id {
            lsp_types::NumberOrString::Number(id) => RequestId::from(id),
            lsp_types::NumberOrString::String(id) => RequestId::from(id),
        };
        let session = [
            lsp_types::request::Initialize::METHOD,
            lsp_types::request::Shutdown::METHOD,
        ];
        let Some(&at) = self.open_ids.get(&id) else {
            return;
        };
        let cancels = self.open.get(&at).and_then(|open| open.request.as_ref());
        if cancels.is_some_and(|request| !session.contains(&request.method.as_str())) {
            self.open_ids.remove(&id);
            self.forget(at);
            let message = "the request was cancelled";
            self.refuse(id, ErrorCode::RequestCanceled, message);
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
        if self.working && self.outdated_task.is_none() {
            self.outdated_task = Some(self.clock.now() + self.limits.edit);
        }
    }

    // ---- messages of the worker -------------------------------------------

    /// A message of the worker; `None` when its output has ended
    fn on_worker(&mut self, message: Option<FromWorker>) {
        let Some(message) = message else {
            // After `shutdown` the worker ends as it should
            return self.handle(Event::WorkerEnded, &Subject::None);
        };
        self.last_contact = self.clock.now();
        match message {
            FromWorker::Response { id, frame } => {
                let Some(at) = self.open_ids.remove(&id) else {
                    return;
                };
                let open = self.forget(at);
                let request = open.and_then(|open| open.request);
                let is_initialize = self.worker_initialize.take_if(|own| *own == id).is_some()
                    || request.as_ref().is_some_and(|request| {
                        request.method == lsp_types::request::Initialize::METHOD
                    });
                if !is_initialize {
                    // It got through what the client has said so far. The
                    // answer to `initialize` does not show that: a worker
                    // that ends over the documents every time is not
                    // started without end
                    self.handle(Event::WorkerAnswered, &Subject::None);
                }
                if request.is_some() {
                    self.answers += u64::from(!is_initialize);
                    let copies = match self.plant.filter(|_| !is_initialize) {
                        Some(plant) => plant.copies(self.answers),
                        None => 1,
                    };
                    for _ in 0..copies {
                        self.pass_client(ToClient::Frame(frame.clone()));
                    }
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
            FromWorker::Working(working) => {
                self.working = working;
                if !working {
                    self.outdated_task = None;
                    // What waited for the task has its time from now
                    let due = self.clock.now() + self.limits.time;
                    for open in self.open.values_mut() {
                        if !is_shutdown(open) {
                            open.deadline = open.deadline.max(due);
                        }
                    }
                }
            }
            FromWorker::Problem(problem) => {
                fpp_core::error_line!("fpp_lsp_server: the worker wrote no message: {problem}");
                self.handle(Event::WorkerProblem, &Subject::None);
            }
        }
    }

    // ---- the limits -------------------------------------------------------

    /// Stops a worker that holds more than its memory limit. Returns whether
    /// there is a worker after it.
    fn check_memory(&mut self) -> bool {
        let used = self.worker.as_mut().map(|worker| worker.memory());
        match used {
            Some(Some(used)) if used > self.limits.memory => {
                self.over_memory = used;
                self.handle(Event::OverMemory, &Subject::None);
                false
            }
            Some(used) => {
                self.resident = used.or(self.resident);
                true
            }
            None => false,
        }
    }

    fn check(&mut self) {
        if !self.check_memory() {
            return;
        }
        // On the wall clock: the worker has not answered `shutdown`
        if self.shutdown_by.is_some_and(|by| Instant::now() >= by) {
            self.shutdown_by = None;
            return self.handle(Event::ShutdownLate, &Subject::None);
        }
        let now = self.clock.now();
        let hurried = self
            .hurry
            .is_some_and(|(until, due)| due <= now && self.open.range(..=until).next().is_some())
            || self.outdated_task.is_some_and(|due| due <= now);
        // The oldest is due first: all but the shutdown have the same limit,
        // and the shutdown hurries
        let late = self
            .open
            .values()
            .next()
            .filter(|open| open.deadline <= now)
            .map(|open| match open {
                _ if is_shutdown(open) => Late::Edit,
                _ if self.is_initialize(open) => Late::Initialize,
                _ if self.working => Late::Request,
                _ => Late::Handler,
            });
        if hurried {
            return self.handle(Event::Overdue(Late::Edit), &Subject::None);
        }
        if let Some(late) = late {
            return self.handle(Event::Overdue(late), &Subject::None);
        }
        let idle = now.saturating_sub(self.last_contact) >= IDLE_CHECK;
        if self.open.is_empty() && idle {
            self.last_contact = now;
            self.handle(Event::Idle, &Subject::None);
        }
    }
}

fn is_shutdown(open: &Open) -> bool {
    let request = open.request.as_ref();
    request.is_some_and(|request| request.method == lsp_types::request::Shutdown::METHOD)
}

const NO_WORKER: &str =
    "the language server keeps failing on this project; it starts again when a document changes";

const HELD: &str = "the language server holds all it may: the client does not read what is \
                    written to it, or asks faster than it is answered";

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
