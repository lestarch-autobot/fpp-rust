//! Lowering from [`fpp_analysis::Analysis`] into the framework-agnostic diagram
//! [`crate::ir`].
//!
//! This is the single analysis-consuming step. It reads the already-resolved
//! semantic model (components, instances, resolved connections with port
//! numbering) and produces an [`ir::Diagram`]. It performs no layout and knows
//! nothing about any rendering framework.

use crate::ir::{self, Diagram, DiagramKind, Edge, Node, Port, TopologyNode, TopologyView};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::{
    Component, ComponentInstance, Connection, Direction as SemDirection, Endpoint, GeneralKind,
    InterfaceInstance, PortInstance, PortInstanceIdentifier, PortInstanceType, Symbol,
    SymbolInterface, Topology,
};
use rustc_hash::{FxHashMap, FxHashSet};
use std::collections::{BTreeMap, BTreeSet};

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
    check_port_count(
        DiagramKind::Component,
        &qualified_name,
        component.port_map().values(),
    )?;
    let node = component_def_node(a, component, &qualified_name);

    Ok(Diagram {
        kind: DiagramKind::Component,
        name: qualified_name,
        nodes: vec![node],
        edges: vec![],
        topology_nodes: vec![],
        boundary_ports: vec![],
    })
}

/// Lower a topology (by fully qualified name) into a diagram of its component
/// instances and all their connections ([`TopologyView::Flattened`]).
pub fn lower_topology(a: &Analysis, name: &str) -> Result<Diagram, LowerError> {
    lower_topology_view(a, name, TopologyView::Flattened)
}

/// Lower a topology (by fully qualified name) into a diagram, with `view`
/// selecting how imported topologies are drawn.
pub fn lower_topology_view(
    a: &Analysis,
    name: &str,
    view: TopologyView,
) -> Result<Diagram, LowerError> {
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
        port_instances(a, &instances).chain(view_ports(a, topology, view)),
    )?;

    let mut diagram = Diagram {
        kind: DiagramKind::Topology,
        name: topology.qualified_name.clone(),
        nodes: vec![],
        edges: vec![],
        topology_nodes: vec![],
        boundary_ports: vec![],
    };
    match view {
        TopologyView::Flattened => {
            diagram.nodes = instance_nodes(a, &instances);
            diagram.edges = topology_edges(a, topology, None);
        }
        TopologyView::Collapsed => {
            let scope = CollapsedScope::new(a, topology);
            diagram.nodes = instance_nodes(a, &scope.component_instances().collect::<Vec<_>>());
            diagram.topology_nodes = scope.topology_nodes();
            diagram.edges = scope.edges(None);
            diagram
                .edges
                .extend(scope.import_alias_edges().into_iter().map(|(_, e)| e));
            let (ports, edges) = scope.boundary();
            diagram.boundary_ports = ports;
            diagram.edges.extend(edges);
        }
    }
    Ok(diagram)
}

/// Lower a single named connection group within a topology into a diagram
/// ([`TopologyView::Flattened`]).
///
/// Only the instances participating in the group's connections are included.
pub fn lower_connection_group(
    a: &Analysis,
    topology_name: &str,
    group: &str,
) -> Result<Diagram, LowerError> {
    lower_connection_group_view(a, topology_name, group, TopologyView::Flattened)
}

