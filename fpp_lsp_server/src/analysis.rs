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
    Update(Uri),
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
            Task::Analysis => f.write_str("Analysis"),
        }
    }
}

/// The reader of the files that a unit includes: it keeps which files
/// were asked for, read or not. A unit whose include could not be read
/// is parsed again when the file comes to be.
struct Reads<'a> {
    vfs: &'a crate::vfs::Vfs,
    read: std::cell::RefCell<Vec<String>>,
}

impl fpp_core::FileReader for &Reads<'_> {
    fn resolve(&self, current: SourceFile, include: &str) -> Result<String, fpp_core::Error> {
        fpp_core::FileReader::resolve(&self.vfs, current, include)
    }

    fn read(&self, path: &str) -> Result<String, fpp_core::Error> {
        self.read.borrow_mut().push(path.to_string());
        fpp_core::FileReader::read(&self.vfs, path)
    }
}

/// What follows from an event for a file (`GlobalState::file_event`)
pub(crate) enum FileEvent {
    Nothing,
    /// The text of the file is another one
    Update,
    /// The files of the project may be other ones
    Reload,
}

/// Which files have a translation unit, as it follows from the state:
/// the files that the project names (the locations file or the scan) and
/// the documents that are open. Kept beside the units so that a change
/// looks at the files it concerns and not at every unit.
#[derive(Default)]
pub(crate) struct UnitIndex {
    /// The files that the project named when it was last read
    project: FxHashSet<String>,
    /// The files that each unit includes
    includes: FxHashMap<String, Vec<String>>,
    /// The units that include each file
    included_by: FxHashMap<String, FxHashSet<String>>,
    /// The files that the project does not name and for which it was
    /// read again since, with whether the file was there: the project is
    /// not read again for each change of a file that is not of it
    asked: FxHashMap<String, bool>,
    /// The files that the parse of each unit asked for
    read: std::sync::Mutex<FxHashMap<String, Vec<String>>>,
}

impl UnitIndex {
    fn add(&mut self, unit: &str, includes: Vec<String>) {
        self.remove(unit);
        for included in &includes {
            (self.included_by.entry(included.clone()).or_default()).insert(unit.to_string());
        }
        self.includes.insert(unit.to_string(), includes);
    }

    fn remove(&mut self, unit: &str) {
        for included in self.includes.remove(unit).unwrap_or_default() {
            if let Some(by) = self.included_by.get_mut(&included) {
                by.remove(unit);
                if by.is_empty() {
                    self.included_by.remove(&included);
                }
            }
        }
    }

    fn includes_of(&self, unit: &str) -> Vec<String> {
        self.includes.get(unit).cloned().unwrap_or_default()
    }

    /// The units that hold the text of `uri`: itself and those that
    /// include it
    fn units_of(&self, uri: &str) -> Vec<String> {
        let mut units: Vec<String> = (self.included_by.get(uri))
            .map(|by| by.iter().cloned().collect())
            .unwrap_or_default();
        units.push(uri.to_string());
        units.sort();
        units.dedup();
        units
    }

