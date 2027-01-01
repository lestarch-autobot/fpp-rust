//! Details of single answers (close-out review of unit F, findings 3.L1,
//! 3.F1, 3.C2 and 3.X1). The refusals that the completion test takes for
//! granted are those of `fpp-check` of the reference on each model.
#![cfg(test)]

use crate::global_state::GlobalState;
use crate::navigation_sweep_tests::{scratch, workspace};
use lsp_types::*;
use std::path::{Path, PathBuf};
use std::str::FromStr;

/// A workspace of the files, and the path of the first
fn workspace_of(name: &str, files: &[(&str, &str)]) -> (GlobalState, PathBuf) {
    let directory = scratch(&format!("protocol-detail/{name}"));
    for (file, text) in files {
        std::fs::write(directory.join(file), text).unwrap();
    }
    (workspace(&directory), directory.join(files[0].0))
}

fn document(file: &Path) -> TextDocumentIdentifier {
    TextDocumentIdentifier {
        uri: Uri::from_str(&crate::uri::from_file_path(file).unwrap()).unwrap(),
    }
}

/// The position of byte `at` of a text of ASCII
fn position(text: &str, at: usize) -> Position {
    let line_start = text[..at].rfind('\n').map_or(0, |i| i + 1);
    Position {
        line: text[..at].matches('\n').count() as u32,
        character: (at - line_start) as u32,
    }
}

fn place(file: &Path, position: Position) -> TextDocumentPositionParams {
    TextDocumentPositionParams {
        text_document: document(file),
        position,
    }
}

/// 3.L1: a link goes to the file that the compiler reads, whose name is the
/// value of the string and not its text
#[test]
fn the_link_of_an_include_is_the_value_of_its_string() {
    let text = "include \"q\\\"q.fppi\"\ninclude \"\\d.fppi\"\ninclude \"\"\"\n  t.fppi\"\"\"\n";
    let (state, file) = workspace_of("links", &[("a.fpp", text)]);
    let links = crate::handlers::handle_document_link_request(
        &state,
        DocumentLinkParams {
            text_document: document(&file),
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
        },
    );
    let names: Vec<String> = (links.unwrap().unwrap().into_iter())
        .map(|link| {
            let link = crate::handlers::handle_document_link_resolve(&state, link).unwrap();
            let path = crate::uri::to_file_path(link.target.unwrap().as_str()).unwrap();
            assert_eq!(path.parent(), file.parent());
            path.file_name().unwrap().to_string_lossy().into_owned()
        })
        .collect();
    assert_eq!(names, ["q\"q.fppi", "d.fppi", "t.fppi"]);
}

/// 3.F1: a formatted file gets no edit, whatever its line ends are
#[test]
fn a_formatted_file_gets_no_edit() {
    let formatted = "module M {\n    constant a = 1\n}\n";
    let crlf = formatted.replace('\n', "\r\n");
    let wide = formatted.replace("    constant", "  constant");
    for (name, text, edits) in [("lf", formatted, 0), ("crlf", &crlf, 0), ("wide", &wide, 1)] {
        let (state, file) = workspace_of(name, &[("a.fpp", text)]);
        let answer = crate::handlers::handle_formatting(
            &state,
            DocumentFormattingParams {
                text_document: document(&file),
                options: FormattingOptions {
                    // Not used: the style is that of `.fpp-format`
                    tab_size: 6,
                    insert_spaces: true,
                    ..Default::default()
                },
                work_done_progress_params: Default::default(),
            },
        );
        let answer = answer.unwrap().expect("an answer");
        assert_eq!(answer.len(), edits, "{name}: {answer:?}");
        if edits > 0 {
            assert_eq!(answer[0].new_text, formatted, "{name}");
        }
    }
}

