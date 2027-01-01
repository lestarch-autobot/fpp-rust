//! Lowering from the framework-agnostic [`crate::ir`] into a sprotty `SModel`
//! JSON tree.
//!
//! This is the sprotty-specific renderer target. The produced model mirrors the
//! shapes the sprotty webview expects (`SGraph` / `SNode` / `SPort` / `SEdge` /
//! `SLabel`), carrying FPP specifics on extra fields (`kind`, `isOutput`) that
//! the FPP `IView`s and the ELK layout configurator read. It is **layout-free**:
//! nodes/ports get fixed label sizes but no positions — layout (ELK) runs in the
//! JS host. See `docs/visualization-work-to-go.md` §2.1.

use crate::ir::{Diagram, Direction, Node, Port, TopologyNode, synthetic};
use serde::{Deserialize, Serialize};

/// Fixed label/port sizes, mirroring the legacy `generator.ts`. Because these
/// are fixed, the host can skip the DOM bounds-measurement round trip and let
/// ELK size nodes from ports + labels.
mod size {
    /// Component name/class label.
    pub const COMPONENT_LABEL: (f64, f64) = (100.0, 15.0);
    /// Port name label.
    pub const PORT_LABEL: (f64, f64) = (50.0, 10.0);
    /// A physical port box.
    pub const PORT: (f64, f64) = (10.0, 10.0);
}

/// A 2D size.
#[derive(Debug, Clone, Copy, Serialize, Deserialize)]
pub struct Dimension {
    pub width: f64,
    pub height: f64,
}

impl From<(f64, f64)> for Dimension {
    fn from((width, height): (f64, f64)) -> Self {
        Dimension { width, height }
    }
}

/// A sprotty model element. Variants are distinguished by the `type` tag, which
/// matches the `configureModelElement` registrations in the webview DI config.
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(tag = "type")]
pub enum SModelElement {
    /// The root graph element.
    #[serde(rename = "graph")]
    Graph {
        id: String,
        children: Vec<SModelElement>,
    },
    /// A component node.
    #[serde(rename = "node:component", rename_all = "camelCase")]
    ComponentNode {
        id: String,
        /// FPP extra: `active` | `queued` | `passive`; drives node styling.
        kind: String,
        children: Vec<SModelElement>,
    },
    /// A port on a component node.
    #[serde(rename = "port", rename_all = "camelCase")]
    Port {
        id: String,
        size: Dimension,
        /// FPP extra: the port kind (e.g. `sync`, `async`, `command recv`);
        /// drives port styling.
        kind: String,
        /// FPP extra: outputs are placed EAST, inputs WEST by the ELK config.
        is_output: bool,
        children: Vec<SModelElement>,
    },
    /// A label on a component node.
    #[serde(rename = "label:node:component")]
    ComponentLabel {
        id: String,
        text: String,
        size: Dimension,
    },
    /// A label on a port.
    #[serde(rename = "label:port")]
    PortLabel {
        id: String,
        text: String,
        size: Dimension,
    },
    /// A collapsed imported topology node (collapsed topology view).
    #[serde(rename = "node:topology", rename_all = "camelCase")]
    TopologyNode {
        id: String,
        /// FPP extra: the topology to open when the node is activated.
        qualified_name: String,
        children: Vec<SModelElement>,
    },
    /// A declared port of the diagrammed topology, drawn on the diagram
    /// boundary (collapsed topology view). It is a node, not a port, so that
    /// ELK can pin it to the first (input) or last (output) layer.
    #[serde(rename = "node:boundary", rename_all = "camelCase")]
    BoundaryNode {
        id: String,
        /// FPP extra: the underlying port kind; drives styling.
        kind: String,
        /// FPP extra: outputs are pinned to the last layer, inputs to the first.
        is_output: bool,
        children: Vec<SModelElement>,
    },
    /// A connection edge.
    #[serde(rename = "edge", rename_all = "camelCase")]
    Edge {
        id: String,
        source_id: String,
        target_id: String,
        /// FPP extra: the edge ends on a collapsed topology node's boundary
        /// rather than a rendered port; drawn dashed.
        #[serde(default, skip_serializing_if = "std::ops::Not::not")]
        implicit: bool,
        /// Hover text; empty if none. Rendered as an SVG `<title>`.
        #[serde(default, skip_serializing_if = "String::is_empty")]
        detail: String,
        /// FPP extra: the number of wires the edge stands for; more than one
        /// makes it a bus, drawn fat with a `/count` label.
        #[serde(default = "one", skip_serializing_if = "is_one")]
        count: u32,
        /// The bus label, if any.
        #[serde(default, skip_serializing_if = "Vec::is_empty")]
        children: Vec<SModelElement>,
    },
    /// The `/count` label of a bus edge.
    #[serde(rename = "label:edge", rename_all = "camelCase")]
    EdgeLabel {
        id: String,
        text: String,
        size: Dimension,
        /// Sprotty edge-label placement (0..1 along the edge).
        edge_placement: EdgePlacement,
    },

