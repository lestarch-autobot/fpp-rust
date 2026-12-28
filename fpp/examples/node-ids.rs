//! Prints the identifier and location of every AST node that parsing the
//! given files and the files they include allocates, in the format of
//! `scripts/scala-oracle/NodeIds.java`, then how many identifiers were
//! allocated (`count N`). A model that is rejected prints the identifiers
//! allocated up to the error, and the exit status is 1.
//!
//! The identifiers must be those of the reference parser, because the order
//! of its hash collections depends on them: `scripts/differential-node-ids.py`.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::Analysis;

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("node-ids");
    let mut context = fpp_core::CompilerContext::new(&mut emitter);
    let parsed = fpp_core::run(&mut context, || {
        let parsed = parse_files(&files, &[]).is_ok_and(|mut tul| {
            // The tools resolve the include specifiers next, which parses
            // the included files
            let mut a = Analysis::new();
            tul.iter_mut().all(|tu| {
                check(fpp_analysis::resolve_includes(
                    &mut a,
                    fpp_fs::FsReader {},
                    tu,
                ))
                .is_ok()
            })
        });
        for (id, span) in fpp_core::node_spans() {
            let location = span.reference_location().replace('\n', " ");
            println!("{id} {location}");
        }
        println!("count {}", fpp_core::reference_id_count());
        parsed
    });
    if !parsed {
        std::process::exit(1);
    }
}