/// Lower a single named connection group within a topology into a diagram,
/// with `view` selecting how imported topologies are drawn.
///
/// Only the nodes participating in the group's connections are included. In the
/// collapsed view the topology's own boundary ports are omitted, since they
/// belong to no connection group.
pub fn lower_connection_group_view(
    a: &Analysis,
    topology_name: &str,
    group: &str,
    view: TopologyView,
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

    let name = format!("{}.{}", topology.qualified_name, group);
    // Keep only the nodes that participate in this group; a collapsed node
    // participates even when the group's wiring lies wholly inside it.
    let (edges, nodes, topology_nodes) = match view {
        TopologyView::Flattened => {
            let edges = topology_edges(a, topology, Some(group));
            let used_nodes: FxHashSet<&str> = edges
                .iter()
                .flat_map(|e| [Port::node_id(&e.from_port), Port::node_id(&e.to_port)])
                .collect();
            let instances: Vec<ComponentInstance> = topology
                .component_instance_map()
                .into_keys()
                .filter(|ci| used_nodes.contains(ci.qualified_name.as_str()))
                .collect();
            check_port_count(
                DiagramKind::ConnectionGroup,
                &name,
                port_instances(a, &instances),
            )?;
            let nodes = instance_nodes(a, &instances);
            (edges, nodes, vec![])
        }
        TopologyView::Collapsed => {
            let scope = CollapsedScope::new(a, topology);
            let mut touched = scope.touched(Some(group));
            // A declared port of a drawn collapsed node brings in what it
            // aliases, which may be another collapsed node with aliases of its own.
            let mut pending = scope.import_alias_edges();
            let mut alias_edges: Vec<Edge> = Vec::new();
            loop {
                let (drawn, rest): (Vec<_>, Vec<_>) = pending
                    .into_iter()
                    .partition(|(import, _)| touched.contains(import));
                if drawn.is_empty() {
                    break;
                }
                for (_, e) in drawn {
                    touched.insert(scope.node_of(&e.from_port).to_string());
                    touched.insert(scope.node_of(&e.to_port).to_string());
                    alias_edges.push(e);
                }
                pending = rest;
            }
            let instances: Vec<ComponentInstance> = scope
                .component_instances()
                .filter(|ci| touched.contains(&ci.qualified_name))
                .collect();
            check_port_count(
                DiagramKind::ConnectionGroup,
                &name,
                port_instances(a, &instances).chain(
                    scope
                        .imported
                        .iter()
                        .filter(|(id, _)| touched.contains(*id))
                        .flat_map(|(_, t)| t.port_interface.port_map.values()),
                ),
            )?;
            let nodes = instance_nodes(a, &instances);
            let topology_nodes = scope
                .topology_nodes()
                .into_iter()
                .filter(|n| touched.contains(&n.id))
                .collect();
            let mut edges = scope.edges(Some(group));
            edges.extend(alias_edges);
            (edges, nodes, topology_nodes)
        }
    };

    Ok(Diagram {
        kind: DiagramKind::ConnectionGroup,
        name,
        nodes,
        edges,
        topology_nodes,
        boundary_ports: vec![],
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

/// The port instances of the components of `instances`
fn port_instances<'a>(
    a: &'a Analysis,
    instances: &'a [ComponentInstance],
) -> impl Iterator<Item = &'a PortInstance> {
    instances
        .iter()
        .filter_map(|ci| a.component_map.get(&ci.component_symbol))
        .flat_map(|component| component.port_map().values())
}

/// The declared ports that `view` draws besides those of the component
/// instances: in the collapsed view, those of the topology itself (its
/// boundary ports) and of the topologies it imports directly (the ports of
/// the collapsed nodes)
fn view_ports<'a>(
    a: &'a Analysis,
    topology: &'a Topology,
    view: TopologyView,
) -> impl Iterator<Item = &'a PortInstance> {
    let collapsed = view == TopologyView::Collapsed;
    std::iter::once(topology)
        .chain(
            topology
                .direct_topologies
                .keys()
                .filter_map(|sym| a.topology_map.get(sym)),
        )
        .filter(move |_| collapsed)
        .flat_map(|t| t.port_interface.port_map.values())
}

/// The number of ports that a diagram of `ports` draws, one per index of a
/// port array: an error above [`PORT_INDEX_CAP`]. Nothing is allocated to
/// count them.
fn check_port_count<'a>(
    kind: DiagramKind,
    name: &str,
    ports: impl IntoIterator<Item = &'a PortInstance>,
) -> Result<(), LowerError> {
    let ports: i128 = ports
        .into_iter()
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
    for (graph_name, connections) in ordered_graphs(topology, only_group) {
        for (i, connection) in connections.into_iter().enumerate() {
            if let Some(edge) = connection_edge(a, topology, graph_name, connection, i) {
                edges.push(edge);
            }
        }
    }
    edges
}

