//! The states of the supervisor and its one transition function, [`next`]:
//! what the supervisor does on an event depends on its [`State`] and on
//! nothing else, and its state changes nowhere else. `supervisor.rs` turns
//! what happens into an [`Event`], and carries out the [`Action`]s; the
//! data (requests, documents, queues, clocks) is there.
//!
//! `docs/lsp-supervisor-transitions.md` is the table of this function over
//! every reachable state and event; `tests/supervisor_transitions.rs`
//! generates it and checks every reachable pair. `tests/supervisor_states.rs`
//! includes this file too and puts a server into the states.

/// How far the session with the client is
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Session {
    /// The client has not sent `initialize`
    Fresh,
    /// It has sent `initialize` and not `initialized`: a worker is sent its
    /// `initialize` and nothing else
    Initializing,
    /// It has sent `initialized`
    Serving,
    /// It has sent `shutdown`: no worker is started any more
    ShuttingDown,
    /// Its input has ended, with `exit` or without: what it asked before is
    /// answered, and the supervisor ends by a time of the wall clock
    Leaving {
        /// It had sent `shutdown`
        clean: bool,
    },
    /// Its input has ended and its requests are answered, or their time is
    /// over: no worker is started any more, and it has the edit limit of
    /// the wall clock to take what is for it
    Draining {
        /// It had sent `shutdown`
        clean: bool,
    },
}

impl Session {
    /// For the test of the states
    #[allow(dead_code)]
    pub const ALL: [Session; 8] = [
        Session::Fresh,
        Session::Initializing,
        Session::Serving,
        Session::ShuttingDown,
        Session::Leaving { clean: false },
        Session::Leaving { clean: true },
        Session::Draining { clean: false },
        Session::Draining { clean: true },
    ];

    /// The client has asked for the shutdown, or has ended its input
    pub fn is_closing(self) -> bool {
        !matches!(
            self,
            Session::Fresh | Session::Initializing | Session::Serving
        )
    }

    /// No worker is started any more: the client has asked for the
    /// shutdown, or the time of its requests is over
    pub fn is_closed(self) -> bool {
        matches!(
            self,
            Session::ShuttingDown | Session::Leaving { clean: true } | Session::Draining { .. }
        )
    }

    /// The client has asked for the shutdown
    pub fn is_shut_down(self) -> bool {
        matches!(
            self,
            Session::ShuttingDown
                | Session::Leaving { clean: true }
                | Session::Draining { clean: true }
        )
    }
}

/// The worker
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Work {
    /// There is none: the workers keep failing, or the session is closing.
    /// One is started when a document changes
    Absent,
    /// There is none: it was stopped because the supervisor could not pass
    /// on what the client said ([`Flow::Held`]). One is started when the
    /// flow is free
    Behind,
    /// It has answered nothing since it started, or `initialize` only
    Starting,
    /// It has answered something after `initialize`: it got through what
    /// the client had said
    Answering,
}

impl Work {
    /// For the test of the states
    #[allow(dead_code)]
    pub const ALL: [Work; 4] = [Work::Absent, Work::Behind, Work::Starting, Work::Answering];
}

/// Whether the supervisor can hold more
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Flow {
    Free,
    /// It holds its budget: the client does not read what is for it, or the
    /// worker does not take or answer what is for it. The client is still
    /// read. Its requests are refused, what it cancels is answered as
    /// cancelled, and anything else it says stops the worker, which could
    /// not be told ([`Work::Behind`])
    Held,
}

impl Flow {
    /// For the test of the states
    #[allow(dead_code)]
    pub const ALL: [Flow; 2] = [Flow::Free, Flow::Held];
}

/// Whether a worker that starts runs the semantic analysis
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Analysis {
    On,
    /// A worker did not get through the current text: the next ones leave
    /// the analysis out until the text changes
    Off,
}

impl Analysis {
    /// For the test of the states
    #[allow(dead_code)]
    pub const ALL: [Analysis; 2] = [Analysis::On, Analysis::Off];
}

