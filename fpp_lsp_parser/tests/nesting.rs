//! Deep and long input (finding 4 of the external review of unit F): the
//! lossless syntax tree is made for exactly the nesting that the compiler tools
//! accept, reports deeper input as one error, and takes linear time and
//! memory on an expression of many operators.

#[path = "../../fpp_core/tests/support/growth.rs"]
mod growth;

use fpp_lsp_parser::{TopEntryPoint, parse};

/// Counts the diagnostics that `fpp_parser` reports.
struct CountingEmitter<'a>(&'a mut usize);

impl fpp_core::DiagnosticEmitter for CountingEmitter<'_> {
    fn emit(&mut self, _: fpp_core::DiagnosticData) {
        *self.0 += 1;
    }
}

/// Whether `fpp_parser` parses `text` as a translation unit without error.
fn compiler_parser_accepts(text: &str) -> bool {
    let mut errors = 0;
    let mut ctx = fpp_core::CompilerContext::new(CountingEmitter(&mut errors));
    fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        fpp_parser::parse(src, |p| p.trans_unit(), None);
    });
    drop(ctx);
    errors == 0
}

/// The messages of the errors that `fpp_lsp_parser` reports on `text`.
fn lossless_parser_errors(text: &str) -> Vec<String> {
    let parse = parse(text, TopEntryPoint::Module);
    parse.errors().iter().map(ToString::to_string).collect()
}

/// The constructs that contain themselves, nested `depth` deep.
fn nested(depth: usize) -> Vec<(&'static str, String)> {
    let wrap = |open: &str, inner: &str, close: &str| {
        format!("{}{inner}{}", open.repeat(depth), close.repeat(depth))
    };
    vec![
        (
            "parentheses",
            format!("constant a = {}", wrap("(", "1", ")")),
        ),
        ("arrays", format!("constant a = {}", wrap("[", "1", "]"))),
        ("structs", format!("constant a = {}", wrap("{x=", "1", "}"))),
        ("members", format!("constant a = {}", wrap("(", "b", ").c"))),
        ("modules", wrap("module M {\n", "", "}\n")),
        (
            "states",
            format!("state machine S {{\n{}}}", wrap("state T {\n", "", "}\n")),
        ),
    ]
}

/// With and without the lossless tree, nesting has no limit: these depths are above what
/// the native image of the reference accepts (4,866 parentheses, 3,254 states).
#[test]
fn deep_nesting_is_accepted_with_and_without_the_tree() {
    fpp_core::stack::with_large_stack(|| {
        for depth in [255, 256, 257, 8_191, 8_192, 8_193, 20_000] {
            for (construct, text) in nested(depth) {
                let errors = lossless_parser_errors(&text);
                assert!(
                    errors.is_empty(),
                    "{construct} nested {depth} deep: {errors:?}"
                );
                assert!(
                    compiler_parser_accepts(&text),
                    "{construct} nested {depth} deep"
                );
            }
        }
    })
    .unwrap();
}

/// A long array is not nested and is accepted with and without the tree. A sum of as many
/// terms nests as deep as it is long, since the operators associate to the
/// left: both accept it (`long_chains_are_accepted`).
#[test]
fn long_expressions_are_accepted() {
    fpp_core::stack::with_large_stack(|| {
        let sum = format!("constant a = {}1\n", "1 + ".repeat(100_000));
        let array = format!("constant a = [{}1]\n", "1, ".repeat(100_000));
        assert_eq!(lossless_parser_errors(&array), [] as [&str; 0]);
        assert_eq!(lossless_parser_errors(&sum), [] as [&str; 0]);
        for text in [sum, array] {
            assert!(compiler_parser_accepts(&text));
        }
    })
    .unwrap();
}

/// The chains of the re-review of unit F (finding 3), as (name, text):
/// `inputs/long/dot_chain_20000.fpp`, `unary_minus_200000.fpp` and
/// `binary_chain_300000.fpp`, and a chain of subscripts.
fn chains(length: usize) -> Vec<(&'static str, String)> {
    vec![
        (
            "members",
            format!("constant a = x{}\n", ".y".repeat(length)),
        ),
        (
            "subscripts",
            format!("constant a = x{}\n", "[0]".repeat(length)),
        ),
        // A sign has no sign as its operand: this is no chain, and one error
        (
            "minus signs",
            format!("constant a = {}1\n", "--".repeat(length + 1)),
        ),
        (
            "terms",
            format!("constant a = 1{}\n", " + 1".repeat(length)),
        ),
        (
            "factors",
            format!("constant a = 1{}\n", "*1".repeat(length)),
        ),
    ]
}

/// A chain makes a tree as deep as it is long. The tree is built for any
/// length the compiler tools accept (fourth review of unit F, finding 5:
/// `inputs/modediff/chain1100.fpp`), in time linear in the length: the chains
/// of the review take seconds together (one took more than 2 minutes).
/// Sixteenth review, finding 6: no bound in seconds; ten times the length
/// takes less than 40 times the time.
#[test]
fn long_chains_are_accepted() {
    let accepted = |lengths: &[usize]| {
        let lengths = lengths.to_vec();
        fpp_core::stack::with_large_stack(move || {
            for length in lengths {
                for (chain, text) in chains(length) {
                    let errors = lossless_parser_errors(&text);
                    let expected: &[&str] = match chain {
                        "minus signs" => &["expression expected"],
                        _ => &[],
                    };
                    assert_eq!(errors, expected, "{chain} of {length}");
                    assert_eq!(
                        compiler_parser_accepts(&text),
                        expected.is_empty(),
                        "{chain} of {length}"
                    );
                }
            }
        })
        .unwrap();
    };
    accepted(&[1024, 1100, 20_000]);
    growth::grows_linearly("the length of a chain", 10_000, |length| {
        accepted(&[length])
    });
}
