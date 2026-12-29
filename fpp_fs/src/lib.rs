use fpp_core::{Error, FileReader};
use std::fs;

mod bounded;
pub mod fprime;
pub mod reference;
mod replace;

pub use bounded::{MAX_FILE_BYTES, read_text};
pub use replace::replace_text;

/// The file reader of the compiler tools: any file that can be read to its
/// end, as the reference reads it. See [`reference::read_text`].
#[derive(Clone, Copy, Debug, Default)]
pub struct FsReader {}

impl FileReader for FsReader {
    fn read(&self, path: &str) -> Result<String, Error> {
        fs::File::open(fpp_core::os_path(path))
            .and_then(reference::read_text)
            .map_err(|err| format!("cannot open file {path}: {err}").into())
    }
}

/// The file reader of the developer tools (language server, diagrams, Python
/// bindings, formatter, query): regular files only, of a bounded size, so
/// that no path a model or a client names can block the tool or exhaust its
/// memory. See [`read_text`].
#[derive(Clone, Copy, Debug, Default)]
pub struct BoundedReader {}

impl FileReader for BoundedReader {
    fn read(&self, path: &str) -> Result<String, Error> {
        read_text(std::path::Path::new(path))
            .map_err(|err| format!("cannot open file {path}: {err}").into())
    }
}