/// 3.C2: what is offered at `|`. A definition is not offered inside itself
/// where the reference refuses the use, nor is an outer definition of the
/// same name, which is not what the name says there; it is offered where the
/// reference accepts it
#[test]
fn a_definition_is_offered_inside_itself_only_where_it_may_be_used() {
    const CASES: &[(&str, &str, bool)] = &[
        ("constant z = |", "z", false),
        ("module M { constant z = M.| }", "z", false),
        ("module M { constant z = 1 }\nconstant z = M.|", "z", true),
        ("constant z = 1\nmodule M { constant z = | }", "z", false),
        ("array Q = [2] |", "Q", false),
        ("type Q = |", "Q", false),
        ("struct Q { a: | }", "Q", false),
        ("enum E : | { A }", "E", false),
        ("enum E { A = 1, B = | }", "B", false),
        ("enum E { A = 1, B = | }", "A", true),
        ("enum E { A = 1, B = | }", "E", true),
        ("enum E { A } default |", "E", true),
        ("interface I { import | }", "I", false),
        ("topology T { import | }", "T", false),
        ("topology T { instance | }", "T", false),
        ("module template T() { expand |() }", "T", false),
        ("module M { constant b = | }", "M", true),
        (
            "passive component C { type T\n array A = [2] | }",
            "C",
            true,
        ),
        (
            "state machine S { action a: |\n initial enter X\n state X }",
            "S",
            true,
        ),
        // The states of a state machine are an enumeration in it: without a
        // body it has none, and no name starts with it
        ("state machine S\narray A = [2] |", "S", false),
        ("state machine S\nconstant a = |", "S", false),
        // (the reference refuses one without a body wherever a type is
        // written, "not a type symbol", and takes one with a body there)
        ("state machine S\nstruct T { x: | }", "S", false),
        ("state machine S\nport P(a: |)", "S", false),
        (
            "passive component K { state machine S }\ntype T = K.|",
            "S",
            false,
        ),
        (
            "state machine S {\n initial enter X\n state X }\nstruct T { x: | }",
            "S",
            true,
        ),
        (
            "state machine S {\n initial enter X\n state X }\nport P(a: |)",
            "S",
            true,
        ),
        (
            "passive component K { state machine S {\n initial enter X\n state X } }\ntype T = K.|",
            "S",
            true,
        ),
        (
            "state machine S {\n initial enter X\n state X }\narray A = [2] |",
            "S",
            true,
        ),
        (
            "state machine S { guard g\n initial enter C\n choice C { if g enter | else enter X }\n state X }",
            "C",
            false,
        ),
        (
            "state machine S { signal s\n initial enter X\n state X { on s enter | } }",
            "X",
            true,
        ),
    ];
    for (index, (model, name, offered)) in CASES.iter().enumerate() {
        let at = model.find('|').unwrap();
        let text = model.replace('|', "");
        let (state, file) = workspace_of(&format!("own-{index}"), &[("a.fpp", &text)]);
        let answer = crate::handlers::handle_completion(
            &state,
            CompletionParams {
                text_document_position: place(&file, position(&text, at)),
                work_done_progress_params: Default::default(),
                partial_result_params: Default::default(),
                context: None,
            },
        );
        let Ok(Some(CompletionResponse::Array(items))) = answer else {
            panic!("{model}: {answer:?}")
        };
        let labels: Vec<&str> = items.iter().map(|item| item.label.as_str()).collect();
        assert_eq!(
            labels.contains(name),
            *offered,
            "{name} in {model}: {labels:?}"
        );
        assert!(items.iter().all(|item| item.data.is_none()), "{items:?}");
    }
}

const NAMES: &str = "\
port P
interface I { output port io: P }
passive component C {
  sync input port pin: P
  output port pout: P
  match pout with pin
}
module template T(constant n: U32, type Ty, instance inst: I) {
  array A = [n] Ty
  topology Sub {
    instance inst
    port sp = inst.io
  }
}
instance c1: C base id 0x100
instance c3: C base id 0x180
topology Top {
  instance c1
  instance c3
  port tp = c1.pin
  connections X {
    c1.pout -> c3.pin
    c3.pout -> c1.pin
  }
}
topology Outer {
  import Top
  port op = Top.tp
}
passive component D { import I }
instance d: D base id 0x300
module E { expand T(constant 3, type U32, instance d) }
";

fn hover(state: &GlobalState, file: &Path, position: Position) -> String {
    let answer = crate::handlers::handle_hover(
        state,
        HoverParams {
            text_document_position_params: place(file, position),
            work_done_progress_params: Default::default(),
        },
    );
    match answer {
        Ok(Some(Hover {
            contents: HoverContents::Markup(text),
            ..
        })) => text.value,
        other => panic!("{position:?}: {other:?}"),
    }
}

/// The bytes at which `name` stands alone in [`NAMES`]
fn places_of(name: &str) -> Vec<usize> {
    let letter = |c: Option<char>| c.is_some_and(|c| c.is_alphanumeric());
    (NAMES.match_indices(name))
        .map(|(at, _)| at)
        .filter(|at| {
            !letter(NAMES[..*at].chars().next_back())
                && !letter(NAMES[at + name.len()..].chars().next())
        })
        .collect()
}

/// 3.X1: a port is described at its definition as at its uses
#[test]
fn a_port_has_one_hover() {
    let (state, file) = workspace_of("hover", &[("a.fpp", NAMES)]);
    assert_eq!(state.diagnostics.all(), Default::default());
    for (name, places, text) in [
        ("pin", 5, "(input port) pin: P()"),
        ("pout", 4, "(output port) pout: P()"),
        ("io", 2, "(output port) io: P()"),
        ("tp", 2, "(input port) tp: P()"),
        ("sp", 1, "(output port) sp: P()"),
    ] {
        let hovers: Vec<String> = (places_of(name).into_iter())
            .map(|at| hover(&state, &file, position(NAMES, at)))
            .collect();
        assert_eq!(hovers, vec![text; places], "{name}");
    }
}

