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

thread_local! {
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
    if std::env::var_os(BACKTRACE).is_some()
        && let Ok(program) = std::env::current_exe()
    {
        use std::os::unix::process::CommandExt;
        let mut arguments = std::env::args_os();
        let mut command = std::process::Command::new(program);
        if let Some(name) = arguments.next() {
            command.arg0(name);
        }
        command.args(arguments).env_remove(BACKTRACE);
        prepare(&mut command);
        // `exec` returns only when it failed
        let _ = command.exec();
    }
    #[cfg(not(unix))]
    let _ = prepare;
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
