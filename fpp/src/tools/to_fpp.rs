//! `fpp-to-fpp`: parse FPP source files, optionally expand them, and write out FPP source.

use super::syntax::write_stdout;
use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolResult, check, parse_files};
use fpp_analysis::{Analysis, ExpandSyntaxAndEnterSymbols};
use fpp_codegen::Line;
use fpp_fpp_writer::fpp_writer;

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

fn run(matches: &Matches) -> ToolResult {
    let files = matches.arguments();
    let mut tul = parse_files(files, &matches.values("imports"))?;
    if matches.flag("expand") {
        check(ExpandSyntaxAndEnterSymbols::tu_list(
            &mut Analysis::new(),
            fpp_fs::FsReader {},
            &mut tul,
        ))?;
    }
    // The imported files are parsed after the input files and are not written
    let file_count = files.len().max(1);
    let lines: Vec<Line> = tul
        .iter()
        .take(file_count)
        .flat_map(fpp_writer::trans_unit)
        .collect();
    write_stdout(&lines);
    Ok(())
}