/// Whether the client takes what is written to it
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Client {
    Reading,
    /// Something waits for it, and it has taken nothing for the edit limit
    /// of the wall clock. Its `shutdown` is answered without the worker,
    /// and once its input has ended the supervisor ends at once
    Stalled,
}

impl Client {
    /// For the test of the states
    #[allow(dead_code)]
    pub const ALL: [Client; 2] = [Client::Reading, Client::Stalled];
}

/// After this many workers in a row that were stopped before they answered
/// anything but `initialize`, no worker is started until a document changes
pub const MAX_FAILED_STARTS: u8 = 3;

/// The state of the supervisor. `client` and `flow` are read from the
/// queues, the allocator and the clock each time ([`next`] never changes
/// them); the others change in [`next`] only.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub struct State {
    pub session: Session,
    pub work: Work,
    pub analysis: Analysis,
    pub client: Client,
    pub flow: Flow,
    /// The workers in a row that were stopped while [`Work::Starting`], at
    /// most [`MAX_FAILED_STARTS`]
    pub failed_starts: u8,
}

/// Why a worker is stopped
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Stop {
    /// A request was not answered in its time, and the worker was in no
    /// task: `initialize`, the handler of a request, or the requests of a
    /// client whose input has ended
    Time,
    /// It held more than its memory limit
    Memory,
    /// It ended itself at its memory limit
    OutOfMemory,
    /// It ended unasked
    Ended,
    /// It wrote something that is not a message
    Output,
    /// A document changed and it did not finish what was asked before
    Edit,
    /// The client asked for the shutdown
    Shutdown,
    /// The supervisor could not pass on what the client said
    Held,
}

impl Stop {
    #[allow(dead_code)]
    pub const ALL: [Stop; 8] = [
        Stop::Time,
        Stop::Memory,
        Stop::OutOfMemory,
        Stop::Ended,
        Stop::Output,
        Stop::Edit,
        Stop::Shutdown,
        Stop::Held,
    ];
}

/// What happens to the supervisor
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Event {
    /// The supervisor starts
    Begin,
    /// Each turn of its loop
    Turn,

    // ---- the client; not read once its input has ended
    /// The request `initialize`
    Initialize,
    /// The request `shutdown`
    Shutdown,
    /// Any other request
    Request,
    /// The notification `initialized`
    Initialized,
    /// The notification `$/cancelRequest`
    Cancel,
    /// A notification that changes a document or the watched files
    Edit,
    /// Any other notification
    Notification,
    /// The answer to a request of the worker
    Answer,
    /// Its input has ended, with `exit` or without
    InputEnded,

    // ---- after the input has ended, each turn one of these two
    /// Its requests are answered and it has taken all that was for it
    Written,
    /// Otherwise: whether its requests are all answered, and whether the
    /// time it was given is over
    Leave { answered: bool, late: bool },

    // ---- the worker; there is one
    /// It answered something that is not `initialize`
    WorkerAnswered,
    /// Its output has ended
    WorkerEnded,
    /// It wrote something that is not a message
    WorkerProblem,
    /// It holds more than its memory limit
    OverMemory,
    /// It has not answered `shutdown` in the edit limit
    ShutdownLate,
    /// Something it owes is late
    Overdue(Late),
    /// It owes nothing and has said nothing for a while
    Idle,

    // ---- what the supervisor did, on [`Action::StopWorker`] and
    // [`Action::StartWorker`]
    /// The worker is stopped; whether it owed the answer to the
    /// `initialize` of the client
    Stopped { why: Stop, owed_initialize: bool },
    /// A worker runs
    Started,
    /// The system did not start one; whether this was for the `initialize`
    /// of the client
    StartFailed { for_initialize: bool },
}

/// What the worker owes for too long
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Late {
    /// What it was asked before a document changed, for the edit limit
    /// since the change: the next worker starts on the new text
    Edit,
    /// The answer to `initialize`, for the time limit. It has read no
    /// document yet
    Initialize,
    /// The answer to another request, for the time limit, while it is in
    /// a task (reading the project, parsing, the analysis). The request
    /// fails; the worker goes on, since the task produces the diagnostics
    /// of the text, and those do not depend on the clock
    Request,
    /// The answer to another request, for the time limit, while it is in
    /// no task: it is in the handler of a request, which produces no
    /// diagnostics
    Handler,
}

