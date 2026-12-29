use crate::global_state::{GlobalState, TranslationUnitCache, Workspace};
use fpp_analysis::Analysis;
use fpp_ast::MutVisitor;
use fpp_core::{CompilerContext, Diagnostic, GarbageCollectionSet, Level, SourceFile};
use lsp_types::Uri;
use rustc_hash::{FxHashMap, FxHashSet};
use std::sync::Arc;

use fpp_parser::ResolveIncludes;
use ignore::WalkBuilder;
use std::ffi::OsStr;
use std::fmt::{Display, Formatter};
use std::mem;
use std::str::FromStr;
use std::time::Instant;

#[derive(Debug)]
pub enum Task {
    Response(lsp_server::Response),
    // Retry(lsp_server::Request),
    ReloadWorkspace,
    /// `fpp/reloadWorkspace`: the texts read from disk are forgotten
    /// first, so that the configuration, the locations file and every
    /// model are read again (an editor without a file watcher has no
    /// other way to say that the disk changed), then
    /// [`Task::ReloadWorkspace`]
    ReloadFromDisk,
    LoadLocsFile(Uri),
    LoadFullWorkspace,
    /// The VFS indicated a file changed, we need to reprocess it in the analysis
    /// This may trigger 0+ 'Reprocess' tasks
    Update(Uri),
    /// This source file has changed and must be re-analyzed
    /// Read the contents from the VFS, parse it, resolve includes, and schedule an analysis
    Reprocess(SourceFile),
    /// One or more translation units have changed and semantic analysis is now out of date
    /// Rerun semantic analysis incorporating all the currently cached translation units
    Analysis,
}

impl Display for Task {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        match self {
            Task::Response(r) => match &r.error {
                None => f.write_fmt(format_args!("Response {{ id = {} }}", r.id)),
                Some(err) => f.write_fmt(format_args!(
                    "Response {{ id = {}, err = {:?} }}",
                    r.id, err
                )),
            },
            Task::ReloadWorkspace => f.write_str("ReloadWorkspace"),
            Task::ReloadFromDisk => f.write_str("ReloadFromDisk"),
            Task::LoadLocsFile(uri) => {
                f.write_fmt(format_args!("LoadLocsFile {{ uri = {} }}", uri.as_str()))
            }
            Task::LoadFullWorkspace => f.write_str("LoadFullWorkspace"),
            Task::Update(uri) => f.write_fmt(format_args!("Update {{ uri = {} }}", uri.as_str())),
            Task::Reprocess(_) => f.write_str("Reprocess"),
            Task::Analysis => f.write_str("Analysis"),
        }
    }
}

/// The places of the names of definitions that are read as
/// [`fpp_parser::MISSING_NAME`]: file and offset. The name of a
/// definition is a [`fpp_ast::Name`] in the syntax, a use is not.
struct NamesOfDefinitions;

impl<'ast> fpp_ast::Visitor<'ast> for NamesOfDefinitions {
    type Break = ();
    type State = Vec<(String, fpp_core::BytePos)>;

    fn super_visit(
        &self,
        names: &mut Self::State,
        node: fpp_ast::Node<'ast>,
    ) -> std::ops::ControlFlow<()> {
        fpp_ast::MoveWalkable::walk(node, names, self)
    }

    fn visit_name(
        &self,
        names: &mut Self::State,
        name: &'ast fpp_ast::Name,
    ) -> std::ops::ControlFlow<()> {
        if name.data == fpp_parser::MISSING_NAME {
            let span = fpp_core::Spanned::span(&name.node_id);
            names.push((span.file().uri(), span.start().pos()));
        }
        std::ops::ControlFlow::Continue(())
    }
}

/// Whether the place (file and offset) is in a member of `members` that
/// is not a module. A module is the members that are read of it; another
/// definition lacks an element that the parser skipped there.
fn in_a_definition(members: &[fpp_ast::ModuleMember], place: &(String, fpp_core::BytePos)) -> bool {
    members.iter().any(|member| {
        let span = fpp_core::Spanned::span(&fpp_ast::AstNode::id(member));
        if !(span.start().pos()..=span.end().pos()).contains(&place.1)
            || span.file().uri() != place.0
        {
            return false;
        }
        match member {
            fpp_ast::ModuleMember::DefModule(module) => in_a_definition(&module.members, place),
            _ => true,
        }
    })
}

