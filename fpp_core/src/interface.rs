use line_index::LineIndex;

use crate::context::CompilerContext;
use crate::{
    BytePos, Diagnostic, DiagnosticEmitter, GarbageCollectionSet, Node, Position, SourceFile, Span,
    SpanData,
};
use std::cell::RefCell;
use std::ops::Range;
use std::sync::Arc;

struct Container<'ctx, E: DiagnosticEmitter> {
    ctx: RefCell<&'ctx mut CompilerContext<E>>,
}

impl<'ctx, E: DiagnosticEmitter> Container<'ctx, E> {
    pub fn new(ctx: &'ctx mut CompilerContext<E>) -> Container<'ctx, E> {
        Container {
            ctx: RefCell::new(ctx),
        }
    }
}

impl<'ctx, E: DiagnosticEmitter> CompilerInterface for Container<'ctx, E> {
    fn node_add(&self, span: &Span, numbered: bool) -> Node {
        self.ctx.borrow_mut().node_add(span, numbered)
    }

    fn node_reference_id(&self, node: &Node) -> Option<usize> {
        self.ctx.borrow().node_get(node).reference_id
    }

    fn node_number(&self, node: &Node) {
        self.ctx.borrow_mut().node_number(node)
    }

    fn node_set_span(&self, node: &Node, span: &Span) {
        self.ctx.borrow_mut().node_set_span(node, span)
    }

    fn reference_id_count(&self) -> usize {
        self.ctx.borrow().reference_id_count()
    }

    fn reference_ids_renew(&self, ids: Range<usize>) {
        self.ctx.borrow_mut().reference_ids_renew(ids)
    }

    fn reference_ids_restart(&self, ranges: &[Range<usize>]) -> Vec<Range<usize>> {
        self.ctx.borrow_mut().reference_ids_restart(ranges)
    }

    fn node_span(&self, node: &Node) -> Span {
        self.ctx.borrow().node_get_span(node)
    }

    fn node_spans(&self) -> Vec<(usize, Span)> {
        self.ctx.borrow().node_spans()
    }

    fn node_pre_annotation(&self, node: &Node) -> Vec<String> {
        self.ctx.borrow().node_get(node).pre_annotation.clone()
    }

    fn node_post_annotation(&self, node: &Node) -> Vec<String> {
        self.ctx.borrow().node_get(node).post_annotation.clone()
    }

    fn node_add_annotation(&self, node: &Node, pre: Vec<String>, post: Vec<String>) {
        let mut ctx = self.ctx.borrow_mut();
        let node = ctx.node_get_mut(node);
        node.pre_annotation = pre;
        node.post_annotation = post;
    }

    fn file_new(&self, uri: &str, content: String, parent: Option<SourceFile>) -> SourceFile {
        self.ctx.borrow_mut().file_new(uri, content, parent)
    }

    fn file_uri(&self, file: &SourceFile) -> String {
        let ctx = self.ctx.borrow();
        ctx.count_uri_read();
        ctx.file_get(file).uri.clone()
    }

    fn file_parent(&self, file: &SourceFile) -> Option<SourceFile> {
        self.ctx.borrow_mut().file_get(file).parent
    }

    fn file_content(&self, file: &SourceFile) -> Arc<String> {
        self.ctx.borrow().file_get(file).content.clone()
    }

    fn file_lines(&self, file: &SourceFile) -> Arc<LineIndex> {
        self.ctx.borrow().file_get(file).lines.clone()
    }

    fn file_len(&self, file: &SourceFile) -> usize {
        self.ctx.borrow().file_get(file).content.len()
    }

    fn span_add(
        &self,
        file: SourceFile,
        start: BytePos,
        length: BytePos,
        include_span: Option<Span>,
        expand_span: Option<Span>,
    ) -> Span {
        self.ctx
            .borrow_mut()
            .span_add(file, start, length, include_span, expand_span)
    }

    fn span_start(&self, s: &Span) -> Position {
        let ctx = self.ctx.borrow();
        let data = ctx.span_get(s);
        data.file
            .upgrade()
            .expect("the context keeps the file of a span alive")
            .position(data.start)
    }

