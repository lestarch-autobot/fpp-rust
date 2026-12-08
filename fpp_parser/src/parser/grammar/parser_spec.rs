//! Port of the Scala parser unit tests (`ParserSpec` in
//! `compiler/lib/src/test/scala/syntax/Parser.scala`).
//!
//! Each test parses its inputs with one nonterminal of the grammar, which is why
//! these modules live inside the grammar: the nonterminals are private to it.
//!
//! The Scala spec's "template format round trip OK" case writes an AST back to
//! FPP source with `FppWriter` and compares the two ASTs with `AstWriter`. This
//! port has neither writer, so that case is not ported.
//!
//! The tests are grouped as the productions are, one module for each module
//! of the grammar.

use crate::parser::{ParseResult, Parser, parse};

mod common;
mod component;
mod definition;
mod expr;
mod state_machine;
mod template;
mod topology;

use fpp_core::{Annotated, SourceFile};

/// A nonterminal of the grammar
type Nonterminal<T> = fn(&mut Parser) -> ParseResult<T>;

/// Parse `s` with `p`, returning the diagnostics if the parse fails, reports an
/// error, or leaves input unconsumed
fn parse_string<T>(p: Nonterminal<T>, s: &str) -> Result<(), String> {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let result = fpp_core::run(&mut ctx, || {
        let source_file = SourceFile::new("input.fpp", s.to_string());
        parse(
            source_file,
            |parser| match p(parser) {
                Ok(_) if !parser.at_end() => Err("unexpected token".to_string()),
                Ok(_) if parser.first_error.is_some() => Err("error".to_string()),
                Ok(_) => Ok(()),
                Err(no_success) => Err(format!("no success: {:?}", no_success.msg)),
            },
            None,
        )
    });
    drop(ctx);

    match (result, diagnostics.is_empty()) {
        (Ok(()), true) => Ok(()),
        (result, _) => Err(format!(
            "{}{}",
            result.err().unwrap_or_default(),
            String::from_utf8_lossy(&diagnostics)
        )),
    }
}

fn parse_all_ok<T>(p: Nonterminal<T>, ss: &[&str]) {
    for s in ss {
        if let Err(err) = parse_string(p, s) {
            panic!("could not parse {s}: {err}");
        }
    }
}

fn parse_all_error<T>(p: Nonterminal<T>, ss: &[&str]) {
    for s in ss {
        assert!(parse_string(p, s).is_err(), "parsed {s}");
    }
}

/// The translation unit nonterminal, which reports its errors as it goes
fn trans_unit(p: &mut Parser) -> ParseResult<fpp_ast::TransUnit> {
    Ok(p.trans_unit())
}

/// The line and column of the first error that parsing `s` as a translation
/// unit reports, if it reports one
fn first_error_location(s: &str) -> Option<(u32, u32)> {
    first_error_location_in(s, |p| {
        p.trans_unit();
    })
}

/// An entry point of the grammar
type EntryPoint = fn(&mut Parser);

/// The line and column of the first error that parsing all of `s` with
/// `entry` reports, if it reports one
fn first_error_location_in(s: &str, entry: EntryPoint) -> Option<(u32, u32)> {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source_file = SourceFile::new("input.fpp", s.to_string());
        parse(source_file, entry, None);
    });
    drop(ctx);

    let diagnostics = String::from_utf8_lossy(&diagnostics).into_owned();
    let location = diagnostics
        .lines()
        .find_map(|l| l.trim().strip_prefix("--> "))?;
    let mut parts = location.rsplit(':');
    let column = parts.next()?.parse().ok()?;
    let line = parts.next()?.parse().ok()?;
    Some((line, column))
}
