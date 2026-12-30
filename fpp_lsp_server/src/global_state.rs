pub use crate::analysis::Task;
use crate::diagnostics::LspDiagnosticsEmitter;
use crate::progress::Progress;
use crate::{lsp, lsp_ext, vfs};
use crossbeam_channel::{Receiver, Sender};
use fpp_analysis::Analysis;
use fpp_core::{CompilerContext, SourceFile};
use lsp_server::RequestId;
use lsp_types::request::Request as _;
use lsp_types::{ProgressToken, SemanticTokens, Uri, WorkspaceFolder};
use rustc_hash::{FxHashMap, FxHashSet};
use std::sync::{Arc, PoisonError};
use std::time::{Duration, Instant};

pub(crate) type ReqHandler = fn(&mut GlobalState, lsp_server::Response);
type ReqQueue = lsp_server::ReqQueue<(String, Instant), ReqHandler>;

/// How long the main loop waits after the last edit-driven change before running
/// semantic analysis. A burst of edits resets this window (every task/message
/// resets it), so we run analysis once—when typing settles—instead of once per
/// keystroke. Analysis re-checks every cached translation unit and is the
/// dominant cost of an edit, so coalescing it keeps the server responsive.
const ANALYSIS_DEBOUNCE: Duration = Duration::from_millis(150);

#[derive(Debug)]
pub struct TranslationUnitCache {
    pub file: SourceFile,
    pub ast: fpp_ast::TransUnit,
    pub include_context_map: FxHashMap<SourceFile, fpp_parser::IncludeParentKind>,
    pub gc: fpp_core::GarbageCollectionSet,
    pub diagnostics: FxHashSet<usize>,
    /// The reference identifiers that the nodes of the unit hold: those of
    /// parsing the file, of the files it includes, and of its state enums.
    /// The tools number all files, then all includes, then all enums, and
    /// each analysis numbers the cached units so (see `Task::Analysis`).
    pub node_ids: std::sync::Mutex<[std::ops::Range<usize>; 3]>,
}

#[derive(Debug, Default, Clone, PartialEq, Eq)]
pub enum Workspace {
    #[default]
    None,
    LocsFile(Uri),
    /// `.fpp-lsp` names a locs file that cannot be read: no project, until
    /// the file is there
    LocsUnreadable(Uri),
    Full,
}

impl Workspace {
    /// Whether there are project files to analyze a document with.
    pub fn is_project(&self) -> bool {
        matches!(self, Workspace::LocsFile(_) | Workspace::Full)
    }

    /// The locs file that the configuration names, readable or not.
    pub fn locs_file(&self) -> Option<&Uri> {
        match self {
            Workspace::LocsFile(uri) | Workspace::LocsUnreadable(uri) => Some(uri),
            Workspace::None | Workspace::Full => None,
        }
    }
}

pub struct TaskWithReply {
    task: Task,
    reply_to: Option<RequestId>,
}

pub struct GlobalState {
    sender: Sender<lsp_server::Message>,
    req_queue: ReqQueue,

    task_rx: Receiver<TaskWithReply>,
    task_tx: Sender<TaskWithReply>,

    pub(crate) vfs: vfs::Vfs,

    pub(crate) shutdown_requested: bool,

    /// The folders of the workspace, by the URIs of their real paths
    pub(crate) workspace_folders: Option<Vec<WorkspaceFolder>>,
    /// The folders as the client named them
    client_folders: Option<Vec<WorkspaceFolder>>,
    /// The names of the client for the documents and the folders
    pub(crate) names: crate::uri::Names,
    pub(crate) workspace: Workspace,

