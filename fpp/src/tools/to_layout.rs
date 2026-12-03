//! `fpp-to-layout`: write layout text files for the connection graphs of F Prime topologies.
//!
//! Not implemented yet (owned by unit D): the command line is complete, and
//! running the tool reports an error.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-to-layout` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-to-layout",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .help('h', "help", HELP)
        .optional_arguments("file ...", ".fpp file(s)")
        .value('i', "imports", FILE_LIST, "files to import")
        .value('d', "directory", "<dir>", "output directory")
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