impl Late {
    #[allow(dead_code)]
    pub const ALL: [Late; 4] = [Late::Edit, Late::Initialize, Late::Request, Late::Handler];
}

/// Why a request of the client is refused
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Refusal {
    InitializedBefore,
    NotInitialized,
    NotServing,
    ShuttingDown,
    Held,
    NoWorker,
}

/// The time the client gets once its input has ended
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Grace {
    /// The time limit of a request: for its requests to be answered
    Requests,
    /// The edit limit: to take what is written to it
    Answers,
}

/// What the supervisor does on an event, in this order
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Action {
    /// Start a worker (for the `initialize` of the client, if the event is
    /// one or the stopped worker owed it), then [`Event::Started`] or
    /// [`Event::StartFailed`]
    StartWorker,
    /// Stop the worker if there is one, then [`Event::Stopped`]
    StopWorker(Stop),
    /// Answer the requests that are over their time with an error and
    /// drop what the worker answers to them later. The worker is not
    /// stopped
    FailLate,
    /// Refuse the request of the client
    Refuse(Refusal),
    /// Keep the parameters of `initialize` for the workers to come
    KeepInitialize,
    /// Forget them: the `initialize` of the client was refused
    ForgetInitialize,
    /// Pass the request on to the worker
    Forward,
    /// Answer `shutdown` without the worker
    AnswerShutdown,
    /// The worker has the edit limit of the wall clock to answer `shutdown`
    ShutdownBy,
    /// The worker has the edit limit to finish what it was asked so far
    Hurry,
    /// Send the worker its `initialize`: that of the client, or one of the
    /// supervisor with the parameters the client gave
    Initialize,
    /// Send the worker `initialized` and the open documents
    Serve,
    /// Answer the request that the client cancels as cancelled
    AnswerCancel,
    /// Count an edit: requests asked before it are out of date
    CountEdit,
    /// Pass the notification on to the worker
    Tell,
    /// Pass the answer of the client on to the worker
    PassAnswer,
    /// Tell the worker to analyze again
    EnableAnalysis,
    /// Ask the worker to answer once it has handled everything sent so far
    Sync,
    /// Answer what the stopped worker left open: `shutdown` with success;
    /// `initialize` is kept for the next worker (`restart`) or refused;
    /// after an edit, requests asked since are kept to be asked again and
    /// the others are refused as out of date; the rest is refused
    AnswerOpen { restart: bool },
    /// Withdraw the diagnostics of the stopped worker
    ClearDiagnostics,
    /// Tell the user that the server was restarted without the analysis
    Warn,
    /// Say that no worker is started until a document changes
    SayWaiting,
    /// Ask the next worker what was kept by [`Action::AnswerOpen`]
    AskAgain,
    /// The supervisor ends by this time
    LeaveBy(Grace),
    /// The supervisor ends
    End,
}

impl Work {
    /// A worker runs
    pub fn is_running(self) -> bool {
        matches!(self, Work::Starting | Work::Answering)
    }
}

