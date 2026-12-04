//! Writing to the standard streams of a tool.
//!
//! A write error (closed pipe, full device) is ignored, as the JVM of the
//! reference tools ignores it: the tool keeps its exit status and never panics.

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
    let _ = stream.write_all(text.as_bytes());
    let _ = stream.flush();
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