    pub(crate) diagnostics: LspDiagnosticsEmitter,
    pub(crate) context: CompilerContext<LspDiagnosticsEmitter>,
    /// Top level files in project pointing to their translation unit
    pub(crate) cache: FxHashMap<SourceFile, Arc<TranslationUnitCache>>,
    /// The unit of each URI in `cache`, so that a changed document finds
    /// its unit without a look at every unit (a unit that was processed
    /// again may still be named here: it is no longer in `cache`)
    pub(crate) units: FxHashMap<String, SourceFile>,
    pub(crate) files: FxHashMap<String, Vec<SourceFile>>,
    /// Which files have a unit, as it follows from the project and the
    /// open documents (`GlobalState::reconcile`)
    pub(crate) state: crate::analysis::UnitIndex,
    /// Computed compiler analysis
    pub(crate) analysis: Arc<Analysis>,
    pub(crate) analysis_diagnostics: FxHashSet<usize>,
    /// What the last analysis added to the compiler context
    pub(crate) analysis_gc: fpp_core::GarbageCollectionSet,
    /// The parses of the documents asked about last
    pub(crate) parses: crate::handlers::Parses,
    /// Set when a cached translation unit has been reprocessed and the current
    /// `analysis` snapshot is stale. The main loop coalesces these into a single
    /// debounced `Task::Analysis` so a burst of edits triggers analysis only once.
    pub(crate) analysis_dirty: bool,
    /// The request `$/fpp/fault` is served (`--fault-injection`)
    pub(crate) fault_injection: bool,
    /// False while the supervisor has the semantic analysis switched off,
    /// after it had to stop the server over the cost of one.
    pub(crate) analysis_enabled: bool,
    /// URIs for which we last pushed a non-empty diagnostic set. Tracked so the next
    /// push can send an empty set to any URI that has since become clean, clearing
    /// stale diagnostics in the editor.
    pub(crate) published_uris: FxHashSet<String>,
    /// The URIs, as the client has them, with a list of diagnostics in the
    /// editor that is not empty ([`GlobalState::send`])
    shown: std::sync::Mutex<FxHashSet<String>>,

    /// True once the client was told that the workspace has no `.fpp-lsp`.
    pub(crate) no_project_notice_sent: bool,
    /// The `.fpp-lsp` files of other workspace folders that the client was
    /// last told are not used.
    pub(crate) unused_configurations_noticed: Vec<std::path::PathBuf>,
    /// The locs file that the client was last told cannot be read.
    pub(crate) locs_unreadable_noticed: Option<String>,

    pub(crate) capabilities: Arc<lsp::capabilities::ClientCapabilities>,

    /// Semantic tokens cache for computing deltas of semantic tokens
    pub(crate) semantic_tokens: FxHashMap<Uri, SemanticTokens>,
}

impl GlobalState {
    pub fn new(
        workspace_folders: Option<Vec<WorkspaceFolder>>,
        sender: Sender<lsp_server::Message>,
        capabilities: lsp::capabilities::ClientCapabilities,
    ) -> GlobalState {
        let (task_tx, task_rx) = crossbeam_channel::unbounded();
        let vfs = vfs::Vfs::new();
        let paths = vfs.paths().clone();
        let diagnostics =
            LspDiagnosticsEmitter::new(capabilities.negotiated_encoding(), paths.clone());
        let names = crate::uri::Names::new(
            paths,
            (workspace_folders.iter().flatten()).map(|folder| folder.uri.as_str()),
        );
        let client_folders = workspace_folders;
        let workspace_folders = real_folders(client_folders.as_deref(), &names);

        GlobalState {
            names,
            client_folders,
            sender,
            req_queue: Default::default(),
            task_rx,
            task_tx,
            vfs,
            shutdown_requested: false,
            no_project_notice_sent: false,
            unused_configurations_noticed: vec![],
            locs_unreadable_noticed: None,
            workspace_folders,
            workspace: Workspace::None,
            diagnostics: diagnostics.clone(),
            context: CompilerContext::new(diagnostics),
            cache: Default::default(),
            units: Default::default(),
            files: Default::default(),
            analysis: Arc::new(Analysis::new()),
            analysis_diagnostics: Default::default(),
            analysis_gc: Default::default(),
            parses: Default::default(),
            state: Default::default(),
            analysis_dirty: false,
            fault_injection: false,
            analysis_enabled: true,
            published_uris: Default::default(),
            shown: Default::default(),
            capabilities: Arc::new(capabilities),
            semantic_tokens: Default::default(),
        }
    }

    /// Sends `message` to the client, with every URI as the client knows
    /// the file
    ///
    /// An empty list of diagnostics goes out only for a URI that has a
    /// list in the editor: a file is found by the scan under one name and
    /// opened by the client under another, and the client is told nothing
    /// about a name under which it was shown nothing.
    pub(crate) fn send(&self, mut message: lsp_server::Message) {
        self.names.client_message(&mut message);
        if let lsp_server::Message::Notification(notification) = &message
            && notification.method
                == <lsp_types::notification::PublishDiagnostics as lsp_types::notification::Notification>::METHOD
            && let Some(uri) = notification.params.get("uri").and_then(|uri| uri.as_str())
        {
            let empty = (notification.params.get("diagnostics"))
                .and_then(|list| list.as_array())
                .is_some_and(|list| list.is_empty());
            let mut shown = self.shown.lock().unwrap_or_else(PoisonError::into_inner);
            if !empty {
                shown.insert(uri.to_string());
            } else if !shown.remove(uri) {
                return;
            }
        }
        // The client may be gone already; the main loop notices that itself.
        if self.sender.send(message).is_err() {
            tracing::warn!("the client closed the connection");
        }
    }

