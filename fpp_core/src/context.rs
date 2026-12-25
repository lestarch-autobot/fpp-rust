use crate::diagnostic::DiagnosticMessage;
use crate::file::SourceFile;
use crate::interface::with;
use crate::map::IdMap;
use crate::span::Span;
use crate::{BytePos, Diagnostic, DiagnosticMessageKind, Level, Node, Position};
use line_index::{LineCol, LineIndex};
use rustc_hash::FxHashSet;
use std::ops::{Deref, Range};
use std::sync::{Arc, Weak};

#[derive(Clone, Debug)]
pub struct SpanData {
    pub handle: usize,
    pub file: Weak<SourceFileData>,
    pub start: BytePos,
    pub length: BytePos,
    /// Location where this location is included. Shared, so that a span in a
    /// chain of includes does not copy the chain.
    pub include_span: Option<Arc<SpanData>>,
    /// Span of the template expansion specifier that copied this span here
    pub expand_span: Option<Arc<SpanData>>,
    /// Handle of the location in the translation unit: where the chain of
    /// expansions, then of includes, of this location ends. Kept here so that
    /// asking for it does not walk the chain.
    pub tu_location: usize,
}

impl SpanData {
    pub fn snippet(&self) -> DiagnosticDataSnippet {
        self.file
            .upgrade()
            .expect("the context keeps the file of a span alive")
            .snippet(self)
    }
}

#[derive(Clone, Debug, Default)]
pub struct GarbageCollectionSet {
    pub files: FxHashSet<usize>,
    pub spans: FxHashSet<usize>,
    pub nodes: FxHashSet<usize>,
}

impl GarbageCollectionSet {
    pub fn get_uri<E: DiagnosticEmitter>(
        &self,
        ctx: &CompilerContext<E>,
        uri: &str,
    ) -> Option<SourceFile> {
        for file in &self.files {
            if uri == ctx.files.get(*file).uri {
                return Some(SourceFile { handle: *file });
            }
        }

        None
    }

    pub fn start() {
        with(|ctx| ctx.garbage_collection_start())
    }

    pub fn finish() -> GarbageCollectionSet {
        with(|ctx| ctx.garbage_collection_finish())
    }

    pub fn cleanup(&self) {
        with(|ctx| ctx.garbage_collection_cleanup(self));
    }
}

pub struct SourceFileData {
    pub handle: usize,
    pub uri: String,
    /// Shared, so that a reader keeps the text without borrowing the context
    pub content: Arc<String>,
    pub lines: Arc<LineIndex>,
    /// The byte offsets of the form feeds of the content, in order: the
    /// reference lexer counts them as line ends
    pub form_feeds: Vec<u32>,
    /// See [`crate::reference_location::wide_samples`]
    pub wide: Vec<u32>,
    pub parent: Option<SourceFile>,
}

impl SourceFileData {
    fn new(
        handle: usize,
        uri: String,
        content: String,
        parent: Option<SourceFile>,
    ) -> SourceFileData {
        let lines = Arc::new(LineIndex::new(&content));
        let form_feeds = content
            .match_indices('\u{c}')
            .map(|(i, _)| i as u32)
            .collect();

        SourceFileData {
            handle,
            uri,
            lines,
            form_feeds,
            wide: crate::reference_location::wide_samples(&content),
            content: Arc::new(content),
            parent,
        }
    }

    pub fn position(&self, offset: BytePos) -> Position {
        let raw_position = self.lines.line_col(offset.into());
        Position {
            pos: offset,
            line: raw_position.line,
            column: raw_position.col,
            source_file: SourceFile {
                handle: self.handle,
            },
        }
    }

    pub fn offset_of(&self, pos: LineCol) -> BytePos {
        self.lines
            .offset(pos)
            .expect("the position is inside the file")
            .into()
    }

