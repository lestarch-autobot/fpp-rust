//! `fpp-to-fpp`: parse FPP source files, optionally expand them, and write out FPP source.
//!
//! Not implemented yet (owned by unit A): the command line is complete, and
//! running the tool reports an error.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-to-fpp` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-to-fpp",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .flag('e', "expand", "expand syntax")
        .help('h', "help", HELP)
        .value('i', "imports", FILE_LIST, "files to import")
        .optional_arguments("file ...", "input files")
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