/// The transition function of the supervisor: the state after `event` in
/// `state`, and what the supervisor does.
pub fn next(state: State, event: Event) -> (State, Vec<Action>) {
    use Action as A;
    let mut to = state;
    let mut actions = Vec::new();
    let held = state.flow == Flow::Held;
    let running = state.work.is_running();
    let stop_as = |otherwise: Stop| match state.session.is_shut_down() {
        // After `shutdown` the worker ends as it should
        true => Stop::Shutdown,
        false => otherwise,
    };
    match event {
        Event::Begin => actions.push(A::StartWorker),
        Event::Turn => {
            // Not once the client has asked for the shutdown or its time
            // is over: no worker is started any more
            if state.work == Work::Behind && !held && !state.session.is_closed() {
                actions.push(A::StartWorker);
            }
        }

        Event::Initialize => {
            if state.session != Session::Fresh {
                actions.push(A::Refuse(Refusal::InitializedBefore));
            } else if held {
                actions.push(A::Refuse(Refusal::Held));
            } else {
                to.session = Session::Initializing;
                actions.push(A::KeepInitialize);
                if running {
                    actions.push(A::Forward);
                } else {
                    // One more attempt, for a client that tries again
                    to.failed_starts = MAX_FAILED_STARTS - 1;
                    actions.push(A::StartWorker);
                }
            }
        }
        Event::Shutdown => {
            if state.session == Session::Fresh {
                actions.push(A::Refuse(Refusal::NotInitialized));
            } else if state.session > Session::ShuttingDown {
                // Does not occur: the client is not read any more
            } else {
                to.session = Session::ShuttingDown;
                actions.push(A::AnswerShutdown);
                if !running || state.session == Session::ShuttingDown {
                    // Answered here
                } else if state.session == Session::Initializing
                    || held
                    || state.client == Client::Stalled
                {
                    // The worker waits for `initialized` and takes nothing
                    // else, cannot be told, or waits for a client that does
                    // not read
                    actions.push(A::StopWorker(Stop::Shutdown));
                } else {
                    // The worker answers
                    actions.clear();
                    actions.extend([A::ShutdownBy, A::Forward, A::Hurry]);
                }
            }
        }
        Event::Request => {
            let refusal = match state.session {
                Session::Fresh => Some(Refusal::NotInitialized),
                Session::Initializing => Some(Refusal::NotServing),
                Session::Serving if held => Some(Refusal::Held),
                Session::Serving if !running => Some(Refusal::NoWorker),
                Session::Serving => None,
                // After the input has ended this does not occur: the client
                // is not read any more
                Session::ShuttingDown | Session::Leaving { .. } | Session::Draining { .. } => {
                    Some(Refusal::ShuttingDown)
                }
            };
            actions.push(refusal.map_or(A::Forward, A::Refuse));
        }
        Event::Initialized => {
            if state.session == Session::Initializing {
                to.session = Session::Serving;
                actions.push(match held {
                    true => A::StopWorker(Stop::Held),
                    false => A::Serve,
                });
            }
        }
        Event::Cancel if held => actions.push(A::AnswerCancel),
        Event::Cancel | Event::Edit | Event::Notification => {
            let is_edit = event == Event::Edit;
            let serving = state.session == Session::Serving;
            if state.session < Session::Serving {
                // Before `initialized` the worker takes nothing. What is
                // said of the documents is kept, the rest has no meaning yet
            } else if held {
                // The worker cannot be told: the next one is, of all of it
                actions.extend(is_edit.then_some(A::CountEdit));
                actions.push(A::StopWorker(Stop::Held));
            } else if is_edit && serving && !running {
                // One more attempt on the new text, still without the analysis
                actions.extend([A::CountEdit, A::StartWorker]);
            } else {
                actions.extend(is_edit.then_some(A::CountEdit));
                // A worker that is starting is reading the project and is
                // left to do so
                if is_edit && serving && state.work != Work::Starting {
                    actions.push(A::Hurry);
                }
                actions.push(A::Tell);
                // After the edit: the analysis is for the new text, not for
                // the one it was switched off over
                if is_edit && serving && state.analysis == Analysis::Off {
                    to.analysis = Analysis::On;
                    actions.push(A::EnableAnalysis);
                }
                if running && event != Event::Cancel {
                    actions.push(A::Sync);
                }
            }
        }
        Event::Answer => actions.push(match held {
            // The worker waits for an answer it cannot be given
            true => A::StopWorker(Stop::Held),
            false => A::PassAnswer,
        }),
        Event::InputEnded => {
            // What the client asked is still answered, each request within
            // its bound
            to.session = Session::Leaving {
                clean: state.session.is_shut_down(),
            };
            actions.push(A::LeaveBy(Grace::Requests));
        }

        Event::Written => {
            if matches!(
                state.session,
                Session::Leaving { .. } | Session::Draining { .. }
            ) {
                actions.push(A::End);
            }
        }
        Event::Leave { answered, late } => match state.session {
            Session::Leaving { clean } => {
                if answered || (late && state.client == Client::Reading) {
                    // The client gets the edit limit to take the answers
                    to.session = Session::Draining { clean };
                    actions.push(A::LeaveBy(Grace::Answers));
                }
                if state.client == Client::Stalled {
                    // Nothing more gets to this client
                    actions.push(A::End);
                } else if late && !answered {
                    // The time of the requests is over: they are answered so
                    actions.push(A::StopWorker(Stop::Time));
                }
            }
            Session::Draining { .. } if late || state.client == Client::Stalled => {
                actions.push(A::End);
            }
            _ => {}
        },

        Event::WorkerAnswered => {
            // It got through what the client has said so far. The answer to
            // `initialize` does not show that: a worker that ends over the
            // documents every time is not started without end
            to.work = Work::Answering;
            to.failed_starts = 0;
        }
        Event::WorkerEnded => actions.push(A::StopWorker(stop_as(Stop::Ended))),
        Event::WorkerProblem => actions.push(A::StopWorker(Stop::Output)),
        Event::OverMemory => actions.push(A::StopWorker(Stop::Memory)),
        Event::ShutdownLate => actions.push(A::StopWorker(Stop::Shutdown)),
        Event::Overdue(Late::Edit) => actions.push(A::StopWorker(stop_as(Stop::Edit))),
        Event::Overdue(Late::Initialize | Late::Handler) => {
            actions.push(A::StopWorker(stop_as(Stop::Time)))
        }
        Event::Overdue(Late::Request) => actions.push(A::FailLate),
        Event::Idle => {
            if state.session >= Session::Serving {
                actions.push(A::Sync);
            }
        }

        Event::Stopped {
            why,
            owed_initialize,
        } => {
            // Stopped for the client, not over what it was doing
            let unasked = !matches!(why, Stop::Shutdown | Stop::Held);
            if state.work == Work::Starting && unasked {
                to.failed_starts = (state.failed_starts + 1).min(MAX_FAILED_STARTS);
            }
            to.work = match why {
                Stop::Held => Work::Behind,
                _ => Work::Absent,
            };
            let closed = state.session.is_closed();
            let restart = unasked && !closed && to.failed_starts < MAX_FAILED_STARTS;
            if owed_initialize && !restart && state.session == Session::Initializing {
                // It is refused: the client may send another
                to.session = Session::Fresh;
            }
            actions.extend([A::AnswerOpen { restart }, A::ClearDiagnostics]);
            if unasked {
                if !matches!(why, Stop::Edit | Stop::Time) {
                    // Most likely the analysis of the current text; do not
                    // repeat it. Not over the time: a worker is not stopped
                    // over the time of the analysis, so the diagnostics of
                    // a text do not depend on the clock
                    to.analysis = Analysis::Off;
                    actions.push(A::Warn);
                }
                actions.push(match restart {
                    true => A::StartWorker,
                    false => A::SayWaiting,
                });
                actions.push(A::AskAgain);
            }
        }
        Event::Started => {
            to.work = Work::Starting;
            actions.push(A::Initialize);
            if state.session >= Session::Serving {
                actions.push(A::Serve);
            }
        }
        Event::StartFailed { for_initialize } => {
            to.work = Work::Absent;
            to.failed_starts = MAX_FAILED_STARTS;
            if for_initialize {
                if state.session == Session::Initializing {
                    to.session = Session::Fresh;
                }
                actions.extend([A::ForgetInitialize, A::Refuse(Refusal::NoWorker)]);
            }
        }
    }
    (to, actions)
}

impl State {
    /// The line that says the state, for the test of the states
    /// (`--fault-injection`)
    pub fn line(self) -> String {
        format!("fpp_lsp_server: state {self:?}")
    }
}
