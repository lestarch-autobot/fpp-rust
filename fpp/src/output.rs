//! Writing to the standard streams of a tool.
//!
//! A write error (closed pipe, full device) is ignored, as the JVM of the
//! reference tools ignores it: the tool keeps its exit status and never panics.
//! The text is encoded as the JVM encodes it for the locale
//! ([`crate::native_encoding`]).

use crate::native_encoding::Encoder;
use std::io::Write;

/// Write `text` to standard output.
pub fn write_stdout(text: &str) {
    write_ignoring_errors(std::io::stdout().lock(), text);
}

/// Write `text` to standard error.
pub fn write_stderr(text: &str) {
    write_ignoring_errors(std::io::stderr().lock(), text);
}

fn write_ignoring_errors(mut stream: impl Write, text: &str) {
    let _ = stream.write_all(&Encoder::default().encode(text.as_bytes()));
    let _ = stream.flush();
}

/// Standard error, for text that is written in parts: each part is whole
/// characters, and is written when it is given.
pub fn stderr() -> Stderr {
    Stderr(std::io::stderr().lock(), Encoder::default())
}

/// See [`stderr`]
pub struct Stderr(std::io::StderrLock<'static>, Encoder);

impl Stderr {
    /// Write `text`, ignoring a write error.
    pub fn write(&mut self, text: &str) {
        let _ = self.0.write_all(&self.1.encode(text.as_bytes()));
        let _ = self.0.flush();
    }
}

/// Standard output, for UTF-8 text that is written in blocks.
pub fn stdout() -> impl Write {
    Encoded(std::io::stdout().lock(), Encoder::default())
}

/// A stream that encodes the UTF-8 text written to it for the locale.
struct Encoded<W: Write>(W, Encoder);

impl<W: Write> Write for Encoded<W> {
    fn write(&mut self, text: &[u8]) -> std::io::Result<usize> {
        self.0.write_all(&self.1.encode(text))?;
        Ok(text.len())
    }

    fn flush(&mut self) -> std::io::Result<()> {
        self.0.flush()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    struct Broken;

    impl Write for Broken {
        fn write(&mut self, _: &[u8]) -> std::io::Result<usize> {
            Err(std::io::ErrorKind::BrokenPipe.into())
        }
        fn flush(&mut self) -> std::io::Result<()> {
            Err(std::io::ErrorKind::BrokenPipe.into())
        }
    }

    #[test]
    fn write_errors_are_ignored() {
        write_ignoring_errors(Broken, "text");
    }

    #[test]
    fn text_is_written() {
        let mut buffer = Vec::new();
        write_ignoring_errors(&mut buffer, "text");
        assert_eq!(buffer, b"text");
    }
}
