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
