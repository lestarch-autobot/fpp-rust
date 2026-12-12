//! Prints the greatest depth of recursion (levels of
//! `fpp_core::stack::grow`) that parsing and checking the model reaches:
//! what `scripts/measure-reference-depth.py` compares with
//! `fpp_core::stack::DEPTH_BOUND`.

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let deepest = fpp_core::stack::with_large_stack(move || {
        let mut emitter = ReferenceEmitter::new("recursion-depth");
        let mut context = fpp_core::CompilerContext::new(&mut emitter);
        fpp_core::run(&mut context, || {
            let mut analysis = Analysis::new();
            let _ = parse_files(&files, &[]).is_ok_and(|mut tul| {
                check(CheckSemantics::tu_list(
                    &mut analysis,
                    fpp_fs::FsReader {},
                    &mut tul,
                ))
                .is_ok()
            });
        });
        fpp_core::stack::deepest_since_last_asked()
    });
    match deepest {
        Ok(deepest) => println!("{deepest}"),
        Err(_) => std::process::exit(2),
    }
}
