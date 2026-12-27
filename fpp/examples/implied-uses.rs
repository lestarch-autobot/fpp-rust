//! Prints the implied uses of every node that has some, by kind, in the
//! iteration order of the reference, with their Scala hash codes, as
//! `scripts/scala-oracle/ImpliedUses.java` does.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::semantics::ImpliedUseKind;
use fpp_analysis::{Analysis, CheckSemantics};
use std::collections::BTreeMap;

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("implied-uses");
    let mut context = fpp_core::CompilerContext::new(&mut emitter);
    fpp_core::run(&mut context, || {
        let Ok(mut tul) = parse_files(&files, &[]) else {
            println!("error");
            return;
        };
        let mut analysis = Analysis::new();
        analysis.dictionary_generation = true;
        if check(CheckSemantics::tu_list(
            &mut analysis,
            fpp_fs::FsReader {},
            &mut tul,
        ))
        .is_err()
        {
            println!("error");
            return;
        }
        let nodes: BTreeMap<_, _> = analysis
            .implied_use_map
            .keys()
            .map(|node| (fpp_ast::scala_hash::reference_id(*node), *node))
            .collect();
        let kinds = [
            ("Constant", ImpliedUseKind::Constant),
            ("Port", ImpliedUseKind::Port),
            ("Type", ImpliedUseKind::Type),
        ];
        for (id, node) in nodes {
            for (name, kind) in kinds {
                for implied_use in analysis.get_implied_uses(kind, node) {
                    let use_id = fpp_ast::scala_hash::reference_id(implied_use.id());
                    let hash = implied_use.scala_hash();
                    println!("{id} {name} {} {use_id} #{hash}", implied_use.name());
                }
            }
        }
    });
}
