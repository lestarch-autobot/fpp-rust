//! The syntax errors that the parser reports when it goes on past the
//! first one (review of area 1, finding 4).

use fpp_core::SourceFile;

fn errors(text: &str) -> String {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("a.fpp", text.to_string());
        let _ = fpp_parser::parse(source, |p| p.trans_unit(), None);
    });
    String::from_utf8(diagnostics).unwrap()
}

/// The parser reads the text again from its start after the first error:
/// it finds that error again and reports it once, and the next one too.
#[test]
fn an_error_found_again_is_reported_once() {
    let found = errors("constant a = 1 2\nconstant b = 3 4\n");
    assert_eq!(found.matches("a.fpp:1:16").count(), 1, "{found}");
    assert_eq!(found.matches("a.fpp:2:16").count(), 1, "{found}");
    assert_eq!(found.matches("unexpected token").count(), 2, "{found}");
}

/// The number of names that the parser reads where one is missing in `text`
fn names_read(text: String) -> usize {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("a.fpp", text);
        fpp_parser::parse_with_missing_name(source, |p| p.trans_unit(), None)
            .1
            .len()
    })
}

/// Each error that is tried costs some forty parses of the text: a large
/// text that is broken all over ends the tries early, after a fixed amount of
/// work (20,000 such lines took 11 seconds). One error is tried in any text.
#[test]
fn a_large_text_broken_all_over_ends_the_tries_early() {
    let broken = "vector Z = <(1\n";
    assert!(names_read(broken.repeat(100)) >= fpp_parser::MISSING_NAMES_TRIED);
    let large = names_read(broken.repeat(10_000));
    assert!(large < 6, "{large}");
    let valid = "constant a = 1\n".repeat(20_000);
    assert_eq!(names_read(valid + "constant z =\n"), 1);
}
