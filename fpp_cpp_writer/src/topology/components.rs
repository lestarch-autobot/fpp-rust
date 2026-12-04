//! Writes C++ for the topology-dependent component implementation
//! (`TopologyCppWriter/TopComponents.scala`): the functions of the
//! component base classes that, with direct port calls, depend on the
//! connections of the topology.

use super::top_component::TopComponentWriter;
use super::utils::{Context, qualifier};
use crate::cpp_doc::{LinesOutput, Member};
use crate::utils::{
    add_member_comment, lines_member, wrap_in_namespace_lines, wrap_members_in_if_directive,
};
use fpp_analysis::semantics::{Component, ComponentInstance, Connection, Direction};
use fpp_codegen::Line;
use std::collections::BTreeMap;

/// Port number -> connection.
pub type PortNumberMap = BTreeMap<i128, Connection>;

/// Component instance -> port number -> connection.
pub type ComponentInstanceMap = BTreeMap<ComponentInstance, PortNumberMap>;

/// Output port name -> component instance -> port number -> connection.
pub type PortNameMap = BTreeMap<String, ComponentInstanceMap>;

/// Qualified component name -> component and its output ports.
type ComponentMap<'a> = BTreeMap<String, (&'a Component, PortNameMap)>;

/// The members that implement the components for the topology.
pub fn get_members(c: &Context) -> Vec<Member> {
    let members = get_component_map(c)
        .iter()
        .map(|(qualified_name, (component, port_name_map))| {
            get_member_for_component(c, qualified_name, component, port_name_map)
        })
        .collect();
    wrap_members_in_if_directive(
        "#if FW_DIRECT_PORT_CALLS",
        add_member_comment(
            "Topology-dependent component implementation",
            members,
            LinesOutput::Cpp,
            None,
        ),
        LinesOutput::Cpp,
    )
}

fn get_member_for_component(
    c: &Context,
    qualified_name: &str,
    component: &Component,
    port_name_map: &PortNameMap,
) -> Member {
    let writer = TopComponentWriter::new(c, component, port_name_map);
    let mut ll = writer.write_is_connected_fns();
    ll.extend(writer.write_out_fns());
    ll.push(Line::blank());
    let mut member_lines = vec![Line::blank()];
    member_lines.extend(wrap_in_namespace_lines(&qualifier(qualified_name), ll));
    lines_member(member_lines, LinesOutput::Cpp)
}

fn get_component_map<'s>(c: &Context<'s, '_>) -> ComponentMap<'s> {
    let mut map = ComponentMap::new();
    // Add empty entries for all output ports of all instances, so that
    // unconnected ports are represented
    for ci in &c.instances {
        let component = c.component(ci);
        for (port_name, port_instance) in component.port_map() {
            if port_instance.get_direction() == Some(Direction::Output) {
                let (_, port_name_map) = map
                    .entry(c.get_component_name(ci))
                    .or_insert_with(|| (component, PortNameMap::new()));
                port_name_map
                    .entry(port_name.clone())
                    .or_default()
                    .entry(ci.clone())
                    .or_default();
            }
        }
    }
    for connection in c.t.connection_map.values().flatten() {
        let port = &connection.from.port;
        let ci = port
            .interface_instance
            .get_component_instance_opt()
            .expect("topology connections are flattened");
        let port_number = c.t.from_port_number_map[connection];
        let (_, port_name_map) = map
            .get_mut(&c.get_component_name(ci))
            .expect("the component of a connected instance is in the map");
        port_name_map
            .entry(port.port_instance.get_unqualified_name().to_string())
            .or_default()
            .entry(ci.clone())
            .or_default()
            .insert(port_number, connection.clone());
    }
    map
}
