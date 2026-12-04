//! Prints the Scala hash code of every telemetry channel entry of every
//! dictionary of the model, as the `ENTRY` lines of
//! `scripts/scala-oracle/HashTree.java` do.

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};

fn main() {
    let files: Vec<String> = std::env::args().skip(1).collect();
    let mut emitter = ReferenceEmitter::new("entry-hashes");
    let mut context = fpp_core::CompilerContext::new(&mut emitter);
    fpp_core::run(&mut context, || {
        let Ok(mut tul) = parse_files(&files, &[]) else {
            println!("error");
            return;
        };
        let mut analysis = Analysis::new();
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
        let mut lines = vec![];
        for dictionary in analysis.dictionary_map.values() {
            for (id, entry) in &dictionary.tlm_channel_entry_map {
                let hash = analysis.tlm_channel_entry_scala_hash(entry);
                lines.push(format!("ENTRY {id} #{hash}"));
            }
        }
        lines.sort();
        lines.iter().for_each(|line| println!("{line}"));
    });
}
