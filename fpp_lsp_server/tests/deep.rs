//! Deep and long input does not take the server down (finding 4 of the
//! external review of unit F): it answers like `fpp-check` does.

mod support;

use support::{Client, Workspace};

const A: &str = "constant a = 1\n";

/// The messages of the diagnostics of `text`, edited into an open file.
fn messages(name: &str, text: &str) -> Vec<String> {
    let workspace = Workspace::new(name, &[("a.fpp", A)]);
    let a = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&a, A);
    assert_eq!(client.diagnostics(&a), []);
    client.change(&a, 2, text);
    let diagnostics = client.diagnostics(&a);
    client.stop();
    diagnostics.into_iter().map(|d| d.4).collect()
}

/// A sum of 20,000 terms nests 20,000 deep; the analysis reaches its last
/// term.
#[test]
fn long_sum() {
    let text = format!("constant a = {}nosuch\n", "1 + ".repeat(20_000));
    assert_eq!(
        messages("deep_long_sum", &text),
        ["symbol nosuch is not defined"]
    );
}

/// Nesting beyond the limit of the parsers is one syntax error.
#[test]
fn deep_parentheses() {
    let text = format!(
        "constant a = {}1{}\n",
        "(".repeat(20_000),
        ")".repeat(20_000)
    );
    assert_eq!(messages("deep_parentheses", &text), ["nesting too deep"]);
}

/// So are modules nested beyond it.
#[test]
fn deep_modules() {
    let text = format!("{}{}", "module M {\n".repeat(2_000), "}\n".repeat(2_000));
    assert_eq!(messages("deep_modules", &text), ["nesting too deep"]);
}