    fn span_end(&self, s: &Span) -> Position {
        let ctx = self.ctx.borrow();
        let data = ctx.span_get(s);
        data.file
            .upgrade()
            .expect("the context keeps the file of a span alive")
            .position(data.start + (data.length as BytePos))
    }

    fn span_len(&self, s: &Span) -> usize {
        let ctx = self.ctx.borrow();
        let data = ctx.span_get(s);
        data.length as usize
    }

    fn span_data(&self, s: &Span) -> SpanData {
        self.ctx.borrow().span_get(s).clone()
    }

    fn span_file(&self, s: &Span) -> SourceFile {
        let ctx = self.ctx.borrow();
        SourceFile {
            handle: ctx
                .span_get(s)
                .file
                .upgrade()
                .expect("the context keeps the file of a span alive")
                .handle,
        }
    }

    fn span_include_span(&self, s: &Span) -> Option<Span> {
        let ctx = self.ctx.borrow();
        Some(Span {
            handle: ctx.span_get(s).include_span.as_ref()?.handle,
        })
    }

    fn span_expand_span(&self, s: &Span) -> Option<Span> {
        let ctx = self.ctx.borrow();
        Some(Span {
            handle: ctx.span_get(s).expand_span.as_ref()?.handle,
        })
    }

    fn span_tu_location(&self, s: &Span) -> Span {
        Span {
            handle: self.ctx.borrow().span_get(s).tu_location,
        }
    }

    fn diagnostic_emit(&self, diag: Diagnostic) {
        self.ctx.borrow_mut().diagnostic_emit(diag)
    }

    fn garbage_collection_start(&self) {
        self.ctx.borrow_mut().garbage_collection_start();
    }

    fn garbage_collection_finish(&self) -> GarbageCollectionSet {
        self.ctx.borrow_mut().garbage_collection_finish()
    }

    fn garbage_collection_cleanup(&self, gc: &GarbageCollectionSet) {
        self.ctx.borrow_mut().garbage_collection_cleanup(gc);
    }
}

/// A read-only [`CompilerInterface`] backed by a shared `&CompilerContext`.
///
/// Used by [`run_ref`] to make the context available on the current thread for
/// read-only reflection (spans, annotations, port lookups) without requiring a
/// mutable borrow. Any mutating interface method panics: callers running under
/// `run_ref` must not create nodes/spans/files or emit diagnostics.
struct RefContainer<'ctx, E: DiagnosticEmitter> {
    ctx: RefCell<&'ctx CompilerContext<E>>,
}

impl<'ctx, E: DiagnosticEmitter> RefContainer<'ctx, E> {
    fn new(ctx: &'ctx CompilerContext<E>) -> RefContainer<'ctx, E> {
        RefContainer {
            ctx: RefCell::new(ctx),
        }
    }
}

impl<E: DiagnosticEmitter> CompilerInterface for RefContainer<'_, E> {
    fn node_add(&self, _span: &Span, _numbered: bool) -> Node {
        panic!("cannot add a node under a read-only compiler context")
    }

    fn node_reference_id(&self, node: &Node) -> Option<usize> {
        self.ctx.borrow().node_get(node).reference_id
    }

    fn node_number(&self, _node: &Node) {
        panic!("cannot number a node under a read-only compiler context")
    }

    fn node_set_span(&self, _node: &Node, _span: &Span) {
        panic!("cannot relocate a node under a read-only compiler context")
    }

    fn reference_id_count(&self) -> usize {
        self.ctx.borrow().reference_id_count()
    }

    fn reference_ids_renew(&self, _ids: Range<usize>) {
        panic!("cannot renumber nodes under a read-only compiler context")
    }

    fn reference_ids_restart(&self, _ranges: &[Range<usize>]) -> Vec<Range<usize>> {
        panic!("cannot renumber nodes under a read-only compiler context")
    }

