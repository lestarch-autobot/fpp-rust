//! Writes the layout files of the topologies of a model.
//!
//! Ports `codegen/LayoutWriter/LayoutWriter.scala` and
//! `LayoutWriterState.scala` of the Scala implementation.

use fpp_analysis::Analysis;
use fpp_analysis::semantics::{Connection, Topology};
use fpp_ast::{DefTopology, ModuleMember, TransUnit};
use fpp_codegen::{Line, line, write_lines};
use std::path::{Path, PathBuf};

/// A layout file whose directory could not be created.
#[derive(Debug, PartialEq, Eq)]
pub struct LayoutError {
    /// The file that could not be written.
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
/// The topology has a symbol and an entry in the topology map (see the
/// invariant in the crate documentation).
fn write_topology(a: &Analysis, dir: &str, node: &DefTopology) -> Result<(), LayoutError> {
    let symbol = a
        .get_symbol(node)
        .expect("a topology definition has a symbol");
    let name = a.get_qualified_name(&symbol).replace('.', "_");
    let directory = Path::new(dir).join(topology_directory_name(&name));
    delete_layout_directory(&directory);
    let topology = &a.topology_map[&symbol];
    for (graph_name, connections) in &topology.connection_map {
        let connections: Vec<Connection> = connections.iter().cloned().collect();
        let sorted = topology.sort_connections(&connections);
        let lines = connection_layout_lines(topology, &sorted);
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
/// directory that still has subdirectories stays. If the directory is a
/// symbolic link, the files of its target are deleted and then the link, not
/// the target, as `java.io.File.delete` does.
fn delete_layout_directory(directory: &Path) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        if entry.path().is_file() {
            let _ = std::fs::remove_file(entry.path());
        }
    }
    let _ = if directory.is_symlink() {
        std::fs::remove_file(directory)
    } else {
        std::fs::remove_dir(directory)
    };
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
///
/// Like the reference, a file that cannot be opened or written (for example
/// because a directory has its name) is skipped silently, and the remaining
/// files are still written. Only a directory that cannot be created is an
/// error; the reference dies there with an uncaught Java exception.
fn write_lines_to_file(
    directory: &Path,
    file_name: &str,
    lines: &[Line],
) -> Result<(), LayoutError> {
    std::fs::create_dir_all(directory).map_err(|_| LayoutError {
        path: directory.join(file_name),
    })?;
    if let Ok(file) = std::fs::File::create(directory.join(file_name)) {
        let _ = write_lines(&mut std::io::BufWriter::new(file), lines);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A fresh scratch directory for one test.
    fn scratch(test: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("fpp-layout-{}-{test}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).expect("scratch directory");
        dir
    }

    #[test]
    fn names_follow_the_reference() {
        assert_eq!(topology_directory_name("M_T"), "M_TLayout");
        assert_eq!(connection_graph_file_name("Graph"), "Graph.txt");
    }

    #[test]
    fn writes_lines_and_creates_the_directory() {
        let dir = scratch("write").join("a").join("TLayout");
        write_lines_to_file(&dir, "G.txt", &[line("x"), line("")]).expect("written");
        assert_eq!(std::fs::read_to_string(dir.join("G.txt")).unwrap(), "x\n\n");
    }

    #[test]
    fn skips_a_file_that_cannot_be_opened() {
        let dir = scratch("skip");
        std::fs::create_dir(dir.join("G.txt")).unwrap();
        assert_eq!(write_lines_to_file(&dir, "G.txt", &[line("x")]), Ok(()));
        assert!(dir.join("G.txt").is_dir());
    }

    #[test]
    fn reports_a_directory_that_cannot_be_created() {
        let dir = scratch("blocked").join("TLayout");
        std::fs::write(&dir, "a file").unwrap();
        let path = dir.join("G.txt");
        assert_eq!(
            write_lines_to_file(&dir, "G.txt", &[]),
            Err(LayoutError { path })
        );
    }

    #[test]
    fn deletes_files_and_keeps_a_directory_with_subdirectories() {
        let dir = scratch("delete");
        let (plain, nested) = (dir.join("ALayout"), dir.join("BLayout"));
        std::fs::create_dir_all(&plain).unwrap();
        std::fs::create_dir_all(nested.join("sub")).unwrap();
        std::fs::write(plain.join("old.txt"), "").unwrap();
        std::fs::write(nested.join("old.txt"), "").unwrap();
        delete_layout_directory(&plain);
        delete_layout_directory(&nested);
        delete_layout_directory(&dir.join("missing"));
        assert!(!plain.exists());
        assert!(nested.join("sub").is_dir());
        assert!(!nested.join("old.txt").exists());
    }
}
