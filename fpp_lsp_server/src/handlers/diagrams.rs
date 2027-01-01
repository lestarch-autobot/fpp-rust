//! Diagrams for the visualizers, and the syntax-tree dump.

use super::parse_text_document;
use crate::dispatcher::InvalidParams;
use crate::global_state::GlobalState;
use crate::lsp_ext::UriRequest;
use crate::util::node_to_file_range;
use anyhow::Result;
use fpp_ast::AstNode;

pub fn handle_diagram(
    state: &GlobalState,
    params: crate::lsp_ext::DiagramParams,
) -> Result<serde_json::Value> {
    // State machines render via Mermaid, not sprotty: return the Mermaid
    // `stateDiagram-v2` source as a JSON string. All other kinds return a
    // sprotty `SModel` JSON object. The client dispatches on the diagram kind.
    if params.kind == crate::lsp_ext::DiagramKind::StateMachine {
        return fpp_diagram::lower_state_machine_to_mermaid(
            &state.analysis,
            &params.name,
            params.transition_action_mode.into(),
        )
        .map(serde_json::Value::String)
        .map_err(|e| InvalidParams(e.to_string()).into());
    }
    fpp_diagram::lower_to_smodel_with(
        &state.analysis,
        params.kind.into(),
        &params.name,
        fpp_diagram::SmodelOptions {
            hide_unused_ports: params.hide_unused_ports,
            transition_action_mode: params.transition_action_mode.into(),
            topology_view: params.topology_view.into(),
            bundle_edges: params.bundle_edges,
            compact_ports: false,
            hide_special_ports: false,
            hide_pattern_connections: false,
        },
    )
    .map_err(|e| InvalidParams(e.to_string()).into())
}

pub fn handle_diagram_elements(
    state: &GlobalState,
    param: UriRequest,
) -> Result<Vec<crate::lsp_ext::DiagramElement>> {
    use crate::lsp_ext::{DiagramElement, DiagramKind};
    use fpp_analysis::semantics::SymbolInterface;

    let uri_str = param.uri.as_str();
    let mut elements: Vec<DiagramElement> = Vec::new();

    // A definition is diagrammable from this document if its defining name node
    // lives in this file. The name of that file is compared as text, so a
    // file whose name is not a URI is passed over like any other file.
    let mut push_if_in_doc =
        |kind: DiagramKind, name: String, display_name: String, node, name_id| {
            if let Some((file, range)) = node_to_file_range(state, name_id)
                && file.uri == uri_str
                && let Some((_, definition_range)) = node_to_file_range(state, node)
            {
                elements.push(DiagramElement {
                    kind,
                    name,
                    display_name,
                    range,
                    definition_range,
                });
            }
        };

    for topology in state.analysis.topology_map.values() {
        push_if_in_doc(
            DiagramKind::Topology,
            topology.qualified_name.clone(),
            topology.symbol.name().data.clone(),
            topology.symbol.node(),
            topology.symbol.name().id(),
        );

        // Each named connection group is independently diagrammable. Anchor its
        // lens at the group's own `connections <name>` location rather than the
        // topology name, so the lenses do not all stack on the topology.
        for graph in &topology.raw_direct_graphs {
            push_if_in_doc(
                DiagramKind::ConnectionGroup,
                format!("{}.{}", topology.qualified_name, graph.name.data),
                graph.name.data.clone(),
                graph.id(),
                graph.name.id(),
            );
        }
    }

    for component in state.analysis.component_map.values() {
        let qualified_name = state.analysis.get_qualified_name(&component.symbol);
        push_if_in_doc(
            DiagramKind::Component,
            qualified_name,
            component.symbol.name().data.clone(),
            component.symbol.node(),
            component.symbol.name().id(),
        );
    }

    for sm in state.analysis.state_machine_map.values() {
        // Only internal (defined) state machines have a body to diagram.
        if matches!(
            sm.get_kind(),
            fpp_analysis::semantics::state_machine::Kind::External
        ) {
            continue;
        }
        // A state machine with a blocking analysis error has an incomplete
        // transition graph; skip it so the diagram is not built from partial
        // data. (It is still stored for editor features like completion.)
        if sm.sma.blocking_error {
            continue;
        }
        let symbol = sm.get_symbol();
        let qualified_name = state.analysis.get_qualified_name(&symbol);
        push_if_in_doc(
            DiagramKind::StateMachine,
            qualified_name,
            sm.node.name.data.clone(),
            sm.node.id(),
            sm.node.name.id(),
        );
    }

    // The components and state machines are in maps hashed by the
    // identifiers of their nodes, which change with every other file of
    // the project: they are listed in the order they are written in
    let rank = |e: &DiagramElement| match e.kind {
        DiagramKind::Component => 1,
        DiagramKind::StateMachine => 2,
        _ => 0,
    };
    elements.sort_by(|a, b| {
        let hashed = |e: &DiagramElement| {
            (rank(e) > 0).then(|| (e.range.start, e.range.end, e.name.clone()))
        };
        (rank(a), hashed(a)).cmp(&(rank(b), hashed(b)))
    });
    Ok(elements)
}

pub fn handle_dump_syntax_tree(state: &mut GlobalState, param: UriRequest) -> Result<()> {
    let (_, source_file, parse) = parse_text_document(state, &param.uri)?;

    let parse_kind = source_file
        .and_then(|f| state.analysis.include_context_map.get(&f).cloned())
        .unwrap_or(fpp_parser::IncludeParentKind::Module);

    let entry_kind = match parse_kind {
        fpp_parser::IncludeParentKind::Component => fpp_lsp_parser::TopEntryPoint::Component,
        fpp_parser::IncludeParentKind::Module => fpp_lsp_parser::TopEntryPoint::Module,
        fpp_parser::IncludeParentKind::TlmPacket => fpp_lsp_parser::TopEntryPoint::TlmPacket,
        fpp_parser::IncludeParentKind::TlmPacketSet => fpp_lsp_parser::TopEntryPoint::TlmPacketSet,
        fpp_parser::IncludeParentKind::Topology => fpp_lsp_parser::TopEntryPoint::Topology,
        fpp_parser::IncludeParentKind::StateMachine => fpp_lsp_parser::TopEntryPoint::StateMachine,
        fpp_parser::IncludeParentKind::State => fpp_lsp_parser::TopEntryPoint::State,
    };

    fpp_core::error_line!(
        "CST {}: entry {entry_kind:?}, source_file: {source_file:?}",
        param.uri.as_str()
    );
    fpp_core::error_line!("{}", parse.debug_dump());

    Ok(())
}