    fn node_span(&self, node: &Node) -> Span {
        self.ctx.borrow().node_get_span(node)
    }

    fn node_spans(&self) -> Vec<(usize, Span)> {
        self.ctx.borrow().node_spans()
    }

    fn node_pre_annotation(&self, node: &Node) -> Vec<String> {
        self.ctx.borrow().node_get(node).pre_annotation.clone()
    }

    fn node_post_annotation(&self, node: &Node) -> Vec<String> {
        self.ctx.borrow().node_get(node).post_annotation.clone()
    }

    fn node_add_annotation(&self, _node: &Node, _pre: Vec<String>, _post: Vec<String>) {
        panic!("cannot annotate a node under a read-only compiler context")
    }

    fn file_new(&self, _uri: &str, _content: String, _parent: Option<SourceFile>) -> SourceFile {
        panic!("cannot create a file under a read-only compiler context")
    }

    fn file_uri(&self, file: &SourceFile) -> String {
        let ctx = self.ctx.borrow();
        ctx.count_uri_read();
        ctx.file_get(file).uri.clone()
    }

    fn file_parent(&self, file: &SourceFile) -> Option<SourceFile> {
        self.ctx.borrow().file_get(file).parent
    }

    fn file_content(&self, file: &SourceFile) -> Arc<String> {
        self.ctx.borrow().file_get(file).content.clone()
    }

    fn file_lines(&self, file: &SourceFile) -> Arc<LineIndex> {
        self.ctx.borrow().file_get(file).lines.clone()
    }

    fn file_len(&self, file: &SourceFile) -> usize {
        self.ctx.borrow().file_get(file).content.len()
    }

    fn span_add(
        &self,
        _file: SourceFile,
        _start: BytePos,
        _length: BytePos,
        _include_span: Option<Span>,
        _expand_span: Option<Span>,
    ) -> Span {
        panic!("cannot add a span under a read-only compiler context")
    }

    fn span_start(&self, s: &Span) -> Position {
        let ctx = self.ctx.borrow();
        let data = ctx.span_get(s);
        data.file
            .upgrade()
            .expect("the context keeps the file of a span alive")
            .position(data.start)
    }

    fn span_end(&self, s: &Span) -> Position {
        let ctx = self.ctx.borrow();
        let data = ctx.span_get(s);
        data.file
            .upgrade()
            .expect("the context keeps the file of a span alive")
            .position(data.start + (data.length as BytePos))
    }

    fn span_len(&self, s: &Span) -> usize {
        let ctx = self.ctx.borrow();
        ctx.span_get(s).length as usize
    }

    fn span_data(&self, s: &Span) -> SpanData {
        self.ctx.borrow().span_get(s).clone()
    }

    fn span_file(&self, s: &Span) -> SourceFile {
        let ctx = self.ctx.borrow();
        SourceFile {
            handle: ctx
                .span_get(s)
                .file
                .upgrade()
                .expect("the context keeps the file of a span alive")
                .handle,
        }
    }

    fn span_include_span(&self, s: &Span) -> Option<Span> {
        let ctx = self.ctx.borrow();
        Some(Span {
            handle: ctx.span_get(s).include_span.as_ref()?.handle,
        })
    }

    fn span_expand_span(&self, s: &Span) -> Option<Span> {
        let ctx = self.ctx.borrow();
        Some(Span {
            handle: ctx.span_get(s).expand_span.as_ref()?.handle,
        })
    }

    fn span_tu_location(&self, s: &Span) -> Span {
        Span {
            handle: self.ctx.borrow().span_get(s).tu_location,
        }
    }

    fn diagnostic_emit(&self, _diag: Diagnostic) {
        panic!("cannot emit a diagnostic under a read-only compiler context")
    }

    fn garbage_collection_start(&self) {
        panic!("cannot run garbage collection under a read-only compiler context")
    }

    fn garbage_collection_finish(&self) -> GarbageCollectionSet {
        panic!("cannot run garbage collection under a read-only compiler context")
    }

