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
use pyo3::exceptions::{PyOSError, PyRuntimeError, PyTypeError, PyValueError};
use pyo3::prelude::*;
use pyo3::types::{PyBytes, PyDict, PyString};
use pyo3_stub_gen::derive::gen_stub_pyfunction;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::sync::{Arc, Condvar, Mutex};
use std::time::Duration;

/// One or more `.fpp` file paths: a `str` or an `os.PathLike` for a single file,
/// any iterable of them for several.
///
/// The hand-rolled `FromPyObject` + [`pyo3_stub_gen::PyStubType`] pair (like the
/// union `*Ref` newtypes in `crate::sem`, but for an *argument*) is what makes the
/// stub render the types instead of the `Any` a bare `Bound<PyAny>` gives.
pub struct Paths(Vec<String>);

impl<'py> FromPyObject<'_, 'py> for Paths {
    type Error = PyErr;

    fn extract(obj: Borrowed<'_, 'py, PyAny>) -> PyResult<Self> {
        // Before the iterable protocol: a `str` is itself iterable, over its chars.
        if let Some(path) = file_path(&obj)? {
            return Ok(Paths(vec![path]));
        }
        let mut paths = Vec::new();
        for item in obj.try_iter().map_err(|_| {
            PyValueError::new_err(
                "expected a file path (str or os.PathLike) or an iterable of file paths",
            )
        })? {
            let item = item?;
            paths.push(file_path(&item)?.ok_or_else(|| not_a_path(&item))?);
        }
        Ok(Paths(paths))
    }
}

/// `object` as a path, as `os.fspath` has it; `None` if it is not one.
fn file_path(object: &Bound<'_, PyAny>) -> PyResult<Option<String>> {
    let is_path = object.is_instance_of::<PyString>()
        || object.is_instance_of::<PyBytes>()
        || object.get_type().hasattr("__fspath__")?;
    if !is_path {
        return Ok(None);
    }
    let path = object
        .py()
        .import("os")?
        .call_method1("fspath", (object,))?;
    match path.cast::<PyString>() {
        Ok(text) => text.extract().map(Some),
        Err(_) => Err(not_a_path(&path)),
    }
}

fn not_a_path(object: &Bound<'_, PyAny>) -> PyErr {
    let kind = object.get_type().name();
    let kind = kind.map_or_else(|_| "another type".to_string(), |name| name.to_string());
    PyTypeError::new_err(format!(
        "a file path must be a str or an os.PathLike of a str, not {kind}"
    ))
}

