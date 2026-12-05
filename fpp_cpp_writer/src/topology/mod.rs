//! Writes C++ for topology definitions and telemetry packet sets.
//!
//! Ports `codegen/CppWriter/TopologyCppWriter/` and
//! `TlmPacketSetCppWriter.scala` of the Scala implementation: this module is
//! `TopologyCppWriter.scala`, with `TopComponentIncludes.scala` and
//! `TopTlmPacketIncludes.scala`.

mod component_instances;
mod components;
mod config_objects;
mod constants;
mod helper_fns;
mod setup_teardown_fns;
mod tlm_packet_set;
mod top_component;
mod utils;

use crate::compute_cpp_files::file_names;
use crate::cpp_doc::{CppDoc, LinesOutput, Member};
use crate::cpp_writer::{CppWriterResult, create_cpp_doc, header_line, write_cpp_doc};
use crate::cpp_writer_state::{CppWriterState, header_string};
use crate::utils::{lines_member, wrap_in_namespaces};
use fpp_analysis::semantics::ComponentInstance;
use fpp_codegen::{Line, line};
use utils::Context;

/// Writes the files of a deployment topology.
pub fn write(s: &mut CppWriterState, def: &fpp_ast::DefTopology) -> CppWriterResult {
    let c = Context::new(s, def);
    c.check_analysis(def)?;
    let cpp_doc = cpp_doc(&c);
    write_cpp_doc(s, &cpp_doc, &[])
}

/// Writes the files of a telemetry packet set of a deployment topology.
pub fn write_tlm_packet_set(
    s: &mut CppWriterState,
    topology: &fpp_ast::DefTopology,
    set: &fpp_ast::SpecTlmPacketSet,
) -> CppWriterResult {
    let topology_symbol = s.a.symbol_map[&topology.node_id].clone();
    let used_symbols = s.a.dictionary_map[&topology_symbol].used_symbol_set.clone();
    let symbol_headers = s.write_include_directives(&used_symbols);
    let cpp_doc = tlm_packet_set::cpp_doc(s, &topology_symbol, set, symbol_headers);
    write_cpp_doc(s, &cpp_doc, &[])
}

fn cpp_doc(c: &Context) -> CppDoc {
    let file_name = file_names::get_topology(c.name);
    let include_guard = c.s.include_guard_from_qualified_name(&c.symbol, &file_name);
    let members = [
        get_include_members(c),
        component_instances::get_members(c),
        get_topology_members(c),
        components::get_members(c),
    ]
    .concat();
    create_cpp_doc(
        &format!("{} topology", c.name),
        &file_name,
        &include_guard,
        members,
        c.s.tool_name.as_deref(),
    )
}

fn get_include_members(c: &Context) -> Vec<Member> {
    let mut strings = get_component_header_strings(c);
    strings.extend(get_tlm_packet_header_strings(c));
    let topology_defs = format!("{}TopologyDefs", c.name);
    strings.push(header_string(
        &c.s.get_include_path(&c.symbol, &topology_defs),
    ));
    strings.sort();
    let mut hpp_lines = vec![Line::blank()];
    hpp_lines.extend(strings.into_iter().map(line));
    let file_name = file_names::get_topology(c.name);
    let cpp_lines = vec![
        Line::blank(),
        header_line(&c.s.get_include_path(&c.symbol, &file_name)),
    ];
    vec![
        lines_member(hpp_lines, LinesOutput::Hpp),
        lines_member(cpp_lines, LinesOutput::Cpp),
    ]
}

/// The include directives for the components of the instances, without
/// duplicates (`TopComponentIncludes`).
fn get_component_header_strings(c: &Context) -> Vec<String> {
    let mut strings: Vec<String> = Vec::new();
    for ci in &c.instances {
        let string = header_string(&get_component_include_path(c, ci));
        if !strings.contains(&string) {
            strings.push(string);
        }
    }
    strings
}

/// The header of the implementation of an instance: the file that the
/// instance names or, by default, `<Component>.hpp` next to the component.
fn get_component_include_path(c: &Context, ci: &ComponentInstance) -> String {
    match &ci.file {
        Some(file) => c.s.get_relative_path(file).to_string_lossy().into_owned(),
        None => {
            let file_name = format!("{}.hpp", c.component(ci).node.name.data);
            c.s.get_neighbor_path(&ci.component_symbol, &file_name)
        }
    }
}

/// The include directives for the telemetry packet sets of the topology
/// (`TopTlmPacketIncludes`).
fn get_tlm_packet_header_strings(c: &Context) -> Vec<String> {
    let dictionary = &c.s.a.dictionary_map[&c.symbol];
    dictionary
        .tlm_packet_set_map
        .values()
        .map(|tps| {
            let tps_name = format!("{}_{}", c.t.get_name(), tps.get_name());
            let file_name = file_names::get_tlm_packet_set(&tps_name);
            header_string(&c.s.get_include_path(&c.symbol, &file_name))
        })
        .collect()
}

fn get_topology_members(c: &Context) -> Vec<Member> {
    let mut hpp_lines = constants::get_lines(c);
    hpp_lines.extend(config_objects::get_hpp_lines(c));
    let (helper_fn_names, helper_fns) = helper_fns::get_members(c);
    let mut defs = vec![
        lines_member(hpp_lines, LinesOutput::Hpp),
        lines_member(config_objects::get_cpp_lines(c), LinesOutput::Cpp),
    ];
    defs.extend(helper_fns);
    defs.extend(setup_teardown_fns::get_members(&helper_fn_names));
    wrap_in_namespaces(&c.namespace_ident_list(), defs)
}