    pub fn include_loc(&self, span: &SpanData) -> DiagnosticDataIncludeLocation {
        let pos = self.position(span.start);
        let line_start = (span.start - pos.column) as usize;
        let column = self.content[line_start..span.start as usize]
            .encode_utf16()
            .count() as u32;

        DiagnosticDataIncludeLocation {
            line: pos.line,
            column,
            uri: self.uri.clone(),
        }
    }

    pub fn snippet(&self, span: &SpanData) -> DiagnosticDataSnippet {
        // Find the line start of the start/end
        let first_line_i = self.lines.line_col(span.start.into()).line;
        let last_line_i = self.lines.line_col((span.start + span.length).into()).line;

        let first_line = self
            .lines
            .line(first_line_i)
            .expect("the span starts on a line of the file");
        let last_line = self
            .lines
            .line(last_line_i)
            .expect("the span ends on a line of the file");
        let full_range = first_line.cover(last_line);

        let first: BytePos = first_line.start().into();

        // Collect all the include locations
        fn collect_include_locs(
            loc: &Option<Arc<SpanData>>,
            out: &mut Vec<DiagnosticDataIncludeLocation>,
        ) {
            match loc {
                None => {}
                Some(loc) => {
                    out.push(
                        loc.file
                            .upgrade()
                            .expect("the context keeps the file of a span alive")
                            .include_loc(loc),
                    );
                    collect_include_locs(&loc.include_span, out)
                }
            }
        }

        // Collect all the template expansion locations
        fn collect_expand_locs(
            loc: &Option<Arc<SpanData>>,
            out: &mut Vec<DiagnosticDataIncludeLocation>,
        ) {
            match loc {
                None => {}
                Some(loc) => {
                    out.push(
                        loc.file
                            .upgrade()
                            .expect("the context keeps the file of a span alive")
                            .include_loc(loc),
                    );
                    collect_expand_locs(&loc.expand_span, out)
                }
            }
        }

        // Collect the full chain of include and template expansion locations:
        // each including location followed by the locations that include and
        // expand it, then each expanding location followed by the locations that
        // include and expand it
        fn collect_includes_expands(
            include_loc: &Option<Arc<SpanData>>,
            expand_loc: &Option<Arc<SpanData>>,
            out: &mut Vec<DiagnosticDataChainLocation>,
        ) {
            if let Some(loc) = include_loc {
                out.push(DiagnosticDataChainLocation {
                    kind: DiagnosticDataChainKind::Included,
                    loc: loc
                        .file
                        .upgrade()
                        .expect("the context keeps the file of a span alive")
                        .include_loc(loc),
                });
                collect_includes_expands(&loc.include_span, &loc.expand_span, out);
            }
            if let Some(loc) = expand_loc {
                out.push(DiagnosticDataChainLocation {
                    kind: DiagnosticDataChainKind::Expanded,
                    loc: loc
                        .file
                        .upgrade()
                        .expect("the context keeps the file of a span alive")
                        .include_loc(loc),
                });
                collect_includes_expands(&loc.include_span, &loc.expand_span, out);
            }
        }

        let mut include_spans = vec![];
        collect_include_locs(&span.include_span, &mut include_spans);

        let mut expand_spans = vec![];
        collect_expand_locs(&span.expand_span, &mut expand_spans);

        let mut includes_expands = vec![];
        collect_includes_expands(&span.include_span, &span.expand_span, &mut includes_expands);

        DiagnosticDataSnippet {
            start: span.start - first,
            end: span.start + span.length - first,
            line_offset: first_line_i as usize,
            uri: self.uri.clone(),
            file_content: Excerpt {
                file: self.content.clone(),
                range: full_range.start().into()..full_range.end().into(),
            },
            include_spans,
            expand_spans,
            includes_expands,
        }
    }
}

impl From<&SourceFileData> for SourceFile {
    fn from(value: &SourceFileData) -> Self {
        SourceFile {
            handle: value.handle,
        }
    }
}

