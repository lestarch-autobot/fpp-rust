//! Deep and long input does not take the server down (finding 4 of the
//! external review of unit F): it answers like `fpp-check` does.

#[path = "../../fpp_core/tests/support/growth.rs"]
mod growth;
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

/// Nesting has no limit, as in the reference: the analysis reaches the
/// innermost expression.
#[test]
fn deep_parentheses() {
    let text = format!(
        "constant a = {}nosuch{}\n",
        "(".repeat(20_000),
        ")".repeat(20_000)
    );
    assert_eq!(
        messages("deep_parentheses", &text),
        ["symbol nosuch is not defined"]
    );
}

/// So does it reach the innermost of nested modules.
#[test]
fn deep_modules() {
    let text = format!(
        "{}constant a = nosuch\n{}",
        "module M {\n".repeat(2_000),
        "}\n".repeat(2_000)
    );
    assert_eq!(
        messages("deep_modules", &text),
        ["symbol nosuch is not defined"]
    );
}

/// The long chains of the re-review of unit F (finding 3,
/// `inputs/long/*.fpp`): the server answers each of them like `fpp-check`
/// does, in time. The member chain took 11 GB of memory, since the names of
/// all its prefixes were alive at once. The sum is shorter than the one of the
/// review: the analysis nests as deep as a sum is long, and a build without
/// optimization has the stack for about 100,000 terms.
/// Sixteenth review, finding 6: no bound in seconds; ten times the length
/// takes less than 40 times the time (the server started and stopped in
/// both).
#[test]
fn long_chains() {
    growth::grows_linearly("the length of a chain", 1, |scale| {
        let members = format!("constant a = x{}\n", ".y".repeat(2_000 * scale));
        assert_eq!(
            messages("long_members", &members),
            ["symbol x is not defined"]
        );
        let minus_signs = format!("constant a = {}1\n", "-".repeat(20_000 * scale));
        assert_eq!(messages("long_minus_signs", &minus_signs).len(), 1);
        let terms = format!("constant a = 1{}\n", " + 1".repeat(5_000 * scale));
        assert_eq!(messages("long_terms", &terms), [""; 0]);
    });
}