    fn included_by_another(&self, uri: &str) -> bool {
        (self.included_by.get(uri)).is_some_and(|by| by.iter().any(|unit| unit != uri))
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

/// Where the qualifier starts that the name at `at` of `text` ends
/// (`A.B.` before it), or `at` where the name has none
fn start_of_qualifier(text: &str, at: usize) -> usize {
    let text = &text.as_bytes()[..at.min(text.len())];
    let without = |text: &[u8], is: fn(&u8) -> bool| {
        text.len() - text.iter().rev().take_while(|byte| is(byte)).count()
    };
    let mut from = at;
    let mut end = without(text, u8::is_ascii_whitespace);
    while end > 0 && text[end - 1] == b'.' {
        let name = without(&text[..end - 1], u8::is_ascii_whitespace);
        let start = without(&text[..name], |byte| {
            byte.is_ascii_alphanumeric() || *byte == b'_' || *byte == b'$'
        });
        if start == name {
            break;
        }
        from = start;
        end = without(&text[..start], u8::is_ascii_whitespace);
    }
    from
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
        self.diagnostics.set_missing_qualifiers(uri, Vec::new());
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
        // Where an enclosure that holds no definition is closed: the
        // element there is not read as it will be written
        let mut elements = Vec::new();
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
            elements.extend(not_read.elements);
            let mut ast = fpp_ast::TransUnit(members);

            parsed = fpp_core::reference_id_count();
            let mut include_context_map = Default::default();
            let reader = Reads {
                vfs: &self.vfs,
                read: Default::default(),
            };
            let includes = ResolveIncludes::new(&reader).with_missing_names();
            let _ = includes.visit_trans_unit(&mut include_context_map, &mut ast);
            (self.state.read.lock())
                .unwrap_or_else(std::sync::PoisonError::into_inner)
                .insert(uri.to_string(), reader.read.take());
            missing.extend(includes.missing_names());
            let not_read = includes.unread();
            unread.extend(not_read.from);
            error_left |= not_read.error_left;
            goes_on |= not_read.goes_on;
            skipped.extend(not_read.errors);
            elements.extend(not_read.elements);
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
        // nor is what it says of the qualifier that the name ends
        // (`CdhCore.`: the module is read as the whole use)
        let qualifiers: Vec<(String, fpp_core::BytePos, fpp_core::BytePos)> = (missing.iter())
            .filter_map(|name| {
                let at = name.start().pos();
                let from = start_of_qualifier(name.file().read().as_ref(), at as usize);
                (from < at as usize).then(|| (name.file().uri(), from as fpp_core::BytePos, at))
            })
            .collect();
        self.diagnostics.set_missing_qualifiers(uri, qualifiers);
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
        let around = (skipped.iter().chain(&elements))
            .map(|at| (at.file().uri(), at.start().pos()))
            .filter(|place| in_a_definition(&ast.0, place));
        let definitions: Vec<_> = definitions.into_iter().chain(around).collect();
        // No name of the unit is read and an error is left: it is read as
        // `fpp-check` reads it, which says nothing of the analysis
        let nothing_repaired = error_left && missing.is_empty();
        self.diagnostics.set_missing_definitions(uri, definitions);
        self.diagnostics.set_missing_names(uri, missing);
        let unread = (unread.iter())
            .map(|from| (from.file().uri(), from.start().pos(), true))
            // (an element of an included file is in the members around
            // each specifier that includes it)
            .chain((elements.iter()).flat_map(|at| {
                std::iter::successors(Some(*at), |at| at.including_span())
                    .map(|at| (at.file().uri(), at.start().pos(), false))
            }))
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

    /// The index of the units is made anew for a project that was read:
    /// `project` are the files that it names.
    fn index_units(&mut self, project: FxHashSet<String>) {
        let units: Vec<String> = self.units.keys().cloned().collect();
        let mut read = mem::take(&mut self.state.read);
        let read = read
            .get_mut()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        let includes: Vec<(String, Vec<String>)> = (units.into_iter())
            .map(|unit| {
                let includes = read.remove(&unit).unwrap_or_default();
                (unit, includes)
            })
            .collect();
        let mut asked = mem::take(&mut self.state.asked);
        asked.retain(|uri, _| !project.contains(uri));
        self.state = UnitIndex {
            project,
            asked,
            ..UnitIndex::default()
        };
        for (unit, includes) in includes {
            self.state.add(&unit, includes);
        }
    }

    /// True if the unit of `uri` was parsed from the text that the file
    /// has now: a unit without includes whose text is the text that was
    /// parsed (a document that is opened as it is on disk) parses to the
    /// same tree, so it is kept, and the analysis with it.
    fn unit_is_current(&mut self, uri: &str) -> bool {
        let Some(file) = self.units.get(uri).copied() else {
            return false;
        };
        let alone = self.state.includes_of(uri).is_empty();
        self.cache.get(&file).is_some_and(|_| {
            alone
                && fpp_core::run(&mut self.context, || {
                    let parsed = file.read();
                    (self.vfs.read(uri)).is_ok_and(|text| text == parsed.as_ref())
                })
        })
    }

    /// The unit of `uri` leaves the analysis, and with it what its parse
    /// reported: the diagnostics of a unit do not outlive the unit.
    fn remove_unit(&mut self, uri: &str) -> bool {
        self.state.remove(uri);
        let Some(file) = self.units.remove(uri) else {
            return false;
        };
        let Some(unit) = self.cache.remove(&file) else {
            return false;
        };
        self.diagnostics
            .cleanup_garbage_collection(&unit.diagnostics);
        self.diagnostics.forget_unit(uri);
        fpp_core::run(&mut self.context, || unit.gc.cleanup());
        self.forget_collected_files();
        true
    }

    /// The text of `uri` is parsed as a unit. False if it cannot be read:
    /// the file was deleted, or it was only ever a document of the editor
    /// and is closed now.
    fn add_unit(&mut self, uri: &str) -> bool {
        let mut ctx = mem::replace(
            &mut self.context,
            CompilerContext::new(self.diagnostics.clone()),
        );
        let unit = fpp_core::run(&mut ctx, || self.new_translation_unit_cache(uri));
        self.context = ctx;
        let includes = (self.state.read.get_mut())
            .unwrap_or_else(std::sync::PoisonError::into_inner)
            .remove(uri)
            .unwrap_or_default();
        match unit {
            Ok(unit) => {
                self.units.insert(uri.to_string(), unit.file);
                self.cache.insert(unit.file, Arc::new(unit));
                self.state.add(uri, includes);
                true
            }
            Err(err) => {
                tracing::warn!(uri = %uri, err = ?err, "a file that cannot be read has no unit");
                false
            }
        }
    }

    /// True if the state asks for a unit of `uri`: the project names the
    /// file, or it is an open document that no other unit includes (it
    /// is analyzed with the project while it is open, as
    /// `fpp-check <project files> <file>`).
    fn wants_unit(&self, uri: &str) -> bool {
        if self.state.project.contains(uri) {
            return true;
        }
        if !self.workspace.is_project() || !self.vfs.is_open(uri) {
            return false;
        }
        // The locations file, which no location names, and the files
        // that configure the project are not models
        if matches!(&self.workspace, Workspace::LocsFile(locs) if locs.as_str() == uri) {
            return false;
        }
        if Uri::from_str(uri).is_ok_and(|uri| crate::config::is_configuration(&uri)) {
            return false;
        }
        !self.state.included_by_another(uri)
    }

    /// The units are made to follow from the state, whatever messages led
    /// to it: every unit has the text of its file as it is now, every file
    /// that the project names and every open document that no unit
    /// includes has a unit, and no other file has one. `changed` is the
    /// file whose text or whose being open changed; `None` after the
    /// project was read, when every unit and open document is looked at.
    pub(crate) fn reconcile(&mut self, changed: Option<&str>) {
        let mut work: Vec<String> = Vec::new();
        let mut different = false;
        // A file that the locations name can be read now and could not
        // before, or the reverse
        let mut located = false;
        match changed {
            Some(uri) => {
                for unit in self.state.units_of(uri) {
                    if !self.units.contains_key(&unit) || self.unit_is_current(&unit) {
                        continue;
                    }
                    work.extend(self.state.includes_of(&unit));
                    self.remove_unit(&unit);
                    match self.add_unit(&unit) {
                        true => work.extend(self.state.includes_of(&unit)),
                        false => located |= self.state.project.contains(&unit),
                    }
                    different = true;
                }
                work.push(uri.to_string());
            }
            None => {
                work.extend(self.vfs.open_uris());
                work.extend(self.units.keys().cloned());
            }
        }
        // A unit that comes or goes changes which files are included:
        // those are looked at in turn. Two documents that include each
        // other end here: a file is looked at twice at most.
        let mut looked: FxHashMap<String, u8> = FxHashMap::default();
        while let Some(uri) = work.pop() {
            let times = looked.entry(uri.clone()).or_default();
            if *times == 2 {
                continue;
            }
            *times += 1;
            match (self.wants_unit(&uri), self.units.contains_key(&uri)) {
                (true, false) => {
                    if self.add_unit(&uri) {
                        work.extend(self.state.includes_of(&uri));
                        located |= self.state.project.contains(&uri);
                        different = true;
                    }
                }
                (false, true) => {
                    work.extend(self.state.includes_of(&uri));
                    self.remove_unit(&uri);
                    different = true;
                }
                _ => {}
            }
        }
        if located && matches!(self.workspace, Workspace::LocsFile(_)) {
            // What the locations file is told of the file is another thing
            self.task(Task::ReloadWorkspace);
        }
        if different {
            // Don't run the expensive full-workspace analysis eagerly. Mark it
            // dirty and let the main loop coalesce a burst of edits into a single
            // debounced `Task::Analysis` once typing settles.
            self.analysis_dirty = true;
        }
    }

    /// True if the text of `uri` is in a unit: its own or one that
    /// includes it.
    pub(crate) fn is_in_the_analysis(&self, uri: &str) -> bool {
        self.units.contains_key(uri) || self.state.included_by.contains_key(uri)
    }

    /// What an event for the file `uri` asks for. The type of the event
    /// is not looked at (a client says `Changed` of a file that is new,
    /// or sends a number that is no type): it follows from the file as
    /// it is on disk now and from what the analysis holds of it.
    pub(crate) fn file_event(&mut self, uri: &Uri) -> FileEvent {
        let name = uri.as_str();
        let named = self.state.project.contains(name) || self.state.included_by.contains_key(name);
        let there = match self.vfs.is_open(name) {
            // A document of the editor keeps the text of the editor
            true => crate::uri::disk_path(uri).is_file(),
            false => match self.vfs.update_fs(name) {
                // The text of a file of the analysis is another one
                Ok(true) if self.is_in_the_analysis(name) => return FileEvent::Update,
                Ok(_) => true,
                Err(_) => {
                    self.vfs.forget_fs(name);
                    false
                }
            },
        };
        // The file that names the files of the project: the project is
        // what it says now, at each event and not at the first only (its text
        // was read again above)
        if let Workspace::LocsFile(locs) | Workspace::LocsUnreadable(locs) = &self.workspace
            && locs.as_str() == name
        {
            return FileEvent::Reload;
        }
        match (named, there) {
            // A file that the project names and that has no unit: it could
            // not be read when the project was
            (true, true) if !self.is_in_the_analysis(name) => FileEvent::Reload,
            (true, true) => FileEvent::Nothing,
            // A file of the project that is not there (any more)
            (true, false) => FileEvent::Reload,
            // A file that the project does not name: it may name it now,
            // or include it. It is asked once for a file as it is.
            (false, there) => match self.state.asked.insert(name.to_string(), there) {
                Some(before) if before == there => FileEvent::Nothing,
                _ => FileEvent::Reload,
            },
        }
    }

    /// The diagnostics of `uri` as they are now are sent: a client that
    /// dropped them when it closed the document has them again when it
    /// opens it, whether or not an analysis follows.
    pub(crate) fn publish_diagnostics_of(&mut self, uri: &Uri) {
        let diagnostics = (self.diagnostics.all().remove(uri.as_str())).unwrap_or_default();
        if !diagnostics.is_empty() {
            self.published_uris.insert(uri.as_str().to_string());
        }
        self.send_notification::<lsp_types::notification::PublishDiagnostics>(
            lsp_types::PublishDiagnosticsParams {
                uri: uri.clone(),
                diagnostics,
                version: None,
            },
        );
    }

    /// There is no project (any more): what was analyzed and published of
    /// one is taken back.
    fn forget_project(&mut self) {
        self.diagnostics.clear();
        self.cache = Default::default();
        self.units = Default::default();
        self.files = Default::default();
        self.analysis = Arc::new(Analysis::new());
        self.analysis_gc = Default::default();
        self.state = UnitIndex::default();
        self.publish_diagnostics();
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
                    crate::config::discover(self.workspace_folders.as_deref(), self.vfs.paths());
                self.workspace = workspace;
                if self.workspace.locs_file().is_none() {
                    self.locs_unreadable_noticed = None;
                }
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
                        self.forget_project();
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
                    Workspace::LocsFile(uri) | Workspace::LocsUnreadable(uri) => {
                        self.task(Task::LoadLocsFile(uri))
                    }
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
                        // A project that cannot be read is not an empty
                        // project: nothing is analyzed until the file is there
                        self.forget_project();
                        self.workspace = Workspace::LocsUnreadable(locs_uri.clone());
                        let path = crate::uri::disk_path(&locs_uri).display().to_string();
                        if self.locs_unreadable_noticed.as_deref() != Some(&path) {
                            self.send_notification::<lsp_types::notification::ShowMessage>(
                                lsp_types::ShowMessageParams {
                                    typ: lsp_types::MessageType::WARNING,
                                    message: format!(
                                        "FPP: the locs file that .fpp-lsp names cannot be read \
                                         ({path}: {err}); files are not analyzed and no errors \
                                         are reported until it is there. Generate the build \
                                         cache (`fprime-util generate`) or correct .fpp-lsp."
                                    ),
                                },
                            );
                            self.locs_unreadable_noticed = Some(path);
                        }
                        return;
                    }
                };
                self.locs_unreadable_noticed = None;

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

                // The files that the locations name: the project
                let mut named = FxHashSet::default();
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
                        .filter(|(file_uri, _)| named.insert(file_uri.clone()))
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
                                    let path = (vfs.paths().path_in_a_message(&file_uri))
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
                // name is analyzed with the project, as when it is opened:
                // a reload must not lose it until its next edit (found by
                // the VS Code command `fpp.load`)
                self.index_units(named);
                self.reconcile(None);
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

                // Every .fpp file below the folders, also one that an ignore
                // file names (a fetched framework is often git-ignored);
                // not below a directory whose name starts with a dot
                let mut files = vec![];
                let paths = self.vfs.paths();
                for workspace_file in workspace_folders {
                    for result in WalkBuilder::new(crate::uri::disk_path(&workspace_file.uri))
                        // A linked directory is a directory of the project
                        // (`lib/fprime` of a project of F Prime); the walk
                        // itself ends on a directory that is below itself
                        .follow_links(true)
                        .standard_filters(false)
                        .hidden(true)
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
                                    match crate::uri::from_file_path(paths.real_path(path)) {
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
                // An open document that is not on disk is analyzed with the
                // project, as with a locations file
                self.index_units(seen);
                self.reconcile(None);
                self.task(Task::Analysis);
            }
            Task::Response(response) => self.respond(response),
            Task::Update(uri) => {
                tracing::info!("updating file");

                // Check if this file is the locs file
                if self.workspace.locs_file() == Some(&uri) {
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

                self.reconcile(Some(uri.as_str()));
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
                            // What no compiler tool reports: an error in a
                            // template that the model never expands. It is
                            // looked for in a model without another error.
                            if !crate::diagnostics::error_is_reported() {
                                let errors =
                                    fpp_analysis::check_unexpanded_templates(&mut asts, |trial| {
                                        trial.bound_hash_work(
                                            crate::diagnostics::WORK_AFTER_FIRST_ERROR,
                                        )
                                    });
                                for error in errors {
                                    // (one error is published of an analysis)
                                    crate::diagnostics::analysis_starts();
                                    error.emit();
                                }
                            }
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