    pub(crate) fn register_request(
        &mut self,
        request: &lsp_server::Request,
        request_received: Instant,
    ) {
        self.req_queue.incoming.register(
            request.id.clone(),
            (request.method.clone(), request_received),
        );
    }

    pub(crate) fn send_request<R: lsp_types::request::Request>(
        &mut self,
        params: R::Params,
        handler: ReqHandler,
    ) {
        let request = self
            .req_queue
            .outgoing
            .register(R::METHOD.to_owned(), params, handler);
        self.send(request.into());
    }

    pub(crate) fn send_notification<N: lsp_types::notification::Notification>(
        &self,
        params: N::Params,
    ) {
        let not = lsp_server::Notification::new(N::METHOD.to_owned(), params);
        self.send(not.into());
    }

    pub(crate) fn respond(&mut self, response: lsp_server::Response) {
        if let Some((method, start)) = self.req_queue.incoming.complete(&response.id) {
            let duration = start.elapsed();
            tracing::debug!(name: "message response", method, %response.id, duration = format_args!("{:0.2?}", duration));
            self.send(response.into());
        } else {
            tracing::warn!(%response.id, "invalid response id")
        }
    }

    /// Registers and handles a request. This should only be called once per incoming request.
    fn on_new_request(&mut self, request_received: Instant, req: lsp_server::Request) {
        let _p =
            tracing::span!(tracing::Level::INFO, "GlobalState::on_new_request", req.method = ?req.method).entered();
        self.register_request(&req, request_received);
        self.on_request(req);
    }

    fn on_message(&mut self, start: Instant, msg: lsp_server::Message) {
        match msg {
            lsp_server::Message::Request(req) => {
                // An edit replaces the syntax tree at once but the analysis only
                // after the debounce. Answering from the old analysis would look
                // up the nodes of the new tree in it and return another symbol,
                // so bring the analysis up to date first.
                // The supervisor asks whether the loop is alive, not for the
                // analysis: the answer must not wait for it.
                if self.analysis_dirty && req.method != lsp_ext::SupervisorSync::METHOD {
                    self.analysis_dirty = false;
                    let _ = self.run_task(Task::Analysis);
                }
                self.on_new_request(start, req);
            }
            lsp_server::Message::Response(res) => {
                match self.req_queue.outgoing.complete(res.id.clone()) {
                    None => {}
                    Some(handler) => handler(self, res),
                }
            }
            lsp_server::Message::Notification(not) => {
                self.on_notification(not);
            }
        }
    }

    /// Runs `task` for the main loop: a panic in it is logged and is the
    /// error of the task, and the loop goes on (see `docs/lsp-robustness.md`).
    fn run_task(&mut self, task: Task) -> anyhow::Result<()> {
        let name = task.to_string();
        // An answer is no work
        let works = !matches!(task, Task::Response(_));
        if works {
            self.send_notification::<lsp_ext::Working>(true);
        }
        let done = crate::dispatcher::contained(|| {
            self.on_task(task);
            Ok(())
        });
        if works {
            self.send_notification::<lsp_ext::Working>(false);
        }
        if done.is_err() {
            tracing::error!(task = %name, "internal error: the task panicked");
        }
        done
    }

    pub(crate) fn task(&self, task: Task) {
        match self.task_tx.send(TaskWithReply {
            task,
            reply_to: None,
        }) {
            Ok(_) => {}
            Err(e) => {
                tracing::error!(err = %e, "failed to queue task")
            }
        }
    }

    pub(crate) fn task_reply_to(&self, task: Task, reply_to: RequestId) {
        match self.task_tx.send(TaskWithReply {
            task,
            reply_to: Some(reply_to),
        }) {
            Ok(_) => {}
            Err(e) => {
                tracing::error!(err = %e, "failed to queue task")
            }
        }
    }

