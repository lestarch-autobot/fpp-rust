//! Parse each file named on a line of standard input and print the calls in
//! the grammar that the parses ran, one per line: `<file>:<line>` (with `:2`
//! for the closing token of a bracketed production), followed by
//!
//! - `succeeded` if the call accepted a token, committed to a success or
//!   ended a part of a sequence with success in some file,
//! - `failed` if it committed to a failure in some file,
//! - `observable <file>` if leaving out that commit changes the errors of
//!   that file.
//!
//! usage: cargo run --release -p fpp_parser --features production-coverage --example production_coverage < list

use fpp_core::SourceFile;
use fpp_parser::coverage::{self, Seen, Site};
use std::collections::BTreeMap;
use std::io::{BufRead, Write};

/// The errors of the parse of `text`, and the calls it ran
fn parse(path: &str, text: &str) -> (Vec<u8>, Vec<(Site, Seen)>) {
    let mut errors = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut errors));
    coverage::take();
    fpp_core::run(&mut ctx, || {
        let file = SourceFile::new(path, text.to_string());
        fpp_parser::parse(file, |p| p.trans_unit(), None);
    });
    drop(ctx);
    (errors, coverage::take())
}

fn main() -> std::io::Result<()> {
    let mut seen: BTreeMap<Site, Seen> = BTreeMap::new();
    let mut observable = BTreeMap::new();
    for path in std::io::stdin().lock().lines() {
        let path = path?;
        let text = String::from_utf8_lossy(&std::fs::read(&path)?).into_owned();
        let (errors, sites) = parse(&path, &text);
        for (site, at) in sites {
            let all = seen.entry(site).or_default();
            all.succeeded |= at.succeeded;
            all.failed |= at.failed;
            if at.failed && !observable.contains_key(&site) {
                coverage::drop_commit(Some(site));
                if parse(&path, &text).0 != errors {
                    observable.insert(site, path.clone());
                }
                coverage::drop_commit(None);
            }
        }
    }
    let mut out = std::io::stdout().lock();
    for (site, at) in seen {
        write!(out, "{}:{}", site.file, site.line)?;
        if site.second {
            write!(out, ":2")?;
        }
        for (flag, name) in [(at.succeeded, "succeeded"), (at.failed, "failed")] {
            if flag {
                write!(out, " {name}")?;
            }
        }
        if let Some(witness) = observable.get(&site) {
            write!(out, " observable {witness}")?;
        }
        writeln!(out)?;
    }
    Ok(())
}
