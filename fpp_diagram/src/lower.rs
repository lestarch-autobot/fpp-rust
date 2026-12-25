//! Lowering from [`fpp_analysis::Analysis`] into the framework-agnostic diagram
//! [`crate::ir`].
//!
//! This is the single analysis-consuming step. It reads the already-resolved
//! semantic model (components, instances, resolved connections with port
//! numbering) and produces an [`ir::Diagram`]. It performs no layout and knows
//! nothing about any rendering framework.

use crate::ir::{self, Diagram, DiagramKind, Edge, Node, Port};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::{
    Component, ComponentInstance, Connection, Direction as SemDirection, GeneralKind,
    InterfaceInstance, PortInstance, PortInstanceType, Symbol, SymbolInterface, Topology,
};
use std::collections::BTreeSet;

/// Errors that can occur while lowering an element to a diagram.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum LowerError {
    /// No element with the requested name and kind was found in the analysis.
    NotFound { kind: DiagramKind, name: String },
    /// The requested connection group does not exist in the topology.
    UnknownConnectionGroup { topology: String, group: String },
    /// The element has an error that leaves its analysis incomplete.
    Incomplete { kind: DiagramKind, name: String },
    /// The element is one that the reference checks but generates no code
    /// for: `reason` is the internal error its generator ends with.
    Invalid {
        kind: DiagramKind,
        name: String,
        reason: String,
    },
    /// The diagram would draw more than [`PORT_INDEX_CAP`] ports.
    TooManyPorts {
        kind: DiagramKind,
        name: String,
        ports: i128,
    },
}

/// The most ports that a diagram draws. A port array is drawn as one port
/// per index, so that each connection ends at the port it names, and the
/// size of a port array is a number of the model (as large as 2^31 - 1): a
/// diagram with more ports is refused before any of them is made
/// (`docs/MODEL-SIZES.md`).
pub const PORT_INDEX_CAP: i128 = 1 << 16;

impl std::fmt::Display for LowerError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            LowerError::NotFound { kind, name } => {
                write!(f, "no {kind:?} named `{name}` found in analysis")
            }
            LowerError::Incomplete { kind, name } => {
                write!(f, "{kind:?} `{name}` has errors: it has no diagram")
            }
            LowerError::Invalid { kind, name, reason } => {
                write!(f, "{kind:?} `{name}` has no diagram: {reason}")
            }
            LowerError::TooManyPorts { kind, name, ports } => write!(
                f,
                "{kind:?} `{name}` has {ports} ports with every port array counted by its size: \
                 a diagram draws at most {PORT_INDEX_CAP}"
            ),
            LowerError::UnknownConnectionGroup { topology, group } => {
                write!(f, "topology `{topology}` has no connection group `{group}`")
            }
        }
    }
}

impl std::error::Error for LowerError {}

/// Lower a component definition (by fully qualified name) into a diagram.
pub fn lower_component(a: &Analysis, name: &str) -> Result<Diagram, LowerError> {
    let component = find_component(a, name).ok_or_else(|| LowerError::NotFound {
        kind: DiagramKind::Component,
        name: name.to_string(),
    })?;

    let qualified_name = a.get_qualified_name(&component.symbol);
    if !a.has_all_of(&component.symbol) {
        return Err(LowerError::Incomplete {
            kind: DiagramKind::Component,
            name: qualified_name,
        });
    }
    check_port_count(DiagramKind::Component, &qualified_name, [component])?;
    let node = component_def_node(a, component, &qualified_name);

    Ok(Diagram {
        kind: DiagramKind::Component,
        name: qualified_name,
        nodes: vec![node],
        edges: vec![],
    })
}