impl GlobalState {
    fn new_translation_unit_cache(&self, uri: &str) -> anyhow::Result<TranslationUnitCache> {
        // Read the file from VFS before starting garbage collection so a read
        // error returns without an open GC context.
        let content = self.vfs.read(uri)?;

        GarbageCollectionSet::start();
        self.diagnostics.start_garbage_collection();
        // The syntax error at a name that is missing is reported
        self.diagnostics.set_missing_names(uri, Vec::new());
        self.diagnostics.set_unread(uri, Vec::new(), false, false);
        self.diagnostics.set_parsing(Some(uri));

        // Produce the initial AST
        let file = SourceFile::new(uri, content);

        let first = fpp_core::reference_id_count();
        let (mut parsed, mut included) = (first, first);
        let mut missing = Vec::new();
        let mut unread = Vec::new();
        let mut error_left = false;
        // The text ends where the parser read what is missing
        let mut goes_on = false;
        // Where an error is left: the element there is not read
        let mut skipped = Vec::new();
        let syntax = fpp_core::stack::with_depth_bound(|| {
            // A text that is being written: the definition around a name
            // that is missing is read (`docs/lsp-navigation.md`)
            let (members, name, not_read) = fpp_parser::parse_with_missing_name(
                file,
                |p: &mut fpp_parser::Parser| p.module_members(),
                None,
            );
            missing.extend(name);
            unread.extend(not_read.from);
            error_left |= not_read.error_left;
            goes_on |= not_read.goes_on;
            skipped.extend(not_read.errors);
            let mut ast = fpp_ast::TransUnit(members);

            parsed = fpp_core::reference_id_count();
            let mut include_context_map = Default::default();
            let includes = ResolveIncludes::new(&self.vfs).with_missing_names();
            let _ = includes.visit_trans_unit(&mut include_context_map, &mut ast);
            missing.extend(includes.missing_names());
            let not_read = includes.unread();
            unread.extend(not_read.from);
            error_left |= not_read.error_left;
            goes_on |= not_read.goes_on;
            skipped.extend(not_read.errors);
            included = fpp_core::reference_id_count();

            // Synthesize the `State` enum for each state machine. This must run once,
            // here, so it is baked into the cached AST rather than re-applied on every
            // analysis pass.
            fpp_analysis::add_state_enums(&mut ast);
            (ast, include_context_map)
        });
        // A file that is nested deeper than the developer tools accept is
        // in the analysis as an empty file with that one error
        let (ast, include_context_map) = syntax.unwrap_or_else(|too_deep| {
            let start = fpp_core::Span::new(file, 0, 0, None);
            crate::diagnostics::beyond_limit(|| {
                fpp_core::Diagnostic::new(start, fpp_core::Level::Error, too_deep.to_string())
                    .emit()
            });
            included = included.max(parsed);
            unread.push(start);
            (fpp_ast::TransUnit(Vec::new()), Default::default())
        });

        self.diagnostics.set_parsing(None);
        tracing::debug!(file = %file, file_dbg = ?file, "computed translation unit cache");
        // What the analysis says of a name that is read there is not
        let missing: Vec<(String, fpp_core::BytePos)> = (missing.iter())
            .map(|name| (name.file().uri(), name.start().pos()))
            .collect();
        let definitions = match missing.is_empty() {
            true => Vec::new(),
            false => {
                let mut names = Vec::new();
                let _ = fpp_ast::Visitor::visit_trans_unit(&NamesOfDefinitions, &mut names, &ast);
                names.retain(|name| missing.contains(name));
                names
            }
        };
        // The element of an error that is left is not read: the member
        // around it lacks what the text says there, as the member around
        // a definition without its name does
        let around = (skipped.iter())
            .map(|at| (at.file().uri(), at.start().pos()))
            .filter(|place| in_a_definition(&ast.0, place));
        let definitions: Vec<_> = definitions.into_iter().chain(around).collect();
        // No name of the unit is read and an error is left: it is read as
        // `fpp-check` reads it, which says nothing of the analysis
        let nothing_repaired = error_left && missing.is_empty();
        self.diagnostics.set_missing_definitions(uri, definitions);
        self.diagnostics.set_missing_names(uri, missing);
        let unread = (unread.iter())
            .map(|from| (from.file().uri(), from.start().pos()))
            .collect();
        self.diagnostics
            .set_unread(uri, unread, error_left || goes_on, nothing_repaired);

        Ok(TranslationUnitCache {
            file,
            ast,
            include_context_map,
            node_ids: std::sync::Mutex::new([
                first..parsed,
                parsed..included,
                included..fpp_core::reference_id_count(),
            ]),
            gc: GarbageCollectionSet::finish(),
            diagnostics: self.diagnostics.finish_garbage_collection(),
        })
    }

