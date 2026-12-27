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
        let mut failed = false;
        let mut stderr = None;
        self.errors(&matches, |error| {
            failed = true;
            stderr
                .get_or_insert_with(crate::output::stderr)
                .write(error);
        });
        i32::from(failed)
    }

    /// Run the tool on a parsed command line inside a compiler context and
    /// pass the text of each of its errors, in the reference format, to
    /// `write`: none if the tool succeeded.
    fn errors(&self, matches: &Matches, mut write: impl FnMut(&str)) {
        let mut emitter = ReferenceEmitter::new(self.name);
        let mut context = fpp_core::CompilerContext::new(&mut emitter);
        let result = fpp_core::run(&mut context, || (self.run)(matches));
        drop(context);
        if emitter.has_error() {
            return emitter.write_errors(write);
        }
        let message = match result {
            Ok(()) => return,
            Err(ToolError::Message(message)) => message,
            Err(ToolError::Xml { file, message }) => {
                return write(&format!("{}\nfile: {file}\nerror: {message}\n", self.name));
            }
            Err(ToolError::UncaughtException(exception)) => {
                return write(&format!("Exception in thread \"main\" {exception}\n"));
            }
            Err(ToolError::NotImplemented(what)) => {
                format!("{what} is not implemented yet in fpp-rust")
            }
            Err(ToolError::Reported) => "internal error: failure without a diagnostic".to_string(),
        };
        write(&render_message(self.name, &message))
    }

    /// The text of the errors of the tool, if it failed.
    #[cfg(test)]
    fn error(&self, matches: &Matches) -> Option<String> {
        let mut text = None;
        self.errors(matches, |error| {
            text.get_or_insert_with(String::new).push_str(error)
        });
        text
    }
}

/// Whether descriptor 0 was closed when the process started
/// ([`probe_standard_input`])
#[cfg(unix)]
static STDIN_CLOSED_AT_START: std::sync::atomic::AtomicBool =
    std::sync::atomic::AtomicBool::new(false);

/// Record whether standard input is closed, before the Rust runtime starts.
///
/// Before `main`, the runtime opens `/dev/null` for reading and writing in
/// place of a closed standard descriptor, which is the descriptor a shell
/// makes for `0<>/dev/null`: after that the two cannot be told apart, and
/// the reference reads an empty input from the one and cannot open the
/// other. A constructor of the executable runs before the runtime.
#[cfg(unix)]
#[ctor::ctor]
fn probe_standard_input() {
    let closed = rustix::fs::fcntl_getfl(rustix::stdio::stdin()).is_err();
    STDIN_CLOSED_AT_START.store(closed, std::sync::atomic::Ordering::Relaxed);
}

/// The environment variable by which a process that starts the tool in its
/// own place (a launcher of the wheel in `multicall.rs`, the tool itself in
/// `run_tool`) tells it that standard input was closed: the runtime of that
/// process has opened the null device in its place. Its value is the
/// identifier of the process, which the tool that takes its place keeps: a
/// variable that some other process has set, or that a user has, says
/// nothing.
pub(crate) const LAUNCHER_STDIN_CLOSED: &str = "FPP_LAUNCHER_STDIN_CLOSED";

/// Tell the process that `command` starts in place of this one that standard
/// input was `closed`.
pub(crate) fn name_closed_stdin(command: &mut std::process::Command, closed: bool) {
    if closed {
        command.env(LAUNCHER_STDIN_CLOSED, std::process::id().to_string());
    }
}

/// Whether the tool was started with standard input closed (`fpp-check <&-`),
/// which the reference reports as `cannot open file stdin`.
#[cfg(unix)]
pub(crate) fn stdin_was_closed() -> bool {
    STDIN_CLOSED_AT_START.load(std::sync::atomic::Ordering::Relaxed)
        || closed_before_this_program(
            std::env::var_os(LAUNCHER_STDIN_CLOSED).as_deref(),
            std::process::id(),
            access_mode(rustix::stdio::stdin()),
            is_null_device(rustix::stdio::stdin()),
        )
}

