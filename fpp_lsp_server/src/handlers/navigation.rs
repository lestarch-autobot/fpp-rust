//! Go to definition, hover and references.

use crate::global_state::GlobalState;
use crate::util::{
    hover_for_node, hover_for_port_instance, hover_for_sm_symbol, hover_for_symbol,
    node_to_location, nodes_at_offset, port_instance_at_position, port_match_at_position,
    position_to_offset, sm_def_at_position, sm_symbol_at_position, symbol_at_position,
};
use anyhow::Result;
use fpp_analysis::semantics::SymbolInterface;
use fpp_ast::{AstNode, Node};
use lsp_types::{
    GotoDefinitionParams, GotoDefinitionResponse, Hover, HoverParams, Location, ReferenceParams,
};

pub fn handle_goto_definition(
    state: &GlobalState,
    request: GotoDefinitionParams,
) -> Result<Option<GotoDefinitionResponse>> {
    let Some(offset) = position_to_offset(
        state,
        &request.text_document_position_params.text_document.uri,
        &request.text_document_position_params.position,
    ) else {
        return Ok(None);
    };

    let uri = &request.text_document_position_params.text_document.uri;

    // Port names in connections resolve to a port instance rather than a symbol;
    // jump to the port instance's declaration. This must be checked *before*
    // `symbol_at_position`: for a qualified port (`A.Sub.someOut`) the instance
    // qualifier's use node spans through the port name, so the generic symbol
    // lookup would otherwise resolve the port name to the (sub)topology.
    // `port_instance_at_position` only matches when the cursor is on the port
    // name itself, so it does not interfere with the qualifier.
    if let Some((_, port_instance)) = port_instance_at_position(state, uri, offset) {
        Ok(Some(GotoDefinitionResponse::Scalar(node_to_location(
            state,
            port_instance.get_node_id(),
        )?)))
    } else if let Some((_, port_instance)) = port_match_at_position(state, uri, offset) {
        // Port names in a match specifier (`match a with b`) resolve to a port
        // instance rather than a symbol; jump to its declaration.
        Ok(Some(GotoDefinitionResponse::Scalar(node_to_location(
            state,
            port_instance.get_node_id(),
        )?)))
    } else if let Some((_, _, sm_symbol)) = sm_symbol_at_position(state, uri, offset) {
        // Uses inside a state machine resolve via the state machine's own
        // use-def map, not the global one; jump to the definition.
        Ok(Some(GotoDefinitionResponse::Scalar(node_to_location(
            state,
            sm_symbol.name().id(),
        )?)))
    } else if let Some((_, symbol)) = symbol_at_position(state, uri, offset) {
        Ok(Some(GotoDefinitionResponse::Scalar(node_to_location(
            state,
            symbol.name().id(),
        )?)))
    } else {
        Ok(None)
    }
}

