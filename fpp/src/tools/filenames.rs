//! `fpp-filenames`: write out the names of the C++ files generated from FPP source files.
//!
//! Ports `fpp-filenames.scala` of the Scala implementation.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, parse_files};
use fpp_analysis::{Analysis, ExpandSyntaxAndEnterSymbols};
use fpp_cpp_writer::computed_names::{Expansions, Mode, TestHelperMode, generated_files};

/// The `fpp-filenames` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-filenames",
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
        .flag('t', "template", "write names of generated template files")
        .flag('u', "unit-test", "write names of generated unit test files")
        .optional_arguments("file ...", "input files")
}

fn run(matches: &Matches) -> ToolResult {
    let mut tul = parse_files(matches.arguments(), &[])?;
    check(ExpandSyntaxAndEnterSymbols::tu_list_unexpanded(
        &mut Analysis::new(),
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    let mode = Mode::new(
        matches.flag("template"),
        matches.flag("unit-test"),
        TestHelperMode::new(matches.flag("auto-test-helpers")),
    );
    let files =
        generated_files(mode, &tul, Expansions::NotEntered).map_err(|_| ToolError::Reported)?;
    crate::output::write_stdout(
        &files
            .iter()
            .map(|file| format!("{file}\n"))
            .collect::<String>(),
    );
    Ok(())
}