/// Lower a topology (by fully qualified name) into a diagram of its component
/// instances and all their connections.
pub fn lower_topology(a: &Analysis, name: &str) -> Result<Diagram, LowerError> {
    let topology = find_topology(a, name).ok_or_else(|| LowerError::NotFound {
        kind: DiagramKind::Topology,
        name: name.to_string(),
    })?;

    if !a.has_all_of_topology(topology) {
        return Err(LowerError::Incomplete {
            kind: DiagramKind::Topology,
            name: topology.qualified_name.clone(),
        });
    }
    let instances: Vec<ComponentInstance> = topology.component_instance_map().into_keys().collect();
    check_port_count(
        DiagramKind::Topology,
        &topology.qualified_name,
        instances
            .iter()
            .filter_map(|ci| a.component_map.get(&ci.component_symbol)),
    )?;
    let nodes = instance_nodes(a, &instances);
    let edges = topology_edges(a, topology, None);

    Ok(Diagram {
        kind: DiagramKind::Topology,
        name: topology.qualified_name.clone(),
        nodes,
        edges,
    })
}

/// Lower a single named connection group within a topology into a diagram.
///
/// Only the instances participating in the group's connections are included.
pub fn lower_connection_group(
    a: &Analysis,
    topology_name: &str,
    group: &str,
) -> Result<Diagram, LowerError> {
    let topology = find_topology(a, topology_name).ok_or_else(|| LowerError::NotFound {
        kind: DiagramKind::ConnectionGroup,
        name: topology_name.to_string(),
    })?;

    if !a.has_all_of_topology(topology) {
        return Err(LowerError::Incomplete {
            kind: DiagramKind::ConnectionGroup,
            name: topology.qualified_name.clone(),
        });
    }
    // A group without connections is in the definition only
    let is_defined = |graphs: &[fpp_ast::SpecDirectConnectionGraph]| {
        graphs.iter().any(|graph| graph.name.data == group)
    };
    if !topology.connection_map.contains_key(group) && !is_defined(&topology.raw_direct_graphs) {
        return Err(LowerError::UnknownConnectionGroup {
            topology: topology.qualified_name.clone(),
            group: group.to_string(),
        });
    }

    let edges = topology_edges(a, topology, Some(group));

    // Keep only the instance nodes that participate in this group.
    let used_nodes: rustc_hash::FxHashSet<&str> = edges
        .iter()
        .flat_map(|e| [Port::node_id(&e.from_port), Port::node_id(&e.to_port)])
        .collect();

    let instances: Vec<ComponentInstance> = topology
        .component_instance_map()
        .into_keys()
        .filter(|ci| used_nodes.contains(ci.qualified_name.as_str()))
        .collect();
    let name = format!("{}.{}", topology.qualified_name, group);
    check_port_count(
        DiagramKind::ConnectionGroup,
        &name,
        instances
            .iter()
            .filter_map(|ci| a.component_map.get(&ci.component_symbol)),
    )?;
    let nodes = instance_nodes(a, &instances);

    Ok(Diagram {
        kind: DiagramKind::ConnectionGroup,
        name,
        nodes,
        edges,
    })
}

// --- node construction ------------------------------------------------------

/// Build the single node for a component-definition diagram.
fn component_def_node(a: &Analysis, component: &Component, qualified_name: &str) -> Node {
    Node {
        id: qualified_name.to_string(),
        name: component.symbol.name().data.clone(),
        qualified_name: qualified_name.to_string(),
        class_name: None,
        kind: (&component.node.kind).into(),
        ports: component_ports(a, component, qualified_name),
    }
}

/// Build nodes for component instances of a topology.
fn instance_nodes(a: &Analysis, instances: &[ComponentInstance]) -> Vec<Node> {
    instances
        .iter()
        .filter_map(|ci| instance_node(a, ci))
        .collect()
}

/// The number of ports that the nodes of `components` have together, one
/// per index of a port array: an error above [`PORT_INDEX_CAP`]. Nothing is
/// allocated to count them.
fn check_port_count<'a>(
    kind: DiagramKind,
    name: &str,
    components: impl IntoIterator<Item = &'a Component>,
) -> Result<(), LowerError> {
    let ports: i128 = components
        .into_iter()
        .flat_map(|component| component.port_map().values())
        .map(|pi| pi.get_array_size().max(1))
        .fold(0, i128::saturating_add);
    if ports > PORT_INDEX_CAP {
        return Err(LowerError::TooManyPorts {
            kind,
            name: name.to_string(),
            ports,
        });
    }
    Ok(())
}