/// The span and the annotations of an AST node
pub struct NodeData {
    /// The identifier the reference implementation gives the node
    /// (`AstNode.id`), if it has a node there: see [`Node::reference_id`]
    pub reference_id: Option<usize>,
    pub span_handle: usize,
    pub pre_annotation: Vec<String>,
    pub post_annotation: Vec<String>,
}

#[derive(Clone, Debug)]
pub struct DiagnosticDataIncludeLocation {
    /// The zero-based line
    pub line: u32,
    /// The zero-based column, in UTF-16 code units
    pub column: u32,
    pub uri: String,
}

/// How a location in the chain of a span brought the span to where it is
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum DiagnosticDataChainKind {
    /// An include specifier spliced the source in at this location
    Included,
    /// A template expansion specifier copied the source here at this location
    Expanded,
}

/// One location in the chain of include and template expansion locations of a
/// span
#[derive(Clone, Debug)]
pub struct DiagnosticDataChainLocation {
    pub kind: DiagnosticDataChainKind,
    pub loc: DiagnosticDataIncludeLocation,
}

/// Some bytes of a file, which it shares: a diagnostic for each of n nested
/// definitions, or for each token of one long line, otherwise holds the
/// text n times.
#[derive(Clone)]
pub struct Excerpt {
    file: Arc<String>,
    range: Range<usize>,
}

impl std::ops::Deref for Excerpt {
    type Target = str;

    fn deref(&self) -> &str {
        &self.file[self.range.clone()]
    }
}

impl Excerpt {
    /// The number of characters before the byte `at` of the excerpt. The
    /// diagnostics of one long line are asked for in turn, so the count goes
    /// on from that of the last call where it can: counting from the start
    /// each time is quadratic in the length of the line.
    pub fn chars_before(&self, at: usize) -> usize {
        type Last = Option<(Arc<String>, usize, usize, usize)>;
        thread_local! {
            static LAST: std::cell::RefCell<Last> = const { std::cell::RefCell::new(None) };
        }
        let at = at.min(self.len());
        LAST.with_borrow_mut(|last| {
            let (from, counted) = match last {
                Some((file, start, to, count))
                    if Arc::ptr_eq(file, &self.file) && *start == self.range.start && *to <= at =>
                {
                    (*to, *count)
                }
                _ => (0, 0),
            };
            let text = &self.as_bytes()[from..at];
            // The bytes that start a character
            let count = counted + text.iter().filter(|b| (**b as i8) >= -0x40).count();
            *last = Some((self.file.clone(), self.range.start, at, count));
            count
        })
    }
}

impl std::fmt::Debug for Excerpt {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        std::fmt::Debug::fmt(&**self, f)
    }
}

impl From<&str> for Excerpt {
    fn from(text: &str) -> Excerpt {
        Excerpt {
            range: 0..text.len(),
            file: Arc::new(text.to_string()),
        }
    }
}

#[derive(Clone, Debug)]
pub struct DiagnosticDataSnippet {
    pub start: BytePos,
    pub end: BytePos,
    pub line_offset: usize,
    pub uri: String,
    /// The whole lines the span is on
    pub file_content: Excerpt,
    pub include_spans: Vec<DiagnosticDataIncludeLocation>,
    /// The chain of template expansion specifiers that copied this span here
    pub expand_spans: Vec<DiagnosticDataIncludeLocation>,
    /// Every location that includes or expands this span, followed in turn by
    /// the locations that include or expand it: the chain a diagnostic reports
    pub includes_expands: Vec<DiagnosticDataChainLocation>,
}

#[derive(Debug)]
pub struct DiagnosticMessageData {
    pub kind: DiagnosticMessageKind,
    pub message: String,
    pub span: Option<SpanData>,
}

#[derive(Debug)]
pub struct DiagnosticData {
    pub level: Level,
    pub message: String,
    pub span: SpanData,
    /// Whether the error is about the model as a whole: see
    /// [`Diagnostic::unlocated`]
    pub unlocated: bool,
    pub children: Vec<DiagnosticMessageData>,
}

