//! `fpp-depend`: compute the dependencies of FPP source files.
//!
//! Ports `fpp-depend.scala` of the Scala implementation.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, create_file, parse_files, sorted_lines};
use fpp_analysis::passes::{ComputeDependencies, compute_framework_dependencies};
use fpp_analysis::{Analysis, ExpandSyntaxAndEnterSymbols};
use fpp_ast::TransUnit;
use fpp_core::File;
use fpp_cpp_writer::computed_names::{Expansions, Mode, TestHelperMode, generated_files};
use std::io::Write;

/// The `fpp-depend` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-depend",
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
        .value('d', "direct", "<file>", "write direct dependencies to file")
        .value(
            'f',
            "framework",
            "<file>",
            "write framework dependencies to file",
        )
        .value(
            'g',
            "generated",
            "<file>",
            "write names of generated autocode files to file",
        )
        .value(
            'i',
            "included",
            "<file>",
            "write included dependencies to file",
        )
        .value(
            'm',
            "missing",
            "<file>",
            "write missing dependencies to file",
        )
        .value(
            'u',
            "unit-test",
            "<file>",
            "write names of generated unit test files to file",
        )
        .optional_arguments("file ...", "input files")
}

fn run(matches: &Matches) -> ToolResult {
    let files = matches.arguments();
    let reader = fpp_fs::FsReader {};
    let mut a = Analysis::new();
    a.dictionary_generation = true;
    a.input_file_set = files
        .iter()
        .map(|file| File::get_path(file).to_string_lossy().into_owned())
        .collect();
    let mut tul = parse_files(files, &[])?;
    check(ComputeDependencies::tu_list(&mut a, &reader, &mut tul))?;
    if let Some(file) = matches.value("direct") {
        write_sorted(a.direct_dependency_file_set.iter().cloned(), file)?;
    }
    if let Some(file) = matches.value("framework") {
        // Not sorted alphabetically: the dependencies are in link order
        let dependencies = compute_framework_dependencies(&tul);
        let text: String = dependencies.iter().map(|d| format!("{d}\n")).collect();
        ignore_write_error(write_file(&text, file));
    }
    let generated = matches.value("generated");
    let unit_test = matches.value("unit-test");
    if generated.is_some() || unit_test.is_some() {
        let tul = expand_syntax(&mut a, tul)?;
        if let Some(file) = generated {
            let files = generated_files(Mode::Autocode, &tul, Expansions::Entered)
                .map_err(|_| ToolError::Reported)?;
            ignore_write_error(write_sorted(files, file));
        }
        if let Some(file) = unit_test {
            let mode = Mode::UnitTest(TestHelperMode::new(matches.flag("auto-test-helpers")));
            let files = generated_files(mode, &tul, Expansions::Entered)
                .map_err(|_| ToolError::Reported)?;
            ignore_write_error(write_sorted(files, file));
        }
    }
    if let Some(file) = matches.value("included") {
        write_sorted(a.included_file_set(), file)?;
    }
    if let Some(file) = matches.value("missing") {
        write_sorted(a.missing_dependency_file_set.iter().cloned(), file)?;
    }
    crate::output::write_stdout(&sorted_lines(a.dependency_file_set.iter().cloned()));
    Ok(())
}

/// Expand the syntax of the input translation units, together with the
/// dependency files parsed during the dependency analysis, which define what
/// the input uses. Return the expanded input translation units.
fn expand_syntax(a: &mut Analysis, mut tul: Vec<TransUnit>) -> Result<Vec<TransUnit>, ToolError> {
    let input_len = tul.len();
    // The dependency files in the order of their paths
    tul.extend(std::mem::take(&mut a.dependency_tu_map).into_values());
    check(ExpandSyntaxAndEnterSymbols::tu_list(
        a,
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    tul.truncate(input_len);
    Ok(tul)
}

/// The reference drops the result of writing the files of the options `-f`,
/// `-g` and `-u` (it yields the result instead of binding it), so a file
/// that cannot be written is not an error for them.
fn ignore_write_error(_result: ToolResult) {}

/// Write `lines` to the file named `file_name`, sorted, one per line.
fn write_sorted(lines: impl IntoIterator<Item = String>, file_name: &str) -> ToolResult {
    write_file(&sorted_lines(lines), file_name)
}

fn write_file(text: &str, file_name: &str) -> ToolResult {
    create_file(file_name)?
        .write_all(text.as_bytes())
        .map_err(|_| ToolError::Message(format!("cannot write file {file_name}")))
}
