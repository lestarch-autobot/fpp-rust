//! `fpp-diagram`: lower an FPP element into a diagram from the command line.
//!
//! Reads FPP source files (or stdin), runs semantic analysis, and lowers the
//! named element to a diagram, emitting either Mermaid `stateDiagram-v2` source
//! (state machines) or sprotty `SModel` JSON to stdout. The warnings of the
//! analysis and its first error (the one `fpp-check` reports) go to stderr.
//! With an error the exit code is 1 and no diagram is written.
//!
//! The input is analyzed together with every file a locs file locates, so it may
//! use definitions from the rest of its project. The locs file is the one given
//! with `--locs` or, for an input file inside an F´ project, the `locs.fpp` in the
//! build cache of the project's default toolchain (found through the nearest
//! `settings.ini`).

// The standard output is written by `fpp_core::output` alone

use std::cell::Cell;
use std::io::Read;
use std::path::{Path, PathBuf};
use std::process::exit;
use std::rc::Rc;

use clap::{Parser, ValueEnum};
use fpp_core::Spanned;
use fpp_core::output::{FAILED, USAGE, cannot_read, cannot_write, fail};
use fpp_diagram::{DiagramKind, SmodelOptions, TopologyView, TransitionActionMode};

const TOOL: &str = "fpp-diagram";

#[derive(Debug, Clone, Copy, PartialEq, Eq, ValueEnum)]
enum ModeArg {
    /// Edge labels show only each transition's own `do { }` actions; entry/exit
    /// actions are shown inside the state.
    Uml,
    /// Edge labels show the actions that run on the transition, in the order
    /// of the generated code: the exit actions of the states left, the `do`
    /// actions, the entry actions of the states entered, the target included.
    /// The initial transition of a target that has substates is an edge of
    /// its own.
    Flattened,
}

impl From<ModeArg> for TransitionActionMode {
    fn from(m: ModeArg) -> Self {
        match m {
            ModeArg::Uml => TransitionActionMode::Uml,
            ModeArg::Flattened => TransitionActionMode::Flattened,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, ValueEnum)]
enum ViewArg {
    /// Every component instance is a node, including those of imported
    /// topologies.
    Flattened,
    /// Directly imported topologies are single collapsed nodes exposing their
    /// declared ports; the topology's own declared ports are drawn on the
    /// boundary; connections reaching into an imported topology are drawn as
    /// implicit edges onto its boundary.
    Collapsed,
}

impl From<ViewArg> for TopologyView {
    fn from(v: ViewArg) -> Self {
        match v {
            ViewArg::Flattened => TopologyView::Flattened,
            ViewArg::Collapsed => TopologyView::Collapsed,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, ValueEnum)]
enum FormatArg {
    /// Mermaid `stateDiagram-v2` source text (state machines only).
    Mermaid,
    /// sprotty `SModel` JSON.
    Sprotty,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, ValueEnum)]
enum KindArg {
    Component,
    Topology,
    ConnectionGroup,
    StateMachine,
}

impl From<KindArg> for DiagramKind {
    fn from(k: KindArg) -> Self {
        match k {
            KindArg::Component => DiagramKind::Component,
            KindArg::Topology => DiagramKind::Topology,
            KindArg::ConnectionGroup => DiagramKind::ConnectionGroup,
            KindArg::StateMachine => DiagramKind::StateMachine,
        }
    }
}

/// Lower an FPP element into a diagram.
///
/// The input is checked as `fpp-check` checks it. If the model has an error,
/// anywhere and for every kind of diagram, the errors are written to standard
/// error, no diagram is written and the exit status is 1.
#[derive(Parser, Debug)]
#[command(name = "fpp-diagram", version, about, long_about)]
struct Args {
    /// The fully qualified name of the element to diagram. For a connection
    /// group this is `<topology>.<group>`.
    #[arg(long)]
    name: String,

    /// The kind of element to diagram.
    #[arg(long, value_enum, default_value_t = KindArg::StateMachine)]
    kind: KindArg,

    /// How state machine transition actions are presented (state machines only).
    /// `uml` unless given.
    #[arg(long, value_enum)]
    mode: Option<ModeArg>,

    /// Output format: Mermaid for a state machine and sprotty for the other
    /// kinds, unless given. Mermaid is valid for state machines only.
    #[arg(long, value_enum)]
    format: Option<FormatArg>,

    /// Prune ports not referenced by any connection (topology diagrams only).
    #[arg(long)]
    hide_unused_ports: bool,

    /// How imported topologies are drawn (topology and connection-group
    /// diagrams only).
    #[arg(long, value_enum, default_value_t = ViewArg::Flattened)]
    view: ViewArg,