/// Build a node for a single component instance, or `None` if its component is
/// unresolved.
fn instance_node(a: &Analysis, ci: &ComponentInstance) -> Option<Node> {
    let component = a.component_map.get(&ci.component_symbol)?;
    Some(Node {
        id: ci.qualified_name.clone(),
        name: ci.get_unqualified_name().to_string(),
        qualified_name: ci.qualified_name.clone(),
        class_name: Some(a.get_qualified_name(&component.symbol)),
        kind: (&component.node.kind).into(),
        ports: component_ports(a, component, &ci.qualified_name),
    })
}

/// Expand all of a component's port instances into per-index [`Port`]s, owned by
/// the node identified by `node_id`.
fn component_ports(a: &Analysis, component: &Component, node_id: &str) -> Vec<Port> {
    let mut ports: Vec<Port> = component
        .port_map()
        .values()
        .flat_map(|pi| expand_port(a, node_id, pi))
        .collect();
    // Deterministic order: by port name, then array index.
    ports.sort_by(|x, y| x.name.cmp(&y.name).then(x.index.cmp(&y.index)));
    ports
}

/// Expand one port instance into one [`Port`] per array index.
fn expand_port(a: &Analysis, node_id: &str, pi: &PortInstance) -> Vec<Port> {
    let name = pi.get_unqualified_name().to_string();
    let direction = match pi.get_direction() {
        Some(SemDirection::Output) => ir::Direction::Output,
        // Internal ports have no direction; treat as input for placement.
        Some(SemDirection::Input) | None => ir::Direction::Input,
    };
    let kind = port_kind(pi);
    let type_name = match pi.get_type() {
        Some(PortInstanceType::DefPort(def)) => {
            Some(a.get_qualified_name(&Symbol::Port(def.clone())))
        }
        Some(PortInstanceType::Serial) | None => None,
    };
    let array_size = pi.get_array_size().max(1);

    (0..array_size)
        .map(|index| {
            let label = if array_size > 1 {
                format!("{name}[{index}]")
            } else {
                name.clone()
            };
            Port {
                id: Port::make_id(node_id, &name, index),
                name: name.clone(),
                label,
                direction,
                kind: kind.clone(),
                index,
                array_size,
                type_name: type_name.clone(),
            }
        })
        .collect()
}

/// Classify a port instance into a rendering-relevant [`ir::PortKind`].
fn port_kind(pi: &PortInstance) -> ir::PortKind {
    match pi {
        PortInstance::General(pi) => match pi.kind {
            GeneralKind::AsyncInput { .. } => ir::PortKind::Async,
            GeneralKind::GuardedInput => ir::PortKind::Guarded,
            GeneralKind::SyncInput => ir::PortKind::Sync,
            GeneralKind::Output => ir::PortKind::Output,
        },
        PortInstance::Special(pi) => ir::PortKind::Special(pi.node.kind.to_string()),
        PortInstance::Internal(_) => ir::PortKind::Internal,
        PortInstance::Topology(pi) => port_kind(&pi.underlying_port),
    }
}

// --- edge construction ------------------------------------------------------