    /// Push the current diagnostic set to the client for every affected URI.
    ///
    /// Diagnostics are push-based: rather than let the client pull (which could
    /// race the debounced analysis and read a stale store), we send the
    /// authoritative set ourselves once analysis finishes. Any URI that had
    /// diagnostics on the previous push but is now clean receives an empty set so
    /// the editor clears it.
    pub(crate) fn publish_diagnostics(&mut self) {
        let current = self.diagnostics.all();

        // Clear any URI that had diagnostics last time but no longer does.
        for uri in &self.published_uris {
            if !current.contains_key(uri)
                && let Ok(parsed) = Uri::from_str(uri)
            {
                self.send_notification::<lsp_types::notification::PublishDiagnostics>(
                    lsp_types::PublishDiagnosticsParams {
                        uri: parsed,
                        diagnostics: Vec::new(),
                        version: None,
                    },
                );
            }
        }

        let mut published = FxHashSet::default();
        for (uri, diagnostics) in current {
            if let Ok(parsed) = Uri::from_str(&uri) {
                self.send_notification::<lsp_types::notification::PublishDiagnostics>(
                    lsp_types::PublishDiagnosticsParams {
                        uri: parsed,
                        diagnostics,
                        version: None,
                    },
                );
                published.insert(uri);
            }
        }

        self.published_uris = published;
    }

    /// The translation unit that `file` belongs to: itself, or the file that
    /// includes it. `None` for a file that the compiler context no longer
    /// holds (it was deleted or closed since the handle was taken).
    pub fn parent_file(&self, file: SourceFile) -> Option<SourceFile> {
        let mut parent = file;
        loop {
            match self.context.file_try_get(&parent)?.parent {
                None => return Some(parent),
                Some(p) => parent = p,
            }
        }
    }

    /// Forget the files that the compiler context no longer holds, so that no
    /// request reaches them through a stale handle.
    fn forget_collected_files(&mut self) {
        let context = &self.context;
        self.files.retain(|_, files| {
            files.retain(|file| context.file_try_get(file).is_some());
            !files.is_empty()
        });
    }