pub fn handle_hover(state: &GlobalState, request: HoverParams) -> Result<Option<Hover>> {
    let Some(offset) = position_to_offset(
        state,
        &request.text_document_position_params.text_document.uri,
        &request.text_document_position_params.position,
    ) else {
        return Ok(None);
    };

    let nodes = match nodes_at_offset(
        state,
        &request.text_document_position_params.text_document.uri,
        offset,
    ) {
        None => return Ok(None),
        Some(nodes) => nodes,
    };

    // Port names in connections resolve to a port instance, not a symbol, so
    // they are absent from use_def_map. Resolve them first: for a qualified port
    // (`A.Sub.someOut`) the instance qualifier's use node spans through the port
    // name, so the generic use_def_map lookup below would otherwise show the
    // (sub)topology. `port_instance_at_position` only matches when the cursor is
    // on the port name, so it does not shadow the qualifier's own hover.
    if let Some((name_node, port_instance)) = port_instance_at_position(
        state,
        &request.text_document_position_params.text_document.uri,
        offset,
    ) {
        return Ok(Some(hover_for_port_instance(
            state,
            name_node,
            &port_instance,
        )));
    }

    // Port names in a match specifier (`match a with b`) are bare identifiers,
    // not symbols, so they are absent from use_def_map. Resolve them against the
    // enclosing component's port map.
    if let Some((name_node, port_instance)) = port_match_at_position(
        state,
        &request.text_document_position_params.text_document.uri,
        offset,
    ) {
        return Ok(Some(hover_for_port_instance(
            state,
            name_node,
            &port_instance,
        )));
    }

    // Uses inside a state machine resolve via the state machine's own use-def
    // map, not the global one; resolve them before the generic lookup.
    if let Some((node, state_machine, sm_symbol)) = sm_symbol_at_position(
        state,
        &request.text_document_position_params.text_document.uri,
        offset,
    ) {
        return Ok(Some(hover_for_sm_symbol(
            state,
            node,
            state_machine,
            &sm_symbol,
        )));
    }

    // State machine member *definitions* (actions, guards, signals, states,
    // choices) are absent from the global symbol_map — they live only in their
    // state machine's analysis. Resolve a hover on such a definition name here
    // so it shows the member's own info; otherwise it would fall through to the
    // enclosing state machine below and show the parent state machine instead.
    if let Some((node, state_machine, sm_symbol)) = sm_def_at_position(
        state,
        &request.text_document_position_params.text_document.uri,
        offset,
    ) {
        return Ok(Some(hover_for_sm_symbol(
            state,
            node,
            state_machine,
            &sm_symbol,
        )));
    }

    // Check if this node is a use/reference to definition
    if let Some((node, symbol)) = nodes.iter().find_map(|node| {
        state
            .analysis
            .use_def_map
            .get(&node.id())
            .map(|def| (*node, def))
    }) {
        return Ok(Some(hover_for_symbol(state, node, symbol)));
    }

    // This is not a use/reference to another definition
    // From here on in we should only show hover information for definitions if we are hovering over
    // the definition's name
    if let Some(Node::Name(name)) = nodes.first() {
        // We are hovering over a name. Only a definition that this name
        // introduces may answer: an unresolved name (a use inside a template
        // body, which resolves only where the template is expanded, or a name
        // that does not resolve at all) would otherwise walk out to the
        // enclosing definition and be described as that definition.
        Ok(nodes
            .iter()
            .filter(|node| node.name() == Some(name.data.as_str()))
            .find_map(|node| hover_for_node(state, name, *node)))
    } else {
        Ok(None)
    }
}

pub fn handle_references(
    state: &GlobalState,
    request: ReferenceParams,
) -> Result<Option<Vec<Location>>> {
    let Some(offset) = position_to_offset(
        state,
        &request.text_document_position.text_document.uri,
        &request.text_document_position.position,
    ) else {
        return Ok(None);
    };

    if let Some(nodes) = nodes_at_offset(
        state,
        &request.text_document_position.text_document.uri,
        offset,
    ) {
        let symbol = {
            // Check if this is a use to a symbol
            if let Some(symbol) = nodes
                .iter()
                .find_map(|node| state.analysis.use_def_map.get(&node.id()))
            {
                Some(symbol)
            // Check if this is a symbol definition
            } else if let Some(symbol) = nodes
                .iter()
                .find_map(|node| state.analysis.symbol_map.get(&node.id()))
                && let Some(Node::Name(_)) = nodes.first()
            {
                Some(symbol)
            } else {
                None
            }
        };

        if let Some(symbol) = symbol {
            // Look for all use-def resolutions that map to this symbol. One use
            // is recorded under several nodes that end at the same place (a type
            // name, its qualified identifier `A.B` and the identifier's name
            // `B`); it is reported once, as the innermost of them.
            let mut locations: Vec<Location> = state
                .analysis
                .use_def_map
                .iter()
                .filter(|(_, i_symbol)| symbol.node() == i_symbol.node())
                .map(|(node, _)| node_to_location(state, *node))
                .collect::<Result<_>>()?;
            locations.sort_by(|l1, l2| {
                (l1.uri.as_str(), l1.range.end, l2.range.start).cmp(&(
                    l2.uri.as_str(),
                    l2.range.end,
                    l1.range.start,
                ))
            });
            locations.dedup_by(|l1, l2| l1.uri == l2.uri && l1.range.end == l2.range.end);
            Ok(Some(locations))
        } else {
            Ok(None)
        }
    } else {
        Ok(None)
    }
}

#[cfg(test)]
mod hover_tests {
    use super::*;
    use crate::global_state::{GlobalState, Task};
    use lsp_types::Position;
    use lsp_types::Uri;
    use lsp_types::{
        HoverContents, MarkupContent, TextDocumentIdentifier, TextDocumentPositionParams,
        WorkDoneProgressParams, WorkspaceFolder,
    };
    use std::path::{Path, PathBuf};
    use std::str::FromStr;

