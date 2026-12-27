//! Prints the Scala hash code of every telemetry channel entry of every
//! dictionary of the model, as the `ENTRY` lines of
//! `scripts/scala-oracle/HashTree.java` do.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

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
            let entries: Vec<_> = dictionary.tlm_channel_entry_map.values().collect();
            let hashes = analysis.tlm_channel_entry_scala_hashes(&entries);
            for (id, hash) in dictionary.tlm_channel_entry_map.keys().zip(hashes) {
                lines.push(format!("ENTRY {id} #{hash}"));
            }
        }
        lines.sort();
        lines.iter().for_each(|line| println!("{line}"));
    });
}