    pub fn new_progress(&mut self, title: &str, total: usize) -> Progress {
        let token = ProgressToken::String(format!("fpp/{title}"));
        assert_ne!(total, 0);

        // Tell the client that work is being done
        self.send_request::<lsp_types::request::WorkDoneProgressCreate>(
            lsp_types::WorkDoneProgressCreateParams {
                token: token.clone(),
            },
            |_, _| (),
        );

        Progress::begin(token, title, total, self.sender.clone())
    }

    /// Serves the client until it sends `shutdown` and `exit`. Returns false if
    /// the connection ended without a `shutdown` request: the client is gone.
    fn main_loop(&mut self, receiver: Receiver<lsp_server::Message>) -> bool {
        while !self.shutdown_requested {
            // Arm the debounce timer only while analysis is pending. It is recreated
            // on every iteration, so any task or incoming message resets the window;
            // analysis fires once the server has been idle for `ANALYSIS_DEBOUNCE`.
            let analysis_timer = if self.analysis_dirty {
                crossbeam_channel::after(ANALYSIS_DEBOUNCE)
            } else {
                crossbeam_channel::never()
            };

            crossbeam_channel::select_biased! {
                recv(self.task_rx) -> msg => {
                    if let Ok(msg) = msg {
                        self.run_queued(msg);
                    }
                }
                recv(receiver) -> msg => {
                    match msg {
                        Ok(mut msg) => {
                            self.real_message(&mut msg);
                            self.on_message(Instant::now(), msg)
                        }
                        // The transport closed the channel: end of input, an
                        // `exit` without `shutdown`, or a frame it cannot read.
                        Err(_) => return false,
                    }
                }
                recv(analysis_timer) -> _ => {
                    // Typing has settled: run the coalesced analysis exactly once.
                    self.analysis_dirty = false;
                    let _ = self.run_task(Task::Analysis);
                }
            }
        }

        // After `shutdown` the client sends `exit`, which makes the transport
        // close this channel. Keep receiving until then: dropping the receiver
        // early fails the transport thread and the process exits with an error.
        // A request in between is an error (LSP 3.17, "Shutdown Request").
        for msg in receiver {
            if let lsp_server::Message::Request(req) = msg {
                self.send(
                    lsp_server::Response::new_err(
                        req.id,
                        lsp_server::ErrorCode::InvalidRequest as i32,
                        "the server is shutting down".to_string(),
                    )
                    .into(),
                );
            }
        }
        true
    }

    /// Runs a task of the queue and queues the answer to the request that
    /// asked for it
    fn run_queued(&mut self, queued: TaskWithReply) {
        let done = self.run_task(queued.task);
        if let Some(reply_id) = queued.reply_to {
            // The previous task might have put some more tasks on the queue
            // We don't want to synchronously respond here since it'll finish early
            // Instead we just place another 'response' task on the queue
            let response = match done {
                Ok(()) => lsp_server::Response::new_ok(reply_id, ()),
                Err(error) => lsp_server::Response::new_err(
                    reply_id,
                    lsp_server::ErrorCode::InternalError as i32,
                    error.to_string(),
                ),
            };
            self.task(Task::Response(response))
        }
    }

    /// Rewrites every URI of a message of the client to the URI of the
    /// real path, under which the server keeps the file. This is where a
    /// URI of the client enters the server proper.
    ///
    /// A name of the client can be another file than it was (a link below
    /// or above the workspace was given another target). The server sees
    /// it here: by a URI of the message that names an open document, by a
    /// folder of the workspace, and, on a request to load the workspace
    /// again and on an event of a watched file, by every name it has. It
    /// then forgets the files of the paths of before and loads the
    /// workspace again, before the message is handled
    /// ([`GlobalState::paths_moved`]).
    pub(crate) fn real_message(&mut self, message: &mut lsp_server::Message) {
        let every_name = match message {
            lsp_server::Message::Request(request) => {
                request.method == <lsp_ext::ReloadWorkspace as lsp_types::request::Request>::METHOD
            }
            lsp_server::Message::Notification(notification) => {
                notification.method
                    == <lsp_types::notification::DidChangeWatchedFiles as lsp_types::notification::Notification>::METHOD
            }
            lsp_server::Message::Response(_) => false,
        };
        if self.names.real_message(message) || every_name {
            self.paths_moved();
        }
    }

