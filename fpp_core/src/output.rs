//! The standard output of the developer tools (`fpp-diagram`, `fpp-query`,
//! `fpp-format`, `fpp_lsp_parser`, and what `fpp_lsp_server` prints outside
//! the protocol): all of it is written here.
//!
//! `print!` panics when the output cannot be written (a full device, a
//! reader that closed the pipe: fourteenth review, finding 5). A tool ends
//! quietly when its reader is gone, and with an ordinary error otherwise.
//! The compiler tools have their own writer (`fpp/src/output.rs`), which
//! does as the JVM of the reference does.

use std::io::{self, Write};

/// Runs `write` on the standard output and flushes it. A reader that
/// closed the pipe (`fpp-query ... | head -1`) is not an error: what it did
/// not read is not written, and the answer is `Ok`. Any other failure is
/// the error to report.
pub fn to_stdout(write: impl FnOnce(&mut dyn Write) -> io::Result<()>) -> io::Result<()> {
    to(io::stdout().lock(), write)
}

/// [`to_stdout`] for the text `text`
pub fn text_to_stdout(text: &str) -> io::Result<()> {
    to_stdout(|out| out.write_all(text.as_bytes()))
}

/// Ends the run of `tool` that was asked for its help or its version:
/// the text is written as every other output is, so a failure to write it
/// is an error like any other (a message and the status 1; fifteenth
/// review, finding 6), and a reader that is gone a quiet end. `styled` is
/// the text with the escape sequences of a terminal, written to one.
pub fn help_and_exit(tool: &str, plain: &str, styled: &str) -> ! {
    use std::io::IsTerminal;
    let colors = io::stdout().is_terminal() && std::env::var_os("NO_COLOR").is_none();
    match text_to_stdout(if colors { styled } else { plain }) {
        Ok(()) => std::process::exit(0),
        Err(error) => {
            crate::error_line!("{tool}: cannot write the help: {error}");
            std::process::exit(1)
        }
    }
}

/// Writes `text` to the standard error. A standard error that cannot be
/// written (a full device, a reader that is gone) is no second error: there
/// is nowhere to report it, and the run goes on to the status it had
/// (sixteenth review, finding 3: `eprintln!` panics there, status 101).
/// Every message of the developer tools outside a rendered diagnostic is
/// written here, through [`error_line!`](crate::error_line); the crates of
/// the tools deny `clippy::print_stdout` and `clippy::print_stderr`
/// (`the_tools_deny_the_print_macros`).
pub fn to_stderr(text: &str) {
    let mut out = io::stderr().lock();
    let _ = out.write_all(text.as_bytes()).and_then(|()| out.flush());
}

/// A line on the standard error, with the arguments of `format!`:
/// [`to_stderr`](crate::output::to_stderr)
#[macro_export]
macro_rules! error_line {
    ($($argument:tt)*) => {
        $crate::output::to_stderr(&format!("{}\n", format_args!($($argument)*)))
    };
}

fn to(out: impl Write, write: impl FnOnce(&mut dyn Write) -> io::Result<()>) -> io::Result<()> {
    let mut out = io::BufWriter::new(out);
    match write(&mut out).and_then(|()| out.flush()) {
        Err(error) if error.kind() == io::ErrorKind::BrokenPipe => {
            // What is left in the buffer has no reader: dropping the
            // writer must not try it again
            let (_, _) = out.into_parts();
            Ok(())
        }
        result => result,
    }
}

#[cfg(test)]
mod tests {
    use super::to;
    use std::io::{self, Write};

    struct Fails(io::ErrorKind);

    impl Write for Fails {
        fn write(&mut self, _: &[u8]) -> io::Result<usize> {
            Err(self.0.into())
        }
        fn flush(&mut self) -> io::Result<()> {
            Ok(())
        }
    }

    /// The crate roots of the developer tools, and of this crate: each
    /// denies the macros that panic when the stream cannot be written, in
    /// what is shipped (the tests print as they like). Clippy, which CI
    /// runs with `-D warnings` on every target, then refuses a use.
    #[test]
    fn the_tools_deny_the_print_macros() {
        let workspace = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
        for root in [
            "fpp_core/src/lib.rs",
            "fpp_lsp_server/src/main.rs",
            "fpp_format/src/lib.rs",
            "fpp_format/src/main.rs",
            "fpp_diagram/src/lib.rs",
            "fpp_diagram/src/bin/fpp-diagram.rs",
            "fpp_query/src/lib.rs",
            "fpp_query/src/main.rs",
            "fpp_lsp_parser/src/lib.rs",
            "fpp_lsp_parser/src/main.rs",
        ] {
            let text = std::fs::read_to_string(workspace.join(root)).unwrap();
            assert!(
                text.contains(
                    "#![cfg_attr(not(test), deny(clippy::print_stdout, clippy::print_stderr))]"
                ),
                "{root} does not deny the print macros"
            );
        }
    }

    #[test]
    fn a_closed_pipe_is_a_quiet_end() {
        assert!(
            to(Fails(io::ErrorKind::BrokenPipe), |out| out
                .write_all(b"text"))
            .is_ok()
        );
    }

    #[test]
    fn a_full_device_is_an_error() {
        let error = to(Fails(io::ErrorKind::StorageFull), |out| {
            out.write_all(b"text")
        });
        assert_eq!(error.unwrap_err().kind(), io::ErrorKind::StorageFull);
    }

    #[test]
    fn what_is_written_arrives() {
        let mut written = vec![];
        to(&mut written, |out| out.write_all(b"text")).unwrap();
        assert_eq!(written, b"text");
    }
}