    // --- state machine elements ---
    /// A state node in a state machine diagram.
    #[serde(rename = "node:state", rename_all = "camelCase")]
    StateNode {
        id: String,
        /// Nesting depth (0 = top level); drives progressively darker shading.
        depth: u32,
        /// Hover text (entry/exit actions); empty if none. Rendered as an SVG
        /// `<title>` by the webview view.
        detail: String,
        children: Vec<SModelElement>,
    },
    /// A choice (junction) node in a state machine diagram.
    #[serde(rename = "node:choice", rename_all = "camelCase")]
    ChoiceNode {
        id: String,
        /// Nesting depth (0 = top level).
        depth: u32,
        children: Vec<SModelElement>,
    },
    /// The initial pseudo-state (filled dot).
    #[serde(rename = "node:initial", rename_all = "camelCase")]
    InitialNode { id: String, size: Dimension },
    /// A label on a state node.
    #[serde(rename = "label:node:state")]
    StateLabel {
        id: String,
        text: String,
        size: Dimension,
    },
    /// A transition edge in a state machine diagram.
    #[serde(rename = "edge:transition", rename_all = "camelCase")]
    TransitionEdge {
        id: String,
        source_id: String,
        target_id: String,
        /// Hover text (full transition incl. actions); empty if none.
        detail: String,
        children: Vec<SModelElement>,
    },
    /// A label on a transition edge.
    #[serde(rename = "label:transition", rename_all = "camelCase")]
    TransitionLabel {
        id: String,
        text: String,
        size: Dimension,
        /// Sprotty edge-label placement (0..1 along the edge).
        edge_placement: EdgePlacement,
    },
}

fn one() -> u32 {
    1
}

fn is_one(n: &u32) -> bool {
    *n == 1
}

/// Placement of a label along an edge, matching sprotty's `EdgePlacement`.
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct EdgePlacement {
    pub position: f64,
    pub side: String,
    pub rotate: bool,
}

/// Lower a diagram IR into a sprotty `SModel` root graph.
pub fn to_smodel(diagram: &Diagram) -> SModelElement {
    let mut children: Vec<SModelElement> = diagram.nodes.iter().map(node_to_smodel).collect();
    children.extend(diagram.topology_nodes.iter().map(topology_node_to_smodel));
    children.extend(diagram.boundary_ports.iter().map(boundary_port_to_smodel));
    children.extend(diagram.edges.iter().map(edge_to_smodel));

    SModelElement::Graph {
        id: crate::ir::ROOT_ID.to_string(),
        children,
    }
}

/// Build an edge element; a bus (more than one wire) carries a `/count` label.
fn edge_to_smodel(edge: &crate::ir::Edge) -> SModelElement {
    let mut children = Vec::new();
    if edge.count > 1 {
        let text = format!("/{}", edge.count);
        children.push(SModelElement::EdgeLabel {
            id: synthetic(&edge.id, "label"),
            size: text_size(&text),
            text,
            edge_placement: EdgePlacement {
                position: 0.5,
                side: "top".to_string(),
                rotate: false,
            },
        });
    }
    SModelElement::Edge {
        id: edge.id.clone(),
        source_id: edge.from_port.clone(),
        target_id: edge.to_port.clone(),
        implicit: edge.implicit,
        detail: edge.detail.clone(),
        count: edge.count,
        children,
    }
}

/// Serialize a diagram IR directly to a sprotty `SModel` JSON value.
pub fn to_smodel_json(diagram: &Diagram) -> serde_json::Value {
    serde_json::to_value(to_smodel(diagram)).expect("SModel serialization is infallible")
}

