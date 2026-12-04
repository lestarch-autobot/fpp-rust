//! The FPP command-line tools.
//!
//! Each tool of the reference implementation (`fpp-check`, `fpp-to-cpp`, ...)
//! is a module in [`tools`] and a binary of this crate; the `fpp` binary
//! dispatches to them by sub-command. The command lines, usage text and error
//! output match the reference tools byte for byte. See `ARCHITECTURE.md` at
//! the root of the repository.

pub mod output;
pub mod reference_emitter;
pub mod scopt;
pub mod tool;
pub mod tools;
pub mod version;

/// Stack sizes to try for the thread that runs a tool, preferred first. The
/// parser and the analysis recurse over the model, so deeply nested input
/// needs more than the default stack of a main thread. The pages are only
/// committed when they are used, but the address space must be available: a
/// process with a limit on it gets the largest stack that fits.
const TOOL_STACK_BYTES: [usize; 3] = [1 << 30, 1 << 28, 1 << 26];

/// The entry point of a tool binary: run the tool named `name` on the
/// arguments of the process and exit with its status.
pub fn main(name: &'static str) -> ! {
    std::panic::set_hook(Box::new(move |info| {
        let location = info.location().map(|l| (l.file(), l.line()));
        let message = internal_error_message(name, info.payload_as_str(), location);
        output::write_stderr(&message);
    }));
    let run_tool = move || run(name, &std::env::args().skip(1).collect::<Vec<_>>());
    let tool_thread = TOOL_STACK_BYTES.iter().find_map(|stack_bytes| {
        std::thread::Builder::new()
            .stack_size(*stack_bytes)
            .spawn(run_tool)
            .ok()
    });
    let status = match tool_thread {
        // A tool that panicked has reported it through the panic hook
        Some(thread) => thread.join().unwrap_or(1),
        // No thread can be created: the stack of the main thread has to do
        None => std::panic::catch_unwind(run_tool).unwrap_or(1),
    };
    std::process::exit(status)
}

/// What a tool writes to standard error when it panics: a broken invariant of
/// the implementation, never an error in the input. It has the shape of an
/// internal error of the reference tools (the tool name, then `internal
/// error: ...`), and the tool exits with status 1.
fn internal_error_message(
    name: &str,
    payload: Option<&str>,
    location: Option<(&str, u32)>,
) -> String {
    let payload = payload.unwrap_or("unknown cause");
    let location = location.map_or(String::new(), |(file, line)| format!(" ({file}:{line})"));
    format!(
        "{name}\ninternal error: {payload}{location}\n\
         This is a bug in fpp-rust. Please report it with the input that caused it.\n"
    )
}

/// Run the tool named `name` on `args` and return its exit status.
fn run(name: &str, args: &[String]) -> i32 {
    if name == tools::multi::NAME {
        return tools::multi::main(args);
    }
    match tools::find(name) {
        Some(tool) => tool.main(args),
        None => {
            output::write_stderr(&format!("{name}\nerror: no such tool\n"));
            1
        }
    }
}

#[cfg(test)]
mod tests {
    use super::internal_error_message;

    #[test]
    fn a_panic_is_reported_as_an_internal_error() {
        let message = internal_error_message("fpp-check", Some("no scope"), Some(("a.rs", 7)));
        assert_eq!(
            message,
            "fpp-check\ninternal error: no scope (a.rs:7)\n\
             This is a bug in fpp-rust. Please report it with the input that caused it.\n"
        );
    }

    #[test]
    fn a_panic_without_message_or_location_is_still_reported() {
        let message = internal_error_message("fpp", None, None);
        assert!(message.starts_with("fpp\ninternal error: unknown cause\n"));
    }
}
