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

/// Stack of the thread that runs a tool. The parser and the analysis recurse
/// over the model, so deeply nested input needs more than the default stack
/// of a main thread; the pages are only committed when they are used.
const TOOL_STACK_BYTES: usize = 1 << 30;

/// The entry point of a tool binary: run the tool named `name` on the
/// arguments of the process and exit with its status.
pub fn main(name: &'static str) -> ! {
    let tool_thread = std::thread::Builder::new()
        .stack_size(TOOL_STACK_BYTES)
        .spawn(move || run(name, &std::env::args().skip(1).collect::<Vec<_>>()));
    let status = match tool_thread.map(std::thread::JoinHandle::join) {
        Ok(Ok(status)) => status,
        // The tool panicked (the panic hook has reported it) or could not start.
        Ok(Err(_)) | Err(_) => 1,
    };
    std::process::exit(status)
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
