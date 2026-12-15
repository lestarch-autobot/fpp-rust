//! The hashing that orders several missing connections at a matched port
//! is counted, and an analysis with a bound on it (the editor) either
//! names the connection that an analysis without one (`fpp-check`) names,
//! or says that it does not order them (`Analysis::bound_hash_work`,
//! `docs/MODEL-SIZES.md`).

use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::{DiagnosticData, DiagnosticEmitter, SourceFile};
use std::sync::{Arc, Mutex};

struct Kept(Arc<Mutex<Vec<String>>>);

impl DiagnosticEmitter for Kept {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        let start = diagnostic.span.start;
        let mut kept = self.0.lock().expect("the messages");
        kept.push(format!("{start:?}: {}", diagnostic.message));
    }
}

/// Six instances at a matched port of `c0`, four of them without the
/// matching connection, and a parameter whose default value is an array
/// of `size` equal elements
fn model(size: u64) -> String {
    let mut text = format!(
        "module Fw {{\n port Cmd\n port CmdReg\n port CmdResponse\n port PrmGet\n port PrmSet\n}}\n\
         array A = [{size}] U8\nport P\npassive component C {{\n param p: A\n\
         command recv port cmdIn\n command reg port cmdRegOut\n command resp port cmdResponseOut\n\
         param get port prmGet\n param set port prmSet\n output port o: [8] P\n\
         sync input port i: [8] P\n match o with i\n}}\n"
    );
    for instance in 0..7 {
        text += &format!(
            "instance c{instance}: C base id {}\n",
            4096 * (instance + 1)
        );
    }
    text += "topology T {\n";
    for instance in 0..7 {
        text += &format!(" instance c{instance}\n");
    }
    text += " connections X {\n";
    for instance in 1..7 {
        text += &format!("  c0.o -> c{instance}.i\n");
    }
    text += "  c2.o -> c0.i\n  c5.o -> c0.i\n }\n}\n";
    text
}

/// The diagnostics of the model and the units its hashing took, with the
/// bound `budget` on them
fn analysed(size: u64, budget: Option<u64>) -> (Vec<String>, u64) {
    let kept = Arc::new(Mutex::new(Vec::new()));
    let mut ctx = fpp_core::CompilerContext::new(Kept(kept.clone()));
    let work = fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("model.fpp", model(size));
        let ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        if let Some(budget) = budget {
            a.bound_hash_work(budget);
        }
        let _ = CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, &mut [ast]);
        a.hash_work()
    });
    let kept = kept.lock().expect("the messages").clone();
    (kept, work)
}

#[test]
fn a_bound_on_hashing_names_the_same_connection_or_none() {
    for size in [1u64, 1024, 1025, 65_535, 65_536, 65_537, 1 << 20] {
        let (exact, work) = analysed(size, None);
        assert_eq!(exact.len(), 1, "{size}: {exact:?}");
        assert!(
            exact[0].ends_with("no match for this connection"),
            "{exact:?}"
        );
        // The array is hashed once, whatever the number of instances
        assert_eq!(work, size.div_ceil(1024), "{size}");
        // At the bound: the same answer. One unit below: no connection is named
        assert_eq!(analysed(size, Some(work)), (exact, work), "{size}");
        let (refused, _) = analysed(size, Some(work - 1));
        assert_eq!(refused.len(), 1, "{size}: {refused:?}");
        assert!(
            refused[0].ends_with(
                "4 connections at this port matching have no match; fpp-check names the first \
                 of them, which the editor does not compute: the model has arrays too large to \
                 hash here"
            ),
            "{size}: {refused:?}"
        );
    }
}

/// With no missing connection, or one, nothing is ordered and nothing is
/// hashed, whatever the size of the array
#[test]
fn nothing_is_hashed_for_fewer_than_two_missing_connections() {
    let size = (1u64 << 31) - 1;
    let valid = model(size).replace(
        "  c2.o -> c0.i\n  c5.o -> c0.i\n",
        &(1..7)
            .map(|i| format!("  c{i}.o -> c0.i\n"))
            .collect::<String>(),
    );
    let one = valid.replace("  c3.o -> c0.i\n", "");
    for (text, errors) in [(valid, 0), (one, 1)] {
        let kept = Arc::new(Mutex::new(Vec::new()));
        let mut ctx = fpp_core::CompilerContext::new(Kept(kept.clone()));
        let work = fpp_core::run(&mut ctx, || {
            let ast =
                fpp_parser::parse(SourceFile::new("model.fpp", text), |p| p.trans_unit(), None);
            let mut a = Analysis::new();
            a.bound_hash_work(0);
            let _ = CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, &mut [ast]);
            a.hash_work()
        });
        let kept = kept.lock().expect("the messages").clone();
        assert_eq!((kept.len(), work), (errors, 0), "{kept:?}");
    }
}
