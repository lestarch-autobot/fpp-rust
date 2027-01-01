//! `fpp-locate-uses`: report the locations of the symbols used in FPP source files.
//!
//! Ports `fpp-locate-uses.scala` of the Scala implementation.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check_semantics, parse_files, sorted_lines};
use fpp_analysis::semantics::{Symbol, SymbolInterface};
use fpp_analysis::{Analysis, UsedSymbols};
use fpp_ast::SpecLocKind;
use fpp_codegen::Line;
use fpp_core::Spanned;
use fpp_fpp_writer::locate_defs_writer::LocationSpecifier;
use std::collections::BTreeSet;

/// The `fpp-locate-uses` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-locate-uses",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .value('d', "directory", "<dir>", "base directory")
        .value('i', "imports", FILE_LIST, "files to import")
        .help('h', "help", HELP)
        .optional_arguments("file ...", "files to analyze")
}

fn run(matches: &Matches) -> ToolResult {
    let files = matches.arguments();
    let mut tul = parse_files(files, &matches.values("imports"))?;
    let mut a = Analysis::new();
    check_semantics(&mut a, &mut tul)?;
    // No file argument means standard input, which is one translation unit
    let tul_files = &tul[..files.len().max(1)];
    let used_symbols = UsedSymbols::tu_list(&mut a, tul_files.iter());
    let base_dir = matches.value("directory");
    // A set of lines: an enum and its constants have the same specifier
    let mut lines = BTreeSet::new();
    for symbol in used_symbols.iter() {
        let written = write_used_symbol(&a, base_dir, symbol)?;
        lines.extend(written.iter().map(Line::to_string));
    }
    crate::output::write_stdout(&sorted_lines(lines));
    Ok(())
}

/// Write the location specifier of a used symbol, if the use requires one.
fn write_used_symbol(
    a: &Analysis,
    base_dir: Option<&str>,
    symbol: &Symbol,
) -> Result<Vec<Line>, ToolError> {
    let Some(kind) = spec_loc_kind(symbol)? else {
        return Ok(Vec::new());
    };
    let qualified_name = Analysis::get_qualified_name_from_map(&a.parent_symbol_map, symbol);
    let mut name = qualified_name.to_ident_list();
    if matches!(symbol, Symbol::EnumConstant(_)) {
        // An enumerated constant is located by its enum
        name.pop_back();
    }
    Ok(LocationSpecifier {
        kind,
        name: name.iter().map(String::as_str).collect(),
        is_absolute: false,
        span: symbol.node().span(),
        is_dictionary_def: symbol.is_dictionary_def(),
    }
    .write(base_dir))
}

/// The kind of location specifier to write for a used symbol, or `None` if
/// the use requires no location specifier.
fn spec_loc_kind(symbol: &Symbol) -> Result<Option<SpecLocKind>, ToolError> {
    Ok(match symbol {
        Symbol::AbsType(_)
        | Symbol::AliasType(_)
        | Symbol::ArrayType(_)
        | Symbol::VectorType(_)
        | Symbol::EnumType(_)
        | Symbol::EnumConstant(_)
        | Symbol::StructType(_) => Some(SpecLocKind::Type),
        Symbol::Component(_) => Some(SpecLocKind::Component),
        Symbol::ComponentInstance(_) | Symbol::Topology(_) => Some(SpecLocKind::Instance),
        Symbol::Constant(_) => Some(SpecLocKind::Constant),
        Symbol::Interface(_) => Some(SpecLocKind::Interface),
        Symbol::Port(_) => Some(SpecLocKind::Port),
        Symbol::StateMachine(_) => Some(SpecLocKind::StateMachine),
        Symbol::Template(_) => Some(SpecLocKind::Template),
        // The reference throws these (fpp-locate-uses.scala:88 and :92). No
        // pass enters a module or a system in the map of uses, so no model
        // reaches them; they end the tool as the reference would
        Symbol::Module(_) => return Err(internal_error("use should not be module symbol")),
        Symbol::System(_) => return Err(internal_error("use should not be system symbol")),
        Symbol::TemplateConstantArg { .. }
        | Symbol::TemplateTypeArg { .. }
        | Symbol::TemplateInterfaceArg { .. } => None,
    })
}

fn internal_error(msg: &str) -> ToolError {
    ToolError::UncaughtException(format!("internal error: {msg}"))
}
