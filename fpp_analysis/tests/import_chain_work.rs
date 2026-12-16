//! The work of resolving a chain of topology imports, counted
//! ([`Analysis::work`]), not timed.
//!
//! Every topology of the chain holds the members of all the topologies
//! below it, as in the reference, so the members resolved are quadratic in
//! the length of the chain. The count depends on the model only: it shows
//! that no topology is resolved more than once and that no member is held
//! more than once, on any machine. It does not show what a member costs:
//! the time of `fpp-check` on the chain grows faster than the count (about
//! n^2.3 between 500 and 4,000 links, measured for the tenth review, with
//! the memory that the sets take), and `fpp/tests/growth_rate.rs` keeps a
//! coarse limit on that time and one on the memory.

use fpp_analysis::{Analysis, check_semantics, resolve_templates};
use fpp_core::SourceFile;
use std::fmt::Write;

/// `achain` of `fpp/tests/growth_rate.rs`: every topology imports the one
/// before it and connects its instance to the instance of that one
fn achain(n: usize) -> String {
    let mut s =
        String::from("port P\npassive component C { output port o: P\n sync input port i: P }\n");
    for k in 0..n {
        writeln!(s, "instance c{k}: C base id {}", k * 16).unwrap();
    }
    s += "topology T0 {\n instance c0\n}\n";
    for k in 1..n {
        let prev = k - 1;
        writeln!(
            s,
            "topology T{k} {{\n import T{prev}\n instance c{k}\n \
             connections G {{ c{k}.o -> c{prev}.i }}\n}}"
        )
        .unwrap();
    }
    s
}

/// The work counted on a chain of `n` topologies
fn work(n: usize) -> u64 {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let work = fpp_core::run(&mut ctx, || {
        let mut ast = fpp_parser::parse(
            SourceFile::new("achain.fpp", achain(n)),
            |p| p.trans_unit(),
            None,
        );
        let mut a = Analysis::new();
        assert!(resolve_templates(&mut a, std::slice::from_mut(&mut ast)).is_continue());
        assert!(check_semantics(&mut a, vec![&ast]).is_continue());
        assert_eq!(a.topology_map.len(), n);
        a.work()
    });
    assert_eq!(String::from_utf8(diagnostics).unwrap(), "");
    work
}

/// Topology `k` (from 0) has `k + 1` instances and `k` connections, its own
/// and the imported ones. Its resolution counts them and one for the
/// topology, `2k + 2`; the pass of the instances before it counts `k + 1`.
fn expected(n: u64) -> u64 {
    (0..n).map(|k| (k + 1) + (2 * k + 2)).sum()
}

#[test]
fn a_chain_of_imports_resolves_each_member_once() {
    for n in [1, 2, 50, 100, 200] {
        assert_eq!(work(n), expected(n as u64), "{n} links");
    }
    // Quadratic: at twice the length, four times the work and no more
    assert!(expected(200) < 4 * expected(100));
    assert!(expected(200) > 39 * expected(100) / 10);
}
