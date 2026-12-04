use crate::diagnostic::DiagnosticMessage;
use crate::file::SourceFile;
use crate::interface::with;
use crate::map::IdMap;
use crate::span::Span;
use crate::{BytePos, Diagnostic, DiagnosticMessageKind, Level, Node, Position};
use line_index::{LineCol, LineIndex};
use rustc_hash::FxHashSet;
use std::collections::BTreeMap;
use std::ops::{Deref, Range};
use std::sync::{Arc, Weak};

#[derive(Clone, Debug)]
pub struct SpanData {
    pub handle: usize,
    pub file: Weak<SourceFileData>,
    pub start: BytePos,
    pub length: BytePos,
    /// Location where this location is included
    pub include_span: Option<Box<SpanData>>,
    /// Span of the template expansion specifier that copied this span here
    pub expand_span: Option<Box<SpanData>>,
}

impl SpanData {
    pub fn snippet(&self) -> DiagnosticDataSnippet {
        self.file.upgrade().unwrap().snippet(self)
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
    pub content: String,
    pub lines: LineIndex,
    pub parent: Option<SourceFile>,
}

impl SourceFileData {
    fn new(
        handle: usize,
        uri: String,
        content: String,
        parent: Option<SourceFile>,
    ) -> SourceFileData {
        let lines = LineIndex::new(&content);

        SourceFileData {
            handle,
            uri,
            content,
            lines,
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
        self.lines.offset(pos).unwrap().into()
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

        let first_line = self.lines.line(first_line_i).unwrap();
        let last_line = self.lines.line(last_line_i).unwrap();
        let full_range = first_line.cover(last_line);

        let first: BytePos = first_line.start().into();

        // Collect all the include locations
        fn collect_include_locs(
            loc: &Option<Box<SpanData>>,
            out: &mut Vec<DiagnosticDataIncludeLocation>,
        ) {
            match loc {
                None => {}
                Some(loc) => {
                    out.push(loc.file.upgrade().unwrap().include_loc(loc));
                    collect_include_locs(&loc.include_span, out)
                }
            }
        }

        // Collect all the template expansion locations
        fn collect_expand_locs(
            loc: &Option<Box<SpanData>>,
            out: &mut Vec<DiagnosticDataIncludeLocation>,
        ) {
            match loc {
                None => {}
                Some(loc) => {
                    out.push(loc.file.upgrade().unwrap().include_loc(loc));
                    collect_expand_locs(&loc.expand_span, out)
                }
            }
        }

        // Collect the full chain of include and template expansion locations:
        // each including location followed by the locations that include and
        // expand it, then each expanding location followed by the locations that
        // include and expand it
        fn collect_includes_expands(
            include_loc: &Option<Box<SpanData>>,
            expand_loc: &Option<Box<SpanData>>,
            out: &mut Vec<DiagnosticDataChainLocation>,
        ) {
            if let Some(loc) = include_loc {
                out.push(DiagnosticDataChainLocation {
                    kind: DiagnosticDataChainKind::Included,
                    loc: loc.file.upgrade().unwrap().include_loc(loc),
                });
                collect_includes_expands(&loc.include_span, &loc.expand_span, out);
            }
            if let Some(loc) = expand_loc {
                out.push(DiagnosticDataChainLocation {
                    kind: DiagnosticDataChainKind::Expanded,
                    loc: loc.file.upgrade().unwrap().include_loc(loc),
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
            file_content: self.content[full_range.start().into()..full_range.end().into()].into(),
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

#[derive(Clone, Debug)]
pub struct DiagnosticDataSnippet {
    pub start: BytePos,
    pub end: BytePos,
    pub line_offset: usize,
    pub uri: String,
    pub file_content: String,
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
    /// The node that holds each reference identifier in use, by identifier.
    /// A node that was since collected is stale.
    reference_holders: BTreeMap<usize, usize>,
    /// The identifiers given to new nodes, each with its node, and the
    /// replays (the identifiers replayed and the first fresh identifier), in
    /// the order they happened: the history that [`Self::node_spans`] reports
    reference_creations: Vec<(usize, usize)>,
    reference_replays: Vec<(Range<usize>, usize)>,
    emitter: E,

    gc: Option<GarbageCollectionSet>,
}

impl<E: DiagnosticEmitter> CompilerContext<E> {
    pub fn new(emitter: E) -> CompilerContext<E> {
        CompilerContext {
            spans: Default::default(),
            files: Default::default(),
            nodes: Default::default(),
            reference_id_count: 0,
            reference_holders: BTreeMap::new(),
            reference_creations: Vec::new(),
            reference_replays: Vec::new(),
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
        let include_span = include_span.map(|s| Box::new(self.span_get(&s).clone()));
        let expand_span = expand_span.map(|s| Box::new(self.span_get(&s).clone()));
        let handle = self.spans.push_with(|handle| SpanData {
            handle,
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
        self.reference_creations.push((id, handle));
        self.reference_id_count = id.saturating_add(1);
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
        self.reference_replays.push((ids, first));
    }

    /// The location of the node that took each reference identifier, in the
    /// order of the identifiers, but for the nodes that were collected. A
    /// node that was replayed is there once for each of its identifiers, so
    /// the result grows as the identifiers do: this is for comparing the
    /// identifiers with those of the reference.
    pub(crate) fn node_spans(&self) -> Vec<(usize, Span)> {
        let mut takers: BTreeMap<usize, usize> = self.reference_creations.iter().copied().collect();
        for (ids, first) in &self.reference_replays {
            let replayed: Vec<(usize, usize)> = takers
                .range(ids.clone())
                .map(|(id, handle)| (first.saturating_add(id - ids.start), *handle))
                .collect();
            takers.extend(replayed);
        }
        let span = |(id, handle): (usize, usize)| {
            let handle = self.nodes.try_get(handle)?.span_handle;
            Some((id, Span { handle }))
        };
        takers.into_iter().filter_map(span).collect()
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

    pub fn span_get(&self, span: &Span) -> &SpanData {
        self.spans.get(span.handle)
    }

    pub fn file_get(&self, file: &SourceFile) -> &SourceFileData {
        self.files.get(file.handle)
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
