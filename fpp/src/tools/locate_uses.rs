//! `fpp-locate-uses`: report the locations of the symbols used in FPP source files.
//!
//! Not implemented yet (owned by unit B): the command line is complete, and
//! running the tool reports an error.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-locate-uses` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-locate-uses",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .value('d', "directory", "<dir>", "base directory")
        .value('i', "imports", FILE_LIST, "files to import")
        .help('h', "help", HELP)
        .optional_arguments("file ...", "files to analyze")
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
