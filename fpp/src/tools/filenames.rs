//! `fpp-filenames`: write out the names of the C++ files generated from FPP source files.
//!
//! Not implemented yet (owned by unit B): the command line is complete, and
//! running the tool reports an error.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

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

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
