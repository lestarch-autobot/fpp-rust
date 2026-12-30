//! What the analysis publishes beside a syntax error, where it goes on
//! past it: on each model one rule of the continuation decides, and
//! without the rule another error is published (review of area 1,
//! finding 4; the plants of `tests/plants/continuation`).

mod support;

use support::{Client, Workspace};

/// Line, column and first line of the message of each diagnostic of `text`
fn published(name: &str, text: &str) -> Vec<(u64, u64, String)> {
    let workspace = Workspace::new(name, &[("a.fpp", text)]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, text);
    client.sync();
    let found = client
        .diagnostics(&uri)
        .into_iter()
        .map(|found| {
            let message = found.4.lines().next().unwrap_or_default().to_string();
            (found.0, found.1, message)
        })
        .collect();
    client.stop();
    found
}

fn one(line: u64, column: u64, message: &str) -> Vec<(u64, u64, String)> {
    vec![(line, column, message.to_string())]
}

/// A name that is not defined may be the name that is not written yet at
/// a definition of its kind: the error follows from the syntax error.
#[test]
fn a_use_that_may_name_what_is_not_written_reports_nothing() {
    for (text, syntax) in [
        (
            "module M { type \n array A = [2] T\n array B = [2] T }",
            one(0, 11, "} expected"),
        ),
        (
            "module M { port \n passive component C { sync input port p: P\n sync input port q: R } }",
            one(0, 16, "identifier expected"),
        ),
    ] {
        assert_eq!(published("continuation_follows", text), syntax, "{text}");
    }
}

/// A member reports its first error, as the reference does, which ends
/// there: the two transitions of the state are one member.
#[test]
fn a_member_reports_one_error() {
    let text = "state machine S { state A { on enter B\n on enter C } }";
    assert_eq!(
        published("continuation_one", text),
        one(0, 28, "} expected")
    );
}

/// What a member reports that uses a definition with a member left out
/// may follow from what the definition lacks.
#[test]
fn a_use_of_what_holds_a_member_left_out_reports_nothing() {
    for (text, syntax) in [
        (
            "topology T { instance \n }\ntopology U { import T\n import T }",
            one(1, 1, "identifier expected"),
        ),
        (
            "module M { type \n enum E { A, B } }\narray A = [2] M.E default [1, 2]",
            one(0, 11, "} expected"),
        ),
    ] {
        assert_eq!(published("continuation_holds", text), syntax, "{text}");
    }
}