/// The connection graphs of a topology by name (all of them, or `only_group`),
/// each with its connections in the order [`topology_edges`] documents.
fn ordered_graphs<'t>(
    topology: &'t Topology,
    only_group: Option<&str>,
) -> Vec<(&'t String, Vec<&'t Connection>)> {
    // The graphs by name. The order of `connection_map` is the order in
    // which the analysis met the graphs, which follows the order of the
    // files it was given: the language server (the files of the project)
    // and `fpp-diagram` (one file and the located ones) then differed.
    let mut graphs: Vec<_> = topology
        .connection_map
        .iter()
        .filter(|(graph_name, _)| only_group.is_none_or(|g| g == graph_name.as_str()))
        .collect();
    graphs.sort_by_key(|(name, _)| *name);
    graphs
        .into_iter()
        .map(|(graph_name, connections)| {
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
            let mut connections: Vec<(usize, &Connection)> =
                connections.iter().enumerate().collect();
            connections.sort_by(|(i1, c1), (i2, c2)| {
                c1.get_loc()
                    .compare(&c2.get_loc())
                    .then_with(|| generation_key(*i1, c1).cmp(&generation_key(*i2, c2)))
            });
            (
                graph_name,
                connections.into_iter().map(|(_, c)| c).collect(),
            )
        })
        .collect()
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

    let (from_index, to_index) = connection_indices(topology, connection);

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
        id: connection_id(graph_name, seq),
        from_port,
        to_port,
        graph_name: graph_name.to_string(),
        unmatched: connection.is_unmatched,
        implicit: false,
        detail: String::new(),
        count: 1,
    })
}

/// The port indices of a connection's endpoints. The resolved (auto-assigned)
/// port numbers are keyed by the original connection; fall back to any explicit
/// number, then to index 0.
fn connection_indices(topology: &Topology, connection: &Connection) -> (i128, i128) {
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
    (from_index, to_index)
}

// --- collapsed view ---------------------------------------------------------

/// Where a connection endpoint lands in the collapsed view.
#[derive(Debug, Clone, PartialEq, Eq)]
enum End {
    /// A rendered port: on a direct component instance, or a declared port of a
    /// collapsed topology node.
    Port(String),
    /// The boundary of a collapsed topology node, reached without going through
    /// one of its declared ports.
    Node(String),
}

impl End {
    fn id(&self) -> &str {
        match self {
            End::Port(id) | End::Node(id) => id,
        }
    }
}

/// What the collapsed view of a topology draws: each directly imported topology
/// as one collapsed node standing in for the component instances it owns, and
/// every other component instance as a node of its own.
///
/// An instance is owned by the innermost directly imported topology containing
/// it: of the imports that contain it, those importing another such import are
/// ruled out. An instance the diagrammed topology declares itself, or that two
/// unrelated imports both contain, has no single owner and stays visible as a
/// node of its own, so nothing is hidden inside a box it does not belong to.
struct CollapsedScope<'a> {
    a: &'a Analysis,
    topology: &'a Topology,
    /// Directly imported topologies by qualified name (the collapsed node id).
    imported: BTreeMap<String, &'a Topology>,
    /// Component instance qualified name → collapsed node id that stands for it.
    owner: FxHashMap<String, String>,
}

