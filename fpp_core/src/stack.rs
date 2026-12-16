//! A large stack for the code that recurses over the model.
//!
//! The parser, the analysis and the tree walks of the tools recurse over the
//! input, and a long expression (`1 + 1 + ... + 1`) is a deep tree. The
//! command-line tools, the language server and the Python bindings all run
//! that code through [`with_large_stack`], so that they accept the same input.

use std::sync::Mutex;

/// The stack of the thread that [`with_large_stack`] starts, where address
/// space is not limited. The pages are only committed when they are used, so
/// the size costs address space and no memory. The recursions over nested
/// input take more with [`grow`]; this much is for the code that does not,
/// such as dropping a deep tree or walking a long chain of operators.
const STACK_BYTES: usize = 1 << 30;

/// The smallest stack of that thread
const MIN_STACK_BYTES: usize = 1 << 21;

/// The part of a limited address space that the stack of that thread takes:
/// the rest is for the heap and for the stack that [`grow`] adds
const STACK_PART_OF_ADDRESS_SPACE: usize = 16;

/// The stack sizes to try, preferred first
fn stack_sizes() -> Vec<usize> {
    let preferred = match address_space_limit() {
        Some(limit) => (limit / STACK_PART_OF_ADDRESS_SPACE).clamp(MIN_STACK_BYTES, STACK_BYTES),
        None => STACK_BYTES,
    };
    let mut sizes = vec![preferred];
    while let Some(&last) = sizes.last()
        && last > MIN_STACK_BYTES
    {
        sizes.push((last / 4).max(MIN_STACK_BYTES));
    }
    sizes
}

/// The limit on the address space of this process in bytes (`ulimit -v`), if
/// there is one and the system tells (Linux does, in `/proc/self/limits`)
fn address_space_limit() -> Option<usize> {
    let limits = std::fs::read_to_string("/proc/self/limits").ok()?;
    let line = limits
        .lines()
        .find(|line| line.starts_with("Max address space"))?;
    line.split_whitespace().nth(3)?.parse().ok()
}

/// The stack that must be free before a production or a visit that contains
/// itself goes one level deeper
const RED_ZONE_BYTES: usize = 1 << 20;

/// The stack added when less than [`RED_ZONE_BYTES`] is free
const SEGMENT_BYTES: usize = 16 << 20;

/// Run `work`, which is one level of a recursion over the input, on more
/// stack if little is left. The code that recurses over nested input (the
/// productions of the parser, the walks over the syntax tree) calls this once
/// per level, so that the depth it accepts is limited by memory, as the depth
/// that the reference accepts is limited by the stack of its JVM.
///
/// Where there is no memory for more stack, this is a failed allocation like
/// any other ([`std::alloc::handle_alloc_error`]): see
/// [`exit_when_out_of_memory`].
pub fn grow<T>(work: impl FnOnce() -> T) -> T {
    let _level = Level::enter();
    more_stack(work)
}

/// [`grow`] without the count against the depth bound: for a walk over a
/// tree that a counted recursion has built, whose depth is bounded by that
/// one or by the size of the input (a chain of operators, which the parser
/// reads in a loop)
pub fn more_stack<T>(work: impl FnOnce() -> T) -> T {
    if stacker::remaining_stack().is_some_and(|free| free >= RED_ZONE_BYTES) {
        return work();
    }
    // `stacker` panics where the system has no memory for the segment. That
    // panic is told from one of `work` by where it happens: before `work`
    // starts. The hook of `exit_when_out_of_memory` keeps it quiet.
    MAPPING_A_SEGMENT.set(true);
    let mut work = Some(work);
    let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
        stacker::grow(SEGMENT_BYTES, || {
            MAPPING_A_SEGMENT.set(false);
            work.take().map(|work| work())
        })
    }));
    match result {
        Ok(Some(value)) => value,
        Ok(None) => unreachable!("the work runs once"),
        Err(_) if MAPPING_A_SEGMENT.replace(false) => {
            std::alloc::handle_alloc_error(std::alloc::Layout::new::<[u8; SEGMENT_BYTES]>())
        }
        Err(panic) => std::panic::resume_unwind(panic),
    }
}

