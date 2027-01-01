//! Go to definition, hover and references: three answers about what the
//! identifier at a position names (`util/target.rs` has the one resolution)

use crate::global_state::GlobalState;
use crate::phases;
use crate::util::{
    Named, Target, hover_for_node, hover_for_port_instance, hover_for_sm_symbol, hover_for_symbol,
    node_to_location, position_to_offset, target_at,
};
use anyhow::Result;
use lsp_types::{
    GotoDefinitionParams, GotoDefinitionResponse, Hover, HoverContents, HoverParams, Location,
    ReferenceParams, TextDocumentPositionParams,
};

fn target<'a>(state: &'a GlobalState, at: &TextDocumentPositionParams) -> Option<Target<'a>> {
    let offset = position_to_offset(state, &at.text_document.uri, &at.position)?;
    target_at(state, &at.text_document.uri, offset)
}

/// The name in the definition of what the identifier names. On the name of a
/// definition that is the name itself.
pub fn handle_goto_definition(
    state: &GlobalState,
    request: GotoDefinitionParams,
) -> Result<Option<GotoDefinitionResponse>> {
    // The `phase` keyword and the code string of an init specifier jump to the
    // generated topology C++. The phase expression itself is excluded, so it
    // still resolves to the `Fpp.ToCpp.Phases` constant below.
    let at = &request.text_document_position_params;
    if let Some(offset) = position_to_offset(state, &at.text_document.uri, &at.position)
        && let Some(init) = phases::init_spec_at_offset(state, &at.text_document.uri, offset)
    {
        let Some(ctx) = phases::phase_context(state, &init) else {
            return Ok(None);
        };
        let mut locations: Vec<Location> = match phases::generated_targets(state, &ctx) {
            Ok(targets) => targets.iter().filter_map(|t| t.location()).collect(),
            Err(_) => vec![],
        };
        return Ok(match locations.len() {
            0 => None,
            1 => Some(GotoDefinitionResponse::Scalar(locations.remove(0))),
            _ => Some(GotoDefinitionResponse::Array(locations)),
        });
    }
    let Some(target) = target(state, &request.text_document_position_params) else {
        return Ok(None);
    };
    let mut locations = vec![];
    for definition in target.definitions(state) {
        let location = node_to_location(state, definition)?;
        if !locations.contains(&location) {
            locations.push(location);
        }
    }
    Ok(Some(match locations.len() {
        1 => GotoDefinitionResponse::Scalar(locations.remove(0)),
        _ => GotoDefinitionResponse::Array(locations),
    }))
}

/// The description of what the identifier names; nothing where it names
/// nothing
pub fn handle_hover(state: &GlobalState, request: HoverParams) -> Result<Option<Hover>> {
    let position = &request.text_document_position_params;
    if let Some(offset) = position_to_offset(state, &position.text_document.uri, &position.position)
        && let Some(init) = phases::init_spec_at_offset(state, &position.text_document.uri, offset)
    {
        return Ok(phases::hover_for_init_spec(state, &init));
    }
    let Some(target) = target(state, &request.text_document_position_params) else {
        return Ok(None);
    };
    let at = target.range(state);
    let describe = |named: &Named| match named {
        // A definition that the analysis left out for an error is
        // described without what the error makes unknown (its value)
        Named::Symbol(symbol) => (matches!(target.at, fpp_ast::Node::Name(_))
            || crate::util::is_named(symbol))
        .then(|| hover_for_symbol(state, at, symbol)),
        Named::Member(machine, member) => Some(hover_for_sm_symbol(state, at, machine, member)),
        Named::Port(port) => Some(hover_for_port_instance(state, at, port)),
        Named::Definition(name, def) => hover_for_node(state, at, name, *def),
    };
    // An identifier in a file that is included n times, or in the body of
    // a template that is expanded n times, names up to n things: each is
    // described, once
    let mut hovers = target.all().filter_map(describe);
    let Some(mut hover) = hovers.next() else {
        return Ok(None);
    };
    if let HoverContents::Markup(contents) = &mut hover.contents {
        let mut shown = vec![contents.value.clone()];
        for other in hovers {
            if let HoverContents::Markup(other) = other.contents
                && !shown.contains(&other.value)
            {
                contents.value.push_str("\n\n---\n\n");
                contents.value.push_str(&other.value);
                shown.push(other.value);
            }
        }
    }
    Ok(Some(hover))
}

/// The uses of what the identifier names, each as the identifier of the use,
/// and with them the names of its definitions when the client asks for the
/// declaration
pub fn handle_references(
    state: &GlobalState,
    request: ReferenceParams,
) -> Result<Option<Vec<Location>>> {
    let Some(target) = target(state, &request.text_document_position) else {
        return Ok(None);
    };
    let Some(mut locations) = target.references(state) else {
        return Ok(None);
    };
    if request.context.include_declaration {
        for definition in target.definitions(state) {
            if let Ok(location) = node_to_location(state, definition)
                && !locations.contains(&location)
            {
                locations.push(location);
            }
        }
        locations.sort_by(|l1, l2| {
            (l1.uri.as_str(), l1.range.start).cmp(&(l2.uri.as_str(), l2.range.start))
        });
    }
    Ok(Some(locations))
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
    ///
    /// A handler is called with real paths (the server translates the names of
    /// the client where a message enters), so the directory is resolved first.
    fn state_for(dir: &Path, src: &str) -> (GlobalState, Uri) {
        let dir = &dir.canonicalize().unwrap();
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

    /// A use inside a template body is resolved in the expansions of the
    /// template (eleventh review, finding 1): a use of a parameter hovers as
    /// that parameter. (Before, it had no hover: the body as written has no
    /// entry in the use-def map.)
    #[test]
    fn hover_on_use_inside_template_body_names_the_parameter() {
        let dir = temp_dir("template-body-use");
        let (state, uri) = state_for(&dir, TEMPLATE_SRC);

        // The second `Elem` and `Size` are the uses in `array Arr = [Size] Elem`.
        for (needle, expected) in [
            ("Size", "(Constant Template Parameter) Size"),
            ("Elem", "(Type Template Parameter) Elem"),
        ] {
            let value = hover_at(&state, &uri, position_of_nth(TEMPLATE_SRC, needle, 1));
            assert!(
                value.contains(expected),
                "hover on the use of `{needle}` in a template body, got:\n{value}"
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
