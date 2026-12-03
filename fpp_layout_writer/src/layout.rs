//! Writes the layout files of the topologies of a model.
//!
//! Ports `codegen/LayoutWriter/LayoutWriter.scala` and
//! `LayoutWriterState.scala` of the Scala implementation.

use fpp_analysis::Analysis;
use fpp_analysis::semantics::{Connection, Topology};
use fpp_ast::{DefTopology, ModuleMember, TransUnit};
use fpp_codegen::{Line, line, write_lines};
use std::path::{Path, PathBuf};

/// A layout file that could not be written.
#[derive(Debug, PartialEq, Eq)]
pub struct LayoutError {
    /// The file that could not be opened for writing.
    pub path: PathBuf,
}

/// Write the layout directory of every topology defined in `tul` under the
/// output directory `dir`.
pub fn write_layouts(a: &Analysis, dir: &str, tul: &[TransUnit]) -> Result<(), LayoutError> {
    tul.iter().try_for_each(|tu| write_members(a, dir, &tu.0))
}

/// Visit module members, descending into modules and expanded templates.
fn write_members(a: &Analysis, dir: &str, members: &[ModuleMember]) -> Result<(), LayoutError> {
    for member in members {
        match member {
            ModuleMember::DefModule(module) => write_members(a, dir, &module.members)?,
            ModuleMember::SpecTemplateExpand(expand) => {
                if let Some(members) = &expand.members {
                    write_members(a, dir, members)?
                }
            }
            ModuleMember::DefTopology(topology) => write_topology(a, dir, topology)?,
            _ => {}
        }
    }
    Ok(())
}

/// Write the layout directory of one topology, replacing an existing one.
fn write_topology(a: &Analysis, dir: &str, node: &DefTopology) -> Result<(), LayoutError> {
    let symbol = a
        .get_symbol(node)
        .expect("a topology definition has a symbol");
    let name = a.get_qualified_name(&symbol).replace('.', "_");
    let directory = Path::new(dir).join(topology_directory_name(&name));
    delete_layout_directory(&directory);
    let topology = &a.topology_map[&symbol];
    for (graph_name, connections) in &topology.connection_map {
        let lines = connection_layout_lines(topology, &topology.sort_connections(connections));
        write_lines_to_file(&directory, &connection_graph_file_name(graph_name), &lines)?;
    }
    Ok(())
}

/// The name of the layout directory of a topology.
fn topology_directory_name(base_name: &str) -> String {
    format!("{base_name}Layout")
}

/// The name of the text file of a connection graph.
fn connection_graph_file_name(base_name: &str) -> String {
    format!("{base_name}.txt")
}

/// Delete the files of an existing layout directory and the directory itself,
/// as far as possible: like the reference, failures are ignored, and a
/// directory that still has subdirectories stays.
fn delete_layout_directory(directory: &Path) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        if entry.path().is_file() {
            let _ = std::fs::remove_file(entry.path());
        }
    }
    let _ = std::fs::remove_dir(directory);
}

/// The layout lines of the connections of one graph.
fn connection_layout_lines(topology: &Topology, connections: &[Connection]) -> Vec<Line> {
    let mut lines = Vec::new();
    for c in connections {
        for (endpoint, numbers) in [
            (&c.from, &topology.from_port_number_map),
            (&c.to, &topology.to_port_number_map),
        ] {
            lines.push(line(endpoint.port.interface_instance.unqualified_name()));
            lines.push(line(endpoint.port.port_instance.to_string()));
            lines.push(line(numbers[c].to_string()));
        }
        lines.push(line(""));
    }
    lines
}

/// Write `lines` to the file `file_name` in `directory`, creating the
/// directory first.
fn write_lines_to_file(
    directory: &Path,
    file_name: &str,
    lines: &[Line],
) -> Result<(), LayoutError> {
    let path = directory.join(file_name);
    let error = |_| LayoutError { path: path.clone() };
    std::fs::create_dir_all(directory).map_err(error)?;
    let mut file = std::io::BufWriter::new(std::fs::File::create(&path).map_err(error)?);
    write_lines(&mut file, lines).map_err(error)
}
