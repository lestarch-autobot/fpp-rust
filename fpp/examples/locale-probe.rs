//! For `scripts/differential-locale-lookup.py`: the locale that the tools
//! take a process on Linux to be in. Each line of standard input is an
//! environment, `NAME=value` separated by tabs; the line written for it is
//! the character set of the locale as the C library names it, or `C` where
//! the C library sets no locale or that of `C`. With the argument
//! `--files` the utility `locale` is not asked, as where it cannot be run.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use fpp::locale::Locale;
use std::io::BufRead;

fn main() {
    let files = std::env::args().nth(1).is_some_and(|a| a == "--files");
    for line in std::io::stdin().lock().lines() {
        let line = line.expect("standard input is text");
        let variables = line.split('\t').filter_map(|variable| {
            let (name, value) = variable.split_once('=')?;
            Some((name.to_string(), value.to_string()))
        });
        let locale = match files {
            true => Locale::of_files(variables.collect()),
            false => Locale::new(variables.collect(), false),
        };
        println!("{}", locale.codeset().as_deref().unwrap_or("C"));
    }
}
