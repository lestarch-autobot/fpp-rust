//! What a completion writes into the text when it is accepted (finding 3
//! of the seventeenth external review of unit F).
//!
//! The server says what is replaced (`textEdit`): the word before the
//! cursor with the `$` that starts it. A client that took its own word
//! for it, and does not count `$` to a word (Neovim), wrote `$$module`
//! for the candidate `module` after a typed `$m`; and before the
//! sixteenth review the name was written without its `$`. The model
//! (`tests/models/completion-insert`) names everything by a keyword; the
//! reference accepts it (`scripts/server-fixtures.py`). Each case types
//! part of a use of the model, accepts one candidate as the protocol says
//! an edit is applied, and compares the text.

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

/// File, a use that is written in it, what is typed in its place (`|`:
/// the cursor), the candidate that is accepted, what is then written in
/// the place of the use
const CASES: &[(&str, &str, &str, &str, &str)] = &[
    // The forms of the review: a typed `$`, a qualified name with and
    // without it, a name that needs none
    ("b.fpp", "$module.$constant", "$m|", "module", "$module"),
    ("b.fpp", "$module.$constant", "m|", "module", "$module"),
    ("b.fpp", "$module.$constant", "|", "module", "$module"),
    (
        "b.fpp",
        "$module.$constant",
        "$module.$c|",
        "constant",
        "$module.$constant",
    ),
    (
        "b.fpp",
        "$module.$constant",
        "$module.c|",
        "constant",
        "$module.$constant",
    ),
    (
        "b.fpp",
        "$module.$constant",
        "$module.|",
        "constant",
        "$module.$constant",
    ),
    (
        "b.fpp",
        "$module.$enum.$type",
        "$module.$enum.$t|",
        "type",
        "$module.$enum.$type",
    ),
    (
        "b.fpp",
        "$module.$enum.$type",
        "$module.$enum.t|",
        "type",
        "$module.$enum.$type",
    ),
    (
        "b.fpp",
        "$module.$enum.$type",
        "$module.$e|",
        "enum",
        "$module.$enum",
    ),
    (
        "b.fpp",
        "$module.plain",
        "$module.p|",
        "plain",
        "$module.plain",
    ),
    (
        "b.fpp",
        "$module.plain",
        "$module.$p|",
        "plain",
        "$module.plain",
    ),
    (
        "b.fpp",
        "$module.plain",
        "$module.|",
        "plain",
        "$module.plain",
    ),
    // The cursor in a word: what is after it stays
    (
        "b.fpp",
        "$module.$constant",
        "$module.$c|onstant",
        "constant",
        "$module.$constantonstant",
    ),
    (
        "b.fpp",
        "$module.$constant",
        "$m|.$constant",
        "module",
        "$module.$constant",
    ),
    // Other places of a name
    (
        "b.fpp",
        "[2] $module.$struct",
        "[2] $module.$s|",
        "struct",
        "[2] $module.$struct",
    ),
    ("b.fpp", "T = $type", "T = $t|", "type", "T = $type"),
    (
        "b.fpp",
        "i2: $component",
        "i2: $c|",
        "component",
        "i2: $component",
    ),
    (
        "a.fpp",
        "$input: $port",
        "$input: $p|",
        "port",
        "$input: $port",
    ),
    (
        "a.fpp",
        "$input: $port",
        "$input: Fw.$o|",
        "on",
        "$input: Fw.$on",
    ),
    (
        "a.fpp",
        "$input: $port",
        "$input: Fw.o|",
        "on",
        "$input: Fw.$on",
    ),
    (
        "a.fpp",
        "instance $queue\n",
        "instance $q|\n",
        "queue",
        "instance $queue\n",
    ),
    (
        "a.fpp",
        "instance $import.$id\n",
        "instance $import.$i|\n",
        "id",
        "instance $import.$id\n",
    ),
    (
        "a.fpp",
        "-> $queue.$input",
        "-> $queue.$i|",
        "input",
        "-> $queue.$input",
    ),
    ("a.fpp", "-> $queue.$input", "-> $q|", "queue", "-> $queue"),
    (
        "a.fpp",
        "$instance.$telemetry\n",
        "$instance.$t|\n",
        "telemetry",
        "$instance.$telemetry\n",
    ),
    (
        "a.fpp",
        "$import.$id.$event\n",
        "$import.$id.$e|\n",
        "event",
        "$import.$id.$event\n",
    ),
    (
        "a.fpp",
        "do { $action }",
        "do { $a| }",
        "action",
        "do { $action }",
    ),
    (
        "a.fpp",
        "if $guard do",
        "if $g| do",
        "guard",
        "if $guard do",
    ),
    (
        "a.fpp",
        "on $signal if",
        "on $s| if",
        "signal",
        "on $signal if",
    ),
    (
        "a.fpp",
        "} enter $choice",
        "} enter $c|",
        "choice",
        "} enter $choice",
    ),
    (
        "a.fpp",
        "$topology: $array",
        "$topology: $a|",
        "array",
        "$topology: $array",
    ),
];

