//! What the handlers answer, not that they answer: each test has a model on
//! which one wrong handler gives another answer (review of area 3, T1 to
//! T4; the plants of `tests/plants/requests`).

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

fn at(uri: &str, line: u32, character: u32) -> Value {
    json!({"textDocument": {"uri": uri}, "position": {"line": line, "character": character}})
}

/// The server with `text` open as the one file of a workspace, and the URI
/// of the file
fn opened(name: &str, text: &str) -> (Workspace, Client, String) {
    let workspace = Workspace::new(name, &[("a.fpp", text), ("c.fppi", "")]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, text);
    client.sync();
    (workspace, client, uri)
}

fn formatted(client: &mut Client, uri: &str) -> Value {
    let options = json!({"tabSize": 2, "insertSpaces": true});
    client.request(
        "textDocument/formatting",
        json!({"textDocument": {"uri": uri}, "options": options}),
    )["result"]
        .clone()
}

/// A definition in the body of a template is one definition in each
/// expansion, and all of them are written at one name: one location.
#[test]
fn a_definition_of_two_expansions_is_one_location() {
    let text = "module template T {\n  constant k = 1\n  constant j = k\n}\nmodule A { expand T() }\nmodule B { expand T() }\n";
    let (_workspace, mut client, uri) = opened("answers_definition", text);
    let answer = client.request("textDocument/definition", at(&uri, 2, 15));
    assert_eq!(
        answer["result"],
        json!({"uri": uri, "range": {"start": {"line": 1, "character": 11}, "end": {"line": 1, "character": 12}}})
    );
    client.stop();
}

/// The link of an `include` in a component: the path as it is written,
/// without the quotes.
#[test]
fn the_link_of_an_include_in_a_component_is_its_path() {
    let text = "module M {\n  passive component C {\n    include \"c.fppi\"\n  }\n}\n";
    let (_workspace, mut client, uri) = opened("answers_link", text);
    let answer = client.request(
        "textDocument/documentLink",
        json!({"textDocument": {"uri": uri}}),
    );
    assert_eq!(
        answer["result"],
        json!([{
            "data": {"origin_uri": uri, "relative_path": "c.fppi"},
            "range": {"start": {"line": 2, "character": 12}, "end": {"line": 2, "character": 20}},
        }])
    );
    client.stop();
}

/// A file with a syntax error is not formatted: no edit, where the same
/// file without the error has one.
#[test]
fn a_file_with_a_syntax_error_has_no_edit() {
    let (_workspace, mut client, uri) =
        opened("answers_format_error", "constant   a = 1\nconstant b =\n");
    assert_eq!(formatted(&mut client, &uri), Value::Null);
    client.change(&uri, 2, "constant   a = 1\nconstant b = 2\n");
    client.sync();
    assert_eq!(
        formatted(&mut client, &uri)[0]["newText"],
        json!("constant a = 1\nconstant b = 2\n")
    );
    client.stop();
}

/// The edit of a file of `\r\n` ends its lines with `\r\n`.
#[test]
fn the_edit_of_a_file_of_crlf_keeps_its_line_ends() {
    let (_workspace, mut client, uri) = opened(
        "answers_format_crlf",
        "constant   a = 1\r\nconstant   b = 2\r\n",
    );
    assert_eq!(
        formatted(&mut client, &uri),
        json!([{
            "newText": "constant a = 1\r\nconstant b = 2\r\n",
            "range": {"start": {"line": 0, "character": 0}, "end": {"line": 2, "character": 0}},
        }])
    );
    client.stop();
}

/// The elements of a file: a component by its qualified name, a state
/// machine that the analysis accepted, and not one that it did not.
#[test]
fn the_elements_are_named_in_full_and_have_no_state_machine_in_error() {
    let text = "module M {\n  passive component C { }\n  state machine Good {\n    initial enter S\n    state S\n  }\n}\n";
    let (_workspace, mut client, uri) = opened("answers_elements", text);
    let elements = |client: &mut Client| -> Vec<(String, String)> {
        client.request("fpp/diagramElements", json!({"uri": uri}))["result"]
            .as_array()
            .expect("a list of elements")
            .iter()
            .map(|e| {
                (
                    e["kind"].as_str().unwrap().to_string(),
                    e["name"].as_str().unwrap().to_string(),
                )
            })
            .collect()
    };
    let pair = |kind: &str, name: &str| (kind.to_string(), name.to_string());
    assert_eq!(
        elements(&mut client),
        [pair("component", "M.C"), pair("stateMachine", "M.Good")]
    );
    // The state machine now enters a state that it does not have
    client.change(&uri, 2, &text.replace("enter S", "enter Nowhere"));
    client.sync();
    assert_eq!(elements(&mut client), [pair("component", "M.C")]);
    client.stop();
}

/// A definition that failed before it had a value is still named: it is
/// described at its own name and at a use, without the value (3.A1).
#[test]
fn a_definition_in_error_is_described_without_its_value() {
    let (_workspace, mut client, uri) =
        opened("answers_hover", "constant a = zz\nconstant b = a\n");
    let hover = |client: &mut Client, line, character| {
        client.request("textDocument/hover", at(&uri, line, character))["result"].clone()
    };
    assert_eq!(
        hover(&mut client, 1, 13)["contents"]["value"],
        json!("(Constant) a")
    );
    assert_eq!(
        hover(&mut client, 0, 9)["contents"]["value"],
        json!("(Constant) a")
    );
    client.stop();
}

/// The delta of the tokens after a change, applied to the tokens before it,
/// gives the tokens that a full request then answers.
#[test]
fn the_delta_of_the_tokens_gives_the_tokens_after_the_change() {
    let (_workspace, mut client, uri) = opened("answers_delta", "constant a = 1\nconstant b = 2\n");
    let document = json!({"uri": uri});
    let before = client.request(
        "textDocument/semanticTokens/full",
        json!({"textDocument": document}),
    )["result"]
        .clone();
    client.change(&uri, 2, "constant a = 1\n");
    client.sync();
    let delta = client.request(
        "textDocument/semanticTokens/full/delta",
        json!({"textDocument": document, "previousResultId": before["resultId"]}),
    )["result"]
        .clone();
    let mut data = before["data"].as_array().expect("tokens").clone();
    // From the last edit to the first, so the offsets of the earlier ones hold
    let mut edits = delta["edits"].as_array().expect("edits").clone();
    edits.sort_by_key(|edit| std::cmp::Reverse(edit["start"].as_u64()));
    for edit in &edits {
        let start = edit["start"].as_u64().unwrap() as usize;
        let count = edit["deleteCount"].as_u64().unwrap() as usize;
        let new = edit["data"].as_array().cloned().unwrap_or_default();
        data.splice(start..start + count, new);
    }
    let after = client.request(
        "textDocument/semanticTokens/full",
        json!({"textDocument": document}),
    )["result"]
        .clone();
    assert_eq!(after["data"].as_array().map(Vec::len), Some(10));
    assert_eq!(Value::Array(data), after["data"]);
    client.stop();
}