    /// A unique temp dir per test (no `tempfile` dependency), mirroring the
    /// helper used in `config::tests`.
    fn temp_dir(tag: &str) -> PathBuf {
        let dir =
            std::env::temp_dir().join(format!("fpp-lsp-hover-test-{tag}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    /// The `(line, character)` position (0-based) of the first occurrence of
    /// `needle` in `src`.
    fn position_of(src: &str, needle: &str) -> Position {
        position_of_nth(src, needle, 0)
    }

    /// The `(line, character)` position (0-based) of the `nth` (0-based)
    /// occurrence of `needle` in `src`.
    fn position_of_nth(src: &str, needle: &str, nth: usize) -> Position {
        let byte = src
            .match_indices(needle)
            .nth(nth)
            .expect("needle present in source")
            .0;
        let prefix = &src[..byte];
        let line = prefix.matches('\n').count() as u32;
        let col = prefix.len() as u32 - prefix.rfind('\n').map_or(0, |i| i as u32 + 1);
        Position {
            line,
            character: col,
        }
    }

    /// Build a workspace-indexed `GlobalState` for `src` written to `<dir>/m.fpp`,
    /// returning the state and the file URI. The full workspace-scan pipeline runs
    /// so the state machine analysis is populated exactly as at runtime.
    fn state_for(dir: &Path, src: &str) -> (GlobalState, Uri) {
        std::fs::write(dir.join(".fpp-lsp"), "scanWorkspace: true\n").unwrap();
        std::fs::write(dir.join("m.fpp"), src).unwrap();

        let root_uri = Uri::from_str(&crate::uri::from_file_path(dir).unwrap()).unwrap();
        let file_uri =
            Uri::from_str(&crate::uri::from_file_path(dir.join("m.fpp")).unwrap()).unwrap();

        let (sender, _receiver) = crossbeam_channel::unbounded();
        let workspace_folders = Some(vec![WorkspaceFolder {
            uri: root_uri,
            name: "test".to_string(),
        }]);
        let mut state = GlobalState::new(workspace_folders, sender, Default::default());

        // Drive the real indexing pipeline: discover the config, scan+parse the
        // workspace, then run semantic analysis.
        state.on_task(Task::ReloadWorkspace);
        state.on_task(Task::LoadFullWorkspace);
        state.on_task(Task::Analysis);

        (state, file_uri)
    }

    fn hover_opt_at(state: &GlobalState, uri: &Uri, position: Position) -> Option<String> {
        let hover = handle_hover(
            state,
            HoverParams {
                text_document_position_params: TextDocumentPositionParams {
                    text_document: TextDocumentIdentifier { uri: uri.clone() },
                    position,
                },
                work_done_progress_params: WorkDoneProgressParams::default(),
            },
        )
        .expect("hover ok")?;
        match hover.contents {
            HoverContents::Markup(MarkupContent { value, .. }) => Some(value),
            other => panic!("expected markup hover, got {other:?}"),
        }
    }

    fn hover_at(state: &GlobalState, uri: &Uri, position: Position) -> String {
        hover_opt_at(state, uri, position).expect("hover present")
    }

    const SM_SRC: &str = "\
module M {
  state machine SM {
    action myAction
    guard myGuard
    signal mySignal
    initial enter Top
    state Top {
      choice Pick { if myGuard enter Top else enter Top }
    }
  }
}
";

    /// Hovering the name of a state machine member *definition* shows that
    /// member's own info (qualified under the state machine), not the enclosing
    /// state machine's. Regression test for the definition-name hover falling
    /// through to the parent `DefStateMachine`.
    #[test]
    fn hover_on_sm_member_definitions() {
        let dir = temp_dir("member-defs");
        let (state, uri) = state_for(&dir, SM_SRC);

        for (needle, expected) in [
            ("myAction", "(Action) SM.myAction"),
            ("myGuard", "(Guard) SM.myGuard"),
            ("mySignal", "(Signal) SM.mySignal"),
            ("Top", "(State) SM.Top"),
            ("Pick", "(Choice) SM.Top.Pick"),
        ] {
            let value = hover_at(&state, &uri, position_of(SM_SRC, needle));
            assert!(
                value.contains(expected),
                "hover on `{needle}` should contain `{expected}`, got:\n{value}"
            );
            assert!(
                !value.contains("(State Machine)"),
                "hover on `{needle}` should not show the parent state machine, got:\n{value}"
            );
        }

        let _ = std::fs::remove_dir_all(&dir);
    }

    const TEMPLATE_SRC: &str = "\
module M {
  port P
  interface Iface {
    output port pOut: P
  }
  module template Tmpl(constant Size: U32, type Elem, instance myInst: Iface) {
    array Arr = [Size] Elem
    topology Top {
      instance myInst
    }
  }
  passive component Comp {
    output port pOut: P
  }
  instance comp: Comp base id 1
  expand Tmpl(constant 3, type U32, instance comp)
}
";

    /// A module template definition and each kind of template parameter are named
    /// by their own hover. Without an arm for them the hover would walk out to the
    /// enclosing definition and describe that instead.
    #[test]
    fn hover_on_template_definition_and_parameters() {
        let dir = temp_dir("template-defs");
        let (state, uri) = state_for(&dir, TEMPLATE_SRC);

        for (needle, expected) in [
            ("Tmpl", "(Module Template) M.Tmpl"),
            ("Size", "(Constant Template Parameter) Size"),
            ("Elem", "(Type Template Parameter) Elem"),
            ("myInst", "(Instance Template Parameter) myInst"),
        ] {
            let value = hover_at(&state, &uri, position_of(TEMPLATE_SRC, needle));
            assert!(
                value.contains(expected),
                "hover on `{needle}` should contain `{expected}`, got:\n{value}"
            );
            assert!(
                !value.contains("(Module) M"),
                "hover on `{needle}` should not describe the enclosing module, got:\n{value}"
            );
        }

        let _ = std::fs::remove_dir_all(&dir);
    }

    /// The name in an expansion specifier is a use of the template, so it hovers
    /// as the template it names.
    #[test]
    fn hover_on_template_expansion_names_the_template() {
        let dir = temp_dir("template-expand");
        let (state, uri) = state_for(&dir, TEMPLATE_SRC);

        // The second `Tmpl` is the one in `expand Tmpl(...)`.
        let value = hover_at(&state, &uri, position_of_nth(TEMPLATE_SRC, "Tmpl", 1));
        assert!(
            value.contains("(Module Template) M.Tmpl"),
            "hover on the expanded template should name it, got:\n{value}"
        );

        let _ = std::fs::remove_dir_all(&dir);
    }

    /// A use inside a template body resolves only where the template is expanded,
    /// so it has no entry in the use-def map of the body as written. It must
    /// produce no hover rather than describing whichever definition encloses it.
    #[test]
    fn hover_on_use_inside_template_body_is_empty() {
        let dir = temp_dir("template-body-use");
        let (state, uri) = state_for(&dir, TEMPLATE_SRC);

        // The second `Elem` and `Size` are the uses in `array Arr = [Size] Elem`.
        for needle in ["Size", "Elem"] {
            let hover = hover_opt_at(&state, &uri, position_of_nth(TEMPLATE_SRC, needle, 1));
            assert!(
                hover.is_none(),
                "hover on the use of `{needle}` in a template body should be empty, got:\n{hover:?}"
            );
        }

        let _ = std::fs::remove_dir_all(&dir);
    }

    const WRITTEN_EXPANSION_SRC: &str = "\
module M {
  module template Tmpl(constant Size: U32) {
  }
  expand Tmpl(constant 3) {
    constant written = Size
    constant other = written
  }
  constant outside = written
}
";

    /// The members of an expansion written in the source are analyzed where they
    /// are written, so a use inside them hovers as the parameter or definition it
    /// names, and a use outside them reaches their definitions.
    #[test]
    fn hover_on_use_inside_written_expansion() {
        let dir = temp_dir("template-written-expand");
        let (state, uri) = state_for(&dir, WRITTEN_EXPANSION_SRC);

        for (needle, nth, expected) in [
            ("Size", 1, "(Constant Template Parameter) Size"),
            ("written", 1, "M.written"),
            ("written", 2, "M.written"),
        ] {
            let value = hover_at(
                &state,
                &uri,
                position_of_nth(WRITTEN_EXPANSION_SRC, needle, nth),
            );
            assert!(
                value.contains(expected),
                "hover on `{needle}` #{nth} should contain `{expected}`, got:\n{value}"
            );
        }

        let _ = std::fs::remove_dir_all(&dir);
    }
}
