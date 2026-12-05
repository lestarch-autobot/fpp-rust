//! `fpp-syntax`: parse FPP source files and optionally write out the AST.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolResult, check, parse_files};
use fpp_analysis::{Analysis, ExpandSyntaxAndEnterSymbols};
use fpp_codegen::Line;
use fpp_fpp_writer::ast_writer;
use std::io::Write;

/// The `fpp-syntax` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-syntax",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .flag('a', "ast", "print the abstract syntax tree (ast)")
        .flag('e', "expand", "expand syntax")
        .help('h', "help", HELP)
        .optional_arguments("file ...", "input files")
}

fn run(matches: &Matches) -> ToolResult {
    let mut tul = parse_files(matches.arguments(), &[])?;
    if matches.flag("expand") {
        check(ExpandSyntaxAndEnterSymbols::tu_list(
            &mut Analysis::new(),
            fpp_fs::FsReader {},
            &mut tul,
        ))?;
    }
    if matches.flag("ast") {
        let lines: Vec<Line> = tul.iter().flat_map(ast_writer::trans_unit).collect();
        write_stdout(&lines);
    }
    Ok(())
}

/// Write `lines` to standard output. As in the reference tools, a failure to
/// write them (closed pipe, full device) is not an error.
pub(super) fn write_stdout(lines: &[Line]) {
    let mut out = std::io::BufWriter::new(std::io::stdout().lock());
    let _ = fpp_codegen::write_lines(&mut out, lines).and_then(|()| out.flush());
}
