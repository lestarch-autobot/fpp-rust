//! `fpp-to-dict`: write JSON dictionaries for F Prime topologies.
//!
//! Ports `tools/fpp/src/main/scala/fpp-to-dict.scala` of the Scala
//! implementation.

use super::{FILE_LIST, HELP};
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::{Diagnostic, Level};
use fpp_dict_writer::{DictionaryError, DictionaryMetadata, write_dictionaries};

/// The version of the dictionary specification that the dictionaries follow.
const DICTIONARY_SPEC_VERSION: &str = "1.0.0";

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

fn run(matches: &Matches) -> ToolResult {
    let files = matches.arguments();
    let mut tul = parse_files(files, &matches.values("imports"))?;
    let mut analysis = Analysis::new();
    analysis.dictionary_generation = true;
    check(CheckSemantics::tu_list(
        &mut analysis,
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    let metadata = DictionaryMetadata {
        deployment_name: String::new(),
        project_version: matches.value("projectVersion").unwrap_or("").to_string(),
        framework_version: matches.value("frameworkVersion").unwrap_or("").to_string(),
        library_versions: matches.values("libraryVersions"),
        dictionary_spec_version: DICTIONARY_SPEC_VERSION.to_string(),
    };
    let dir = matches.value("directory").unwrap_or(".");
    let input_tul = &tul[..files.len().max(1)];
    write_dictionaries(&analysis, dir, &metadata, input_tul).map_err(|error| match error {
        DictionaryError::DuplicateJsonFile {
            file,
            loc,
            prev_loc,
        } => {
            Diagnostic::new(loc, Level::Error, format!("duplicate JSON file {file}"))
                .span_note(prev_loc, "previous file would be generated here")
                .emit();
            ToolError::Reported
        }
        DictionaryError::CannotOpenFile(path) => {
            ToolError::Message(format!("cannot open file {}", path.display()))
        }
        DictionaryError::UncaughtException(exception) => ToolError::UncaughtException(exception),
        DictionaryError::Internal(guarantee) => {
            ToolError::Message(format!("internal error: {guarantee}"))
        }
    })
}
