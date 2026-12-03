//! `fpp-depend`: compute the dependencies of FPP source files.
//!
//! Not implemented yet (owned by unit B): the command line is complete, and
//! running the tool reports an error.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-depend` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-depend",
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
        .value('d', "direct", "<file>", "write direct dependencies to file")
        .value(
            'f',
            "framework",
            "<file>",
            "write framework dependencies to file",
        )
        .value(
            'g',
            "generated",
            "<file>",
            "write names of generated autocode files to file",
        )
        .value(
            'i',
            "included",
            "<file>",
            "write included dependencies to file",
        )
        .value(
            'm',
            "missing",
            "<file>",
            "write missing dependencies to file",
        )
        .value(
            'u',
            "unit-test",
            "<file>",
            "write names of generated unit test files to file",
        )
        .optional_arguments("file ...", "input files")
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
