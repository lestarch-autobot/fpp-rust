//! `fpp-to-layout`: write layout text files for the connection graphs of F Prime topologies.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_layout_writer::LayoutError;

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

fn run(matches: &Matches) -> ToolResult {
    let files = matches.arguments();
    let mut tul = parse_files(files, &matches.values("imports"))?;
    let mut analysis = Analysis::new();
    check(CheckSemantics::tu_list(
        &mut analysis,
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    let dir = matches.value("directory").unwrap_or(".");
    let input_tul = &tul[..files.len().max(1)];
    fpp_layout_writer::write_layouts(&analysis, dir, input_tul).map_err(|error| match error {
        LayoutError::UncaughtException(exception) => ToolError::UncaughtException(exception),
        LayoutError::Internal(guarantee) => {
            ToolError::Message(format!("internal error: {guarantee}"))
        }
    })
}
