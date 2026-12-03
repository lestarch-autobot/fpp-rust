//! `fpp-syntax`: parse FPP source files and optionally write out the AST.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, parse_files};
use fpp_analysis::{Analysis, ExpandSyntaxAndEnterSymbols};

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
        // Owned by unit A: write the AST with `fpp_fpp_writer::ast_writer`
        return Err(ToolError::NotImplemented("fpp-syntax --ast"));
    }
    Ok(())
}
