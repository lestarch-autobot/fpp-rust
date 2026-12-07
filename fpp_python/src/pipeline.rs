//! The two front doors — `parse` and `analyze` — and the input coercion they
//! share. They differ only in [`Depth`].
//!
//! The `CompilerContext` each call creates is **not** dropped when `run` returns:
//! it is moved into the resulting [`ModelData`] so locations and annotations
//! resolve lazily via `run_ref` at getter time.
//!
//! Include resolution runs at *both* depths: it reads files, but it is a purely
//! syntactic splice, and without it a syntax tree would have `SpecInclude` holes
//! where members belong.
//!
//! Template expansion does not: resolving `expand T` to the template it names
//! needs a symbol table, so it belongs to the analysis and runs at [`Depth::Full`]
//! only. A `SpecTemplateExpand` from `parse` therefore has only the `members`
//! the source writes out, in the form `expand T { ... }`.

use crate::diagnostics::{OwnedDiagnostic, SharedEmitter};
use crate::ir_core::{ModelData, UnitData};
use crate::lower_core;
use crate::model::{Model, SyntaxTree};
use fpp_core::FileReader;
use pyo3::exceptions::{PyOSError, PyRuntimeError, PyTimeoutError, PyValueError};
use pyo3::prelude::*;
use pyo3::types::PyString;
use pyo3_stub_gen::derive::gen_stub_pyfunction;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::sync::{Arc, Mutex, mpsc};
use std::time::{Duration, Instant};

/// One or more `.fpp` file paths: `str` for a single file, any iterable of `str`
/// for several.
///
/// The hand-rolled `FromPyObject` + [`pyo3_stub_gen::PyStubType`] pair (like the
/// union `*Ref` newtypes in `crate::sem`, but for an *argument*) is what makes the
/// stub render `str | list[str]` instead of the `Any` a bare `Bound<PyAny>` gives.
pub struct Paths(Vec<String>);

impl<'py> FromPyObject<'_, 'py> for Paths {
    type Error = PyErr;

    fn extract(obj: Borrowed<'_, 'py, PyAny>) -> PyResult<Self> {
        // Before the iterable protocol: a `str` is itself iterable, over its chars.
        if let Ok(s) = obj.cast::<PyString>() {
            return Ok(Paths(vec![s.extract()?]));
        }
        let mut paths = Vec::new();
        for item in obj.try_iter().map_err(|_| {
            PyValueError::new_err("expected a file path (str) or an iterable of file paths")
        })? {
            paths.push(item?.extract::<String>()?);
        }
        Ok(Paths(paths))
    }
}

