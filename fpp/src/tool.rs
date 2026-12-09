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
    /// An error in the F Prime XML file `file`.
    Xml {
        /// The name of the file
        file: String,
        /// The message
        message: String,
    },
    /// The reference ends here with an uncaught Java exception, given by its
    /// class and message. The tool reports the first line of the Java
    /// runtime, `Exception in thread "main" <class>: <message>`, and not the
    /// stack trace that follows it (frames of the JVM and line numbers of
    /// the Scala sources); the exit status is 1 in both.
    UncaughtException(String),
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
        match self.error(&matches) {
            None => 0,
            Some(error) => {
                crate::output::write_stderr(&error);
                1
            }
        }
    }

    /// Run the tool on a parsed command line inside a compiler context and
    /// return the text of its error, in the reference format, if it failed.
    fn error(&self, matches: &Matches) -> Option<String> {
        let mut emitter = ReferenceEmitter::new(self.name);
        let mut context = fpp_core::CompilerContext::new(&mut emitter);
        let result = fpp_core::run(&mut context, || (self.run)(matches));
        drop(context);
        let message = match (emitter.rendered(), result) {
            (Some(error), _) => return Some(error.to_string()),
            (None, Ok(())) => return None,
            (None, Err(ToolError::Message(message))) => message,
            (None, Err(ToolError::Xml { file, message })) => {
                return Some(format!("{}\nfile: {file}\nerror: {message}\n", self.name));
            }
            (None, Err(ToolError::UncaughtException(exception))) => {
                return Some(format!("Exception in thread \"main\" {exception}\n"));
            }
            (None, Err(ToolError::NotImplemented(what))) => {
                format!("{what} is not implemented yet in fpp-rust")
            }
            (None, Err(ToolError::Reported)) => {
                "internal error: failure without a diagnostic".to_string()
            }
        };
        Some(render_message(self.name, &message))
    }
}

/// Whether the tool was started with standard input closed (`fpp-check <&-`),
/// which the reference reports as `cannot open file stdin`.
///
/// Before `main`, the Rust runtime opens `/dev/null` for reading and writing
/// in place of a closed standard descriptor, so that a read of it is an empty
/// input and not an error. That replacement is recognized here: standard
/// input is the null device, open for writing too. A shell that redirects
/// input from `/dev/null` opens it for reading only.
/// `fpp-check 0<>/dev/null` makes the same descriptor as the runtime does
/// and is taken for closed input, unlike the reference (see STATUS.md).
#[cfg(unix)]
fn stdin_was_closed() -> bool {
    use rustix::fs::{OFlags, fcntl_getfl, fstat};
    let stdin = std::io::stdin();
    let read_write = fcntl_getfl(&stdin).is_ok_and(|flags| flags & OFlags::ACCMODE == OFlags::RDWR);
    let device = |stat: rustix::fs::Stat| (stat.st_dev, stat.st_ino);
    let null = std::fs::File::open("/dev/null")
        .ok()
        .and_then(|null| fstat(&null).ok());
    let is_null =
        null.is_some_and(|null| fstat(&stdin).is_ok_and(|stat| device(stat) == device(null)));
    read_write && is_null
}

#[cfg(not(unix))]
fn stdin_was_closed() -> bool {
    false
}

/// Parse the input files of a tool into translation units.
///
/// `files` are the positional arguments and `imports` the files of an
/// `--imports` option, parsed after them. As in the reference tools, no
/// positional argument means standard input, and a file is named in
/// diagnostics by its absolute, normalized path.
pub fn parse_files(files: &[String], imports: &[String]) -> Result<Vec<TransUnit>, ToolError> {
    let mut tul = Vec::new();
    if files.is_empty() {
        if stdin_was_closed() {
            return Err(cannot_open("stdin"));
        }
        let mut content = String::new();
        std::io::stdin()
            .read_to_string(&mut content)
            .map_err(|_| cannot_open("stdin"))?;
        tul.push(parse_source(SourceFile::new("stdin", content))?);
    }
    // As in the reference (Parser.scala, `parseFile`), each file is opened
    // and parsed in turn, so the first failure in argument order is reported
    for file in files.iter().chain(imports) {
        let path = File::get_path(file).to_string_lossy().into_owned();
        // As in the reference, a file that is not UTF-8 "cannot be opened".
        let content =
            std::fs::read_to_string(fpp_core::os_path(&path)).map_err(|_| cannot_open(&path))?;
        tul.push(parse_source(SourceFile::new(&path, content))?);
    }
    Ok(tul)
}