/// Lower a state machine diagram IR into a sprotty `SModel` root graph.
///
/// Composite states nest their child states/choices: a node whose `parent` is
/// another node becomes a child element of that parent, so the layout draws a
/// containment box.
///
/// With ELK's hierarchical layout (`elk.hierarchyHandling: INCLUDE_CHILDREN`),
/// each edge is routed within — and its coordinates are relative to — the
/// **lowest common ancestor** of its endpoints. So an edge must be placed as a
/// child of that LCA container, not at the root; otherwise it renders wildly
/// offset. We bucket edges by their LCA id and attach them there.
pub fn state_machine_to_smodel(diagram: &crate::ir::StateMachineDiagram) -> SModelElement {
    // Group node ids by their parent id (None → top level).
    let mut children_of: rustc_hash::FxHashMap<Option<&str>, Vec<&crate::ir::SmNode>> =
        rustc_hash::FxHashMap::default();
    for node in &diagram.nodes {
        children_of
            .entry(node.parent.as_deref())
            .or_default()
            .push(node);
    }

    let ancestors = Ancestors::of(&diagram.nodes);

    // Bucket each edge under its LCA container id (`None` = graph root).
    let mut edges_of: rustc_hash::FxHashMap<Option<&str>, Vec<SModelElement>> =
        rustc_hash::FxHashMap::default();
    for edge in &diagram.edges {
        let lca = ancestors.lowest_common(&edge.from, &edge.to);
        edges_of
            .entry(lca)
            .or_default()
            .push(transition_edge_element(edge));
    }

    // Recursively build the top-level nodes (each pulls in its descendant nodes
    // and the edges whose LCA is that node), then the root-level edges.
    let mut children: Vec<SModelElement> = children_of
        .get(&None)
        .map(|roots| {
            roots
                .iter()
                .map(|n| sm_node_to_smodel(n, &children_of, &mut edges_of))
                .collect()
        })
        .unwrap_or_default();

    if let Some(root_edges) = edges_of.remove(&None) {
        children.extend(root_edges);
    }

    SModelElement::Graph {
        id: crate::ir::ROOT_ID.to_string(),
        children,
    }
}

/// Serialize a state machine diagram IR directly to a sprotty `SModel` JSON.
pub fn state_machine_to_smodel_json(diagram: &crate::ir::StateMachineDiagram) -> serde_json::Value {
    serde_json::to_value(state_machine_to_smodel(diagram))
        .expect("SModel serialization is infallible")
}

fn sm_node_to_smodel<'a>(
    node: &'a crate::ir::SmNode,
    children_of: &rustc_hash::FxHashMap<Option<&'a str>, Vec<&'a crate::ir::SmNode>>,
    edges_of: &mut rustc_hash::FxHashMap<Option<&'a str>, Vec<SModelElement>>,
) -> SModelElement {
    use crate::ir::SmNodeKind;

    // Nested states/choices declared under this node, followed by the edges whose
    // lowest-common-ancestor container is this node (ELK routes them here).
    let mut nested: Vec<SModelElement> = children_of
        .get(&Some(node.id.as_str()))
        .map(|kids| {
            kids.iter()
                // The nesting is that of the states, which the parser bounds
                .map(|k| {
                    fpp_core::stack::more_stack(|| sm_node_to_smodel(k, children_of, edges_of))
                })
                .collect()
        })
        .unwrap_or_default();
    if let Some(own_edges) = edges_of.remove(&Some(node.id.as_str())) {
        nested.extend(own_edges);
    }

    match node.kind {
        SmNodeKind::Initial => SModelElement::InitialNode {
            id: node.id.clone(),
            size: Dimension {
                width: 14.0,
                height: 14.0,
            },
        },
        SmNodeKind::State => {
            let mut children = vec![sm_node_label(node)];
            children.extend(nested);
            SModelElement::StateNode {
                id: node.id.clone(),
                depth: node.depth,
                detail: node.detail.clone(),
                children,
            }
        }
        SmNodeKind::Choice => {
            let mut children = vec![sm_node_label(node)];
            children.extend(nested);
            SModelElement::ChoiceNode {
                id: node.id.clone(),
                depth: node.depth,
                children,
            }
        }
    }
}

/// Build a transition edge element (with its optional label child).
fn transition_edge_element(edge: &crate::ir::SmEdge) -> SModelElement {
    let mut edge_children = Vec::new();
    if !edge.label.is_empty() {
        // The visible label is the trigger only (single line); actions live in
        // `detail` (hover). Size is deterministic without DOM metrics.
        edge_children.push(SModelElement::TransitionLabel {
            id: synthetic(&edge.id, "label"),
            text: edge.label.clone(),
            size: text_size(&edge.label),
            edge_placement: EdgePlacement {
                position: 0.5,
                side: "top".to_string(),
                rotate: false,
            },
        });
    }
    SModelElement::TransitionEdge {
        id: edge.id.clone(),
        source_id: edge.from.clone(),
        target_id: edge.to.clone(),
        detail: edge.detail.clone(),
        children: edge_children,
    }
}

