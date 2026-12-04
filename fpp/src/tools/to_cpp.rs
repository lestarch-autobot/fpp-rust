//! `fpp-to-cpp`: check FPP models and write out C++ files.
//!
//! The driver follows `fpp-to-cpp.scala`: parse the files and the imports,
//! check the model, compute the names of the generated files (which finds
//! name collisions before anything is written), write the names if asked
//! to, then write the files.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, create_file, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_cpp_writer::component::{impl_writer, test};
use fpp_cpp_writer::compute_cpp_files;
use fpp_cpp_writer::cpp_writer::{self, CppWriterError, Mode, TestHelperMode};
use fpp_cpp_writer::cpp_writer_state::CppWriterState;
use std::io::Write;

/// The `fpp-to-cpp` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-to-cpp",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .help('h', "help", HELP)
        .flag(
            'a',
            "auto-test-helpers",
            "enable automatic generation of test helper code",
        )
        .value('d', "directory", "<dir>", "output directory")
        .value('i', "imports", FILE_LIST, "files to import")
        .value(
            'g',
            "guard-prefix",
            "<prefix>",
            "prefix for generated include guards",
        )
        .value(
            'n',
            "names",
            "<file>",
            "write names of generated files to <file>",
        )
        .value(
            'p',
            "path-prefixes",
            "<prefix1>,<prefix2>...",
            "prefixes to delete from generated file paths",
        )
        .flag('t', "template", "emit template code")
        .flag('u', "unit-test", "emit unit test code")
        .optional_arguments("file ...", "files to translate")
}

fn run(matches: &Matches) -> ToolResult {
    let files = matches.arguments();
    let mode = Mode::get(matches.flag("template"), matches.flag("unit-test"));
    let test_helper_mode = TestHelperMode::get(matches.flag("auto-test-helpers"));
    let mut tul = parse_files(files, &matches.values("imports"))?;
    let mut analysis = Analysis::new();
    check(CheckSemantics::tu_list(
        &mut analysis,
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    // Code is generated for the files to translate, not for the imports;
    // without files, the model is read from standard input
    let tul_files = &tul[..files.len().max(1)];
    let mut state = CppWriterState::new(&mut analysis);
    if let Some(dir) = matches.value("directory") {
        state.dir = dir.to_string();
    }
    state.guard_prefix = matches.value("guard-prefix").map(str::to_string);
    state.path_prefixes = matches.values("path-prefixes");
    state.tool_name = Some(TOOL.name.to_string());
    match mode {
        Mode::Autocode => {
            compute_cpp_files::autocode_files(&mut state, tul_files).map_err(tool_error)?;
        }
        Mode::ImplTemplate => {
            impl_writer::compute_files(&mut state, tul_files).map_err(tool_error)?;
        }
        Mode::UnitTest => {
            // The unit test harness is generated next to the autocode
            compute_cpp_files::autocode_files(&mut state, tul_files).map_err(tool_error)?;
            test::compute_files(&mut state, tul_files, test_helper_mode).map_err(tool_error)?;
        }
        Mode::UnitTestTemplate => {
            test::compute_impl_files(&mut state, tul_files, test_helper_mode)
                .map_err(tool_error)?;
        }
    }
    if let Some(file_name) = matches.value("names") {
        write_cpp_file_names(&state, file_name)?;
    }
    match mode {
        Mode::Autocode => cpp_writer::autocode_tu_list(&mut state, tul_files),
        Mode::ImplTemplate => impl_writer::write_tu_list(&mut state, tul_files),
        Mode::UnitTest => test::write_tu_list(&mut state, tul_files, test_helper_mode),
        Mode::UnitTestTemplate => test::write_impl_tu_list(&mut state, tul_files, test_helper_mode),
    }
    .map_err(tool_error)
}

/// Write the sorted names of the generated files to the file `file_name`.
fn write_cpp_file_names(state: &CppWriterState, file_name: &str) -> ToolResult {
    let names: String = state
        .location_map
        .keys()
        .map(|name| format!("{name}\n"))
        .collect();
    create_file(file_name)?
        .write_all(names.as_bytes())
        .map_err(|_| ToolError::Message(format!("cannot open file {file_name}")))
}

fn tool_error(error: CppWriterError) -> ToolError {
    match error {
        CppWriterError::Reported => ToolError::Reported,
        CppWriterError::CannotOpen(path) => ToolError::Message(format!("cannot open file {path}")),
        CppWriterError::NotImplemented(what) => ToolError::NotImplemented(what),
        CppWriterError::Internal(what) => ToolError::Message(format!("internal error: {what}")),
    }
}