    fn garbage_collection_cleanup(&self, _gc: &GarbageCollectionSet) {
        panic!("cannot run garbage collection under a read-only compiler context")
    }
}

pub(crate) trait CompilerInterface {
    /// Ast Node related functions
    fn node_add(&self, span: &Span, numbered: bool) -> Node;
    fn node_reference_id(&self, node: &Node) -> Option<usize>;
    fn node_number(&self, node: &Node);
    fn node_set_span(&self, node: &Node, span: &Span);
    fn reference_id_count(&self) -> usize;
    fn reference_ids_renew(&self, ids: Range<usize>);
    fn reference_ids_restart(&self, ranges: &[Range<usize>]) -> Vec<Range<usize>>;
    fn node_span(&self, node: &Node) -> Span;
    fn node_spans(&self) -> Vec<(usize, Span)>;
    fn node_pre_annotation(&self, node: &Node) -> Vec<String>;
    fn node_post_annotation(&self, node: &Node) -> Vec<String>;
    fn node_add_annotation(&self, node: &Node, pre: Vec<String>, post: Vec<String>);

    /// Source file related functions
    fn file_new(&self, uri: &str, content: String, parent: Option<SourceFile>) -> SourceFile;
    fn file_uri(&self, file: &SourceFile) -> String;
    fn file_parent(&self, file: &SourceFile) -> Option<SourceFile>;
    fn file_content(&self, file: &SourceFile) -> Arc<String>;
    fn file_lines(&self, file: &SourceFile) -> Arc<LineIndex>;
    fn file_len(&self, file: &SourceFile) -> usize;

    /// Span related functions
    fn span_add(
        &self,
        file: SourceFile,
        start: BytePos,
        length: BytePos,
        include_span: Option<Span>,
        expand_span: Option<Span>,
    ) -> Span;
    fn span_start(&self, s: &Span) -> Position;
    fn span_end(&self, s: &Span) -> Position;
    fn span_len(&self, s: &Span) -> usize;
    fn span_data(&self, s: &Span) -> SpanData;
    fn span_file(&self, s: &Span) -> SourceFile;
    fn span_include_span(&self, s: &Span) -> Option<Span>;
    fn span_expand_span(&self, s: &Span) -> Option<Span>;
    fn span_tu_location(&self, s: &Span) -> Span;

    /// Diagnostic related functions
    fn diagnostic_emit(&self, diag: Diagnostic);

    /// Garbage collection related functions
    fn garbage_collection_start(&self);
    fn garbage_collection_finish(&self) -> GarbageCollectionSet;
    fn garbage_collection_cleanup(&self, gc: &GarbageCollectionSet);
}

