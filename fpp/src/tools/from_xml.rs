//! `fpp-from-xml`: convert older F Prime XML files to FPP files.
//!
//! Not implemented yet (owned by unit D): the command line is complete, and
//! running the tool reports an error.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-from-xml` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-from-xml",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .help('h', "help", HELP)
        .required_arguments("file ...", "files to translate")
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