impl<'a> CollapsedScope<'a> {
    fn new(a: &'a Analysis, topology: &'a Topology) -> Self {
        let imported: BTreeMap<String, &Topology> = topology
            .direct_topologies
            .keys()
            .filter_map(|sym| a.topology_map.get(sym))
            .map(|t| (t.qualified_name.clone(), t))
            .collect();

        let direct: FxHashSet<&str> = topology
            .direct_component_instances
            .keys()
            .filter_map(|sym| a.component_instance_map.get(sym))
            .map(|ci| ci.qualified_name.as_str())
            .collect();

        // Imports containing each instance, innermost first.
        let mut containing: FxHashMap<String, Vec<&Topology>> = FxHashMap::default();
        for imported_topology in imported.values() {
            for ci in imported_topology.component_instance_map().into_keys() {
                if !direct.contains(ci.qualified_name.as_str()) {
                    containing
                        .entry(ci.qualified_name)
                        .or_default()
                        .push(imported_topology);
                }
            }
        }
        let imports = |t: &Topology, other: &Topology| -> bool {
            t.transitive_import_set.iter().any(|sym| {
                a.topology_map.get(sym).map(|d| d.qualified_name.as_str())
                    == Some(&other.qualified_name)
            })
        };
        let owner = containing
            .into_iter()
            .filter_map(|(instance, candidates)| {
                let innermost: Vec<&Topology> = candidates
                    .iter()
                    .copied()
                    .filter(|c| {
                        !candidates
                            .iter()
                            .any(|o| !std::ptr::eq(*c, *o) && imports(c, o))
                    })
                    .collect();
                match innermost.as_slice() {
                    [only] => Some((instance, only.qualified_name.clone())),
                    _ => None,
                }
            })
            .collect();

        CollapsedScope {
            a,
            topology,
            imported,
            owner,
        }
    }

