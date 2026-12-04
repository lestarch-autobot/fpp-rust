//! `fpp-check`: semantic checking of FPP models.

use super::HELP;
use crate::scopt::{Matches, Parser};
use crate::tool::{Tool, ToolError, ToolResult, check, create_file, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_scala::collections::Collection;
use std::io::Write;

/// The `fpp-check` tool.
pub const TOOL: Tool = Tool {
    name: "fpp-check",
    spec,
    run,
};

fn spec() -> Parser {
    Parser::new(TOOL.name, crate::version::version())
        .help('h', "help", HELP)
        .value(
            'u',
            "unconnected",
            "<file>",
            "write unconnected ports to file",
        )
        .optional_arguments("file ...", "input files")
}

fn run(matches: &Matches) -> ToolResult {
    let mut tul = parse_files(matches.arguments(), &[])?;
    let mut analysis = Analysis::new();
    check(CheckSemantics::tu_list(
        &mut analysis,
        fpp_fs::FsReader {},
        &mut tul,
    ))?;
    match matches.value("unconnected") {
        Some(file) => write_unconnected_ports(&analysis, file),
        None => Ok(()),
    }
}

/// Write, for each topology that has unconnected ports, the qualified name of
/// the topology and the sorted qualified names of those ports.
fn write_unconnected_ports(analysis: &Analysis, file_name: &str) -> ToolResult {
    let mut report = String::new();
    // The reference iterates over `a.topologyMap`, a Scala `Map` of the
    // topology symbols (fpp-check.scala, `writeUnconnectedPorts`)
    let mut topologies = Collection::new();
    for symbol in analysis.topology_map.keys() {
        topologies.insert(symbol, symbol.scala_hash());
    }
    for symbol in topologies.into_ordered() {
        let topology = &analysis.topology_map[symbol];
        if topology.unconnected_port_set.is_empty() {
            continue;
        }
        let mut ports: Vec<String> = topology
            .unconnected_port_set
            .iter()
            .map(|port| port.qualified_name())
            .collect();
        ports.sort();
        report.push_str(&format!(
            "Topology {}:\n",
            analysis.get_qualified_name(symbol)
        ));
        for port in ports {
            report.push_str(&format!("  {port}\n"));
        }
        report.push('\n');
    }
    create_file(file_name)?
        .write_all(report.as_bytes())
        .map_err(|_| ToolError::Message(format!("cannot open file {file_name}")))
}
