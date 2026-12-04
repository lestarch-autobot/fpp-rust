//! Prints the identifier and location of every AST node that parsing the
//! given files allocates, in the format of `scripts/scala-oracle/NodeIds.java`.
//!
//! The identifiers must be those of the reference parser, because the order
//! of its hash collections depends on them: `scripts/differential-node-ids.py`.

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::parse_files;

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("node-ids");
    let mut context = fpp_core::CompilerContext::new(&mut emitter);
    let parsed = fpp_core::run(&mut context, || {
        let parsed = parse_files(&files, &[]).is_ok();
        for (id, span) in fpp_core::node_spans() {
            let location = span.reference_location().replace('\n', " ");
            println!("{id} {location}");
        }
        parsed
    });
    if !parsed {
        std::process::exit(1);
    }
}