pub trait DiagnosticEmitter {
    fn emit(&mut self, diagnostic: DiagnosticData);
}

pub struct CompilerContext<E: DiagnosticEmitter> {
    spans: IdMap<SpanData>,
    files: IdMap<Arc<SourceFileData>>,
    /// Manage spans and annotations of AST nodes
    nodes: IdMap<NodeData>,
    /// How many reference identifiers have been given to nodes. Replaying
    /// the parse of an element triples the identifiers of each level of
    /// nesting, as parsing it again does in the reference, so the count
    /// saturates rather than overflows on inputs that the reference cannot
    /// parse in any practical time.
    reference_id_count: usize,
    /// The reference identifiers in use, each with the node that holds it,
    /// in the order of the identifiers. A node that was since collected is
    /// stale.
    reference_holders: std::collections::BTreeMap<usize, usize>,
    emitter: E,
    /// How many times the URI of a file was read (and so copied). Counted
    /// work for the tests of the language server: finding the unit of a
    /// document reads no more of them as more documents are open.
    uri_reads: std::sync::atomic::AtomicU64,

    gc: Option<GarbageCollectionSet>,
}

impl<E: DiagnosticEmitter> CompilerContext<E> {
    /// See the field `uri_reads`
    pub fn uri_reads(&self) -> u64 {
        self.uri_reads.load(std::sync::atomic::Ordering::Relaxed)
    }

    pub(crate) fn count_uri_read(&self) {
        self.uri_reads
            .fetch_add(1, std::sync::atomic::Ordering::Relaxed);
    }

    pub fn new(emitter: E) -> CompilerContext<E> {
        CompilerContext {
            spans: Default::default(),
            files: Default::default(),
            nodes: Default::default(),
            uri_reads: Default::default(),
            reference_id_count: 0,
            reference_holders: Default::default(),
            emitter,

            gc: Default::default(),
        }
    }

    pub(crate) fn file_new(
        &mut self,
        uri: &str,
        content: String,
        parent: Option<SourceFile>,
    ) -> SourceFile {
        let handle = self.files.push_with(|handle| {
            Arc::new(SourceFileData::new(
                handle,
                uri.to_string(),
                content,
                parent,
            ))
        });

        self.gc.as_mut().map(|g| g.files.insert(handle));

        SourceFile { handle }
    }

    pub(crate) fn garbage_collection_start(&mut self) {
        assert!(self.gc.is_none(), "GC context is already set");
        self.gc = Some(GarbageCollectionSet::default());
    }

    pub(crate) fn garbage_collection_finish(&mut self) -> GarbageCollectionSet {
        match self.gc.take() {
            Some(context) => context,
            None => panic!("GC context is not set"),
        }
    }

    pub(crate) fn garbage_collection_cleanup(&mut self, gc: &GarbageCollectionSet) {
        self.files.extract_if(|k, _| gc.files.contains(k));
        self.spans.extract_if(|k, _| gc.spans.contains(k));
        self.nodes.extract_if(|k, _| gc.nodes.contains(k));
        self.reference_holders
            .retain(|_, handle| !gc.nodes.contains(handle));
    }

    pub fn files(&self) -> impl Iterator<Item = &SourceFileData> {
        self.files.iter().map(|f| f.deref())
    }

    /// Create a new AST node with a fresh identifier, located at `span`
    pub(crate) fn node_add(&mut self, span: &Span, numbered: bool) -> Node {
        let reference_id = numbered.then_some(self.reference_id_count);
        let handle = self.nodes.push(NodeData {
            reference_id,
            span_handle: span.handle,
            pre_annotation: vec![],
            post_annotation: vec![],
        });
        if let Some(id) = reference_id {
            self.reference_id_take(id, handle);
        }

        self.gc.as_mut().map(|g| g.nodes.insert(handle));

        Node { handle }
    }