/// Whether the program that this one replaced found standard input closed:
/// it named this process in `variable`, and standard input is what the Rust
/// runtime opens in place of a closed descriptor, the null device for
/// reading and writing. An input that is anything else is read, whatever
/// the environment says.
#[cfg(unix)]
fn closed_before_this_program(
    variable: Option<&std::ffi::OsStr>,
    process: u32,
    mode: Option<rustix::fs::OFlags>,
    is_null_device: bool,
) -> bool {
    let names_this_process = variable
        .and_then(std::ffi::OsStr::to_str)
        .is_some_and(|value| value == process.to_string());
    names_this_process && mode == Some(rustix::fs::OFlags::RDWR) && is_null_device
}

/// Whether `descriptor` is open for reading, for writing or for both
#[cfg(unix)]
fn access_mode(descriptor: impl std::os::fd::AsFd) -> Option<rustix::fs::OFlags> {
    let flags = rustix::fs::fcntl_getfl(descriptor).ok()?;
    Some(flags & rustix::fs::OFlags::ACCMODE)
}

/// Whether `descriptor` is the null device
#[cfg(unix)]
fn is_null_device(descriptor: impl std::os::fd::AsFd) -> bool {
    use rustix::fs::fstat;
    let device = |stat: rustix::fs::Stat| (stat.st_dev, stat.st_ino);
    let null = std::fs::File::open("/dev/null")
        .ok()
        .and_then(|null| fstat(&null).ok());
    null.is_some_and(|null| fstat(descriptor).is_ok_and(|stat| device(stat) == device(null)))
}

#[cfg(not(unix))]
pub(crate) fn stdin_was_closed() -> bool {
    false
}

/// Descriptor 0 as it is, read without the standard library: that one reads
/// a descriptor that cannot be read (`0>/dev/null`, the write end of a pipe)
/// as an empty input, and the reference cannot open it.
#[cfg(unix)]
struct StandardInput;

#[cfg(unix)]
impl std::io::Read for StandardInput {
    fn read(&mut self, buffer: &mut [u8]) -> std::io::Result<usize> {
        Ok(rustix::io::read(rustix::stdio::stdin(), buffer)?)
    }
}