impl pyo3_stub_gen::PyStubType for Paths {
    fn type_output() -> pyo3_stub_gen::TypeInfo {
        use pyo3_stub_gen::TypeInfo;
        let one = TypeInfo::builtin("str")
            | TypeInfo::with_module("os.PathLike[builtins.str]", "os".into());
        // Not `list`: a `list[pathlib.Path]` is no `list[str | os.PathLike[str]]`
        let mut many = TypeInfo::with_module(
            &format!("collections.abc.Iterable[{}]", one.name),
            "collections.abc".into(),
        );
        many.import.extend(one.import.iter().cloned());
        one | many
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
    paths: Option<Vec<String>>,
    source: Option<String>,
    uri: &str,
    imports: Option<Vec<String>>,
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
    if let Some(paths) = paths {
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
    if let Some(imports) = imports {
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
    let (units, analysis, tables, by_name) = fpp_core::run(&mut ctx, || {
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
        let by_name = lower_core::build_indexes(&analysis, &tables.ids);
        (units, analysis, tables, by_name)
    });
    let data = ModelData {
        units,
        analysis,
        ctx: std::sync::Arc::new(ctx),
        ids: tables.ids,
        node_ptrs: tables.node_ptrs,
        children: tables.children,
        by_name,
    };
    (data, emitter.take())
}

/// Stack sizes to try for the compiler thread, preferred first, as
/// `fpp_core::stack`: the parser and the analysis recurse over the model, and
/// a stack overflow kills the interpreter.
const STACK_BYTES: [usize; 3] = [1 << 30, 1 << 28, 1 << 26];

/// How often a waiting call looks for a signal (Ctrl-C)
const POLL: Duration = Duration::from_millis(50);

type Outcome = std::thread::Result<(ModelData, Vec<OwnedDiagnostic>)>;

/// What a call was given, kept to ask a child process the same
struct Asked<'a> {
    paths: Option<Vec<String>>,
    source: Option<String>,
    uri: &'a str,
    imports: Option<Vec<String>>,
    depth: Depth,
}

/// With a `timeout`, the compiler first runs on the same input in a child
/// process (`fpp.isolated.diagnostics`), which is killed when the time is up
/// or its memory limit is reached. A thread cannot be stopped, so this is
/// what makes a call that is given up leave nothing behind: the calling
/// process compiles only an input that a child process has compiled in time.
/// The input is compiled twice then; that is the price of the bound.
fn compiles_within(py: Python<'_>, asked: &Asked<'_>, timeout: Option<f64>) -> PyResult<()> {
    let Some(seconds) = timeout else {
        return Ok(());
    };
    if !(seconds.is_finite() && seconds >= 0.0) {
        return Err(PyValueError::new_err("timeout must be a number >= 0"));
    }
    let options = PyDict::new(py);
    options.set_item("source", &asked.source)?;
    options.set_item("uri", asked.uri)?;
    options.set_item("analyze", asked.depth == Depth::Full)?;
    options.set_item("timeout", seconds.min(1e9))?;
    if asked.depth == Depth::Full {
        options.set_item("imports", &asked.imports)?;
    }
    let isolated = py.import("fpp.isolated")?;
    isolated.call_method("diagnostics", (&asked.paths,), Some(&options))?;
    Ok(())
}

/// Runs the compiler on a thread of its own, for its stack, and waits for it
/// without the interpreter lock. The wait is what makes the call
/// interruptible: a signal handler that raises (`KeyboardInterrupt`) ends the
/// call, and the compiler thread then runs on to its end in the background.
/// For an input whose cost is not known, `timeout` bounds that:
/// see [`compiles_within`].
///
/// `catch_unwind` because a compiler panic is reported as `RuntimeError`.
fn run_off_gil(
    py: Python<'_>,
    inputs: Vec<UnitInput>,
    depth: Depth,
) -> PyResult<(ModelData, Vec<OwnedDiagnostic>)> {
    // Where the thread leaves its result. A mutex and a condition, not a
    // channel: on macOS a forked child was ended by a trap in its first
    // analysis after one of the parent. A channel parks the waiting thread
    // with a semaphore of the system made in the parent, which is the
    // suspected cause (the fork test of the bindings is the check)
    let slot = Arc::new((Mutex::new(None::<Outcome>), Condvar::new()));
    // `spawn` consumes its closure even when it fails, so the attempts share
    // the work and the thread that starts takes it
    let work = Arc::new(Mutex::new(Some((inputs, slot.clone()))));
    let started = STACK_BYTES.iter().find_map(|stack_bytes| {
        let work = work.clone();
        let run = move || {
            let taken = work.lock().ok().and_then(|mut work| work.take());
            if let Some((inputs, slot)) = taken {
                let outcome = catch_unwind(AssertUnwindSafe(|| run_pipeline(inputs, depth)));
                // The caller may have given up
                if let Ok(mut left) = slot.0.lock() {
                    *left = Some(outcome);
                }
                slot.1.notify_all();
            }
        };
        // The name tells the thread apart in a listing of the process
        let builder = std::thread::Builder::new()
            .name("fpp-compiler".to_string())
            .stack_size(*stack_bytes);
        builder.spawn(run).ok()
    });
    let Some(thread) = started else {
        return Err(PyRuntimeError::new_err("cannot start the compiler thread"));
    };
    let panic = || PyRuntimeError::new_err("internal FPP compiler panic");
    // Input that recurses deeper than the bound is refused, not a defect
    let failed = |payload: Box<dyn std::any::Any + Send>| match fpp_core::stack::too_deep(&*payload)
    {
        Some(refusal) => pyo3::exceptions::PyRecursionError::new_err(refusal.to_string()),
        None => panic(),
    };
    loop {
        let waiting = slot.clone();
        let received = py.detach(move || {
            let (left, arrives) = &*waiting;
            let left = left.lock().ok()?;
            let (mut left, _) = arrives
                .wait_timeout_while(left, POLL, |left| left.is_none())
                .ok()?;
            Some(left.take())
        });
        let result = match received {
            Some(Some(Ok(result))) => Ok(result),
            Some(Some(Err(payload))) => Err(failed(payload)),
            None => Err(panic()),
            // A thread that has ended has left its result
            Some(None) if thread.is_finished() => {
                match slot.0.lock().ok().and_then(|mut left| left.take()) {
                    Some(Ok(result)) => Ok(result),
                    Some(Err(payload)) => Err(failed(payload)),
                    None => Err(panic()),
                }
            }
            Some(None) => {
                py.check_signals()?;
                continue;
            }
        };
        // The thread has left its result and ends: the call leaves no
        // thread behind when it returns
        let _ = py.detach(move || thread.join());
        return result;
    }
}

/// The work of `parse` and `analyze`
fn compile(
    py: Python<'_>,
    asked: Asked<'_>,
    timeout: Option<f64>,
) -> PyResult<(ModelData, Vec<OwnedDiagnostic>)> {
    // Before the child process: what is wrong with the arguments is raised
    // here, and the files are read once
    let (paths, imports) = (asked.paths.clone(), asked.imports.clone());
    let sources = collect_sources(paths, asked.source.clone(), asked.uri, imports)?;
    compiles_within(py, &asked, timeout)?;
    run_off_gil(py, sources, asked.depth)
}

/// Parse FPP sources into a syntax tree, without semantic analysis.
///
/// `paths` is a single `.fpp` file path (`str` or `os.PathLike`) or an iterable of them; `source` is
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
/// (seconds) it is safe on input whose cost is not known: the compiler first
/// runs in a child process (`fpp.isolated.diagnostics`) with a memory limit,
/// which is killed when the time is up, and the call then raises
/// `TimeoutError` or `MemoryError` and leaves nothing running. Only an input
/// the child process has finished is compiled in this process, so a call with
/// `timeout` compiles twice and starts a Python process: it takes more than
/// twice the time of the call without (the model cannot be handed over from
/// the child process: it is not picklable). Without `timeout` neither time
/// nor memory is bounded, and
/// a compiler thread that is interrupted finishes in the background.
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
    let asked = Asked {
        paths: paths.map(|Paths(paths)| paths),
        source,
        uri,
        imports: None,
        depth: Depth::Syntax,
    };
    let (data, diags) = compile(py, asked, timeout)?;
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
/// (seconds) it is safe on input whose cost is not known: the compiler first
/// runs in a child process (`fpp.isolated.diagnostics`) with a memory limit,
/// which is killed when the time is up, and the call then raises
/// `TimeoutError` or `MemoryError` and leaves nothing running. Only an input
/// the child process has finished is compiled in this process, so a call with
/// `timeout` compiles twice and starts a Python process: it takes more than
/// twice the time of the call without (the model cannot be handed over from
/// the child process: it is not picklable). Without `timeout` neither time
/// nor memory is bounded, and
/// a compiler thread that is interrupted finishes in the background.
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
    let asked = Asked {
        paths: paths.map(|Paths(paths)| paths),
        source,
        uri,
        imports: imports.map(|Paths(paths)| paths),
        depth: Depth::Full,
    };
    let (data, diags) = compile(py, asked, timeout)?;
    Py::new(py, Model::new(data, diags))
}

pub fn register(m: &Bound<'_, PyModule>) -> PyResult<()> {
    m.add_function(wrap_pyfunction!(parse, m)?)?;
    m.add_function(wrap_pyfunction!(analyze, m)?)?;
    Ok(())
}