    pub(crate) fn span_add(
        &mut self,
        file: SourceFile,
        start: BytePos,
        length: BytePos,
        include_span: Option<Span>,
        expand_span: Option<Span>,
    ) -> Span {
        let file = self.files.get(file.handle);
        let include_span = include_span.map(|s| Arc::new(self.span_get(&s).clone()));
        let expand_span = expand_span.map(|s| Arc::new(self.span_get(&s).clone()));
        let tu_location = expand_span
            .as_ref()
            .or(include_span.as_ref())
            .map(|s| s.tu_location);
        let handle = self.spans.push_with(|handle| SpanData {
            handle,
            tu_location: tu_location.unwrap_or(handle),
            file: Arc::downgrade(file),
            start,
            length,
            include_span,
            expand_span,
        });

        self.gc.as_mut().map(|g| g.spans.insert(handle));

        Span { handle }
    }

    /// Get the data of an AST node: its location and annotations. Panics if
    /// the node is not in the context.
    /// Record that the node `handle` took the next reference identifier, `id`
    fn reference_id_take(&mut self, id: usize, handle: usize) {
        self.reference_holders.insert(id, handle);
        self.reference_id_count = id.saturating_add(1);
    }

    /// Change the location of a node
    pub(crate) fn node_set_span(&mut self, node: &Node, span: &Span) {
        self.nodes.get_mut(node.handle).span_handle = span.handle;
    }

    /// Give the next reference identifier to a node that has none
    pub(crate) fn node_number(&mut self, node: &Node) {
        let id = self.reference_id_count;
        let data = self.nodes.get_mut(node.handle);
        assert!(data.reference_id.is_none(), "the node has an identifier");
        data.reference_id = Some(id);
        self.reference_id_take(id, node.handle);
    }

    /// How many reference identifiers have been given to nodes
    pub(crate) fn reference_id_count(&self) -> usize {
        self.reference_id_count
    }

    /// Give the nodes that hold the reference identifiers `ids` fresh
    /// identifiers, in the same order, as if they had been created again.
    /// Every identifier of `ids` is used up, also those that no node holds
    /// any more, so the cost is that of the nodes and not of the identifiers.
    pub(crate) fn reference_ids_renew(&mut self, ids: Range<usize>) {
        let first = self.reference_id_count;
        // Their fresh identifiers are beyond all others. The holders are a
        // tree and not a list in order: n nested elements that are replayed
        // from the innermost each have the holders of all the inner ones
        // behind theirs, which taking them out of a list would move.
        let held: Vec<(usize, usize)> = self
            .reference_holders
            .range(ids.clone())
            .map(|(id, handle)| (*id, *handle))
            .collect();
        for (id, handle) in held {
            self.reference_holders.remove(&id);
            let fresh = first.saturating_add(id - ids.start);
            if let Some(data) = self.nodes.try_get_mut(handle) {
                data.reference_id = Some(fresh);
                self.reference_holders.insert(fresh, handle);
            }
        }
        self.reference_id_count = first.saturating_add(ids.len());
    }

    /// Number the nodes again from zero, as a new run of the reference
    /// would: the nodes that hold the identifiers of `ranges[0]` come
    /// first, then those of `ranges[1]`, and so on, each range keeping its
    /// length and the place of each node in it. The result is the new range
    /// of each. Nodes outside the ranges keep stale identifiers and are no
    /// longer counted, so the ranges must cover every node that is still
    /// hashed.
    ///
    /// A driver that keeps parsed files across analyses (the language
    /// server) calls this before each analysis with the ranges of its files
    /// in the order in which the tools would have parsed them: the order of
    /// the reference's hash collections depends on the identifiers.
    pub(crate) fn reference_ids_restart(&mut self, ranges: &[Range<usize>]) -> Vec<Range<usize>> {
        let old = std::mem::take(&mut self.reference_holders);
        let mut next = 0usize;
        let mut fresh_ranges = Vec::with_capacity(ranges.len());
        for ids in ranges {
            for (id, handle) in old.range(ids.clone()) {
                let fresh = next.saturating_add(id - ids.start);
                if let Some(data) = self.nodes.try_get_mut(*handle) {
                    data.reference_id = Some(fresh);
                    self.reference_holders.insert(fresh, *handle);
                }
            }
            let end = next.saturating_add(ids.len());
            fresh_ranges.push(next..end);
            next = end;
        }
        self.reference_id_count = next;
        fresh_ranges
    }

