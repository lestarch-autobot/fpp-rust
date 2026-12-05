//! Writes C++ for component configuration objects
//! (`TopologyCppWriter/TopConfigObjects.scala`).

use super::utils::{Context, get_code_lines_for_phase};
use crate::cpp_writer::phases;
use crate::cpp_writer_state::ident_from_qualified_name;
use crate::utils::{add_banner_comment, wrap_in_namespace, wrap_in_scope};
use fpp_analysis::semantics::{
    ComponentInstance, Direction, InterfaceInstance, PortInstanceIdentifier,
};
use fpp_codegen::{Line, add_blank_postfix, add_blank_prefix, flatten_with_blank_prefix, line};
use std::collections::BTreeMap;

const BANNER_COMMENT: &str = "Component configuration objects";

/// The component that receives each ping port number of a health component.
type PingMap = BTreeMap<i128, ComponentInstance>;

/// The definitions of the configuration objects.
pub fn get_cpp_lines(c: &Context) -> Vec<Line> {
    let ll = wrap_in_config_objects(c, |ci| get_instance_config_object_lines(c, ci));
    add_banner_comment(BANNER_COMMENT, add_blank_prefix(ll))
}

/// The declarations of the built-in configuration objects.
pub fn get_hpp_lines(c: &Context) -> Vec<Line> {
    let ll = wrap_in_config_objects(c, |ci| get_special_code(c, ci, get_ping_declaration_block));
    add_banner_comment(BANNER_COMMENT, add_blank_prefix(ll))
}

/// The configuration objects of an instance, including built-in objects.
pub fn get_instance_config_object_lines(c: &Context, ci: &ComponentInstance) -> Option<Vec<Line>> {
    get_special_code(c, ci, get_ping_entry_block)
        .or_else(|| get_code_lines_for_phase(phases::CONFIG_OBJECTS, ci))
}

fn wrap_in_config_objects(
    c: &Context,
    code: impl Fn(&ComponentInstance) -> Option<Vec<Line>>,
) -> Vec<Line> {
    let namespaces = c
        .instances
        .iter()
        .filter_map(|ci| {
            let ident = ident_from_qualified_name(&ci.qualified_name);
            Some(wrap_in_namespace(&ident, code(ci)?))
        })
        .collect();
    wrap_in_namespace(
        "ConfigObjects",
        add_blank_postfix(flatten_with_blank_prefix(namespaces)),
    )
}

/// The code generated for instances of framework components: the ping
/// entries of `Svc.Health`.
fn get_special_code(
    c: &Context,
    ci: &ComponentInstance,
    block_gen: fn(&PingMap, i128) -> Vec<Line>,
) -> Option<Vec<Line>> {
    match c.get_component_name(ci).as_str() {
        "Svc.Health" => get_health_code(c, ci, block_gen),
        _ => None,
    }
}

fn get_ping_entry_block(map: &PingMap, max_num: i128) -> Vec<Line> {
    let get_entry_lines = |n: i128| {
        let ss = match map.get(&n) {
            // Entry for connected port
            Some(ci) => {
                let ident = ident_from_qualified_name(&ci.qualified_name);
                vec![
                    format!("PingEntries::{ident}::WARN,"),
                    format!("PingEntries::{ident}::FATAL,"),
                    format!("\"{ident}\""),
                ]
            }
            // Dummy entry for unconnected port
            None => vec!["0".to_string(), "0".to_string(), String::new()],
        };
        wrap_in_scope("{", ss.into_iter().map(line).collect(), "},")
    };
    wrap_in_scope(
        "Svc::Health::PingEntry pingEntries[NUM_PING_ENTRIES] = {",
        // Entries are positional, so there is one for each port number up
        // to the maximum, connected or not
        (0..=max_num).flat_map(get_entry_lines).collect(),
        "};",
    )
}

fn get_ping_declaration_block(_map: &PingMap, max_num: i128) -> Vec<Line> {
    let num_entries = max_num + 1;
    vec![
        line("//!< Number of entries in the pingEntryies array"),
        line(format!(
            "constexpr FwSizeType NUM_PING_ENTRIES = {num_entries};"
        )),
        line("//!< Ping entry configuration for Svc::Health"),
        line("extern Svc::Health::PingEntry pingEntries[NUM_PING_ENTRIES];"),
    ]
}

fn get_health_code(
    c: &Context,
    ci: &ComponentInstance,
    block_gen: fn(&PingMap, i128) -> Vec<Line>,
) -> Option<Vec<Line>> {
    let a = &*c.s.a;
    // The reference takes the first match of `portMap.values`, a
    // `Map[Name, PortInstance]` (TopConfigObjects.scala, getHealthCode)
    let ping_out_port = fpp_scala::collections::string_map_values(c.component(ci).port_map())
        .into_iter()
        .find(|pi| a.is_general_port(pi, Direction::Output, "Svc.Ping"))?;
    let pii = PortInstanceIdentifier {
        interface_instance: InterfaceInstance::from_component_instance(ci.clone()),
        port_instance: ping_out_port.clone(),
    };
    let mut map = PingMap::new();
    let mut max_num = 0;
    for connection in c.t.get_connections_from(&pii) {
        let n =
            c.t.get_port_number(&pii.port_instance, &connection)
                .expect("a connection has port numbers");
        let to_instance = connection
            .to
            .port
            .interface_instance
            .get_component_instance_opt()
            .expect("topology connections are flattened");
        map.insert(n, to_instance.clone());
        max_num = max_num.max(n);
    }
    // Without ping connections there are no entries
    (!map.is_empty()).then(|| block_gen(&map, max_num))
}
