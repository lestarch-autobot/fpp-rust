//! `Analysis::get_scope` and `Analysis::get_symbol_scope` on symbols that
//! open no scope. Both panicked there until the seventh review of unit B.

use fpp_analysis::semantics::{ScopeOwner, Symbol};
use fpp_analysis::{Analysis, check_semantics, resolve_templates};
use fpp_core::SourceFile;

const MODEL: &str = "
module M { constant d = 1 }
constant c = M.d
passive component C {}
instance i: C base id 0x100
topology T { instance i }
";

/// Every symbol that a use of [`MODEL`] resolves to, with whether
/// `get_scope` and `get_symbol_scope` give a scope for it
fn scopes() -> Vec<(String, bool, bool, bool)> {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let found = fpp_core::run(&mut ctx, || {
        let mut ast = fpp_parser::parse(
            SourceFile::new("scopes.fpp", MODEL.to_string()),
            |p| p.trans_unit(),
            None,
        );
        let mut a = Analysis::new();
        assert!(resolve_templates(&mut a, std::slice::from_mut(&mut ast)).is_continue());
        assert!(check_semantics(&mut a, vec![&ast]).is_continue());
        assert!(a.get_scope(&ScopeOwner::Global).is_some());
        assert!(a.get_symbol_scope(&None).is_some());
        a.use_def_map
            .values()
            .map(|symbol| {
                let kind = match symbol {
                    Symbol::Module(_) => "module",
                    Symbol::Constant(_) => "constant",
                    Symbol::Component(_) => "component",
                    Symbol::ComponentInstance(_) => "instance",
                    _ => "other",
                };
                (
                    kind.to_string(),
                    a.get_scope(&ScopeOwner::Symbol(symbol.clone())).is_some(),
                    a.get_symbol_scope(&Some(symbol.clone())).is_some(),
                    a.lookup_scope(symbol).is_some(),
                )
            })
            .collect()
    });
    assert_eq!(String::from_utf8(diagnostics).unwrap(), "");
    found
}

#[test]
fn a_symbol_that_opens_no_scope_has_none() {
    let scopes = scopes();
    for kind in ["constant", "instance"] {
        let of_kind: Vec<_> = scopes.iter().filter(|scope| scope.0 == kind).collect();
        assert!(!of_kind.is_empty(), "no use of a {kind} in the model");
        for (_, get_scope, get_symbol_scope, _) in of_kind {
            assert!(!get_scope, "get_scope gives a scope for a {kind}");
            assert!(
                !get_symbol_scope,
                "get_symbol_scope gives a scope for a {kind}"
            );
        }
    }
}

#[test]
fn a_symbol_that_opens_a_scope_has_one() {
    let scopes = scopes();
    for kind in ["module", "component"] {
        let of_kind: Vec<_> = scopes.iter().filter(|scope| scope.0 == kind).collect();
        assert!(!of_kind.is_empty(), "no use of a {kind} in the model");
        for (_, get_scope, get_symbol_scope, _) in of_kind {
            assert!(get_scope, "get_scope gives no scope for a {kind}");
            assert!(
                get_symbol_scope,
                "get_symbol_scope gives no scope for a {kind}"
            );
        }
    }
}

#[test]
fn both_agree_with_lookup_scope() {
    for (kind, get_scope, get_symbol_scope, lookup_scope) in scopes() {
        assert_eq!(get_scope, lookup_scope, "{kind}");
        assert_eq!(get_symbol_scope, lookup_scope, "{kind}");
    }
}