/// The greatest number of levels of [`grow`] within each other that
/// [`with_depth_bound`] lets through: the depth of recursion that the
/// developer tools accept. `docs/depth-bound.md` has the measurements that
/// the number comes from.
pub const DEPTH_BOUND: usize = 100_000;

/// The greatest length of a chain of topology imports (`topology A { import
/// B }`, `topology B { import C }`, ...: two links) that the developer tools
/// accept. The analysis of the reference keeps for each topology the set of
/// all topologies that it imports through others, so the work and the memory
/// grow with the square of the length of such a chain, here as there.
/// `docs/depth-bound.md` has the measurements that the number comes from.
pub const IMPORT_CHAIN_BOUND: usize = 6_000;

/// The greatest number of diagnostics that the developer tools show: the
/// language server for one document, `fpp-query` for one run. One more says
/// that the others are left out. An input can have a diagnostic for every
/// few bytes (16 MiB of stray characters: 3 million of them, 1.5 GiB of text
/// printed, over 4 GiB held by the server). The count is of diagnostics in
/// the order in which they are reported, so what is shown is a function of
/// the input. The compiler tools show every diagnostic, as the reference
/// does.
pub const DIAGNOSTICS_LIMIT: usize = 10_000;

/// The answer of [`with_depth_bound`] for input that the developer tools
/// refuse
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TooDeep {
    /// The input recurses deeper than [`DEPTH_BOUND`]
    Nesting,
    /// A chain of topology imports is longer than [`IMPORT_CHAIN_BOUND`]
    ImportChain,
}

impl std::fmt::Display for TooDeep {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            TooDeep::Nesting => write!(
                f,
                "the input is nested or chained deeper than {DEPTH_BOUND} levels of recursion: not processed"
            ),
            TooDeep::ImportChain => write!(
                f,
                "the input has a chain of topology imports longer than {IMPORT_CHAIN_BOUND} links: not processed"
            ),
        }
    }
}

impl std::error::Error for TooDeep {}

/// Run `work` and refuse recursion over the input that goes deeper than
/// [`DEPTH_BOUND`] levels of [`grow`]: the level that would be one too deep
/// is not entered, the levels above it are left as by a panic (without the
/// panic hook, so nothing is printed), and the result is [`TooDeep`].
/// `work` must leave nothing behind that such an exit breaks.
///
/// The tools that are not compiler tools (the language server, the Python
/// bindings, `fpp-format`, `fpp-diagram`, `fpp-query`) run the parser and
/// the analysis through this. The compiler tools do not: they accept what
/// memory allows, as the reference accepts what its stack allows.
pub fn with_depth_bound<T>(work: impl FnOnce() -> T) -> Result<T, TooDeep> {
    let outer = (LIMIT.replace(Some(DEPTH_BOUND)), DEPTH.replace(0));
    let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(work));
    LIMIT.set(outer.0);
    DEPTH.set(outer.1);
    match result {
        Ok(value) => Ok(value),
        Err(panic) => match too_deep(&*panic) {
            Some(refusal) => Err(refusal),
            None => std::panic::resume_unwind(panic),
        },
    }
}

/// Make every thread of this process refuse recursion deeper than
/// [`DEPTH_BOUND`], from now on: the level that would be one too deep is
/// left by a panic whose payload is [`TooDeep`] and which the panic hook
/// does not see. A process that calls this catches that where it catches
/// panics, and [`too_deep`] tells it apart.
///
/// For the processes whose recursion is on threads that they do not start
/// one by one (the language server, the Python bindings).
pub fn bound_the_depth_of_this_process() {
    PROCESS_IS_BOUNDED.store(true, std::sync::atomic::Ordering::Relaxed);
}