// The [`CompilerInterface`] of the innermost run of this thread, borrowed for
// the time of the run.
scoped_tls_hkt::scoped_thread_local!(static TLV: for<'a> &'a (dyn CompilerInterface + 'a));

/// Run the compiler under a closure with a compiler context
///
/// # Arguments
///
/// * `ctx`: Context to attach to the core compiler
/// * `f`: Function closure to run
pub fn run<F, T, E>(ctx: &mut CompilerContext<E>, f: F) -> T
where
    F: FnOnce() -> T,
    E: DiagnosticEmitter,
{
    let container = Container::new(ctx);
    run1(&container, f)
}

/// Run a closure with read-only access to a compiler context.
///
/// Like [`run`], but takes a shared `&CompilerContext`, so it can be called
/// while the context is otherwise borrowed immutably (e.g. from an LSP request
/// handler holding `&GlobalState`). This makes reflection APIs that read the
/// context through the thread-local (spans, annotations, and analysis helpers
/// that call [`Spanned::span`]) usable without a mutable borrow.
///
/// The closure must not mutate the context: creating nodes/spans/files or
/// emitting diagnostics will panic.
pub fn run_ref<F, T, E>(ctx: &CompilerContext<E>, f: F) -> T
where
    F: FnOnce() -> T,
    E: DiagnosticEmitter,
{
    let container = RefContainer::new(ctx);
    run1(&container, f)
}

/// [`run`] for a context of its own inside another run: the developer tools
/// parse a text for its syntax tree while they hold the context of the
/// model. Inside `f` the outer context is out of reach.
pub fn run_apart<F, T, E>(ctx: &mut CompilerContext<E>, f: F) -> T
where
    F: FnOnce() -> T,
    E: DiagnosticEmitter,
{
    run(ctx, f)
}

/// Make `interface` the context of this thread while `f` runs. A run inside
/// another run hides the context of the outer one until it returns.
fn run1<F, T>(interface: &dyn CompilerInterface, f: F) -> T
where
    F: FnOnce() -> T,
{
    TLV.set(interface, f)
}

/// Call `f` with the [`CompilerInterface`] of the innermost [`run`] of this
/// thread. The interface is borrowed for the call only, so it cannot outlive
/// the run.
///
/// # Panics
///
/// Outside a run: the caller has no compiler context.
pub(crate) fn with<R>(f: impl FnOnce(&dyn CompilerInterface) -> R) -> R {
    assert!(
        TLV.is_set(),
        "fpp_core is used outside fpp_core::run: there is no compiler context"
    );
    TLV.with(|interface| f(interface))
}

/// The reference identifiers in use ([`Node::reference_id`]), in order, each
/// with the location of the node that holds it. This includes the nodes that
/// are not in the syntax tree, those of abandoned parses, but not the
/// identifiers that the replay of a parse superseded.
pub fn node_spans() -> Vec<(usize, Span)> {
    with(|w| w.node_spans())
}

/// How many reference identifiers ([`Node::reference_id`]) the nodes of the
/// context have taken: the next node takes this one
pub fn reference_id_count() -> usize {
    with(|w| w.reference_id_count())
}

/// Give the nodes that hold the reference identifiers `ids` fresh ones, in
/// the same order, as if the nodes had been created again. A parser that
/// replays a parse where the reference parser parses again calls this to
/// number the nodes as the reference does.
pub fn reference_ids_renew(ids: Range<usize>) {
    with(|w| w.reference_ids_renew(ids))
}

/// Number the nodes again from zero: those that hold the identifiers of the
/// first range, then those of the second, and so on. Returns the new range
/// of each. For a driver that keeps parsed files across analyses and must
/// number them as one run of the tools would have.
pub fn reference_ids_restart(ranges: &[Range<usize>]) -> Vec<Range<usize>> {
    with(|w| w.reference_ids_restart(ranges))
}

#[cfg(test)]
mod tests {
    use crate::{CompilerContext, DiagnosticData, DiagnosticEmitter, SourceFile};

    struct NoEmitter;

    impl DiagnosticEmitter for NoEmitter {
        fn emit(&mut self, _diagnostic: DiagnosticData) {}
    }

    fn path(file: SourceFile) -> String {
        file.uri()
    }

    #[test]
    fn a_run_inside_a_run_has_its_own_context_and_gives_the_outer_one_back() {
        let mut outer = CompilerContext::new(NoEmitter);
        let mut inner = CompilerContext::new(NoEmitter);
        crate::run(&mut outer, || {
            let a = SourceFile::new("a.fpp", "outer".to_string());
            let b = crate::run(&mut inner, || {
                let b = SourceFile::new("b.fpp", "inner".to_string());
                assert_eq!(b.read().as_ref(), "inner");
                path(b)
            });
            assert_eq!(b, "b.fpp");
            assert_eq!(path(a), "a.fpp");
            assert_eq!(a.read().as_ref(), "outer");
        });
    }

    #[test]
    fn what_a_file_hands_out_outlives_the_run() {
        let mut ctx = CompilerContext::new(NoEmitter);
        let content = crate::run(&mut ctx, || {
            SourceFile::new("a.fpp", "text".to_string()).read()
        });
        assert_eq!(content.as_ref(), "text");
    }

    #[test]
    #[should_panic(expected = "outside fpp_core::run")]
    fn use_outside_a_run_panics_with_a_message() {
        SourceFile::new("a.fpp", String::new());
    }
}
