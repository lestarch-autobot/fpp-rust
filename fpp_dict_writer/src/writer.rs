//! Writes the JSON dictionaries of the deployment topologies and systems of
//! a model.
//!
//! Ports `codegen/DictionaryJsonWriter/DictionaryJsonWriter.scala`,
//! `ComputeDictionaryFiles.scala` and `DictionaryJsonEncoderState.scala` of
//! the Scala implementation.

use crate::encoder::{DictionaryJsonEncoder, DictionaryMetadata};
use crate::json::{Json, OutOfMemoryError};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::Symbol;
use fpp_ast::{AstNode, ModuleMember, TransUnit};
use fpp_core::{Span, Spanned};
use std::io::Write;
use std::path::{Path, PathBuf};

/// Why the dictionaries could not be written.
#[derive(Debug)]
pub enum DictionaryError {
    /// Two definitions generate a dictionary file of the same name.
    DuplicateJsonFile {
        /// The name of the file.
        file: String,
        /// The location of the second definition.
        loc: Span,
        /// The location of the first definition.
        prev_loc: Span,
    },
    /// A dictionary file could not be opened for writing.
    CannotOpenFile(PathBuf),
    /// A dictionary is too large for the reference to print. The reference
    /// ends with an exception of the Java runtime that nothing catches; this
    /// is the text after `Exception in thread "main" `.
    UncaughtException(String),
}

/// A dictionary to generate.
struct DictionaryFile {
    /// The name of the JSON file.
    name: String,
    /// The location of the definition that the file is generated for.
    loc: Span,
    /// The deployment topology whose dictionary goes into the file.
    topology: Symbol,
}

/// Write the dictionary of every deployment topology and every system
/// defined in `tul` into the directory `dir`. `metadata` gives the versions
/// to record; the deployment name is that of the topology.
pub fn write_dictionaries(
    a: &Analysis,
    dir: &str,
    metadata: &DictionaryMetadata,
    tul: &[TransUnit],
) -> Result<(), DictionaryError> {
    let mut files: Vec<DictionaryFile> = Vec::new();
    for tu in tul {
        compute_dictionary_files(a, &tu.0, &mut files)?;
    }
    files
        .iter()
        .try_for_each(|file| write_dictionary(a, dir, metadata, file))
}

/// Collect the dictionaries to generate for module members, descending into
/// modules and expanded templates, and check that their file names differ.
fn compute_dictionary_files(
    a: &Analysis,
    members: &[ModuleMember],
    files: &mut Vec<DictionaryFile>,
) -> Result<(), DictionaryError> {
    fpp_core::stack::grow(|| {
        for member in members {
            let file = match member {
                ModuleMember::DefModule(module) => {
                    compute_dictionary_files(a, &module.members, files)?;
                    continue;
                }
                ModuleMember::SpecTemplateExpand(expand) => {
                    if let Some(members) = &expand.members {
                        compute_dictionary_files(a, members, files)?;
                    }
                    continue;
                }
                ModuleMember::DefTopology(node) if node.is_deployment => DictionaryFile {
                    name: topology_file_name(&node.name.data),
                    loc: node.span(),
                    topology: definition_symbol(a, node),
                },
                ModuleMember::DefSystem(node) => {
                    let symbol = definition_symbol(a, node);
                    let base_name = a.get_qualified_name(&symbol).replace('.', "_");
                    DictionaryFile {
                        name: system_file_name(&base_name),
                        loc: node.span(),
                        topology: a.use_def_map[&node.topology.id()].clone(),
                    }
                }
                _ => continue,
            };
            if let Some(prev) = files.iter().find(|prev| prev.name == file.name) {
                return Err(DictionaryError::DuplicateJsonFile {
                    file: file.name,
                    loc: file.loc,
                    prev_loc: prev.loc,
                });
            }
            files.push(file);
        }
        Ok(())
    })
}

fn definition_symbol(a: &Analysis, node: &impl AstNode) -> Symbol {
    a.get_symbol(node).expect("a definition has a symbol")
}

/// The name of the JSON file generated for a topology definition.
fn topology_file_name(base_name: &str) -> String {
    format!("{base_name}TopologyDictionary.json")
}

/// The name of the JSON file generated for a system definition.
fn system_file_name(base_name: &str) -> String {
    format!("{base_name}SystemDictionary.json")
}

fn write_dictionary(
    a: &Analysis,
    dir: &str,
    metadata: &DictionaryMetadata,
    file: &DictionaryFile,
) -> Result<(), DictionaryError> {
    let metadata = DictionaryMetadata {
        deployment_name: a.get_qualified_name(&file.topology),
        ..metadata.clone()
    };
    let dictionary = &a.dictionary_map[&file.topology];
    let json = DictionaryJsonEncoder::new(a, dictionary, &metadata).dictionary_as_json();
    let path = Path::new(dir).join(&file.name);
    let cannot_open = |_| DictionaryError::CannotOpenFile(fpp_core::normalize_path(&path));
    match json {
        Ok(json) => write_json_file(&path, &json).map_err(cannot_open),
        Err(OutOfMemoryError(exception)) => {
            // The reference opens the file, which empties it, and then
            // fails to print the dictionary
            std::fs::File::create(&path).map_err(cannot_open)?;
            Err(DictionaryError::UncaughtException(exception))
        }
    }
}

/// Write a JSON value and a line break to a file.
fn write_json_file(path: &Path, json: &Json) -> std::io::Result<()> {
    let mut out = std::io::BufWriter::new(std::fs::File::create(path)?);
    json.write(&mut out)?;
    out.write_all(b"\n")?;
    out.flush()
}