    /// Resolves every name of the client again. Where one is another file
    /// than it was: what was published is taken back (it went under names
    /// that are other files now), an open document of such a name with
    /// nothing unsaved has the text of the file that the name is now (a
    /// document whose file is not there is no longer open; one with a
    /// change that is not saved keeps the text of the client), every text read from disk is forgotten and the workspace is
    /// loaded again, at once.
    pub(crate) fn paths_moved(&mut self) {
        let before: Vec<String> = (self.published_uris.iter())
            .map(|uri| self.names.of_client(uri).into_owned())
            .collect();
        let Some(documents) = self.names.resolve_again() else {
            // The files may be others under the names they had (a
            // directory put in the place of another): an open document
            // with nothing unsaved has the text of its file
            if self.vfs.take_disk_text() {
                let _ = self.run_task(Task::ReloadFromDisk);
            }
            return;
        };
        tracing::info!("a name of the client is another file: loading the workspace again");
        for uri in &before {
            self.send(crate::uri::nothing_published_under(uri).into());
        }
        self.published_uris.clear();
        self.workspace_folders = real_folders(self.client_folders.as_deref(), &self.names);
        for (known, now) in &documents {
            self.vfs.moved(known, now);
            self.semantic_tokens.retain(|uri, _| uri.as_str() != known);
        }
        self.vfs.take_disk_text();
        // The message that showed it is answered from the files of now
        let _ = self.run_task(Task::ReloadFromDisk);
        while let Ok(queued) = self.task_rx.try_recv() {
            self.run_queued(queued);
        }
    }

    /// Runs the server on `connection`; see [`GlobalState::main_loop`] for the
    /// result.
    pub fn run(
        workspace_folders: Option<Vec<WorkspaceFolder>>,
        connection: lsp_server::Connection,
        capabilities: lsp::capabilities::ClientCapabilities,
        analysis_enabled: bool,
        fault_injection: bool,
    ) -> bool {
        let mut state = GlobalState::new(workspace_folders, connection.sender, capabilities);
        state.analysis_enabled = analysis_enabled;
        state.fault_injection = fault_injection;
        if let (true, Some(ms)) = (
            fault_injection,
            std::env::var("FPP_LSP_FAULT_SLOW_ANALYSIS_MS")
                .ok()
                .and_then(|ms| ms.parse().ok()),
        ) {
            crate::diagnostics::SLOW_ANALYSIS_MS.store(ms, std::sync::atomic::Ordering::Relaxed);
        }
        // Discover the `.fpp-lsp` project config and index the workspace on startup.
        state.task(Task::ReloadWorkspace);
        state.main_loop(connection.receiver)
    }
}
/// The folders of the client with the URIs of their real paths
fn real_folders(
    client: Option<&[WorkspaceFolder]>,
    names: &crate::uri::Names,
) -> Option<Vec<WorkspaceFolder>> {
    let folders = client?;
    Some(
        (folders.iter().zip(names.real_folders()))
            .map(|(folder, real)| WorkspaceFolder {
                uri: std::str::FromStr::from_str(real).unwrap_or_else(|_| folder.uri.clone()),
                name: folder.name.clone(),
            })
            .collect(),
    )
}

#[cfg(test)]
impl GlobalState {
    /// Drop every queued task without running it (test harness only)
    pub(crate) fn discard_pending_tasks(&mut self) {
        while self.task_rx.try_recv().is_ok() {}
    }

    /// Drain and run every queued task synchronously (test harness only).
    pub(crate) fn run_pending_tasks(&mut self) {
        while let Ok(msg) = self.task_rx.try_recv() {
            self.on_task(msg.task);
        }
    }

    /// Drain and run every queued task except the debounced `Task::Analysis`,
    /// leaving `self.analysis` stale (test only). Reproduces the window between
    /// an edit-driven reprocess and the coalesced analysis in the real loop.
    pub(crate) fn run_pending_tasks_except_analysis(&mut self) {
        while let Ok(msg) = self.task_rx.try_recv() {
            if matches!(msg.task, Task::Analysis) {
                continue;
            }
            self.on_task(msg.task);
        }
    }

    /// The current analysis snapshot (test only).
    pub(crate) fn snapshot_analysis(&self) -> Arc<Analysis> {
        self.analysis.clone()
    }

    /// The top-level source file registered under `uri`, if any (test only).
    pub(crate) fn source_file_for_uri(&self, uri: &str) -> Option<SourceFile> {
        self.files.get(uri).and_then(|v| v.first().copied())
    }

    /// Number of resolved symbol uses in the current analysis (test only).
    pub(crate) fn use_def_count(&self) -> usize {
        self.analysis.use_def_map.len()
    }
}
