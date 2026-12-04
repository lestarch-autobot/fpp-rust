//! `fpp-locate-defs`: report the locations of symbol definitions.
//!
//! Ports `fpp-locate-defs.scala` of the Scala implementation.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolResult, check, parse_files, sorted_lines};
use fpp_analysis::{Analysis, ExpandSyntaxAndEnterSymbols};
use fpp_fpp_writer::locate_defs_writer;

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

fn run(matches: &Matches) -> ToolResult {
    let mut tul = parse_files(matches.arguments(), &[])?;
    check(ExpandSyntaxAndEnterSymbols::tu_list(
        &mut Analysis::new(),
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    let base_dir = matches.value("directory");
    let lines = tul
        .iter()
        .flat_map(|tu| locate_defs_writer::trans_unit(base_dir, tu))
        .map(|line| line.to_string());
    crate::output::write_stdout(&sorted_lines(lines));
    Ok(())
}
