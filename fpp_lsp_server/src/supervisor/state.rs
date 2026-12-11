//! The states of the supervisor. What it does with a message of the client
//! or an end of the worker depends on these three and on nothing else that
//! is a state: `tests/supervisor_states.rs` includes this file and puts a
//! server into every combination of them.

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
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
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
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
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
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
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
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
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

/// The state of the supervisor
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct State {
    pub session: Session,
    pub work: Work,
    pub analysis: Analysis,
    pub client: Client,
    pub flow: Flow,
}

impl State {
    /// The line that says the state, for the test of the states
    /// (`--fault-injection`)
    pub fn line(self) -> String {
        format!("fpp_lsp_server: state {self:?}")
    }
}
