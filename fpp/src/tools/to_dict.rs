//! `fpp-to-dict`: write JSON dictionaries for F Prime topologies.
//!
//! Not implemented yet (owned by unit D): the command line is complete, and
//! running the tool reports an error.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

/// The `fpp-to-dict` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-to-dict",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .help('h', "help", HELP)
        .optional_arguments("file ...", ".fpp file(s)")
        .value('i', "imports", FILE_LIST, "files to import")
        .value('d', "directory", "<dir>", "output directory")
        .value(
            'f',
            "frameworkVersion",
            "<frameworkVersion>",
            "framework version",
        )
        .value('p', "projectVersion", "<projectVersion>", "project version")
        .value(
            'l',
            "libraryVersions",
            "<lib1ver>,<lib2ver>,...",
            "library versions",
        )
}

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
