//! Prints, for every AST node of the checked model (of the parsed model if it
//! does not check) by identifier, the Scala hash code of the node and of its
//! data, as `scripts/scala-oracle/AstHashes.java` does.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_ast::scala_hash;

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("ast-hashes");
    let mut context = fpp_core::CompilerContext::new(&mut emitter);
    fpp_core::run(&mut context, || {
        let Ok(mut tul) = parse_files(&files, &[]) else {
            println!("error");
            return;
        };
        let parsed = tul.clone();
        let mut analysis = Analysis::new();
        if check(CheckSemantics::tu_list(
            &mut analysis,
            fpp_fs::FsReader {},
            &mut tul,
        ))
        .is_err()
        {
            tul = parsed;
        }
        let mut hashes: Vec<_> = tul.iter().flat_map(scala_hash::trace).collect();
        hashes.sort_by_key(|node| node.id);
        hashes.dedup_by_key(|node| node.id);
        for node in hashes {
            println!("{} {} {}", node.id, node.hash, node.data);
        }
    });
}