/// The names offered after `Demo.` and what is typed: those that start with
/// it, in any case. (5.F11: all of them were, whatever was typed.)
#[test]
fn only_what_starts_with_the_typed_word_is_offered() {
    let model = |typed: &str| {
        format!(
            "module Demo {{\n  constant plain = 1\n  constant place = 2\n  constant Pi = 3\n  \
             constant x = 4\n}}\nconstant q = Demo.{typed}\n"
        )
    };
    let workspace = Workspace::new("completion_prefix", &[("a.fpp", &model("x"))]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, &model("x"));
    for (version, (typed, expected)) in [
        ("", &["Pi", "place", "plain", "x"][..]),
        ("p", &["Pi", "place", "plain"]),
        ("pl", &["place", "plain"]),
        ("PLA", &["place", "plain"]),
        ("plai", &["plain"]),
        ("plain", &["plain"]),
        ("lain", &[]),
        ("$pl", &["place", "plain"]),
    ]
    .into_iter()
    .enumerate()
    {
        client.change(&uri, version as u64 + 2, &model(typed));
        let answer = client.request(
            "textDocument/completion",
            json!({"textDocument": {"uri": uri},
                   "position": {"line": 6, "character": "constant q = Demo.".len() + typed.len()}}),
        );
        let mut labels: Vec<&str> = (answer["result"].as_array().into_iter().flatten())
            .map(|item| item["label"].as_str().unwrap())
            .collect();
        labels.sort_unstable();
        assert_eq!(labels, expected, "`{typed}`: {answer}");
    }
    client.stop();
}

/// The offset of a position in `text`
fn offset(text: &str, position: &Value) -> usize {
    let line = position["line"].as_u64().unwrap() as usize;
    let before: usize = text.split('\n').take(line).map(|line| line.len() + 1).sum();
    before + position["character"].as_u64().unwrap() as usize
}

#[test]
fn an_accepted_completion_writes_the_name() {
    let models =
        std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/completion-insert");
    let read = |file: &str| std::fs::read_to_string(models.join(file)).unwrap();
    let (a, b, fw) = (read("a.fpp"), read("b.fpp"), read("fw.fpp"));
    let workspace = Workspace::new(
        "completion_insert",
        &[("a.fpp", &a), ("b.fpp", &b), ("fw.fpp", &fw)],
    );
    let mut client = Client::start(&workspace);
    client.open(&workspace.uri("a.fpp"), &a);
    client.open(&workspace.uri("b.fpp"), &b);
    let mut version = 1;
    for (file, written, typed, label, expected) in CASES {
        let whole = if *file == "a.fpp" { &a } else { &b };
        let at = whole
            .find(written)
            .unwrap_or_else(|| panic!("{written} in {file}"));
        let cursor = at + typed.find('|').expect("a cursor");
        let typed = typed.replace('|', "");
        let text = format!("{}{typed}{}", &whole[..at], &whole[at + written.len()..]);
        let uri = workspace.uri(file);
        version += 1;
        client.change(&uri, version, &text);
        let line = text[..cursor].matches('\n').count();
        let character = cursor - text[..cursor].rfind('\n').map_or(0, |end| end + 1);
        let answer = client.request(
            "textDocument/completion",
            json!({"textDocument": {"uri": uri},
                   "position": {"line": line, "character": character}}),
        );
        let items = match &answer["result"] {
            Value::Array(items) => items.clone(),
            list => list["items"].as_array().cloned().unwrap_or_default(),
        };
        let case = format!("{file}: `{typed}` typed for `{written}`, `{label}` accepted");
        let item = (items.iter())
            .find(|item| item["label"] == *label && item["kind"] != 14)
            .unwrap_or_else(|| panic!("{case}: not offered: {answer}"));
        // As the protocol says: the range is replaced by the new text
        let edit = &item["textEdit"];
        let (start, end) = (
            offset(&text, &edit["range"]["start"]),
            offset(&text, &edit["range"]["end"]),
        );
        assert_eq!(end, cursor, "{case}: the range ends at the cursor: {item}");
        let new = edit["newText"].as_str().expect("the new text");
        let accepted = format!("{}{new}{}", &text[..start], &text[end..]);
        let wanted = format!("{}{expected}{}", &whole[..at], &whole[at + written.len()..]);
        assert_eq!(accepted, wanted, "{case}: {item}");
        // What a client compares with what is written in the range. Only
        // what starts with that is offered: a client that does not filter
        // (Neovim 0.11) accepted the first of all the names. In any case,
        // as the server filters (`completion_at`): `A` after `$a`
        for item in &items {
            let filter = (item["filterText"].as_str()).unwrap_or(item["label"].as_str().unwrap());
            let written = &text[start..cursor];
            assert!(
                (filter.get(..written.len()))
                    .is_some_and(|start| start.eq_ignore_ascii_case(written)),
                "{case}: `{}` is written in the range, the filter text is `{filter}`: {item}",
                &text[start..cursor]
            );
        }
        // A client that knows no `textEdit` writes this in the place of
        // what it takes for the word
        let insert = item["insertText"].as_str().unwrap_or(label);
        assert_eq!(insert, new, "{case}");
        // No keyword and no type of the language is a name after `$`
        if text[start..cursor].starts_with('$') {
            for item in &items {
                assert!(
                    item["kind"] != 14 && item["label"] != "U32",
                    "{case}: {item} is offered after `$`"
                );
            }
        }
    }
    client.stop();
}