/// Parse one source file into a translation unit.
///
/// The parser recovers from a syntax error for the developer tools; the
/// compiler tools stop at the first file that has one.
fn parse_source(source: SourceFile) -> Result<TransUnit, ToolError> {
    let tu = fpp_parser::parse(source, |parser| parser.trans_unit(), None);
    if error_reported() {
        return Err(ToolError::Reported);
    }
    Ok(tu)
}

/// Open the output file `name` for writing, as `File.openWrite` does.
pub fn create_file(name: &str) -> Result<std::fs::File, ToolError> {
    let path = File::get_path(name);
    std::fs::File::create(fpp_core::os_path(&path))
        .map_err(|_| cannot_open(&path.to_string_lossy()))
}

fn cannot_open(name: &str) -> ToolError {
    ToolError::Message(format!("cannot open file {name}"))
}

/// Sort strings as the reference tools do: `String.compareTo` of Java orders
/// by UTF-16 code unit.
pub fn sort_strings(strings: &mut [String]) {
    strings.sort_by(|a, b| a.encode_utf16().cmp(b.encode_utf16()));
}

/// The text of `lines`, sorted, one per line.
pub fn sorted_lines(lines: impl IntoIterator<Item = String>) -> String {
    let mut lines: Vec<String> = lines.into_iter().collect();
    sort_strings(&mut lines);
    lines.iter().map(|line| format!("{line}\n")).collect()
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

/// Check the semantics of the translation units `tul`, which stops at the
/// first error as the reference does.
///
/// Where the reference looks a definition up unconditionally, the analysis
/// leaves out one that an earlier pass failed on, because that pass reported
/// the error. This verifies it: analysis that left something out and
/// reported no error is an internal error, not a success.
pub fn check_semantics(a: &mut fpp_analysis::Analysis, tul: &mut [TransUnit]) -> ToolResult {
    a.stop_after_error = Some(error_reported);
    let flow = fpp_analysis::CheckSemantics::tu_list(a, fpp_fs::FsReader {}, tul);
    if let (Some(what), false) = (a.skipped(), error_reported()) {
        return Err(ToolError::Message(format!(
            "internal error: the analysis left out {what} and reported no error. \
             This is a bug in fpp-rust."
        )));
    }
    check(flow)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::tools::check;
    use std::ops::ControlFlow;
    use std::path::PathBuf;

    /// A directory for the files of the test `name`, empty at the start.
    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("fpp-rust-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).expect("scratch directory");
        dir
    }

    fn matches(tool: &Tool, args: &[&str]) -> Matches {
        let args: Vec<String> = args.iter().map(|arg| (*arg).to_string()).collect();
        let (mut out, mut err) = (String::new(), String::new());
        match (tool.spec)().parse_to(&args, &mut out, &mut err) {
            Parsed::Matches(matches) => matches,
            Parsed::Exit(status) => panic!("exit {status}: {err}"),
        }
    }

    fn tool(run: fn(&Matches) -> ToolResult) -> Tool {
        Tool {
            name: "fpp-test",
            spec: || Parser::new("fpp-test", "v1").optional_arguments("file ...", "input files"),
            run,
        }
    }

    #[test]
    fn success_has_no_error() {
        let tool = tool(|_| Ok(()));
        assert_eq!(tool.error(&matches(&tool, &[])), None);
    }

    #[test]
    fn errors_without_location() {
        let tool = tool(|_| Err(ToolError::Message("cannot open file x".to_string())));
        assert_eq!(
            tool.error(&matches(&tool, &[])).as_deref(),
            Some("fpp-test\nerror: cannot open file x\n")
        );
        let tool = self::tool(|_| Err(ToolError::NotImplemented("code generation")));
        assert_eq!(
            tool.error(&matches(&tool, &[])).as_deref(),
            Some("fpp-test\nerror: code generation is not implemented yet in fpp-rust\n")
        );
    }

    #[test]
    fn missing_file_is_named_by_its_absolute_path() {
        let dir = scratch("tool_missing_file");
        let file = dir.join("sub/../missing.fpp");
        let tool = tool(|matches| parse_files(matches.arguments(), &[]).map(|_| ()));
        assert_eq!(
            tool.error(&matches(&tool, &[file.to_str().expect("path")])),
            Some(format!(
                "fpp-test\nerror: cannot open file {}/missing.fpp\n",
                dir.display()
            ))
        );
    }

    #[test]
    fn file_that_is_not_utf8_cannot_be_opened() {
        let file = scratch("tool_not_utf8").join("latin1.fpp");
        std::fs::write(&file, b"constant a = 1 # \xe9\n").expect("write");
        let tool = tool(|matches| parse_files(matches.arguments(), &[]).map(|_| ()));
        assert_eq!(
            tool.error(&matches(&tool, &[file.to_str().expect("path")])),
            Some(format!(
                "fpp-test\nerror: cannot open file {}\n",
                file.display()
            ))
        );
    }

    /// The diagnostic of a pass is rendered with its location and the
    /// location of the related definition; the tool stops before its output.
    #[test]
    fn reported_error_is_rendered_and_stops_the_tool() {
        let dir = scratch("tool_reported_error");
        let (model, report) = (dir.join("model.fpp"), dir.join("unconnected.txt"));
        std::fs::write(&model, "constant a = 1\nconstant a = 2\n").expect("write");
        let args = [
            "-u",
            report.to_str().expect("path"),
            model.to_str().expect("path"),
        ];
        let error = check::TOOL.error(&matches(&check::TOOL, &args));
        let model = model.display();
        assert_eq!(
            error,
            Some(format!(
                "fpp-check\n{model}:2.1\nconstant a = 2\n^\nerror: redefinition of symbol a\n\
                 previous definition is here:\n{model}:1.1\nconstant a = 1\n^\n"
            ))
        );
        assert!(!report.exists(), "output written for an erroneous model");
    }

    /// A location in an included file names the place of the inclusion.
    #[test]
    fn location_in_an_included_file() {
        let dir = scratch("tool_included_file");
        let (outer, inner) = (dir.join("outer.fpp"), dir.join("inner.fppi"));
        std::fs::write(&outer, "module M {\n  include \"inner.fppi\"\n}\n").expect("write");
        std::fs::write(&inner, "constant b = 1\nconstant b = 2\n").expect("write");
        let error = check::TOOL.error(&matches(&check::TOOL, &[outer.to_str().expect("path")]));
        let (outer, inner) = (outer.display(), inner.display());
        assert_eq!(
            error,
            Some(format!(
                "fpp-check\n{inner}:2.1\nconstant b = 2\n^\n  included at {outer}:2.11\n\
                 error: redefinition of symbol b\nprevious definition is here:\n\
                 {inner}:1.1\nconstant b = 1\n^\n  included at {outer}:2.11\n"
            ))
        );
    }

    #[test]
    fn check_fails_when_an_error_was_reported() {
        assert_eq!(check(ControlFlow::Break(())), Err(ToolError::Reported));
        let tool = tool(|_| check(ControlFlow::Continue(())));
        assert_eq!(tool.error(&matches(&tool, &[])), None);
    }
}
