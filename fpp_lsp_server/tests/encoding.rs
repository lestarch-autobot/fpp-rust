//! Columns are counted in the position encoding negotiated with the client:
//! UTF-16 code units unless the client offers UTF-8 or UTF-32 (finding 2 of
//! the re-review of unit F; the reviewer's `astral_then_error.fpp` and
//! `astral_then_completion.fpp`). The compiler counts bytes.

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

/// A rocket is 4 bytes, 2 UTF-16 code units and 1 character.
const MODEL: &str = "module M { constant ae = 1 }
constant t = \"\u{1F680}\" + nope
constant u = \"\u{1F680}\" + M.ae
constant v = \"\u{1F680}\" + M.
";

/// The column after the string literal of lines 1 to 3, which starts at
/// column 13, for each encoding a client may offer.
const AFTER_STRING: [(&str, u64); 4] =
    [("none", 17), ("utf-16", 17), ("utf-8", 19), ("utf-32", 16)];

fn position(uri: &str, line: u64, character: u64) -> Value {
    json!({"textDocument": {"uri": uri}, "position": {"line": line, "character": character}})
}

#[test]
fn columns_in_the_encoding_of_the_client() {
    for (encoding, after_string) in AFTER_STRING {
        let workspace = Workspace::new(&format!("encoding_{encoding}"), &[("a.fpp", MODEL)]);
        let uri = workspace.uri("a.fpp");
        let capabilities = match encoding {
            "none" => json!({}),
            _ => json!({"general": {"positionEncodings": [encoding]}}),
        };
        // (Without line 3: a name that is not defined may be defined in a
        // text that goes on after its end, and is not reported there)
        let ends = MODEL.rfind("constant v").unwrap();
        let mut client = Client::start_with(&workspace, capabilities);
        client.open(&uri, &MODEL[..ends]);

        // `nope` and `M.ae` start 3 columns after the string
        let column = after_string + 3;
        let diagnostics = client.diagnostics_when(&uri, |diagnostics| !diagnostics.is_empty());
        let ranges: Vec<_> = diagnostics
            .iter()
            .map(|(line, start, _, end, _)| (*line, *start, *end))
            .collect();
        assert!(
            ranges.contains(&(1, column, column + 4)),
            "{encoding}: {diagnostics:?}"
        );
        client.change(&uri, 2, MODEL);

        let at_use = position(&uri, 2, column + 3);
        let definition = client.request("textDocument/definition", at_use.clone());
        assert_eq!(
            definition["result"]["range"]["start"],
            json!({"line": 0, "character": 20}),
            "{encoding}: {definition}"
        );
        let hover = client.request("textDocument/hover", at_use);
        // The range of the hover is the identifier, after `M.`
        let at_name = json!({"line": 2, "character": column + 2});
        assert_eq!(
            hover["result"]["range"]["start"], at_name,
            "{encoding}: {hover}"
        );
        let references = client.request(
            "textDocument/references",
            json!({
                "textDocument": {"uri": uri},
                "position": {"line": 0, "character": 20},
                "context": {"includeDeclaration": false},
            }),
        );
        assert_eq!(
            references["result"][0]["range"]["start"], at_name,
            "{encoding}: {references}"
        );

        // After `M.` on line 3
        let completion = client.request("textDocument/completion", position(&uri, 3, column + 2));
        let items = match &completion["result"] {
            Value::Array(items) => items.clone(),
            result => result["items"].as_array().cloned().unwrap_or_default(),
        };
        let labels: Vec<_> = items.iter().map(|item| item["label"].clone()).collect();
        assert_eq!(labels, [json!("ae")], "{encoding}: {completion}");

        // The columns of the tokens of line 2: none is past the end of the line,
        // and one is in the name after the string
        let tokens = client.request(
            "textDocument/semanticTokens/full",
            json!({"textDocument": {"uri": uri}}),
        );
        let data: Vec<u64> = tokens["result"]["data"]
            .as_array()
            .unwrap_or_else(|| panic!("{encoding}: {tokens}"))
            .iter()
            .filter_map(Value::as_u64)
            .collect();
        let (mut line, mut start) = (0, 0);
        let mut starts = vec![];
        for token in data.chunks(5) {
            start = if token[0] == 0 {
                start + token[1]
            } else {
                token[1]
            };
            line += token[0];
            if line == 2 {
                starts.push(start);
            }
        }
        assert_eq!(starts, [9, column, column + 2], "{encoding}: {tokens}");
        client.stop();
    }
}
