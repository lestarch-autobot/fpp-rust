//! The annotations of the connections of a direct connection graph
//! (nasa/fpp 3dc4831): the server answers on an annotated connection what it
//! answers on the connection without them, and highlights the annotations.

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

const HEAD: &str = "port P
passive component C {
  @ The output
  output port p: [4] P
  @ The input
  sync input port q: [4] P
}
@ The first instance
instance a: C base id 0x100
instance b: C base id 0x200
topology T {
  instance a
  instance b
  connections C {
";

/// The connections, with and without their annotations
const CONNECTIONS: [(&str, &str); 5] = [
    ("      @ Pre\n    a.p -> b.q @< Post\n", "    a.p -> b.q\n"),
    (
        "  @ Pre 1\n        @ Pre 2\n    a.p[1]->b.q[1] @< Post 1\n        @< Post 2\n",
        "    a.p[1]->b.q[1]\n",
    ),
    ("    b.p -> a.q, @ Pre after a comma\n", "    b.p -> a.q\n"),
    ("    b.p -> a.q # A comment\n", "    b.p -> a.q\n"),
    (
        "    @ Pre of the last connection\n    b.p -> b.q\n    @< Post of the last connection\n",
        "    b.p -> b.q\n",
    ),
];

const TAIL: &str = "  }\n}\n";

fn text(annotated: bool) -> String {
    let connections = CONNECTIONS.map(|(with, without)| if annotated { with } else { without });
    // The two files are one model: each has its module, on the first line
    let module = if annotated { "With" } else { "Without" };
    format!(
        "module {module} {{ {HEAD}{}{TAIL}}}\n",
        connections.concat()
    )
}

/// The lines of the connections and the columns of their names and indices
fn places(text: &str) -> Vec<(usize, usize)> {
    let mut places = vec![];
    for (number, line) in text.lines().enumerate().skip(HEAD.lines().count()) {
        let code = line.split(['@', '#']).next().unwrap_or_default();
        if !code.contains("->") {
            continue;
        }
        let mut word = false;
        for (column, character) in code.char_indices() {
            let is_word = character.is_ascii_alphanumeric();
            if is_word && !word {
                places.push((number, column));
            }
            word = is_word;
        }
    }
    places
}

fn at(uri: &str, (line, column): (usize, usize)) -> Value {
    json!({"textDocument": {"uri": uri}, "position": {"line": line, "character": column}})
}

#[test]
fn an_annotated_connection_is_served_as_the_connection() {
    let (with, without) = (text(true), text(false));
    let workspace = Workspace::new(
        "connection_annotations",
        &[("with.fpp", &with), ("without.fpp", &without)],
    );
    let uris = [workspace.uri("with.fpp"), workspace.uri("without.fpp")];
    let mut client = Client::start(&workspace);
    for (uri, text) in uris.iter().zip([&with, &without]) {
        client.open(uri, text);
        assert_eq!(client.diagnostics(uri), [], "{uri}");
    }

    // Hover and definition on every name and index of every connection
    let (places_with, places_without) = (places(&with), places(&without));
    assert_eq!(places_with.len(), 22);
    assert_eq!(places_with.len(), places_without.len());
    let mut hovers = vec![];
    for (place_with, place_without) in places_with.iter().zip(&places_without) {
        let mut answers = vec![];
        for (uri, place) in [(&uris[0], place_with), (&uris[1], place_without)] {
            let hover = client.request("textDocument/hover", at(uri, *place));
            let definition = client.request("textDocument/definition", at(uri, *place));
            let target = &definition["result"];
            let target = target.get(0).unwrap_or(target);
            let range = target.get("targetSelectionRange").or(target.get("range"));
            let hover = hover["result"]["contents"]["value"]
                .as_str()
                .map(str::to_string);
            let hover = hover.map(|hover| hover.replace("Without.", "With."));
            answers.push((hover, range.cloned()));
        }
        assert_eq!(
            answers[0], answers[1],
            "{place_with:?} and {place_without:?}"
        );
        hovers.push(answers[0].0.clone().unwrap_or_default());
    }
    // The hover of a name is that of its definition: the annotations of the
    // connection are not those of the instance or of the port
    assert!(hovers[0].contains("The first instance"), "{}", hovers[0]);
    assert!(hovers[1].contains("The output"), "{}", hovers[1]);
    assert!(hovers[3].contains("The input"), "{}", hovers[3]);
    for hover in &hovers {
        assert!(!hover.contains("Pre") && !hover.contains("Post"), "{hover}");
    }

    // An annotation is no name: no hover and no definition in it
    for (number, line) in with.lines().enumerate().skip(HEAD.lines().count()) {
        let Some(column) = line.find('@') else {
            continue;
        };
        for column in [column, column + 3, line.len() - 1] {
            let hover = client.request("textDocument/hover", at(&uris[0], (number, column)));
            assert!(hover["result"].is_null(), "{number}:{column}: {hover}");
            let definition =
                client.request("textDocument/definition", at(&uris[0], (number, column)));
            let result = &definition["result"];
            assert!(
                result.is_null() || result.as_array().is_some_and(Vec::is_empty),
                "{number}:{column}: {definition}"
            );
        }
    }

    // The tokens: every annotation is one token from `@` to the end of its
    // line, all of one type, and no other token of a connection has that type
    let tokens = client.request(
        "textDocument/semanticTokens/full",
        json!({"textDocument": {"uri": uris[0]}}),
    );
    let data: Vec<usize> = tokens["result"]["data"]
        .as_array()
        .unwrap_or_else(|| panic!("{tokens}"))
        .iter()
        .filter_map(|value| value.as_u64().map(|value| value as usize))
        .collect();
    let (mut line, mut start) = (0, 0);
    let mut found = vec![];
    for token in data.chunks(5) {
        if token[0] > 0 {
            start = 0;
        }
        line += token[0];
        start += token[1];
        found.push((line, start, token[2], token[3]));
    }
    let lines: Vec<&str> = with.lines().collect();
    let annotation = found
        .iter()
        .find(|(line, start, _, _)| lines[*line][*start..].starts_with('@'))
        .unwrap_or_else(|| panic!("no token at an annotation: {found:?}"))
        .3;
    let mut annotations = 0;
    for (number, text) in lines.iter().enumerate() {
        let of_line = found.iter().filter(|(line, ..)| *line == number);
        let are_annotations: Vec<_> = of_line.filter(|token| token.3 == annotation).collect();
        match text.find('@') {
            Some(column) if !text[..column].contains('#') => {
                assert_eq!(
                    are_annotations,
                    [&(number, column, text.len() - column, annotation)],
                    "line {number}: {text}"
                );
                annotations += 1;
            }
            _ => assert_eq!(
                are_annotations,
                [] as [&(usize, usize, usize, usize); 0],
                "{text}"
            ),
        }
    }
    assert_eq!(annotations, 3 + 9);

    client.stop();
}