    /// Bundle parallel wires between the same two elements into one bus edge
    /// carrying a wire count (topology and connection-group diagrams only).
    #[arg(long)]
    bundle_edges: bool,

    /// Draw each declared port once, labelled `name: [size] Type`, instead of
    /// once per array element (component diagrams only).
    #[arg(long)]
    compact_ports: bool,

    /// Leave out the framework special ports (command, event, telemetry,
    /// time, parameter, ...) (component diagrams only).
    #[arg(long)]
    hide_special_ports: bool,

    /// Leave out the connections generated by connection patterns (command,
    /// events, telemetry, text events, time, health, parameters).
    #[arg(long)]
    hide_pattern_connections: bool,

    /// A locs file locating the definitions the input uses. Every file it
    /// locates is analyzed with the input. Defaults to the `locs.fpp` of the F´
    /// project containing the input file.
    #[arg(long, conflicts_with = "no_locs")]
    locs: Option<PathBuf>,

    /// Analyze the input alone, without the locs file of its F´ project.
    #[arg(long)]
    no_locs: bool,

    /// The FPP source files to read, analyzed together as `fpp-check` analyzes
    /// its arguments (an `include` is read relative to the file that has it).
    /// Reads from stdin when omitted.
    file: Vec<String>,
}

/// The arguments; the help and the version go through the one writer of
/// the developer tools, and a usage error is left to `clap`
fn arguments() -> Args {
    use clap::Parser;
    Args::try_parse().unwrap_or_else(|error| {
        if error.use_stderr() {
            error.exit()
        }
        let text = error.render();
        fpp_core::output::help_and_exit("fpp-diagram", &text.to_string(), &text.ansi().to_string())
    })
}

/// The tool recurses over its input, so it runs on a large stack.
fn main() {
    fpp_core::stack::exit_when_out_of_memory();
    let bounded = || fpp_core::stack::with_depth_bound(run);
    match fpp_core::stack::with_large_stack(bounded) {
        Ok(Ok(())) => (),
        // Refused before the recursion that would be too deep
        Ok(Err(too_deep)) => {
            fpp_core::error_line!("fpp-diagram: {too_deep}");
            std::process::exit(1);
        }
        Err(panic) => std::panic::resume_unwind(panic),
    }
}

fn run() {
    let args = arguments();
    let kind: DiagramKind = args.kind.into();
    if args.format == Some(FormatArg::Mermaid) && kind != DiagramKind::StateMachine {
        fail(TOOL, USAGE, "the format mermaid is for state machines only");
    }
    if args.mode.is_some() && kind != DiagramKind::StateMachine {
        fail(TOOL, USAGE, "--mode is for state machines only");
    }
    if args.hide_unused_ports && kind != DiagramKind::Topology {
        fail(TOOL, USAGE, "--hide-unused-ports is for topologies only");
    }

    let mut sources: Vec<(String, String)> = Vec::new();
    for path in &args.file {
        match fpp_fs::read_text(std::path::Path::new(path)) {
            Ok(s) => sources.push((path.clone(), s)),
            Err(e) => fail(TOOL, FAILED, cannot_read(path, &e)),
        }
    }
    if sources.is_empty() {
        let mut s = String::new();
        if let Err(e) = std::io::stdin().read_to_string(&mut s) {
            fail(TOOL, FAILED, cannot_read("the standard input", &e));
        }
        sources.push(("<stdin>".to_string(), s));
    }

    let locs = locs_file(&args).map(|path| match fpp_fs::read_text(&path) {
        Ok(content) => (path, content),
        Err(e) => fail(TOOL, FAILED, cannot_read(path.display(), &e)),
    });

    let has_errors = Rc::new(Cell::new(false));
    let mut ctx = fpp_core::CompilerContext::new(StderrEmitter {
        write: fpp_errors::WriteEmitter::new(std::io::stderr()),
        has_errors: has_errors.clone(),
        errors: fpp_core::ReportedErrors::default(),
    });

    let output = fpp_core::run(&mut ctx, || {
        let mut tul: Vec<fpp_ast::TransUnit> = sources
            .into_iter()
            .map(|(name, text)| {
                let src = fpp_core::SourceFile::new(&name, text);
                fpp_parser::parse(src, |p| p.trans_unit(), None)
            })
            .collect();
        if let Some((path, content)) = locs {
            let inputs: Vec<&Path> = args.file.iter().map(Path::new).collect();
            tul.extend(located_units(&path, content, &inputs));
        }

        let mut a = fpp_analysis::Analysis::new();
        let _ = fpp_analysis::CheckSemantics::tu_list(&mut a, fpp_fs::BoundedReader {}, &mut tul);

        lower(&a, &args)
    });

    match output {
        // One rule for every kind: a model with an error has no diagram
        _ if has_errors.get() => {
            fpp_core::error_line!("fpp-diagram: the model has errors: no diagram is written");
            exit(1);
        }
        Ok(text) => {
            if let Err(error) = fpp_core::output::text_to_stdout(&format!("{text}\n")) {
                fail(TOOL, FAILED, cannot_write("the standard output", &error));
            }
        }
        Err(e) => {
            fpp_core::error_line!("fpp-diagram: {e}");
            exit(1);
        }
    }
}

/// Writes the warnings and the errors that `fpp-check` reports to stderr and
/// records whether there is an error.
struct StderrEmitter {
    write: fpp_errors::WriteEmitter<std::io::Stderr>,
    has_errors: Rc<Cell<bool>>,
    errors: fpp_core::ReportedErrors,
}

impl fpp_core::DiagnosticEmitter for StderrEmitter {
    fn emit(&mut self, diagnostic: fpp_core::DiagnosticData) {
        if diagnostic.level == fpp_core::Level::Error {
            self.has_errors.set(true);
        }
        // Of the errors those are written that `fpp-check` reports and
        // ends at: a later one may follow from them
        if !self.errors.writes(&diagnostic) {
            return;
        }
        self.write.emit(diagnostic);
    }
}

/// The locs file to analyze the input with, if any.
fn locs_file(args: &Args) -> Option<PathBuf> {
    if let Some(locs) = &args.locs {
        return Some(locs.clone());
    }
    if args.no_locs {
        return None;
    }
    // Stdin has no location to find a project from.
    let file = std::fs::canonicalize(args.file.first()?).ok()?;
    let settings = fpp_fs::fprime::Settings::find(&file)?;
    let locs = settings.locs_file();
    if locs.is_file() {
        Some(locs)
    } else {
        fpp_core::error_line!(
            "warning: no locs file at {}; analyzing {} alone (run `fprime-util generate` to create it)",
            locs.display(),
            file.display(),
        );
        None
    }
}

/// Parse every file the locs file at `path` locates, except `inputs`, which are
/// already part of the model. A file that locates several definitions is parsed
/// once.
///
/// Must be called inside a `fpp_core::run` scope. A located file that cannot be
/// read is reported at its location specifier.
fn located_units(path: &Path, content: String, inputs: &[&Path]) -> Vec<fpp_ast::TransUnit> {
    let locs = fpp_core::SourceFile::new(&path.to_string_lossy(), content);
    let fpp_ast::TransUnit(members) = fpp_parser::parse(locs, |p| p.trans_unit(), None);

    let base = path.parent().unwrap_or(Path::new(""));
    let canonical = |p: &Path| std::fs::canonicalize(p).unwrap_or_else(|_| p.to_path_buf());
    let mut seen: rustc_hash::FxHashSet<PathBuf> = inputs.iter().map(|p| canonical(p)).collect();

    let mut units = Vec::new();
    for member in members {
        let fpp_ast::ModuleMember::SpecLoc(loc) = member else {
            continue;
        };
        let file = canonical(&base.join(&loc.file.data));
        if !seen.insert(file.clone()) {
            continue;
        }
        match fpp_fs::read_text(&file) {
            Ok(text) => {
                let src = fpp_core::SourceFile::new(&file.to_string_lossy(), text);
                units.push(fpp_parser::parse(src, |p| p.trans_unit(), None));
            }
            Err(e) => fpp_core::Diagnostic::new(
                loc.file.span(),
                fpp_core::Level::Error,
                "cannot read located file",
            )
            .annotation(format!("{}: {e}", file.display()))
            .emit(),
        }
    }
    units
}

/// Lower the requested element to its output string.
fn lower(a: &fpp_analysis::Analysis, args: &Args) -> Result<String, fpp_diagram::LowerError> {
    let kind: DiagramKind = args.kind.into();
    let options = SmodelOptions {
        hide_unused_ports: args.hide_unused_ports,
        transition_action_mode: args.mode.unwrap_or(ModeArg::Uml).into(),
        topology_view: args.view.into(),
        bundle_edges: args.bundle_edges,
        compact_ports: args.compact_ports,
        hide_special_ports: args.hide_special_ports,
        hide_pattern_connections: args.hide_pattern_connections,
    };

    let format = args.format.unwrap_or(match kind {
        DiagramKind::StateMachine => FormatArg::Mermaid,
        _ => FormatArg::Sprotty,
    });
    match format {
        FormatArg::Mermaid => fpp_diagram::lower_state_machine_to_mermaid(
            a,
            &args.name,
            options.transition_action_mode,
        ),
        FormatArg::Sprotty => {
            let json = fpp_diagram::lower_to_smodel_with(a, kind, &args.name, options)?;
            Ok(json.to_string())
        }
    }
}
