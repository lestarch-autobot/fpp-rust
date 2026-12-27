//! Prints the used symbols of every dictionary of the model in the iteration
//! order of the reference, with their Scala hash codes, as
//! `scripts/scala-oracle/UsedSymbols.java` does (less the kind of a symbol).

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_scala::collections::hash_set_order;

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("used-symbols");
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
        for dictionary in analysis.dictionary_map.values() {
            println!("SET HashSet");
            let symbols: Vec<_> = dictionary.used_symbol_set.iter().collect();
            for symbol in hash_set_order(symbols, |symbol| symbol.scala_hash()) {
                let name = symbol.unqualified_name();
                println!("{name} #{}", symbol.scala_hash());
            }
        }
    });
}
