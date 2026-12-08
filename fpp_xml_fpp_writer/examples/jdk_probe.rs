//! Prints what a probe of `scripts/jdk-probe` prints for the cases on the
//! standard input, from this crate in the place of the Java runtime:
//!
//!     cargo run --release -p fpp_xml_fpp_writer --features probe --example jdk_probe -- reader < cases
//!     cargo run --release -p fpp_xml_fpp_writer --features probe --example jdk_probe -- decode < cases
//!     cargo run --release -p fpp_xml_fpp_writer --features probe --example jdk_probe -- native < cases
//!     cargo run --release -p fpp_xml_fpp_writer --features probe --example jdk_probe -- collate < cases
//!
//! `scripts/check-jdk-probes.sh` compares the output with that of the probe.

use fpp_xml_fpp_writer::collator::Collator;
use fpp_xml_fpp_writer::xml::probe;
use std::io::{self, BufRead, Write};

fn main() -> io::Result<()> {
    let name = std::env::args().nth(1).unwrap_or_default();
    let collator = Collator::new();
    let run: Box<dyn Fn(&str) -> String> = match name.as_str() {
        "reader" => Box::new(probe::reader_trace),
        "decode" => Box::new(probe::decode),
        "native" => Box::new(probe::native),
        "collate" => Box::new(move |case| collate(&collator, case)),
        _ => {
            eprintln!("usage: jdk_probe reader|decode|native|collate < cases");
            std::process::exit(2);
        }
    };
    let mut out = io::BufWriter::new(io::stdout().lock());
    for case in io::stdin().lock().lines() {
        out.write_all(run(&case?).as_bytes())?;
    }
    out.flush()
}

/// The answer of `CollateProbe` to a case: the case and how its two strings,
/// given as code points in hexadecimal, are ordered.
fn collate(collator: &Collator, case: &str) -> String {
    let text = |points: &str| -> String {
        let points = points.split(',').filter(|&point| point != "-");
        let point = |point| u32::from_str_radix(point, 16).ok().and_then(char::from_u32);
        points
            .map(|text| point(text).expect("a code point"))
            .collect()
    };
    let (first, second) = case.split_once(' ').expect("two strings");
    let order = collator.compare(&text(first), &text(second));
    format!("{case} {}\n", ['<', '=', '>'][order as usize + 1])
}