/// The text of standard input, or none where the reference cannot open it
fn read_standard_input() -> Option<String> {
    if stdin_was_closed() {
        return None;
    }
    #[cfg(unix)]
    let input = StandardInput;
    #[cfg(not(unix))]
    let input = std::io::stdin().lock();
    fpp_fs::reference::read_text(input).ok()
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
        let content = read_standard_input().ok_or_else(|| cannot_open("stdin"))?;
        tul.push(parse_source(SourceFile::new("stdin", content))?);
    }
    // As in the reference (Parser.scala, `parseFile`), each file is opened
    // and parsed in turn, so the first failure in argument order is reported
    for file in files.iter().chain(imports) {
        let path = File::get_path(file).to_string_lossy().into_owned();
        // As in the reference, a file that is not UTF-8, or that is longer
        // than a Java array, "cannot be opened".
        let content = std::fs::File::open(fpp_core::os_path(&path))
            .and_then(fpp_fs::reference::read_text)
            .map_err(|_| cannot_open(&path))?;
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

/// Write `text` to the output file `name`, as the reference writes the
/// file of an option ([`fpp_core::write_reference_file`]): the tool fails
/// only if the file cannot be opened.
pub fn write_output_file(name: &str, text: &str) -> ToolResult {
    let path = File::get_path(name);
    fpp_core::write_reference_file(&path, |file| file.write_all(text.as_bytes()))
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
    a.stop_after_error_when(|_work| error_reported());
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
    fn only_a_closed_standard_input_is_named_to_the_next_process() {
        let named = |closed| {
            let mut command = std::process::Command::new("fpp-test");
            name_closed_stdin(&mut command, closed);
            command
                .get_envs()
                .map(|(name, value)| (name.to_owned(), value.map(ToOwned::to_owned)))
                .collect::<Vec<_>>()
        };
        assert_eq!(named(false), []);
        let this_process = std::process::id().to_string();
        assert_eq!(
            named(true),
            [(LAUNCHER_STDIN_CLOSED.into(), Some(this_process.into()))]
        );
    }

    /// The variable says that standard input was closed only where it names
    /// this process and the input is what the runtime opens for a closed one.
    #[cfg(unix)]
    #[test]
    fn a_closed_standard_input_is_named_by_the_process_and_seen_in_the_descriptor() {
        use rustix::fs::OFlags;
        use std::ffi::OsStr;
        let closed = |variable: Option<&str>, mode, null| {
            closed_before_this_program(variable.map(OsStr::new), 4242, mode, null)
        };
        assert!(closed(Some("4242"), Some(OFlags::RDWR), true));
        // What a user or another process has set
        assert!(!closed(Some("1"), Some(OFlags::RDWR), true));
        assert!(!closed(Some("4243"), Some(OFlags::RDWR), true));
        assert!(!closed(Some(""), Some(OFlags::RDWR), true));
        assert!(!closed(None, Some(OFlags::RDWR), true));
        // `0</dev/null` and `0>/dev/null` are not the descriptor of the runtime
        assert!(!closed(Some("4242"), Some(OFlags::RDONLY), true));
        assert!(!closed(Some("4242"), Some(OFlags::WRONLY), true));
        assert!(!closed(Some("4242"), None, true));
        // `0<>file`
        assert!(!closed(Some("4242"), Some(OFlags::RDWR), false));
    }

    #[cfg(unix)]
    #[test]
    fn the_access_mode_and_the_null_device_are_those_of_the_descriptor() {
        use rustix::fs::OFlags;
        let open = |path: &str, read, write| {
            std::fs::OpenOptions::new()
                .read(read)
                .write(write)
                .open(path)
                .expect("open")
        };
        let dir = scratch("tool_access_mode");
        let file = dir.join("file");
        std::fs::write(&file, "").expect("write");
        let file = file.to_str().expect("path");
        for (path, null) in [("/dev/null", true), (file, false)] {
            for (read, write, mode) in [
                (true, false, OFlags::RDONLY),
                (false, true, OFlags::WRONLY),
                (true, true, OFlags::RDWR),
            ] {
                let descriptor = open(path, read, write);
                assert_eq!(access_mode(&descriptor), Some(mode), "{path}");
                assert_eq!(is_null_device(&descriptor), null, "{path}");
            }
        }
    }

    /// A descriptor that cannot be read is an error, not an empty input.
    #[cfg(unix)]
    #[test]
    fn reading_a_descriptor_that_is_open_for_writing_fails() {
        use std::io::Read;
        struct Descriptor(std::fs::File);
        impl Read for Descriptor {
            fn read(&mut self, buffer: &mut [u8]) -> std::io::Result<usize> {
                Ok(rustix::io::read(&self.0, buffer)?)
            }
        }
        let write_only = std::fs::OpenOptions::new()
            .write(true)
            .open("/dev/null")
            .expect("open");
        assert!(fpp_fs::reference::read_text(Descriptor(write_only)).is_err());
        let readable = std::fs::File::open("/dev/null").expect("open");
        assert_eq!(
            fpp_fs::reference::read_text(Descriptor(readable)).ok(),
            Some(String::new())
        );
    }

    /// The errors of an emitter as one text are those it writes one by one.
    #[test]
    fn the_rendered_errors_are_the_written_ones() {
        let dir = scratch("tool_rendered_errors");
        let model = dir.join("model.fpp");
        std::fs::write(&model, "constant a = 1\nconstant a = 2\n").expect("write");
        let matches = matches(&check::TOOL, &[model.to_str().expect("path")]);
        let mut emitter = ReferenceEmitter::new("fpp-check");
        let mut context = fpp_core::CompilerContext::new(&mut emitter);
        let result = fpp_core::run(&mut context, || (check::TOOL.run)(&matches));
        drop(context);
        assert!(result.is_err());
        let mut written = String::new();
        emitter.write_errors(|error| written.push_str(error));
        assert!(written.ends_with("constant a = 1\n^\n"), "{written}");
        assert_eq!(emitter.rendered(), Some(written));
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
