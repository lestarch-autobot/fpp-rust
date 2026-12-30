//! `Parse::visit`: every node and every token of the tree, in the order
//! of the text (review of area 6, E3).

use fpp_lsp_parser::{
    Parse, SyntaxNode, SyntaxToken, TopEntryPoint, Visitor, VisitorResult, parse,
};

const TEXT: &str = "module M {\n  constant a = [1, 2]\n}\n";

#[derive(Default)]
struct Seen {
    nodes: usize,
    text: String,
}

struct All;

impl Visitor for All {
    type State = Seen;

    fn visit_node(&self, state: &mut Seen, _: &SyntaxNode) -> VisitorResult {
        state.nodes += 1;
        VisitorResult::Recurse
    }

    fn visit_token(&self, state: &mut Seen, token: &SyntaxToken) {
        state.text.push_str(token.text());
    }
}

/// Only the root: `Next` leaves the children of a node out
struct Root;

impl Visitor for Root {
    type State = Seen;

    fn visit_node(&self, state: &mut Seen, _: &SyntaxNode) -> VisitorResult {
        state.nodes += 1;
        VisitorResult::Next
    }

    fn visit_token(&self, state: &mut Seen, token: &SyntaxToken) {
        state.text.push_str(token.text());
    }
}

#[test]
fn the_visitor_sees_every_node_and_token() {
    let tree: Parse = parse(TEXT, TopEntryPoint::Module);
    let mut seen = Seen::default();
    tree.visit(&mut seen, &All);
    assert_eq!(seen.text, TEXT);
    assert_eq!(seen.nodes, tree.syntax_node().descendants().count());
    assert!(seen.nodes > 3, "{}", seen.nodes);

    let mut seen = Seen::default();
    tree.visit(&mut seen, &Root);
    assert_eq!((seen.nodes, seen.text.as_str()), (1, ""));
}
