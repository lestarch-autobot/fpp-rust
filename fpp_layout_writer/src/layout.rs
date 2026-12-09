//! Writes the layout files of the topologies of a model.
//!
//! Ports `codegen/LayoutWriter/LayoutWriter.scala` and
//! `LayoutWriterState.scala` of the Scala implementation.

use crate::java_files::{self, JavaException};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::{Connection, Topology};
use fpp_ast::{DefTopology, ModuleMember, TransUnit};
use fpp_codegen::{Line, line, write_lines};
use fpp_scala::collections::collection_order;
use fpp_scala::hash::string_hash;

/// Why the layouts could not be written.
#[derive(Debug, PartialEq, Eq)]
pub enum LayoutError {
    /// The uncaught Java exception that ends the reference where a layout
    /// directory cannot be listed or created: its class and its message,
    /// e.g. `java.nio.file.FileAlreadyExistsException: ./TLayout`.
    UncaughtException(String),
    /// The analysis lacks what the semantic checks guarantee (see the
    /// invariant in the crate documentation): the guarantee that is broken.
    Internal(String),
}

impl From<JavaException> for LayoutError {
    fn from(exception: JavaException) -> Self {
        LayoutError::UncaughtException(exception.0)
    }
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
    let internal =
        |guarantee: &str| LayoutError::Internal(format!("{guarantee}: {}", node.name.data));
    let symbol = a
        .get_symbol(node)
        .ok_or_else(|| internal("a topology definition has a symbol"))?;
    let name = a.get_qualified_name(&symbol).replace('.', "_");
    let directory_name = topology_directory_name(&name);
    // The reference names the directory to delete by concatenation and the
    // directory to write by `Paths.get`, which differ for the directory ""
    delete_layout_directory(&format!("{dir}/{directory_name}"))?;
    let topology = a
        .topology_map
        .get(&symbol)
        .ok_or_else(|| internal("a checked topology is in the topology map"))?;
    // The connection map is a Scala hashed map (LayoutWriter.scala:39). Its
    // order shows where two graph names are one file (`G` and `g` on a file
    // system that ignores case): the file has the name of the graph that is
    // written first and the content of the one that is written last
    let graphs = collection_order(topology.connection_map.iter().collect(), |(name, _)| {
        string_hash(name)
    });
    for (graph_name, connections) in graphs {
        let connections: Vec<Connection> = connections.iter().cloned().collect();
        let sorted = topology.sort_connections(&connections);
        let lines = connection_layout_lines(topology, &sorted)?;
        let file_name = connection_graph_file_name(graph_name);
        write_lines_to_file(dir, &directory_name, &file_name, &lines)?;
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
/// as far as possible: like the reference, failures to delete are ignored,
/// and a directory that still has subdirectories stays. If the directory is
/// a symbolic link, the files of its target are deleted and then the link,
/// not the target, as `java.io.File.delete` does. A directory that exists
/// and cannot be listed ends the reference with an exception.
///
/// The reference does this through `java.io.File`, which keeps a name as a
/// string and encodes it in the character set of the locale
/// (`fpp_core::os_path`): a character of `directory` that the set does not
/// have is a question mark. A file whose name the runtime cannot read is,
/// to the reference, a file of another name (the one that the decoded name
/// encodes to), which mostly does not exist: the file stays, and the
/// directory with it.
fn delete_layout_directory(directory: &str) -> Result<(), LayoutError> {
    let os_directory = fpp_core::os_path(directory);
    let directory_path = os_directory.as_path();
    if !directory_path.is_dir() {
        return Ok(());
    }
    let entries =
        std::fs::read_dir(directory_path).map_err(|_| java_files::list_files_is_null())?;
    for entry in entries.flatten() {
        // `File.listFiles`: the name as the runtime reads it, below the
        // directory; the file that this names to the operating system
        let name = fpp_core::native_name(&entry.file_name());
        let file = fpp_core::os_path(format!("{directory}/{name}"));
        if file.is_file() {
            // `File.delete` reports a failure by returning false, which
            // the reference ignores (LayoutWriter.scala): the file stays
            let _ = std::fs::remove_file(file);
        }
    }
    // Ignored like the result of `File.delete` in the reference: a directory
    // that is not empty (a file could not be deleted, or it holds
    // directories) stays
    let _ = if directory_path.is_symlink() {
        std::fs::remove_file(directory_path)
    } else {
        std::fs::remove_dir(directory_path)
    };
    Ok(())
}

/// The layout lines of the connections of one graph.
fn connection_layout_lines(
    topology: &Topology,
    connections: &[Connection],
) -> Result<Vec<Line>, LayoutError> {
    let mut lines = Vec::new();
    for c in connections {
        for (endpoint, numbers) in [
            (&c.from, &topology.from_port_number_map),
            (&c.to, &topology.to_port_number_map),
        ] {
            let number = numbers.get(c).ok_or_else(|| {
                LayoutError::Internal(format!(
                    "a connection of a checked topology has port numbers: {}",
                    endpoint.port.port_instance
                ))
            })?;
            lines.push(line(endpoint.port.interface_instance.unqualified_name()));
            lines.push(line(endpoint.port.port_instance.to_string()));
            lines.push(line(number.to_string()));
        }
        lines.push(line(""));
    }
    Ok(lines)
}

/// Write `lines` to the file `file_name` in the directory `directory_name`
/// of the output directory `dir`, creating the directory first.
///
/// Like the reference, a file that cannot be opened or written (for example
/// because a directory has its name) is skipped silently, and the remaining
/// files are still written. Only a directory that cannot be created is an
/// error. The file is opened through the path as given, the directory is
/// created through its normalized path (see
/// [`java_files::create_directories`]): the two differ if a `..` of `dir`
/// follows a name that does not exist, and then no file is written.
fn write_lines_to_file(
    dir: &str,
    directory_name: &str,
    file_name: &str,
    lines: &[Line],
) -> Result<(), LayoutError> {
    let directory = java_files::path_of(&[dir, directory_name]);
    // `Paths.get(dir, directoryName)` of the reference
    if !fpp_core::is_native_path(&directory) {
        let exception = fpp_core::invalid_path_exception(&directory);
        return Err(JavaException(exception).into());
    }
    java_files::create_directories(&directory)?;
    let path = java_files::path_of(&[dir, directory_name, file_name]);
    // A file that cannot be opened is skipped on purpose: `file.openWrite()`
    // of the reference gives the error as a value, which `writeLinesToFile`
    // (LayoutWriter.scala) drops, and the next graph is written
    if let Ok(file) = std::fs::File::create(fpp_core::os_path(path)) {
        // The reference writes through a `PrintWriter`, which records an
        // error instead of throwing it, and never asks for it
        let _ = write_lines(&mut std::io::BufWriter::new(file), lines);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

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
        let dir = scratch("write").join("a");
        let dir_name = dir.to_str().unwrap();
        write_lines_to_file(dir_name, "TLayout", "G.txt", &[line("x"), line("")]).expect("written");
        let file = dir.join("TLayout").join("G.txt");
        assert_eq!(std::fs::read_to_string(file).unwrap(), "x\n\n");
    }

    #[test]
    fn skips_a_file_that_cannot_be_opened() {
        let dir = scratch("skip");
        std::fs::create_dir_all(dir.join("TLayout").join("G.txt")).unwrap();
        let dir_name = dir.to_str().unwrap();
        assert_eq!(
            write_lines_to_file(dir_name, "TLayout", "G.txt", &[line("x")]),
            Ok(())
        );
        assert!(dir.join("TLayout").join("G.txt").is_dir());
    }

    #[test]
    fn writes_no_file_through_a_missing_directory_before_dot_dot() {
        let dir = scratch("dotdot");
        let dir_name = format!("{}/missing/../q", dir.display());
        assert_eq!(
            write_lines_to_file(&dir_name, "TLayout", "G.txt", &[line("x")]),
            Ok(())
        );
        assert!(dir.join("q").join("TLayout").is_dir());
        assert!(!dir.join("q").join("TLayout").join("G.txt").exists());
        assert!(!dir.join("missing").exists());
    }

    #[test]
    fn reports_a_directory_that_cannot_be_created() {
        let dir = scratch("blocked");
        std::fs::write(dir.join("TLayout"), "a file").unwrap();
        let dir_name = dir.to_str().unwrap();
        let exception = format!("java.nio.file.FileAlreadyExistsException: {dir_name}/TLayout");
        assert_eq!(
            write_lines_to_file(dir_name, "TLayout", "G.txt", &[]),
            Err(LayoutError::UncaughtException(exception))
        );
    }

    #[cfg(unix)]
    #[test]
    fn reports_a_directory_that_cannot_be_listed() {
        use std::os::unix::fs::PermissionsExt;
        let dir = scratch("unreadable").join("TLayout");
        std::fs::create_dir(&dir).unwrap();
        std::fs::set_permissions(&dir, std::fs::Permissions::from_mode(0o333)).unwrap();
        // The superuser may read anything: nothing to test then
        if std::fs::read_dir(&dir).is_err() {
            let error = delete_layout_directory(dir.to_str().unwrap()).unwrap_err();
            assert!(matches!(
                error,
                LayoutError::UncaughtException(exception)
                    if exception.starts_with("java.lang.NullPointerException: ")
            ));
            assert!(dir.is_dir());
        }
        std::fs::set_permissions(&dir, std::fs::Permissions::from_mode(0o755)).unwrap();
    }

    #[test]
    fn deletes_files_and_keeps_a_directory_with_subdirectories() {
        let dir = scratch("delete");
        let (plain, nested) = (dir.join("ALayout"), dir.join("BLayout"));
        std::fs::create_dir_all(&plain).unwrap();
        std::fs::create_dir_all(nested.join("sub")).unwrap();
        std::fs::write(plain.join("old.txt"), "").unwrap();
        std::fs::write(nested.join("old.txt"), "").unwrap();
        for directory in [&plain, &nested, &dir.join("missing")] {
            assert_eq!(delete_layout_directory(directory.to_str().unwrap()), Ok(()));
        }
        assert!(!plain.exists());
        assert!(nested.join("sub").is_dir());
        assert!(!nested.join("old.txt").exists());
    }
}

#[cfg(test)]
mod invariant_tests {
    use super::*;

    /// A topology that the analysis has not seen breaks the invariant of
    /// the generator: an error, not a panic
    #[test]
    fn a_topology_without_a_symbol_is_an_internal_error() {
        let mut diagnostics = vec![];
        let mut context =
            fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
        let error = fpp_core::run(&mut context, || {
            let file = fpp_core::SourceFile::new("t.fpp", "topology T {}".to_string());
            let tul = [fpp_parser::parse(file, |parser| parser.trans_unit(), None)];
            write_layouts(&Analysis::new(), "/nonexistent", &tul).unwrap_err()
        });
        assert_eq!(
            error,
            LayoutError::Internal("a topology definition has a symbol: T".into())
        );
    }
}
