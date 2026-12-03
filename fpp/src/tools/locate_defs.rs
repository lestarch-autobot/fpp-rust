//! `fpp-locate-defs`: report the locations of symbol definitions.
//!
//! Not implemented yet (owned by unit B): the command line is complete, and
//! running the tool reports an error.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-locate-defs` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-locate-defs",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .value('d', "directory", "<dir>", "base directory")
        .help('h', "help", HELP)
        .optional_arguments("file ...", "files to analyze")
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