    pub(crate) fn on_task(&mut self, task: Task) {
        let span = tracing::info_span!("", task = %task);
        let _enter = span.enter();

        match task {
            Task::ReloadFromDisk => {
                tracing::info!("forgetting the texts read from disk");
                self.vfs.forget_every_fs();
                self.on_task(Task::ReloadWorkspace);
            }
            Task::ReloadWorkspace => {
                tracing::info!("reloading workspace");

                // Re-read the `.fpp-lsp` project config so external edits to it are
                // picked up. This is the single source of truth for project setup.
                let (workspace, unused) =
                    crate::config::discover(self.workspace_folders.as_deref());
                self.workspace = workspace;
                // One project is analyzed: a folder whose configuration is
                // not the one in use is told to the user, once per set
                if !unused.is_empty() && self.unused_configurations_noticed != unused {
                    let unused_names: Vec<String> =
                        unused.iter().map(|p| p.display().to_string()).collect();
                    self.send_notification::<lsp_types::notification::ShowMessage>(
                        lsp_types::ShowMessageParams {
                            typ: lsp_types::MessageType::WARNING,
                            message: format!(
                                "FPP: the workspace has several folders with a .fpp-lsp project \
                                 configuration. The server analyzes one project: the first \
                                 folder's configuration is used; not used: {}",
                                unused_names.join(", ")
                            ),
                        },
                    );
                }
                self.unused_configurations_noticed = unused;

                match self.workspace.clone() {
                    Workspace::None => {
                        tracing::info!("no .fpp-lsp project config found; workspace not indexed");
                        // The project that was there is gone, and with it what
                        // was analyzed and reported of it: an editor that keeps
                        // the errors of a closed project shows a state that no
                        // longer exists (found by the VS Code command `fpp.close`)
                        self.diagnostics.clear();
                        self.cache = Default::default();
                        self.units = Default::default();
                        self.files = Default::default();
                        self.analysis = Arc::new(Analysis::new());
                        self.analysis_gc = Default::default();
                        self.publish_diagnostics();
                        // Without a project there is nothing to analyze, and an
                        // editor without diagnostics looks like a clean model.
                        if !mem::replace(&mut self.no_project_notice_sent, true) {
                            self.send_notification::<lsp_types::notification::ShowMessage>(
                                lsp_types::ShowMessageParams {
                                    typ: lsp_types::MessageType::WARNING,
                                    message: "FPP: no .fpp-lsp project configuration found in the \
                                              workspace; files are not analyzed and no errors are \
                                              reported. Run `fpp_lsp_server --generate-config` in \
                                              the project root."
                                        .to_string(),
                                },
                            );
                        }
                    }
                    Workspace::LocsFile(uri) => self.task(Task::LoadLocsFile(uri)),
                    Workspace::Full => self.task(Task::LoadFullWorkspace),
                }
            }
            Task::LoadLocsFile(locs_uri) => {
                tracing::info!("reloading locs file");

                let now = Instant::now();

                // Read the locs file to build a list of files to add to the analysis
                let locs_content = match self.vfs.read(locs_uri.as_str()) {
                    Ok(locs_content) => locs_content,
                    Err(err) => {
                        tracing::warn!(err = ?err, "failed to read locs file during workspace reload");
                        return;
                    }
                };

                // Refresh the context and all caches
                self.diagnostics.clear();
                self.cache = Default::default();
                self.units = Default::default();
                self.files = Default::default();
                self.analysis = Arc::new(Analysis::new());
                self.analysis_gc = Default::default();
                self.workspace = Workspace::LocsFile(locs_uri.clone());

                let vfs = self.vfs.clone();

                let mut progress = self.new_progress("Indexing locs file", 1);

                let mut ctx = CompilerContext::new(self.diagnostics.clone());
                self.cache = fpp_core::run(&mut ctx, || {
                    GarbageCollectionSet::start();
                    let locs_tu = fpp_parser::parse(
                        SourceFile::new(locs_uri.as_str(), locs_content),
                        |p| p.module_members(),
                        None,
                    );
                    let locs_gc = GarbageCollectionSet::finish();

                    // Each file once, with the first specifier that names it
                    let mut seen = FxHashSet::default();
                    let files: Vec<(String, fpp_core::Span)> = locs_tu
                        .into_iter()
                        .filter_map(|loc| match loc {
                            fpp_ast::ModuleMember::SpecLoc(loc) => Some(loc),
                            _ => None,
                        })
                        .filter_map(|loc| {
                            let at = fpp_core::Spanned::span(&loc.file);
                            match vfs.resolve_uri_relative_path(locs_uri.as_str(), &loc.file.data) {
                                Ok(file_uri) => Some((file_uri, at)),
                                Err(err) => {
                                    Diagnostic::new(
                                        loc,
                                        Level::Error,
                                        "failed to resolve location specifier",
                                    )
                                    .annotation(err.to_string())
                                    .emit();
                                    None
                                }
                            }
                        })
                        .filter(|(file_uri, _)| seen.insert(file_uri.clone()))
                        .collect();

                    progress.set_total(files.len());

                    let out = files
                        .into_iter()
                        .filter_map(|(file_uri, at)| {
                            let filename = &file_uri
                                [(file_uri.rfind("/").unwrap_or(0) + 1).min(file_uri.len())..];
                            progress.report(filename);

                            tracing::debug!(uri = %file_uri, "processing file from locs");
                            match self.new_translation_unit_cache(&file_uri) {
                                Ok(tu_cache) => Some((tu_cache.file, Arc::new(tu_cache))),
                                // A location specifier may name a file that
                                // does not exist: fpp-check accepts that as
                                // long as nothing uses the symbol, and reports
                                // the use as undefined otherwise. The user is
                                // told at the specifier: the symbols of the
                                // file are missing from every answer.
                                Err(err) => {
                                    tracing::warn!(uri = %file_uri, err = ?err, "cannot read a located file");
                                    let path = crate::uri::to_file_path(&file_uri)
                                        .map_or(file_uri.clone(), |path| path.display().to_string());
                                    Diagnostic::new(
                                        at,
                                        Level::Warning,
                                        format!("cannot read the located file {path}"),
                                    )
                                    .annotation(err.to_string())
                                    .emit();
                                    None
                                }
                            }
                        })
                        .collect();

                    locs_gc.cleanup();
                    out
                });
                self.units = fpp_core::run(&mut ctx, || {
                    self.cache.keys().map(|file| (file.uri(), *file)).collect()
                });

                // Replace the context and drop the old one
                let _ = mem::replace(&mut self.context, ctx);

                tracing::info!(
                    "finished reparsing workspace in {:.1}s",
                    now.elapsed().as_secs_f64()
                );
                // A document that is open and that the locations do not
                // name is analyzed with the project, as when it is opened
                // (`Task::Update`): a reload must not lose it until its next
                // edit (found by the VS Code command `fpp.load`)
                // Not the locations file itself, which no location names:
                // its update is this reload, and each would ask for the
                // other without end.
                for uri in self.vfs.open_uris() {
                    if !self.units.contains_key(&uri)
                        && uri != locs_uri.as_str()
                        && let Ok(uri) = Uri::from_str(&uri)
                    {
                        self.task(Task::Update(uri));
                    }
                }
                self.task(Task::Analysis);
                progress.finish(None);
            }
            Task::LoadFullWorkspace => {
                let now = Instant::now();

                let mut progress = self.new_progress("Indexing workspace", 1);

                let workspace_folders = match &self.workspace_folders {
                    None => {
                        tracing::warn!("ignoring load workspace index without a workspace loaded");
                        return;
                    }
                    Some(f) => f,
                };

                tracing::info!("scanning workspace for FPP files");

                // WalkBuilder automatically respects .gitignore rules by default
                // Scan for all the .fpp files in the workspace
                let mut files = vec![];
                for workspace_file in workspace_folders {
                    for result in WalkBuilder::new(crate::uri::disk_path(&workspace_file.uri))
                        // A linked directory is a directory of the project
                        // (`lib/fprime` of a project of F Prime); the walk
                        // itself ends on a directory that is below itself
                        .follow_links(true)
                        .build()
                    {
                        match result {
                            Ok(entry) => {
                                let path = entry.path();

                                // Check if the entry is a file and matches the extension filter
                                if path.is_file()
                                    && path.extension().is_some_and(|ext| OsStr::new("fpp") == ext)
                                {
                                    // Under its real path: a file found
                                    // through a link is the file itself
                                    match crate::uri::from_file_path(crate::uri::real_path(path)) {
                                        Ok(uri_str) => match Uri::from_str(&uri_str) {
                                            Ok(uri) => {
                                                files.push(uri);
                                            }
                                            Err(err) => {
                                                tracing::warn!(context = "load full workspace", err = ?err, "failed to convert file URI into Uri");
                                            }
                                        },
                                        Err(()) => {
                                            tracing::warn!(context = "load full workspace", path = ?path, "convert file path into URI");
                                        }
                                    }
                                }
                            }
                            Err(err) => {
                                tracing::warn!(context = "load full workspace", err = ?err, "failed to walk directory");
                            }
                        }
                    }
                }

                // Two folders, or two links, can hold one file
                let mut seen = FxHashSet::default();
                files.retain(|uri| seen.insert(uri.as_str().to_string()));
                tracing::info!("found {} FPP files", files.len());
                progress.set_total(files.len());

                // Refresh the context and all caches
                self.diagnostics.clear();
                self.cache = Default::default();
                self.units = Default::default();
                self.files = Default::default();
                self.analysis = Arc::new(Analysis::new());
                self.analysis_gc = Default::default();
                self.workspace = Workspace::Full;

                let mut ctx = CompilerContext::new(self.diagnostics.clone());
                let cache = fpp_core::run(&mut ctx, || {
                    let mut cache = FxHashMap::default();
                    for file in files {
                        let path = file.path().as_str();
                        let filename = &path[(path.rfind("/").unwrap_or(0) + 1).min(path.len())..];
                        progress.report(filename);

                        match self.new_translation_unit_cache(file.as_str()) {
                            Ok(tu_cache) => {
                                cache.insert(tu_cache.file, Arc::new(tu_cache));
                            }
                            Err(err) => {
                                tracing::error!(file_uri = %file.as_str(), err = ?err, "failed to process file in workspace");
                            }
                        }
                    }

                    cache
                });
                self.units = fpp_core::run(&mut ctx, || {
                    cache.keys().map(|file| (file.uri(), *file)).collect()
                });

                // Replace the context and drop the old one
                let _ = mem::replace(&mut self.context, ctx);

                tracing::info!(
                    "finished reparsing workspace in {:.1}s",
                    now.elapsed().as_secs_f64()
                );
                progress.finish(None);

                self.cache = cache;
                self.task(Task::Analysis);
            }
            Task::Response(response) => self.respond(response),
            Task::Update(uri) => {
                tracing::info!("updating file");

                // Check if this file is the locs file
                if self.workspace == Workspace::LocsFile(uri.clone()) {
                    tracing::info!("workspace locs has updated, refreshing workspace");
                    self.task(Task::ReloadWorkspace);
                    return;
                }

                // A file that configures the project is not a model: it is
                // read from the disk when the project is (`.fpp-lsp`), or
                // by `--generate-config` only (`settings.ini`). Open as a
                // document it is not analyzed, so nothing is reported in it.
                if crate::config::is_configuration(&uri) {
                    tracing::info!("a configuration file, not analyzed");
                    return;
                }

                // Check if this file is currently part of the compiler context
                // The files of the analysis are known after the next analysis
                // only. A unit that was added since then (an open document
                // that changed again before the analysis ran) is processed
                // again, not added a second time with its old text.
                let pending: Vec<SourceFile> = match self.files.contains_key(uri.as_str()) {
                    true => Vec::new(),
                    // By the URI, not by a look at every unit: that took
                    // a time with the square of the open documents that
                    // the project does not name
                    false => (self.units.get(uri.as_str()).copied().into_iter())
                        .filter(|file| self.cache.contains_key(file))
                        .collect(),
                };
                if !pending.is_empty() {
                    for file in pending {
                        self.task(Task::Reprocess(file));
                    }
                    return;
                }
                match self.files.get(uri.as_str()) {
                    // A document that the project does not name (it is not in
                    // the locs file, or it is new) is analyzed with the project
                    // while it is open, as `fpp-check <project files> <file>`.
                    None if self.workspace != Workspace::None && self.vfs.is_open(uri.as_str()) => {
                        let mut ctx = mem::replace(
                            &mut self.context,
                            CompilerContext::new(self.diagnostics.clone()),
                        );
                        let cache = fpp_core::run(&mut ctx, || {
                            self.new_translation_unit_cache(uri.as_str())
                        });
                        self.context = ctx;
                        match cache {
                            Ok(cache) => {
                                self.units.insert(uri.as_str().to_string(), cache.file);
                                self.cache.insert(cache.file, Arc::new(cache));
                                self.analysis_dirty = true;
                            }
                            Err(err) => {
                                tracing::error!(uri = %uri.as_str(), err = ?err, "failed to process an opened file");
                            }
                        }
                    }
                    None => {
                        tracing::warn!("not part of the compiler context, ignoring analysis");
                    }
                    Some(files) => {
                        // This file is added in one or more ways to the compiler analysis
                        // Select the top level parent that needs to be updated
                        let update_set: FxHashSet<SourceFile> = files
                            .iter()
                            .filter_map(|file| self.parent_file(*file))
                            .collect();

                        for file in update_set {
                            self.task(Task::Reprocess(file))
                        }
                    }
                }
            }
            Task::Reprocess(source_file) => {
                // A file that was deleted since the task was queued has no
                // cache entry: there is nothing to process again.
                // A unit without includes whose text is the text that was
                // parsed (a document that is opened as it is on disk) parses
                // to the same tree: it is kept, and the analysis with it.
                let unchanged = self.cache.get(&source_file).is_some_and(|unit| {
                    unit.include_context_map.is_empty()
                        && fpp_core::run(&mut self.context, || {
                            let parsed = source_file.read();
                            self.vfs
                                .read(source_file.uri().as_str())
                                .is_ok_and(|text| text == parsed.as_ref())
                        })
                });
                if unchanged {
                    return;
                }
                let Some(old_cache) = self.cache.remove(&source_file) else {
                    tracing::warn!(source_file = ?source_file, "file to reprocess is not cached");
                    return;
                };
                self.diagnostics
                    .cleanup_garbage_collection(&old_cache.diagnostics);

                let mut ctx = mem::replace(
                    &mut self.context,
                    CompilerContext::new(self.diagnostics.clone()),
                );
                let (new_cache, uri) = fpp_core::run(&mut ctx, || {
                    let uri = source_file.uri();

                    tracing::info!(source_file = ?source_file, "reprocessing source file");

                    // Clean up the old file cache in the compiler context
                    old_cache.gc.cleanup();

                    (self.new_translation_unit_cache(uri.as_str()), uri)
                });
                self.context = ctx;

                match new_cache {
                    Ok(tu_cache) => {
                        self.units.insert(uri, tu_cache.file);
                        self.cache.insert(tu_cache.file, Arc::new(tu_cache));
                    }
                    // The file can no longer be read: it was deleted, or it
                    // was only ever a document of the editor and is closed
                    // now. It leaves the analysis.
                    Err(err) => {
                        tracing::warn!(context = "reprocess file", uri = %uri.as_str(), err = ?err, "dropping a file that cannot be read");
                        self.forget_collected_files();
                    }
                }

                // Don't run the expensive full-workspace analysis eagerly. Mark it
                // dirty and let the main loop coalesce a burst of edits into a single
                // debounced `Task::Analysis` once typing settles.
                self.analysis_dirty = true;
            }
            Task::Analysis => {
                // Clear all analysis diagnostics
                self.diagnostics
                    .cleanup_garbage_collection(&self.analysis_diagnostics);
                self.diagnostics.start_garbage_collection();

                let previous = mem::take(&mut self.analysis_gc);
                // The analysis that this one replaces is released first, or
                // the server holds two analyses of a large model at a time
                self.analysis = Arc::new(Analysis::new());
                let (analysis, files, gc) = fpp_core::run(&mut self.context, || {
                    // The analysis adds files, spans and nodes to the context
                    // (template expansions, for one). Those of the previous
                    // analysis are released here, or the server grows with
                    // every edit.
                    previous.cleanup();
                    GarbageCollectionSet::start();

                    let mut files = FxHashMap::default();
                    let mut analysis = Analysis::new();
                    crate::diagnostics::analysis_starts();
                    analysis.stop_after_error_when(
                        crate::diagnostics::budget_after_first_error_is_spent,
                    );
                    analysis.bound_hash_work(crate::diagnostics::WORK_AFTER_FIRST_ERROR);
                    // What does not depend on an error is analyzed: a
                    // name that does not resolve in one file does not
                    // take the ports and channels of every other file
                    analysis.go_on_past_errors(crate::diagnostics::analysis_goes_on);
                    analysis.names_not_written(self.diagnostics.missing_definitions());
                    analysis.text_not_read(
                        self.diagnostics.unread(),
                        self.diagnostics.element_skipped(),
                    );

                    for (file, cache) in &self.cache {
                        for (included, include_context) in &cache.include_context_map {
                            analysis
                                .include_context_map
                                .insert(*included, *include_context);
                            let included_uri = included.uri();

                            match files.get_mut(&included_uri) {
                                None => {
                                    files.insert(included_uri, vec![*included]);
                                }
                                Some(v) => {
                                    v.push(*included);
                                }
                            }
                        }

                        let file_uri = file.uri();
                        match files.get_mut(&file_uri) {
                            None => {
                                files.insert(file_uri, vec![*file]);
                            }
                            Some(v) => {
                                v.push(*file);
                            }
                        }
                    }

                    let start = std::time::Instant::now();

                    // Template expansion rewrites the tree, so it runs on a copy:
                    // the cached ASTs are shared with the request handlers, which
                    // walk them by source position. An expansion copy carries the
                    // span of the template body it came from, so leaving it out of
                    // the cache keeps position lookups unambiguous.
                    // In the order of their paths, as `fpp-check` analyzes a
                    // sorted list of files: of two definitions of one name, the
                    // one in the later file is the redefinition, wherever the
                    // project is checked out.
                    let mut units: Vec<_> = self.cache.values().collect();
                    units.sort_by_cached_key(|unit| unit.file.uri());
                    let first_file = units.first().map(|unit| unit.file);
                    // The order of the reference's hash collections, and so
                    // which of several errors `fpp-check` reports first,
                    // depends on the identifiers of the nodes. The tools
                    // parse all files, then resolve the includes of each,
                    // then add the state enums of each; the units were
                    // parsed one by one, whenever they changed. Number them
                    // as the tools would have.
                    let mut ids: Vec<_> = units
                        .iter()
                        .map(|unit| unit.node_ids.lock().unwrap_or_else(|e| e.into_inner()))
                        .collect();
                    let ranges: Vec<_> = (0..3)
                        .flat_map(|step| ids.iter().map(move |ids| ids[step].clone()))
                        .collect();
                    let fresh = fpp_core::reference_ids_restart(&ranges);
                    let count = ids.len();
                    for (index, range) in fresh.into_iter().enumerate() {
                        ids[index % count][index / count] = range;
                    }
                    drop(ids);
                    let mut asts: Vec<fpp_ast::TransUnit> =
                        units.into_iter().map(|unit| unit.ast.clone()).collect();
                    // The cached units already have their includes resolved and
                    // their state enums added, so the analysis starts from the
                    // steps that follow those in ExpandSyntaxAndEnterSymbols.
                    // The passes rely on what earlier passes established. If
                    // half-typed code breaks such an invariant, the analysis
                    // stops there: the server keeps what was analyzed and the
                    // diagnostics reported so far.
                    let enabled = self.analysis_enabled;
                    let checked = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
                        if enabled
                            && fpp_analysis::resolve_templates(&mut analysis, &mut asts)
                                .is_continue()
                        {
                            let _ =
                                fpp_analysis::check_semantics(&mut analysis, asts.iter().collect());
                        }
                    }));
                    crate::diagnostics::analysis_ends();
                    crate::diagnostics::count_errors_outside_the_rule(
                        fpp_analysis::errors_outside_the_rule(&analysis),
                    );
                    match checked {
                        Ok(()) => (),
                        // Refused before the recursion that would be too
                        // deep: the server keeps what was analyzed
                        Err(panic) if fpp_core::stack::too_deep(&*panic).is_some() => {
                            let refusal =
                                fpp_core::stack::too_deep(&*panic).expect("the panic is a refusal");
                            tracing::error!("{refusal}");
                            if let Some(file) = first_file {
                                crate::diagnostics::beyond_limit(|| {
                                    fpp_core::Diagnostic::new(
                                        fpp_core::Span::new(file, 0, 0, None),
                                        fpp_core::Level::Error,
                                        refusal.to_string(),
                                    )
                                    .emit()
                                });
                            }
                        }
                        Err(_panic) => {
                            #[cfg(test)]
                            PANICKED.with(|panicked| {
                                let said =
                                    (_panic.downcast_ref::<&str>().map(|said| said.to_string()))
                                        .or_else(|| _panic.downcast_ref::<String>().cloned());
                                panicked.borrow_mut().push(said.unwrap_or_default());
                            });
                            tracing::error!("internal error: the semantic analysis panicked")
                        }
                    }
                    tracing::info!(
                        "analyzed {} Translation Units in {:.2?}",
                        self.cache.len(),
                        start.elapsed()
                    );

                    (analysis, files, GarbageCollectionSet::finish())
                });
                self.analysis_gc = gc;

                self.analysis_diagnostics = self.diagnostics.finish_garbage_collection();
                self.files = files;
                self.analysis = Arc::new(analysis);

                // Push the fresh diagnostic set to the client. Analysis is debounced,
                // so a pull-based client could otherwise read the store mid-window and
                // show stale results; pushing sends the authoritative set directly.
                self.publish_diagnostics();

                // Semantic highlights are pull-based and resolve colors against
                // `self.analysis`. Edits refresh that snapshot only here, after the
                // debounce, so the tokens the client pulled mid-edit were computed
                // against the stale pre-edit analysis. Ask the client to re-pull now
                // that the authoritative snapshot is in place, otherwise stale
                // highlights persist until an unrelated event triggers another pull.
                self.send_request::<lsp_types::request::SemanticTokensRefresh>((), |_, _| {});
            }
        }
    }
}

#[cfg(test)]
thread_local! {
    /// What each analysis of this thread that panicked said: the sweeps of
    /// the corpus fail on one, for the server keeps only what was analyzed
    /// before it
    pub(crate) static PANICKED: std::cell::RefCell<Vec<String>> = const { std::cell::RefCell::new(vec![]) };
}