    /// The component instances not stood in for by a collapsed node.
    fn component_instances(&self) -> impl Iterator<Item = ComponentInstance> + '_ {
        self.topology
            .component_instance_map()
            .into_keys()
            .filter(|ci| !self.owner.contains_key(&ci.qualified_name))
    }

    /// One collapsed node per directly imported topology, carrying its declared
    /// ports.
    fn topology_nodes(&self) -> Vec<TopologyNode> {
        self.imported
            .iter()
            .map(|(id, t)| TopologyNode {
                id: id.clone(),
                name: t.get_name().to_string(),
                qualified_name: id.clone(),
                ports: declared_ports(self.a, t, id),
            })
            .collect()
    }

    /// Where a port instance identifier (as written in a connection or topology
    /// port) lands: a rendered port, or the boundary of a collapsed node.
    fn resolve_end(&self, pii: &PortInstanceIdentifier, index: i128) -> Option<End> {
        let port_name = pii.port_instance.get_unqualified_name();
        self.resolve_instance_end(&pii.interface_instance, port_name, index)
    }

    fn resolve_instance_end(
        &self,
        instance: &InterfaceInstance,
        port_name: &str,
        index: i128,
    ) -> Option<End> {
        match instance {
            InterfaceInstance::Topology(t) => {
                if self.imported.contains_key(&t.qualified_name) {
                    return Some(End::Port(Port::make_id(
                        &t.qualified_name,
                        port_name,
                        index,
                    )));
                }
                // Not a collapsed node here: follow the alias to what it names.
                let aliased = instance.as_topology(self.a)?;
                let tp = aliased.port_map.get(port_name)?;
                self.resolve_end(&tp.pii, index)
            }
            InterfaceInstance::Component(ci) => match self.owner.get(&ci.qualified_name) {
                Some(node) => Some(End::Node(node.clone())),
                None => Some(End::Port(Port::make_id(
                    &ci.qualified_name,
                    port_name,
                    index,
                ))),
            },
            // A bound template parameter stands for the instance it was bound to.
            InterfaceInstance::TemplateArg(arg) => {
                self.resolve_instance_end(&arg.instance, port_name, index)
            }
        }
    }

    /// The node an edge end belongs to: the end is either a collapsed node id
    /// or a port id.
    fn node_of<'b>(&self, end: &'b str) -> &'b str {
        if self.imported.contains_key(end) {
            end
        } else {
            Port::node_id(end)
        }
    }

    /// The connection graphs to draw: all of them, or just `only_group`, in
    /// the order of the flattened view.
    fn graphs(&self, only_group: Option<&str>) -> Vec<(&'a String, Vec<&'a Connection>)> {
        ordered_graphs(self.topology, only_group)
    }

    /// Ids of the nodes the connections of the given graphs touch, including
    /// collapsed nodes whose interior wiring they are.
    fn touched(&self, only_group: Option<&str>) -> FxHashSet<String> {
        self.graphs(only_group)
            .into_iter()
            .flat_map(|(_, connections)| connections)
            .flat_map(|c| {
                let (from_index, to_index) = connection_indices(self.topology, c);
                [
                    self.resolve_end(&as_written(&c.from).port, from_index),
                    self.resolve_end(&as_written(&c.to).port, to_index),
                ]
            })
            .flatten()
            .map(|end| match end {
                End::Port(id) => Port::node_id(&id).to_string(),
                End::Node(id) => id,
            })
            .collect()
    }

    /// Edges for every connection of the topology, imported ones included,
    /// except those lying wholly inside one collapsed node. When `only_group` is
    /// `Some`, only that named graph is included.
    fn edges(&self, only_group: Option<&str>) -> Vec<Edge> {
        let mut edges: Vec<Edge> = Vec::new();
        // Implicit edges drawn between the same two elements collapse into one.
        let mut by_ends: FxHashMap<(String, String), usize> = FxHashMap::default();
        for (graph_name, connections) in self.graphs(only_group) {
            for (seq, connection) in connections.into_iter().enumerate() {
                let Some(edge) = self.connection_edge(graph_name, connection, seq) else {
                    continue;
                };
                if !edge.implicit {
                    edges.push(edge);
                    continue;
                }
                let key = (edge.from_port.clone(), edge.to_port.clone());
                match by_ends.get(&key) {
                    Some(&i) => {
                        let detail = &mut edges[i].detail;
                        if !detail.contains(&edge.detail) {
                            detail.push('\n');
                            detail.push_str(&edge.detail);
                        }
                        edges[i].unmatched &= edge.unmatched;
                        edges[i].count += edge.count;
                    }
                    None => {
                        by_ends.insert(key, edges.len());
                        edges.push(edge);
                    }
                }
            }
        }
        edges
    }

    fn connection_edge(
        &self,
        graph_name: &str,
        connection: &Connection,
        seq: usize,
    ) -> Option<Edge> {
        let (from_index, to_index) = connection_indices(self.topology, connection);
        let from = self.resolve_end(&as_written(&connection.from).port, from_index)?;
        let to = self.resolve_end(&as_written(&connection.to).port, to_index)?;

        // A connection between two instances of the same collapsed node lies
        // entirely inside it.
        if let (End::Node(f), End::Node(t)) = (&from, &to)
            && f == t
        {
            return None;
        }

        let implicit = matches!(from, End::Node(_)) || matches!(to, End::Node(_));
        let detail = if implicit {
            let from_ep = connection.from.get_underlying_endpoint(self.a).ok()?;
            let to_ep = connection.to.get_underlying_endpoint(self.a).ok()?;
            format!(
                "{} -> {}",
                underlying_label(self.a, from_ep.port, from_index),
                underlying_label(self.a, to_ep.port, to_index),
            )
        } else {
            String::new()
        };

        Some(Edge {
            id: connection_id(graph_name, seq),
            from_port: from.id().to_string(),
            to_port: to.id().to_string(),
            graph_name: graph_name.to_string(),
            unmatched: connection.is_unmatched,
            implicit,
            detail,
            count: 1,
        })
    }

    /// The topology's own declared ports, drawn on the diagram boundary, and
    /// the edges joining each to the port it aliases.
    fn boundary(&self) -> (Vec<Port>, Vec<Edge>) {
        self.alias_edges(
            self.topology,
            &self.topology.qualified_name,
            "",
            "boundary-port",
        )
    }

    /// Edges joining a declared port of a collapsed node to what it aliases
    /// when that lies outside the node: an instance drawn on its own, or one
    /// owned by another collapsed node. Each is paired with the collapsed
    /// node's id.
    fn import_alias_edges(&self) -> Vec<(String, Edge)> {
        self.imported
            .iter()
            .flat_map(|(id, t)| {
                self.alias_edges(t, id, id, "alias-port")
                    .1
                    .into_iter()
                    .map(move |e| (id.clone(), e))
            })
            .collect()
    }

    /// `topology`'s declared ports as ports of the node `node_id`, and an edge
    /// from each to the port it aliases unless that lies inside the same node.
    /// The edge ids are [`alias_id`] of `id_of` and `id_part`.
    fn alias_edges(
        &self,
        topology: &Topology,
        node_id: &str,
        id_of: &str,
        id_part: &str,
    ) -> (Vec<Port>, Vec<Edge>) {
        let mut ports = Vec::new();
        let mut edges = Vec::new();
        for port in declared_ports(self.a, topology, node_id) {
            let Some(tp) = topology.port_map.get(&port.name) else {
                continue;
            };
            let Some(inner) = self.resolve_end(&tp.pii, port.index) else {
                continue;
            };
            if inner.id() == node_id {
                ports.push(port);
                continue;
            }
            let implicit = matches!(inner, End::Node(_));
            let detail = if implicit {
                underlying_label(self.a, tp.pii.clone(), port.index)
            } else {
                String::new()
            };
            let (from_port, to_port) = match port.direction {
                ir::Direction::Input => (port.id.clone(), inner.id().to_string()),
                ir::Direction::Output => (inner.id().to_string(), port.id.clone()),
            };
            edges.push(Edge {
                id: alias_id(id_of, id_part, &port),
                from_port,
                to_port,
                graph_name: String::new(),
                unmatched: false,
                implicit,
                detail,
                count: 1,
            });
            ports.push(port);
        }
        (ports, edges)
    }
}