/// Build edges for a topology. When `only_group` is `Some`, only connections in
/// that named graph are included; otherwise all connections are included.
///
/// The graphs come out by name and each graph's edges in source order, so
/// `{graph}#connection#0` is the graph's first written connection. The lists of
/// [`Topology::connection_map`] are not in source order: each holds the most
/// recently added connection first, and resolution re-adds the direct
/// connections before it adds the imported and the pattern ones. So the
/// connections are sorted by location.
///
/// The connections of one pattern share the pattern's location, and they keep
/// the order the pattern generated them in. A topology adds the connections of
/// its own patterns one at a time, so its list holds them newest first. It
/// imports the connections of another topology by walking that topology's
/// local list, which is newest first, so its own list holds them oldest first.
fn topology_edges(a: &Analysis, topology: &Topology, only_group: Option<&str>) -> Vec<Edge> {
    let mut edges = Vec::new();
    // The graphs by name. The order of `connection_map` is the order in
    // which the analysis met the graphs, which follows the order of the
    // files it was given: the language server (the files of the project)
    // and `fpp-diagram` (one file and the located ones) then differed.
    let mut graphs: Vec<_> = topology.connection_map.iter().collect();
    graphs.sort_by_key(|(name, _)| *name);
    for (graph_name, connections) in graphs {
        if let Some(group) = only_group
            && group != graph_name
        {
            continue;
        }
        let local: BTreeSet<&Connection> = topology
            .local_connection_map
            .get(graph_name)
            .map(|cs| cs.iter().collect())
            .unwrap_or_default();
        // The generation order of the connections that share a location: a
        // local connection counts from the back of the list, an imported one
        // from the front
        let generation_key = |i: usize, c: &Connection| {
            let i = i as isize;
            if local.contains(c) { (0, -i) } else { (1, i) }
        };
        let mut connections: Vec<(usize, &Connection)> = connections.iter().enumerate().collect();
        connections.sort_by(|(i1, c1), (i2, c2)| {
            c1.get_loc()
                .compare(&c2.get_loc())
                .then_with(|| generation_key(*i1, c1).cmp(&generation_key(*i2, c2)))
        });
        for (i, (_, connection)) in connections.into_iter().enumerate() {
            if let Some(edge) = connection_edge(a, topology, graph_name, connection, i) {
                edges.push(edge);
            }
        }
    }
    edges
}

/// Build a single edge from a resolved connection, resolving both endpoints
/// through any topology-port aliases down to the underlying component ports.
///
/// [`Endpoint::get_underlying_endpoint`] also follows a bound port interface
/// instance template parameter to the instance it stands for, so an endpoint of
/// an expanded template arrives here already named after that instance — which
/// is the name [`instance_nodes`] builds its node under.
///
/// [`Endpoint::get_underlying_endpoint`]: fpp_analysis::semantics::Endpoint::get_underlying_endpoint
fn connection_edge(
    a: &Analysis,
    topology: &Topology,
    graph_name: &str,
    connection: &Connection,
    seq: usize,
) -> Option<Edge> {
    let from_ep = connection.from.get_underlying_endpoint(a).ok()?;
    let to_ep = connection.to.get_underlying_endpoint(a).ok()?;

    // Only connections between component instances render as port-to-port edges.
    if !matches!(
        *from_ep.port.interface_instance,
        InterfaceInstance::Component(_)
    ) || !matches!(
        *to_ep.port.interface_instance,
        InterfaceInstance::Component(_)
    ) {
        return None;
    }

    // The resolved (auto-assigned) port numbers are keyed by the original
    // connection; fall back to any explicit number, then to index 0.
    let from_index = topology
        .from_port_number_map
        .get(connection)
        .copied()
        .or(connection.from.port_number)
        .unwrap_or(0);
    let to_index = topology
        .to_port_number_map
        .get(connection)
        .copied()
        .or(connection.to.port_number)
        .unwrap_or(0);

    let from_port = Port::make_id(
        &from_ep.port.interface_instance.qualified_name(),
        from_ep.port.port_instance.get_unqualified_name(),
        from_index,
    );
    let to_port = Port::make_id(
        &to_ep.port.interface_instance.qualified_name(),
        to_ep.port.port_instance.get_unqualified_name(),
        to_index,
    );

    Some(Edge {
        id: crate::ir::synthetic(
            graph_name,
            &format!("connection{}{seq}", crate::ir::SYNTHETIC),
        ),
        from_port,
        to_port,
        graph_name: graph_name.to_string(),
        unmatched: connection.is_unmatched,
    })
}

// --- lookup helpers ---------------------------------------------------------

/// Find a fully resolved topology by its fully qualified name.
fn find_topology<'a>(a: &'a Analysis, name: &str) -> Option<&'a Topology> {
    a.topology_map.values().find(|t| t.qualified_name == name)
}

/// Find a component by its fully qualified name.
fn find_component<'a>(a: &'a Analysis, name: &str) -> Option<&'a Component> {
    a.component_map
        .values()
        .find(|c| a.get_qualified_name(&c.symbol) == name)
}
