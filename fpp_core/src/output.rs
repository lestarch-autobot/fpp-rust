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