/// The endpoint as written in the connection: a resolved endpoint records the
/// topology-port alias it came through, so walk out to the outermost one.
fn as_written(endpoint: &Endpoint) -> &Endpoint {
    let mut written = endpoint;
    while let Some(alias) = &written.topology_port {
        written = alias;
    }
    written
}

/// A topology's declared ports (`port x = inst.p`), expanded per index and owned
/// by the node identified by `node_id`.
fn declared_ports(a: &Analysis, topology: &Topology, node_id: &str) -> Vec<Port> {
    let mut ports: Vec<Port> = topology
        .port_interface
        .port_map
        .values()
        .flat_map(|pi| expand_port(a, node_id, pi))
        .collect();
    ports.sort_by(|x, y| x.name.cmp(&y.name).then(x.index.cmp(&y.index)));
    ports
}

/// `inst.port` or `inst.port[index]` for the component port a topology-port
/// alias ultimately names.
fn underlying_label(a: &Analysis, pii: PortInstanceIdentifier, index: i128) -> String {
    let mut pii = pii;
    while let Some(top) = pii.interface_instance.as_topology(a) {
        match top.port_map.get(pii.port_instance.get_unqualified_name()) {
            Some(tp) => pii = tp.pii.clone(),
            None => break,
        }
    }
    if pii.port_instance.get_array_size() > 1 {
        format!("{}[{index}]", pii.qualified_name())
    } else {
        pii.qualified_name()
    }
}

/// The id of the edge of the connection `seq` of a graph: `Graph#connection#0`
fn connection_id(graph_name: &str, seq: usize) -> String {
    ir::synthetic(&ir::synthetic(graph_name, "connection"), &seq.to_string())
}

/// The id of the edge that joins the declared port `port` to what it
/// aliases: `#boundary-port#p#0` for a port of the diagrammed topology,
/// `T#alias-port#p#0` for one of the collapsed node `T`. A connection edge
/// is `Graph#connection#n`, and no graph name is empty or has a `#`.
fn alias_id(of: &str, part: &str, port: &Port) -> String {
    ir::synthetic(
        &ir::synthetic(&ir::synthetic(of, part), &port.name),
        &port.index.to_string(),
    )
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
