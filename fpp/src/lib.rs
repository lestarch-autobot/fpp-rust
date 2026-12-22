//! The FPP command-line tools.
//!
//! Each tool of the reference implementation (`fpp-check`, `fpp-to-cpp`, ...)
//! is a module in [`tools`] and a binary of this crate; the `fpp` binary
//! dispatches to them by sub-command. The command lines, usage text and error
//! output match the reference tools byte for byte. See `ARCHITECTURE.md` at
//! the root of the repository.

#![forbid(unsafe_code)]

pub mod implementation;
pub mod locale;
#[cfg(all(feature = "multicall", unix))]
mod multicall;
pub mod native_encoding;
pub mod output;
pub mod reference_emitter;
pub mod runtime_options;
pub mod scopt;
pub mod tool;
pub mod tools;
pub mod version;

/// The arguments of the process without the run-time options of the native
/// image, decoded as the Java runtime decodes them; or the status with which
/// such an option ends the process.
fn arguments() -> Result<Vec<String>, i32> {
    match runtime_options::take(std::env::args_os().skip(1)) {
        runtime_options::Arguments::Exit(status) => Err(status),
        runtime_options::Arguments::Tool(arguments) => Ok(arguments
            .iter()
            .map(|argument| native_encoding::decode_argument(argument))
            .collect()),
    }
}

/// The entry point of the binary of the tool `name` (`fpp-check`, ...): run
/// the tool on the arguments of the process and exit with its status. With
/// the feature `multicall` (on Unix; elsewhere it has no effect) the binary
/// holds no tool: it runs the `fpp` executable next to it under its own name.
pub fn tool_main(name: &'static str) -> ! {
    #[cfg(all(feature = "multicall", unix))]
    multicall::run_fpp_as(name);
    #[cfg(not(all(feature = "multicall", unix)))]
    main(name)
}

/// The entry point of the `fpp` binary. With the feature `multicall`, `fpp`
/// started under the name of a tool (by a launcher, or through a link named
/// `fpp-check`) is that tool.
pub fn fpp_main() -> ! {
    #[cfg(all(feature = "multicall", unix))]
    if let Some(tool) = multicall::tool_of_this_process() {
        main(tool)
    }
    main(tools::multi::NAME)
}

/// Run the tool named `name` on the arguments of the process and exit with
/// its status.
fn main(name: &'static str) -> ! {
    std::process::exit(status_of(name, move || {
        native_encoding::install();
        // The new process cannot see that standard input was closed: the
        // runtime of this one has opened the null device in its place
        fpp_core::stack::restart_without_backtrace(|command| {
            tool::name_closed_stdin(command, tool::stdin_was_closed())
        });
        // after the panic hook of `status_of`, which it wraps
        fpp_core::stack::exit_when_out_of_memory();
        match arguments() {
            Ok(arguments) => run(name, &arguments),
            Err(status) => status,
        }
    }))
}

/// The exit status of the tool `name` whose work is `run_tool`: the status
/// that the work returns, or [`INTERNAL_ERROR_STATUS`] when it panics.
///
/// This is where every broken invariant of the implementation ends, in any
/// crate: an `expect`, an `unwrap`, a `panic!` or an index out of range in
/// the analysis or in a generator unwinds to here, and the panic hook has
/// written [`internal_error_message`] by then.
fn status_of(name: &'static str, run_tool: impl FnOnce() -> i32 + Send) -> i32 {
    std::panic::set_hook(Box::new(move |info| {
        // the reference ends here with an exception that nothing catches
        if let Some(exception) = info.payload().downcast_ref::<fpp_core::UncaughtException>() {
            let line = format!("Exception in thread \"main\" {}\n", exception.0);
            return output::write_stderr(&line);
        }
        if let Some(crash) = info.payload().downcast_ref::<fpp_core::ReferenceCrash>() {
            let message = format!("Exception in thread \"main\" {}\n", crash.0);
            return output::write_stderr(&message);
        }
        let location = info.location().map(|l| (l.file(), l.line()));
        let message = internal_error_message(name, info.payload_as_str(), location);
        output::write_stderr(&message);
    }));
    fpp_core::stack::with_large_stack(run_tool).unwrap_or(INTERNAL_ERROR_STATUS)
}

/// The exit status of a tool that panicked: that of an internal error of the
/// reference tools.
const INTERNAL_ERROR_STATUS: i32 = 1;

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
    use super::{INTERNAL_ERROR_STATUS, internal_error_message, status_of};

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
    fn a_name_that_is_no_tool_fails() {
        assert_eq!(super::run("fpp-no-such-tool", &[]), 1);
    }

    #[test]
    fn a_panic_without_message_or_location_is_still_reported() {
        let message = internal_error_message("fpp", None, None);
        assert!(message.starts_with("fpp\ninternal error: unknown cause\n"));
    }

    /// A failed `expect` in the work of a tool ends in the one place that
    /// reports internal errors, with the status of an internal error
    #[test]
    fn a_broken_invariant_gives_the_status_of_an_internal_error() {
        let uses: Vec<i32> = Vec::new();
        let broken = move || {
            *uses
                .first()
                .expect("the use was resolved to its definition")
        };
        assert_eq!(status_of("fpp-check", broken), INTERNAL_ERROR_STATUS);
        assert_eq!(status_of("fpp-check", || 0), 0);
        let _ = std::panic::take_hook();
    }

    /// With `tests/locale_provider.rs`: every tool has the locale of the
    /// process, for the character set and for the case of letters.
    #[test]
    fn the_entry_point_installs_the_locale_of_the_process() {
        super::native_encoding::install();
        assert!(fpp_core::has_case_language());
        let source = include_str!("lib.rs");
        let main = source.split("\nfn main(name: &'static str) -> ! {").nth(1);
        let body = main.and_then(|rest| rest.split("\n}\n").next()).unwrap();
        assert!(body.contains("native_encoding::install();"), "{body}");
    }
}