/// The refusal that `panic` is, if it is one: of input that recurses too
/// deep or that has too long a chain of topology imports
pub fn too_deep(panic: &(dyn std::any::Any + Send)) -> Option<TooDeep> {
    panic.downcast_ref::<TooDeep>().copied()
}

/// Whether this thread refuses what the developer tools refuse
pub fn bounded() -> bool {
    PROCESS_IS_BOUNDED.load(std::sync::atomic::Ordering::Relaxed) || LIMIT.get().is_some()
}

/// Refuse a topology at the end of a chain of `links` imports where the
/// developer tools run and the chain is longer than [`IMPORT_CHAIN_BOUND`];
/// the compiler tools accept every length. The exit is the one of
/// [`with_depth_bound`], with [`TooDeep::ImportChain`].
pub fn import_chain(links: usize) {
    if links > IMPORT_CHAIN_BOUND && bounded() {
        std::panic::resume_unwind(Box::new(TooDeep::ImportChain));
    }
}

/// Whether [`bound_the_depth_of_this_process`] was called
static PROCESS_IS_BOUNDED: std::sync::atomic::AtomicBool =
    std::sync::atomic::AtomicBool::new(false);

/// The greatest depth of [`grow`] that this thread has reached since the
/// last call of this, for measuring what a model needs
pub fn deepest_since_last_asked() -> usize {
    DEEPEST.replace(0)
}

/// Count a chain of `links` operators against the depth bound, at the level
/// of [`grow`] that the caller is in. The parser reads `a.b.c` and `1 + 1 +
/// 1` in a loop, and the tree it builds is as deep as the chain is long:
/// where the depth is bounded, no tree is built that the walks over it
/// would refuse.
pub fn chain(links: usize) {
    let limit = match PROCESS_IS_BOUNDED.load(std::sync::atomic::Ordering::Relaxed) {
        true => Some(DEPTH_BOUND),
        false => LIMIT.get(),
    };
    let depth = DEPTH.get().saturating_add(links);
    if limit.is_some_and(|limit| depth > limit) {
        std::panic::resume_unwind(Box::new(TooDeep::Nesting));
    }
    if depth > DEEPEST.get() {
        DEEPEST.set(depth);
    }
}

/// One level of [`grow`], counted while it lasts
struct Level;

impl Level {
    fn enter() -> Level {
        let depth = DEPTH.get() + 1;
        let limit = match PROCESS_IS_BOUNDED.load(std::sync::atomic::Ordering::Relaxed) {
            true => Some(DEPTH_BOUND),
            false => LIMIT.get(),
        };
        if limit.is_some_and(|limit| depth > limit) {
            std::panic::resume_unwind(Box::new(TooDeep::Nesting));
        }
        DEPTH.set(depth);
        if depth > DEEPEST.get() {
            DEEPEST.set(depth);
        }
        Level
    }
}

impl Drop for Level {
    fn drop(&mut self) {
        DEPTH.set(DEPTH.get().saturating_sub(1));
    }
}

thread_local! {
    /// The levels of [`grow`] that this thread is in
    static DEPTH: std::cell::Cell<usize> = const { std::cell::Cell::new(0) };
    /// The greatest value of `DEPTH` since [`deepest_since_last_asked`]
    static DEEPEST: std::cell::Cell<usize> = const { std::cell::Cell::new(0) };
    /// The depth that [`with_depth_bound`] refuses to exceed, if it runs
    static LIMIT: std::cell::Cell<Option<usize>> = const { std::cell::Cell::new(None) };
    /// Whether this thread is in [`grow`], asking the system for a segment
    static MAPPING_A_SEGMENT: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Make the process end with one message and status 1 where it is out of
/// memory, whether for the heap or for the stack.
///
/// An allocation that fails ends the process: the runtime writes
/// `memory allocation of N bytes failed` to standard error and aborts, which
/// a shell reports as a crash (status 134 and a core file). A command-line
/// tool calls this once it has installed its panic hook, if it has one, so
/// that the message of the runtime is the only output and the status is
/// that of any other error.
pub fn exit_when_out_of_memory() {
    restart_without_backtrace(|_| ());
    let report = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |info| {
        if !MAPPING_A_SEGMENT.get() {
            report(info);
        }
    }));
    let always = std::sync::Arc::new(std::sync::atomic::AtomicBool::new(true));
    // Without the handler the process aborts as before, so a failure to
    // install it is not reported
    let _ =
        signal_hook::flag::register_conditional_shutdown(signal_hook::consts::SIGABRT, 1, always);
}