/// 1.F2: a port of a component that is left out (its text is not all read)
/// is described with the kind that it has in the analysis, without its type
#[test]
fn a_port_of_a_component_that_is_left_out_keeps_its_kind() {
    let text = "port P\npassive component C {\n  sync input port pin: P\n  output port pout: P\n  \
                command recv port cmdIn\n  time get port timeOut\n  internal port ip\n  \
                event E severity warning high id 2 \\\n    throttle 5\n}\n";
    let (state, file) = workspace_of("hover-left-out", &[("a.fpp", text)]);
    assert_eq!(state.diagnostics.all().len(), 1);
    for (name, wanted) in [
        ("pin", "(input port) pin"),
        ("pout", "(output port) pout"),
        ("cmdIn", "(input port) cmdIn"),
        ("timeOut", "(output port) timeOut"),
        ("ip", "(none port) ip"),
    ] {
        let at = text.find(name).unwrap();
        assert_eq!(hover(&state, &file, position(text, at)), wanted, "{name}");
    }
}

/// Vector and range types (docs/V4.md)
#[test]
fn vectors_and_ranges_are_described() {
    let text = "type FwSizeStoreType = U16\nconstant least = 1\n\
                vector V = <least + 2> U8 in [least, 9] default < 2 >\n\
                type R = F32 in (--, 2.5)\nstruct S { v: V, r: R }\n\
                constant c = < 1, 2 >\n";
    let (state, file) = workspace_of("vectors", &[("a.fpp", text)]);
    assert_eq!(state.diagnostics.all(), Default::default());
    for (at, wanted) in [
        ("V = <", "(Vector) V"),
        ("V, r", "(Vector) V"),
        ("R = F32", "(Type Alias) R"),
        ("c = <", "(Constant) c = < 1, 2 >"),
        ("least + 2", "(Constant) least = 1"),
        ("least, 9", "(Constant) least = 1"),
    ] {
        let at = text.find(at).unwrap();
        assert_eq!(hover(&state, &file, position(text, at)), wanted);
    }
}

/// The type of each semantic token of a file, by its line and character
fn token_types(
    state: &mut GlobalState,
    file: &Path,
) -> std::collections::BTreeMap<(u32, u32), u32> {
    let answer = crate::handlers::handle_semantic_tokens_full(
        state,
        SemanticTokensParams {
            text_document: document(file),
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
        },
    );
    let Ok(Some(SemanticTokensResult::Tokens(tokens))) = answer else {
        panic!("{answer:?}")
    };
    let mut kinds = std::collections::BTreeMap::new();
    let (mut line, mut start) = (0, 0);
    for token in tokens.data {
        if token.delta_line > 0 {
            start = 0;
        }
        line += token.delta_line;
        start += token.delta_start;
        kinds.insert((line, start), token.token_type);
    }
    kinds
}

/// 3.X1: a parameter of a template has one token type, where it is declared
/// and where it is used
#[test]
fn a_template_parameter_has_one_token_type() {
    use crate::lsp::semantic_tokens::SemanticTokenKind;
    let (mut state, file) = workspace_of("tokens", &[("a.fpp", NAMES)]);
    let kinds = token_types(&mut state, &file);
    for (name, places, kind) in [
        ("n", 2, SemanticTokenKind::Constant),
        ("Ty", 2, SemanticTokenKind::TypeTemplateArg),
        ("inst", 3, SemanticTokenKind::InstanceTemplateArg),
    ] {
        let found: Vec<Option<u32>> = (places_of(name).into_iter())
            .map(|at| position(NAMES, at))
            .map(|at| kinds.get(&(at.line, at.character)).copied())
            .collect();
        assert_eq!(found, vec![Some(kind as u32); places], "{name}");
    }
}

/// The name of a vector has the token type of an array's, where it is defined
/// and where it is used
#[test]
fn a_vector_has_one_token_type() {
    use crate::lsp::semantic_tokens::SemanticTokenKind;
    let text = "type FwSizeStoreType = U16\nvector V = <3> U8\nstruct S { v: V }\n";
    let (mut state, file) = workspace_of("vector_tokens", &[("a.fpp", text)]);
    let kinds = token_types(&mut state, &file);
    for (at, kind) in [
        ("V = <", SemanticTokenKind::ArrayType),
        ("3>", SemanticTokenKind::Number),
        ("V }", SemanticTokenKind::ArrayType),
    ] {
        let place = position(text, text.find(at).unwrap());
        let found = kinds.get(&(place.line, place.character)).copied();
        assert_eq!(found, Some(kind as u32), "{at}");
    }
}