    /// The reference identifiers in use, in order, each with the location
    /// of the node that holds it, but for the nodes that were collected. The
    /// identifiers that a replay superseded are not there: the reference
    /// gave them to nodes of parses that it abandoned.
    pub(crate) fn node_spans(&self) -> Vec<(usize, Span)> {
        let span = |(id, handle): (&usize, &usize)| {
            let handle = self.nodes.try_get(*handle)?.span_handle;
            Some((*id, Span { handle }))
        };
        self.reference_holders.iter().filter_map(span).collect()
    }

    pub fn node_get(&self, node: &Node) -> &NodeData {
        self.nodes.get(node.handle)
    }

    /// Fallible variant of [`CompilerContext::node_get`]. Returns `None` when
    /// the node handle is no longer present in the context (for example, a
    /// symbol held by a stale analysis snapshot whose translation unit has
    /// already been garbage collected). Callers that may outlive the nodes they
    /// reference should prefer this over `node_get`.
    pub fn node_try_get(&self, node: &Node) -> Option<&NodeData> {
        self.nodes.try_get(node.handle)
    }

    pub(crate) fn node_get_mut(&mut self, node: &Node) -> &mut NodeData {
        self.nodes.get_mut(node.handle)
    }

    /// Get the location of an AST node. Panics if the node is not in the
    /// context.
    pub fn node_get_span(&self, node: &Node) -> Span {
        Span {
            handle: self.nodes.get(node.handle).span_handle,
        }
    }

    /// The span of a node, unless the node is of a text read again since
    pub fn node_try_get_span(&self, node: &Node) -> Option<&SpanData> {
        self.spans
            .try_get(self.nodes.try_get(node.handle)?.span_handle)
    }

    pub fn span_get(&self, span: &Span) -> &SpanData {
        self.spans.get(span.handle)
    }

    pub fn file_get(&self, file: &SourceFile) -> &SourceFileData {
        self.files.get(file.handle)
    }

    /// The data of `file`, or `None` once the file was garbage collected: a
    /// holder of a stale handle (the language server, between an edit and the
    /// next analysis) asks instead of panicking.
    pub fn file_try_get(&self, file: &SourceFile) -> Option<&SourceFileData> {
        self.files.try_get(file.handle).map(|data| &**data)
    }

    fn diagnostic_message_get(&self, diagnostic: DiagnosticMessage) -> DiagnosticMessageData {
        DiagnosticMessageData {
            message: diagnostic.message,
            kind: diagnostic.kind,
            span: diagnostic.span.map(|s| self.span_get(&s).clone()),
        }
    }

    /// Resolves `diagnostic`'s span(s) against this context
    pub fn diagnostic_get(&self, diagnostic: Diagnostic) -> DiagnosticData {
        DiagnosticData {
            level: diagnostic.level,
            message: diagnostic.msg,
            span: self.span_get(&diagnostic.span).clone(),
            unlocated: diagnostic.unlocated,
            children: diagnostic
                .children
                .into_iter()
                .map(|child| self.diagnostic_message_get(child))
                .collect(),
        }
    }

    pub(crate) fn diagnostic_emit(&mut self, diag: Diagnostic) {
        // Convert a standard diagnostic to a flattened diagnostic
        // Send to the emitter
        self.emitter.emit(self.diagnostic_get(diag));
    }
}