/// The variable that makes the Rust runtime print a stack trace
const BACKTRACE: &str = "RUST_BACKTRACE";

/// Replace this process by the same program without `RUST_BACKTRACE`, if it
/// is set; `prepare` may add to the environment of the new process.
///
/// With that variable the runtime follows `memory allocation of N bytes
/// failed` by a stack trace, for which it maps the debug information of the
/// program: lines and memory that a process out of memory should not need.
/// Safe code can neither remove the variable from this process nor tell the
/// runtime to ignore it, so the process starts again without it. The tools
/// report their own panics without a trace, so nothing else is lost. Where
/// the program cannot be started again, it goes on as it is.
pub fn restart_without_backtrace(prepare: impl FnOnce(&mut std::process::Command)) {
    #[cfg(unix)]
    if let Some(mut command) = restart_command(
        std::env::var_os(BACKTRACE).is_some(),
        std::env::current_exe(),
        std::env::args_os(),
    ) {
        prepare(&mut command);
        replace_process(command);
    }
    #[cfg(not(unix))]
    let _ = prepare;
}

/// The command that starts `program` again with the same name and
/// `arguments` (the first of which is the name), in the same environment
/// but for `RUST_BACKTRACE`; none where the variable is not set or the
/// program is not known. Standard input, output and error, the working
/// directory, the limits and the handling of signals are those of this
/// process: the new program takes its place.
#[cfg(unix)]
fn restart_command(
    backtrace_is_set: bool,
    program: std::io::Result<std::path::PathBuf>,
    mut arguments: impl Iterator<Item = std::ffi::OsString>,
) -> Option<std::process::Command> {
    use std::os::unix::process::CommandExt;
    if !backtrace_is_set {
        return None;
    }
    let mut command = std::process::Command::new(program.ok()?);
    if let Some(name) = arguments.next() {
        command.arg0(name);
    }
    command.args(arguments).env_remove(BACKTRACE);
    Some(command)
}

/// Run `command` in place of this process. This returns only where the
/// program could not be started, and the process then goes on as it is.
#[cfg(unix)]
fn replace_process(mut command: std::process::Command) {
    use std::os::unix::process::CommandExt;
    let _ = command.exec();
}

/// Run `work` on a thread with a large stack and return its result, or the
/// payload of its panic. Where no such thread can be created, `work` runs on
/// the stack of the caller.
pub fn with_large_stack<T: Send>(work: impl FnOnce() -> T + Send) -> std::thread::Result<T> {
    // `spawn_scoped` consumes its closure even when it fails, so the threads
    // share the work and the one that starts takes it
    let work = Mutex::new(Some(work));
    let take = || work.lock().ok().and_then(|mut work| work.take());
    std::thread::scope(|scope| {
        for stack_bytes in stack_sizes() {
            let spawned = std::thread::Builder::new()
                .stack_size(stack_bytes)
                .spawn_scoped(scope, || take().map(|work| work()));
            if let Ok(thread) = spawned {
                return thread
                    .join()
                    .map(|result| result.expect("the work runs once"));
            }
        }
        let work = take().expect("the work runs once");
        std::panic::catch_unwind(std::panic::AssertUnwindSafe(work))
    })
}

