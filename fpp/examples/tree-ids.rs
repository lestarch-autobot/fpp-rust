//! Prints the identifier and location of every AST node that parsing and
//! checking the given files allocates. The nodes of the checked model that
//! `scripts/scala-oracle/TreeIds.java` prints must be among them.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("tree-ids");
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
        for (id, span) in fpp_core::node_spans() {
            let location = span.reference_location().replace('\n', " ");
            println!("{id} {location}");
        }
    });
}
