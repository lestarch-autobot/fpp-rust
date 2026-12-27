//! Prints the qualified name and the reference identifier of every symbol of
//! the checked model, in the format of `scripts/scala-oracle/SymbolIds.java`.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::semantics::SymbolInterface;
use fpp_analysis::{Analysis, CheckSemantics};
use std::collections::BTreeSet;

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("symbol-ids");
    let mut context = fpp_core::CompilerContext::new(&mut emitter);
    fpp_core::run(&mut context, || {
        let mut analysis = Analysis::new();
        let checked = parse_files(&files, &[]).is_ok_and(|mut tul| {
            check(CheckSemantics::tu_list(
                &mut analysis,
                fpp_fs::FsReader {},
                &mut tul,
            ))
            .is_ok()
        });
        if !checked {
            println!("error");
            return;
        }
        let symbols = analysis
            .parent_symbol_map
            .iter()
            .flat_map(|(symbol, parent)| [symbol, parent])
            .chain(analysis.symbol_scope_map.keys());
        let lines: BTreeSet<String> = symbols
            .map(|symbol| {
                let name = analysis.get_qualified_name(symbol);
                match symbol.node().reference_id() {
                    Some(id) => format!("{name} {id}"),
                    None => format!("{name} none"),
                }
            })
            .collect();
        for line in lines {
            println!("{line}");
        }
    });
}