#[cfg(test)]
mod tests {
    use super::{grow, with_large_stack};

    #[test]
    fn an_import_chain_is_refused_one_link_beyond_its_bound_where_bounded() {
        use super::{IMPORT_CHAIN_BOUND, TooDeep, import_chain, with_depth_bound};
        // Without the bound (the compiler tools) every length is accepted
        import_chain(IMPORT_CHAIN_BOUND + 1);
        assert_eq!(
            with_depth_bound(|| import_chain(IMPORT_CHAIN_BOUND - 1)),
            Ok(())
        );
        assert_eq!(
            with_depth_bound(|| import_chain(IMPORT_CHAIN_BOUND)),
            Ok(())
        );
        let refused = with_depth_bound(|| import_chain(IMPORT_CHAIN_BOUND + 1));
        assert_eq!(refused, Err(TooDeep::ImportChain));
        let text = TooDeep::ImportChain.to_string();
        assert!(
            text.contains("imports longer than 6000 links: not processed"),
            "{text}"
        );
    }

    #[cfg(unix)]
    mod restart {
        use super::super::{BACKTRACE, replace_process, restart_command};
        use std::ffi::{OsStr, OsString};

        fn arguments(list: &[&str]) -> impl Iterator<Item = OsString> {
            list.iter()
                .map(OsString::from)
                .collect::<Vec<_>>()
                .into_iter()
        }

        #[test]
        fn nothing_is_restarted_where_the_variable_is_not_set() {
            let command = restart_command(false, Ok("/bin/tool".into()), arguments(&["tool"]));
            assert!(command.is_none());
        }

        #[test]
        fn nothing_is_restarted_where_the_program_is_not_known() {
            let unknown = Err(std::io::Error::other("no path"));
            assert!(restart_command(true, unknown, arguments(&["tool"])).is_none());
        }

        #[test]
        fn the_program_is_started_with_its_arguments_and_without_the_variable() {
            let command = restart_command(
                true,
                Ok("/bin/tool".into()),
                arguments(&["name", "-a", "b c", ""]),
            )
            .expect("there is a command");
            assert_eq!(command.get_program(), "/bin/tool");
            let passed: Vec<_> = command.get_args().collect();
            assert_eq!(passed, ["-a", "b c", ""]);
            // The only change to the environment, which is otherwise inherited
            let changes: Vec<_> = command.get_envs().collect();
            assert_eq!(changes, [(OsStr::new(BACKTRACE), None)]);
        }

        #[test]
        fn the_process_goes_on_where_the_program_cannot_be_started() {
            let missing = std::process::Command::new("/nonexistent/fpp-restart-test");
            replace_process(missing);
            // Reached: the process was not replaced and did not end
        }
    }

    fn depth(n: u64) -> u64 {
        // The buffer keeps the frame from being optimized away
        let frame = std::hint::black_box([n; 64]);
        if n == 0 {
            0
        } else {
            1 + grow(|| depth(frame[0] - 1))
        }
    }

    /// A recursion that grows the stack takes more than the thread has
    #[test]
    fn deep_recursion_fits() {
        assert_eq!(with_large_stack(|| depth(400_000)).unwrap(), 400_000);
        assert_eq!(depth(400_000), 400_000);
    }

    #[test]
    fn stack_sizes_decrease_to_the_smallest() {
        let sizes = super::stack_sizes();
        assert!(sizes.windows(2).all(|pair| pair[0] > pair[1]), "{sizes:?}");
        assert_eq!(sizes.last(), Some(&super::MIN_STACK_BYTES));
    }

    #[test]
    fn borrows_and_panics() {
        let text = String::from("borrowed");
        assert_eq!(with_large_stack(|| text.len()).unwrap(), 8);
        assert!(with_large_stack(|| panic!("reported")).is_err());
    }
}