/// The nodes of a state machine as a forest, for the lowest common ancestor
/// of two of them in a time logarithmic in their depth: besides its parent,
/// each node knows one ancestor further up (a skew-binary jump pointer), so
/// that a state machine with a transition out of each of `n` nested states
/// does not cost `n * n` steps.
struct Ancestors<'a> {
    index: rustc_hash::FxHashMap<&'a str, usize>,
    ids: Vec<&'a str>,
    /// Parent, jump and depth of each node; a root is its own parent
    up: Vec<(usize, usize, usize)>,
}

impl<'a> Ancestors<'a> {
    fn of(nodes: &'a [crate::ir::SmNode]) -> Ancestors<'a> {
        let ids: Vec<&str> = nodes.iter().map(|node| node.id.as_str()).collect();
        let index: rustc_hash::FxHashMap<&str, usize> =
            ids.iter().enumerate().map(|(at, id)| (*id, at)).collect();
        let parent = |at: usize| {
            let parent: Option<&str> = nodes[at].parent.as_deref();
            parent.and_then(|id| index.get(id).copied())
        };
        let mut up: Vec<Option<(usize, usize, usize)>> = vec![None; nodes.len()];
        for node in 0..nodes.len() {
            // The ancestors that are not placed yet, then from the outermost
            let mut pending = vec![];
            let mut current = Some(node);
            while let Some(at) = current.filter(|at| up[*at].is_none()) {
                // A node that is around itself has no place in a forest: it
                // is a root
                if pending.contains(&at) {
                    break;
                }
                pending.push(at);
                current = parent(at);
            }
            for at in pending.into_iter().rev() {
                up[at] = Some(match parent(at).and_then(|p| Some((p, up[p]?))) {
                    None => (at, at, 0),
                    Some((p, (_, jump, depth))) => {
                        let (_, further, _) = up[jump].expect("placed before");
                        let depth_of = |at: usize| up[at].expect("placed before").2;
                        let same = depth - depth_of(jump) == depth_of(jump) - depth_of(further);
                        (p, if same { further } else { p }, depth + 1)
                    }
                });
            }
        }
        let up = up.into_iter().map(|up| up.expect("placed")).collect();
        Ancestors { index, ids, up }
    }

    /// The lowest node that is `a`, `b` or around both; `None` where there
    /// is none (the container is the root of the graph).
    fn lowest_common(&self, a: &str, b: &str) -> Option<&'a str> {
        let (mut a, mut b) = (*self.index.get(a)?, *self.index.get(b)?);
        let depth = |at: usize| self.up[at].2;
        // Bring the deeper one up to the depth of the other
        if depth(a) < depth(b) {
            std::mem::swap(&mut a, &mut b);
        }
        while depth(a) > depth(b) {
            let (parent, jump, _) = self.up[a];
            a = if depth(jump) >= depth(b) {
                jump
            } else {
                parent
            };
        }
        while a != b {
            let ((parent_a, jump_a, _), (parent_b, jump_b, _)) = (self.up[a], self.up[b]);
            if parent_a == a || parent_b == b {
                return None;
            }
            (a, b) = match jump_a != jump_b {
                true => (jump_a, jump_b),
                false => (parent_a, parent_b),
            };
        }
        Some(self.ids[a])
    }
}

/// Build the visible name label for a state or choice node — the name only.
/// Entry/exit actions are carried in the node's `detail` (hover), not the label,
/// so state boxes stay small.
fn sm_node_label(node: &crate::ir::SmNode) -> SModelElement {
    SModelElement::StateLabel {
        id: synthetic(&node.id, "label"),
        text: node.label.clone(),
        size: text_size(&node.label),
    }
}

/// Estimate the rendered size of a single-line text, using fixed per-character
/// width and a fixed line height so ELK layout needs no DOM metrics.
fn text_size(text: &str) -> Dimension {
    const CHAR_WIDTH: f64 = 7.0;
    const LINE_HEIGHT: f64 = 14.0;
    let chars = text.chars().count();
    Dimension {
        width: (chars as f64 * CHAR_WIDTH).max(20.0),
        height: LINE_HEIGHT,
    }
}