impl pyo3_stub_gen::PyStubType for Paths {
    fn type_output() -> pyo3_stub_gen::TypeInfo {
        pyo3_stub_gen::TypeInfo::builtin("str") | pyo3_stub_gen::TypeInfo::list_of::<String>()
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Depth {
    /// Parse + include resolution.
    Syntax,
    /// The whole of `CheckSemantics::tu_list`: include resolution, the state
    /// enums, symbol entering, template expansion and the semantic checks.
    Full,
}

/// One translation unit's input.
struct UnitInput {
    uri: String,
    content: String,
    /// `false` for a unit supplied only to resolve references (`imports=`).
    is_source: bool,
}

/// One [`UnitInput`] per translation unit: the sources first (paths, then `source=`),
/// then the imports.
///
/// Reads happen here — outside the `run` scope — so an unreadable path raises
/// `OSError` before any compiler work starts.
fn collect_sources(
    paths: Option<Paths>,
    source: Option<String>,
    uri: &str,
    imports: Option<Paths>,
) -> PyResult<Vec<UnitInput>> {
    let read = |path: String, is_source: bool| -> PyResult<UnitInput> {
        let content = fpp_fs::BoundedReader {}
            .read(&path)
            .map_err(|e| PyOSError::new_err(e.to_string()))?;
        Ok(UnitInput {
            uri: path,
            content,
            is_source,
        })
    };
    let mut sources = Vec::new();
    if let Some(Paths(paths)) = paths {
        for path in paths {
            sources.push(read(path, true)?);
        }
    }
    if let Some(source) = source {
        if source.len() as u64 > fpp_fs::MAX_FILE_BYTES {
            return Err(PyValueError::new_err(format!(
                "source is larger than {} bytes",
                fpp_fs::MAX_FILE_BYTES
            )));
        }
        sources.push(UnitInput {
            uri: uri.to_owned(),
            content: source,
            is_source: true,
        });
    }
    // Sources only: `imports=` alone is nothing to compile, since an import is
    // present to be referenced, not to be processed.
    if sources.is_empty() {
        return Err(PyValueError::new_err(
            "nothing to compile: pass at least one file path or source=...",
        ));
    }
    if let Some(Paths(imports)) = imports {
        for path in imports {
            sources.push(read(path, false)?);
        }
    }
    Ok(sources)
}

/// The recording walk runs last, after every AST mutation, so the pointers it
/// records stay valid for the life of the returned [`ModelData`] — this ordering
/// is what [`crate::noderef`]'s soundness argument rests on.
fn run_pipeline(inputs: Vec<UnitInput>, depth: Depth) -> (ModelData, Vec<OwnedDiagnostic>) {
    let emitter = SharedEmitter::default();
    let mut ctx = fpp_core::CompilerContext::new(emitter.clone());
    let (units, analysis, tables, by_qualified_name) = fpp_core::run(&mut ctx, || {
        // Include resolution needs an `Analysis` only for its `include_context_map`,
        // so the same one accumulates across all units.
        let mut analysis = fpp_analysis::Analysis::new();
        // The syntax trees are collected apart from the per-unit bookkeeping because
        // template resolution below takes them as one contiguous slice.
        let mut labels: Vec<(String, bool)> = Vec::with_capacity(inputs.len());
        let mut trans_units: Vec<fpp_ast::TransUnit> = Vec::with_capacity(inputs.len());
        for input in inputs {
            let src = fpp_core::SourceFile::new(&input.uri, input.content);
            let mut tu = fpp_parser::parse(src, |p| p.trans_unit(), None);
            if depth == Depth::Syntax {
                let _ = fpp_analysis::resolve_includes(
                    &mut analysis,
                    fpp_fs::BoundedReader {},
                    &mut tu,
                );
            }
            labels.push((input.uri, input.is_source));
            trans_units.push(tu);
        }

        // All units at once, so a definition in one resolves uses in any other —
        // which is the whole point of an import: it is analyzed exactly like a
        // source, and only `UnitData::is_source` tells them apart afterwards.
        //
        // `CheckSemantics::tu_list` resolves the includes, enters the model's
        // symbols and splices a copy of each expanded template body into the AST,
        // so it has to precede the walk below. It stops before the semantic checks
        // when symbol entering or template expansion fails, since checking
        // semantics against an incomplete symbol table would bury the real
        // diagnostic under a cascade of unresolved names.
        if depth == Depth::Full {
            let _ = fpp_analysis::CheckSemantics::tu_list(
                &mut analysis,
                fpp_fs::BoundedReader {},
                &mut trans_units,
            );
        }

        let mut units: Vec<UnitData> = labels
            .into_iter()
            .zip(trans_units)
            .map(|((uri, is_source), tu)| UnitData {
                uri,
                tu,
                roots: Vec::new(),
                is_source,
                // Filled by the walk below.
                id_range: 0..0,
            })
            .collect();

        // Last, now that no AST will change again. Collecting the roots first keeps
        // the `&u.tu` borrows out of the way of the `roots` writes; neither step
        // moves a `UnitData`.
        let mut walker = lower_core::Walker::new();
        let walked: Vec<(Vec<fpp_core::Node>, std::ops::Range<u32>)> = units
            .iter()
            .map(|u| {
                let start = walker.next_id();
                let roots = crate::ast::walk_trans_unit(&mut walker, &u.tu);
                (roots, start..walker.next_id())
            })
            .collect();
        for (unit, (roots, id_range)) in units.iter_mut().zip(walked) {
            unit.roots = roots;
            unit.id_range = id_range;
        }

        let tables = walker.finish();
        let by_qualified_name = lower_core::build_indexes(&analysis, &tables.ids);
        (units, analysis, tables, by_qualified_name)
    });
    let data = ModelData {
        units,
        analysis,
        ctx: std::sync::Arc::new(ctx),
        ids: tables.ids,
        node_ptrs: tables.node_ptrs,
        children: tables.children,
        by_qualified_name,
    };
    (data, emitter.take())
}

/// Stack sizes to try for the compiler thread, preferred first, as
/// `fpp_core::stack`: the parser and the analysis recurse over the model, and
/// a stack overflow kills the interpreter.
const STACK_BYTES: [usize; 3] = [1 << 30, 1 << 28, 1 << 26];

/// How often a waiting call looks for a signal (Ctrl-C) and at its timeout
const POLL: Duration = Duration::from_millis(50);

type Outcome = std::thread::Result<(ModelData, Vec<OwnedDiagnostic>)>;

/// Runs the compiler on a thread of its own and waits for it without the
/// interpreter lock. The wait is what makes the call interruptible: a signal
/// handler that raises (`KeyboardInterrupt`) or the end of `timeout` ends the
/// call. A thread cannot be stopped, so the compiler thread then runs on to
/// its end in the background and its result is dropped.
///
/// `catch_unwind` because a compiler panic is reported as `RuntimeError`.
fn run_off_gil(
    py: Python<'_>,
    inputs: Vec<UnitInput>,
    depth: Depth,
    timeout: Option<f64>,
) -> PyResult<(ModelData, Vec<OwnedDiagnostic>)> {
    let deadline = match timeout {
        None => None,
        Some(seconds) if seconds.is_finite() && seconds >= 0.0 => {
            Some(Instant::now() + Duration::from_secs_f64(seconds.min(1e9)))
        }
        Some(_) => return Err(PyValueError::new_err("timeout must be a number >= 0")),
    };
    let (sender, receiver) = mpsc::channel::<Outcome>();
    // `spawn` consumes its closure even when it fails, so the attempts share
    // the work and the thread that starts takes it
    let work = Arc::new(Mutex::new(Some((inputs, sender))));
    let started = STACK_BYTES.iter().any(|stack_bytes| {
        let work = work.clone();
        let run = move || {
            let taken = work.lock().ok().and_then(|mut work| work.take());
            if let Some((inputs, sender)) = taken {
                let outcome = catch_unwind(AssertUnwindSafe(|| run_pipeline(inputs, depth)));
                // The caller may have given up
                let _ = sender.send(outcome);
            }
        };
        let builder = std::thread::Builder::new().stack_size(*stack_bytes);
        builder.spawn(run).is_ok()
    });
    if !started {
        return Err(PyRuntimeError::new_err("cannot start the compiler thread"));
    }
    let mut receiver = receiver;
    loop {
        // The receiver is moved into the wait and back: it cannot be shared
        let (returned, received) = py.detach(move || {
            let received = receiver.recv_timeout(POLL);
            (receiver, received)
        });
        receiver = returned;
        match received {
            Ok(Ok(result)) => return Ok(result),
            Ok(Err(_)) | Err(mpsc::RecvTimeoutError::Disconnected) => {
                return Err(PyRuntimeError::new_err("internal FPP compiler panic"));
            }
            Err(mpsc::RecvTimeoutError::Timeout) => {}
        }
        py.check_signals()?;
        if deadline.is_some_and(|deadline| Instant::now() >= deadline) {
            return Err(PyTimeoutError::new_err(
                "the FPP compiler did not finish within the timeout",
            ));
        }
    }
}

/// Parse FPP sources into a syntax tree, without semantic analysis.
///
/// `paths` is a single `.fpp` file path or an iterable of them; `source` is
/// in-memory FPP text labelled `uri`. Either or both may be given, and each input
/// becomes one translation unit. `include` directives are resolved, which reads
/// the included files.
///
/// This is the fast front end: the nodes it yields carry locations, annotations,
/// and children, but no resolved symbols, types, or values. Use `analyze` for
/// those. A `SpecTemplateExpand` is likewise left unexpanded, because naming the
/// template it expands is already a symbol lookup: its `members` is `None`
/// unless the source writes the expansion out, as `expand T { ... }`.
///
/// There is no `imports=` here, unlike `analyze`: nothing at this depth reads
/// another translation unit, so every unit `parse` returns is a source.
///
/// A file or `source` larger than 16 MiB, or a path that is not a regular file,
/// is refused. The call can be interrupted (Ctrl-C), and with `timeout`
/// (seconds) it raises `TimeoutError` when the compiler is not done by then;
/// either way the compiler thread, which cannot be stopped, finishes in the
/// background. Memory is not bounded: for untrusted input ask
/// `fpp.isolated.diagnostics` first, which runs the call in a child process
/// with a memory and a time limit.
///
/// Raises `OSError` if a path cannot be read, `ValueError` if no input is given.
#[gen_stub_pyfunction]
#[pyfunction]
#[pyo3(signature = (paths = None, *, source = None, uri = "<string>", timeout = None))]
fn parse(
    py: Python<'_>,
    paths: Option<Paths>,
    source: Option<String>,
    uri: &str,
    timeout: Option<f64>,
) -> PyResult<Py<SyntaxTree>> {
    let sources = collect_sources(paths, source, uri, None)?;
    let (data, diags) = run_off_gil(py, sources, Depth::Syntax, timeout)?;
    SyntaxTree::build(py, data, diags)
}

/// Parse and semantically analyze FPP sources, returning a `Model`.
///
/// Takes the same inputs as `parse`, one translation unit per input, but analyzes
/// all units **together**, so a definition in one resolves uses in another.
///
/// `imports` names units that are present only to resolve references — the
/// counterpart of `fpp-to-cpp -i`. Their units answer `is_source == False`, as does
/// `AstNode.in_source` for the nodes inside them. So the units a caller asked
/// about are `[u for u in model.ast if u.is_source]`.
/// `imports` alone is not enough to compile: it raises `ValueError`.
///
/// `model.ast` is the *transformed* AST after running analysis transformations —
/// so each `SpecTemplateExpand` in it carries the expanded template body in its
/// `members`.
///
/// As for `parse`, a file or `source` larger than 16 MiB, or a path that is not a regular file,
/// is refused. The call can be interrupted (Ctrl-C), and with `timeout`
/// (seconds) it raises `TimeoutError` when the compiler is not done by then;
/// either way the compiler thread, which cannot be stopped, finishes in the
/// background. Memory is not bounded: for untrusted input ask
/// `fpp.isolated.diagnostics` first, which runs the call in a child process
/// with a memory and a time limit.
///
/// Raises `OSError` if a path cannot be read, `ValueError` if no source is given.
#[gen_stub_pyfunction]
#[pyfunction]
#[pyo3(signature = (paths = None, *, source = None, uri = "<string>", imports = None, timeout = None))]
fn analyze(
    py: Python<'_>,
    paths: Option<Paths>,
    source: Option<String>,
    uri: &str,
    imports: Option<Paths>,
    timeout: Option<f64>,
) -> PyResult<Py<Model>> {
    let sources = collect_sources(paths, source, uri, imports)?;
    let (data, diags) = run_off_gil(py, sources, Depth::Full, timeout)?;
    Py::new(py, Model::new(data, diags))
}

pub fn register(m: &Bound<'_, PyModule>) -> PyResult<()> {
    m.add_function(wrap_pyfunction!(parse, m)?)?;
    m.add_function(wrap_pyfunction!(analyze, m)?)?;
    Ok(())
}
