//! `fpp-to-cpp`: check FPP models and write out C++ files.
//!
//! Not implemented yet (owned by unit C1, C2 and C3): the command line is complete, and
//! running the tool reports an error.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};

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

fn run(_matches: &Matches) -> ToolResult {
    Err(ToolError::NotImplemented(TOOL.name))
}