fn node_to_smodel(node: &Node) -> SModelElement {
    let mut children: Vec<SModelElement> = Vec::new();

    // Primary label: the instance/component name.
    children.push(SModelElement::ComponentLabel {
        id: synthetic(&node.id, "label#name"),
        text: node.name.clone(),
        size: size::COMPONENT_LABEL.into(),
    });
    // Secondary label: the component class name, when present.
    if let Some(class_name) = &node.class_name {
        children.push(SModelElement::ComponentLabel {
            id: synthetic(&node.id, "label#class"),
            text: class_name.clone(),
            size: size::COMPONENT_LABEL.into(),
        });
    }

    children.extend(node.ports.iter().map(port_to_smodel));

    SModelElement::ComponentNode {
        id: node.id.clone(),
        kind: component_kind_str(node.kind).to_string(),
        children,
    }
}

fn topology_node_to_smodel(node: &TopologyNode) -> SModelElement {
    let mut children = vec![
        SModelElement::ComponentLabel {
            id: synthetic(&node.id, "label#name"),
            text: node.name.clone(),
            size: size::COMPONENT_LABEL.into(),
        },
        SModelElement::ComponentLabel {
            id: synthetic(&node.id, "label#class"),
            text: format!("topology {}", node.qualified_name),
            size: size::COMPONENT_LABEL.into(),
        },
    ];
    children.extend(node.ports.iter().map(port_to_smodel));
    SModelElement::TopologyNode {
        id: node.id.clone(),
        qualified_name: node.qualified_name.clone(),
        children,
    }
}

fn boundary_port_to_smodel(port: &Port) -> SModelElement {
    let label = SModelElement::ComponentLabel {
        id: synthetic(&port.id, "label"),
        text: port.label.clone(),
        size: text_size(&port.label),
    };
    SModelElement::BoundaryNode {
        id: port.id.clone(),
        kind: port_kind_str(&port.kind),
        is_output: matches!(port.direction, Direction::Output),
        children: vec![label],
    }
}

fn port_to_smodel(port: &Port) -> SModelElement {
    let label = SModelElement::PortLabel {
        id: synthetic(&port.id, "label"),
        text: port.label.clone(),
        size: size::PORT_LABEL.into(),
    };
    SModelElement::Port {
        id: port.id.clone(),
        size: size::PORT.into(),
        kind: port_kind_str(&port.kind),
        is_output: matches!(port.direction, Direction::Output),
        children: vec![label],
    }
}

fn component_kind_str(kind: crate::ir::ComponentKind) -> &'static str {
    match kind {
        crate::ir::ComponentKind::Active => "active",
        crate::ir::ComponentKind::Passive => "passive",
        crate::ir::ComponentKind::Queued => "queued",
    }
}

/// The string form of a port kind, matching what the webview port views key on.
fn port_kind_str(kind: &crate::ir::PortKind) -> String {
    use crate::ir::PortKind;
    match kind {
        PortKind::Sync => "sync".to_string(),
        PortKind::Async => "async".to_string(),
        PortKind::Guarded => "guarded".to_string(),
        PortKind::Output => "output".to_string(),
        PortKind::Special(s) => s.clone(),
        PortKind::Internal => "internal".to_string(),
    }
}

#[cfg(test)]
mod tests {
    use super::Ancestors;

    /// The lowest common ancestor is the one that walking up finds, in a
    /// chain, a bush and trees of every shape between
    #[test]
    fn the_lowest_common_ancestor_is_that_of_the_walk() {
        use crate::ir::{SmNode, SmNodeKind};
        let node = |id: usize, parent: Option<usize>| SmNode {
            id: id.to_string(),
            label: String::new(),
            kind: SmNodeKind::State,
            parent: parent.map(|p| p.to_string()),
            depth: 0,
            entry_actions: vec![],
            exit_actions: vec![],
            internal_transitions: vec![],
            detail: String::new(),
        };
        for spread in [1usize, 2, 3, 7, 50] {
            // Node `n` is in a node up to `spread` before it; some are in none
            let parent = |n: usize| {
                let up = 1 + (n * 7919) % spread;
                (n >= up && !n.is_multiple_of(41)).then(|| n - up)
            };
            // Children before their parents, so that the order does not matter
            let nodes: Vec<SmNode> = (0..300).rev().map(|n| node(n, parent(n))).collect();
            let ancestors = Ancestors::of(&nodes);
            let chain = |mut n: usize| {
                let mut chain = vec![n];
                while let Some(up) = parent(n) {
                    chain.push(up);
                    n = up;
                }
                chain
            };
            for a in 0..300 {
                for b in (0..300).step_by(7) {
                    let around_a = chain(a);
                    let walked = chain(b).into_iter().find(|n| around_a.contains(n));
                    let found = ancestors.lowest_common(&a.to_string(), &b.to_string());
                    assert_eq!(found.map(str::to_string), walked.map(|n| n.to_string()));
                }
            }
        }
    }
}
