//! `fpp-from-xml`: convert older F Prime XML files to FPP files.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult};
use fpp_xml_fpp_writer::{xml, xml_fpp_writer};
use std::io::{BufWriter, Write};

/// The `fpp-from-xml` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-from-xml",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .help('h', "help", HELP)
        .required_arguments("file ...", "files to translate")
}

fn run(matches: &Matches) -> ToolResult {
    // As in the reference, the files are translated last to first
    let files = matches
        .arguments()
        .iter()
        .rev()
        .map(|file| parse_xml_file(file))
        .collect::<Result<Vec<_>, _>>()?;
    let lines = xml_fpp_writer::write_file_list(&files).map_err(|error| match error {
        xml_fpp_writer::Error::Semantic { file, message } => ToolError::Xml { file, message },
        xml_fpp_writer::Error::UncaughtException(exception) => {
            ToolError::UncaughtException(exception)
        }
    })?;
    write_stdout(&lines)
}

/// Write `lines` to standard output, in blocks: a translation may have
/// hundreds of thousands of lines.
fn write_stdout(lines: &[fpp_codegen::Line]) -> ToolResult {
    let mut out = BufWriter::new(crate::output::stdout());
    fpp_codegen::write_lines(&mut out, lines)
        .and_then(|()| out.flush())
        .map_err(|error| ToolError::Message(format!("cannot write standard output: {error}")))
}

/// Reads the XML file `file`. An error has the text of the Java exception
/// that the reference reports.
fn parse_xml_file(file: &str) -> Result<xml_fpp_writer::File, ToolError> {
    let path = fpp_core::File::get_path(file)
        .to_string_lossy()
        .into_owned();
    let error = |message: String| ToolError::Xml {
        file: path.clone(),
        message,
    };
    let os_path = fpp_core::os_path(&path);
    let is_directory = os_path.is_dir();
    let bytes = if is_directory {
        directory_listing(&os_path)
    } else {
        std::fs::read(&os_path)
    };
    let bytes = bytes.map_err(|e| {
        let reason = os_error_text(&e);
        error(format!("java.io.FileNotFoundException: {path} ({reason})"))
    })?;
    let system_id = system_id(&path, is_directory);
    let elem = xml::read(&bytes).map_err(|e| error(e.exception(&system_id)))?;
    Ok(xml_fpp_writer::File::new(path, elem))
}

/// The text of the operating system for `error`, as the Java runtime
/// reports it: the description without the error number.
fn os_error_text(error: &std::io::Error) -> String {
    let text = error.to_string();
    match text.rsplit_once(" (os error ") {
        Some((description, _)) => description.to_string(),
        None => text,
    }
}

/// What the Java runtime reads from the URL of a directory: the names of its
/// entries, one per line, in the order of the collator of the locale (here
/// the root locale and English); names that it does not tell apart are in
/// byte order (in the reference: the order in which the system lists them).
fn directory_listing(path: &std::path::Path) -> std::io::Result<Vec<u8>> {
    let mut names = std::fs::read_dir(path)?
        .map(|entry| Ok(fpp_core::native_name(&entry?.file_name())))
        .collect::<std::io::Result<Vec<_>>>()?;
    names.sort();
    let collator = fpp_xml_fpp_writer::collator::Collator::new();
    names.sort_by(|first, second| collator.compare(first, second));
    Ok(names
        .iter()
        .flat_map(|name| format!("{name}\n").into_bytes())
        .collect())
}

/// The system identifier of a document: the URI that `java.io.File.toURI`
/// makes of its absolute path.
fn system_id(path: &str, is_directory: bool) -> String {
    let mut uri = String::from("file:");
    for c in path.chars() {
        let legal = if c.is_ascii() {
            c.is_ascii_alphanumeric() || "_-!.~'()*,;:$&+=/@".contains(c)
        } else {
            !c.is_control() && !c.is_whitespace()
        };
        if legal {
            uri.push(c);
        } else {
            let mut buffer = [0; 4];
            for byte in c.encode_utf8(&mut buffer).bytes() {
                uri.push_str(&format!("%{byte:02X}"));
            }
        }
    }
    if is_directory && !uri.ends_with('/') {
        uri.push('/');
    }
    uri
}
