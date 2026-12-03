//! The frame shared by every command-line tool: option parsing, the compiler
//! context, error output and the exit status.
//!
//! This is the Rust counterpart of `Tool.mainMethod` in the Scala
//! implementation. A tool is a [`Tool`] value: its name, its command-line
//! specification and the function that does the work.

use crate::reference_emitter::{ReferenceEmitter, error_reported, render_message};
use crate::scopt::{Matches, Parsed, Parser};
use fpp_ast::TransUnit;
use fpp_core::{File, SourceFile};
use std::io::Read;

/// Why a tool failed.
#[derive(Debug, PartialEq, Eq)]
pub enum ToolError {
    /// The compiler reported the error as a diagnostic.
    Reported,
    /// An error without a source location, e.g. a file that cannot be opened.
    Message(String),
    /// The tool, or the requested mode of the tool, is not implemented yet.
    NotImplemented(&'static str),
}

/// The result of running a tool.
pub type ToolResult = Result<(), ToolError>;

/// A command-line tool.
#[derive(Clone, Copy, Debug)]
pub struct Tool {
    /// The name of the executable, e.g. `fpp-check`.
    pub name: &'static str,
    /// The command-line specification.
    pub spec: fn() -> Parser,
    /// Runs the tool on a parsed command line, inside a compiler context.
    pub run: fn(&Matches) -> ToolResult,
}

impl Tool {
    /// Run the tool on the command-line arguments `args` (without the program
    /// name) and return the exit status.
    pub fn main(&self, args: &[String]) -> i32 {
        let matches = match (self.spec)().parse(args) {
            Parsed::Matches(matches) => matches,
            Parsed::Exit(status) => return status,
        };
        let mut emitter = ReferenceEmitter::new(self.name);
        let mut context = fpp_core::CompilerContext::new(&mut emitter);
        let result = fpp_core::run(&mut context, || (self.run)(&matches));
        drop(context);
        let error = match (emitter.first_error(), result) {
            (Some(error), _) => error.to_string(),
            (None, Ok(())) => return 0,
            (None, Err(ToolError::Message(message))) => render_message(self.name, &message),
            (None, Err(ToolError::NotImplemented(what))) => render_message(
                self.name,
                &format!("{what} is not implemented yet in fpp-rust"),
            ),
            (None, Err(ToolError::Reported)) => {
                render_message(self.name, "internal error: failure without a diagnostic")
            }
        };
        crate::output::write_stderr(&error);
        1
    }
}

/// Parse the input files of a tool into translation units.
///
/// `files` are the positional arguments and `imports` the files of an
/// `--imports` option, parsed after them. As in the reference tools, no
/// positional argument means standard input, and a file is named in
/// diagnostics by its absolute, normalized path.
pub fn parse_files(files: &[String], imports: &[String]) -> Result<Vec<TransUnit>, ToolError> {
    let mut sources = Vec::new();
    if files.is_empty() {
        let mut content = String::new();
        std::io::stdin()
            .read_to_string(&mut content)
            .map_err(|_| cannot_open("stdin"))?;
        sources.push(SourceFile::new("stdin", content));
    }
    for file in files.iter().chain(imports) {
        let path = File::get_path(file).to_string_lossy().into_owned();
        let content = std::fs::read_to_string(&path).map_err(|_| cannot_open(&path))?;
        sources.push(SourceFile::new(&path, content));
    }
    Ok(sources
        .into_iter()
        .map(|source| fpp_parser::parse(source, |parser| parser.trans_unit(), None))
        .collect())
}

/// Open the output file `name` for writing, as `File.openWrite` does.
pub fn create_file(name: &str) -> Result<std::fs::File, ToolError> {
    let path = File::get_path(name);
    std::fs::File::create(&path).map_err(|_| cannot_open(&path.to_string_lossy()))
}

fn cannot_open(name: &str) -> ToolError {
    ToolError::Message(format!("cannot open file {name}"))
}

/// Convert the outcome of a compiler pass, which has reported its errors as
/// diagnostics, to a tool result. A pass that reported an error and carried
/// on has failed as well.
pub fn check(flow: std::ops::ControlFlow<()>) -> ToolResult {
    match flow {
        std::ops::ControlFlow::Continue(()) if !error_reported() => Ok(()),
        _ => Err(ToolError::Reported),
    }
}
