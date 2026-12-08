//! Growth of the time `fpp-check` takes on the shapes of the fifth review of
//! the analysis (findings 2 to 4, generators of `perf/pg.py`): a model of
//! twice or four times the size may take at most the stated multiple of the
//! time, and every run stays within an address space limit.
//!
//! The first four shapes were quadratic (each port or import copied the
//! component, the interface or the path of the search) and are linear now.
//! `topo_import_diamond` has an error in its first level, which ends the
//! analysis. The other three are quadratic in the reference as well: an
//! interface or a topology holds its own copy of everything it imports.
#![cfg(target_os = "linux")]

use std::fmt::Write;
use std::process::Command;
use std::time::{Duration, Instant};

/// The definitions every shape of `perf/pg.py` starts with (`FW`). The
/// generators below write what those of the review write, byte for byte.
const PORT: &str =
    "type FwSizeStoreType = U16\nconstant FW_FIXED_LENGTH_STRING_SIZE = 16\nport P(a: U32)\n";

fn comp_ports(n: usize) -> String {
    let mut s = format!("{PORT}passive component C {{\n");
    for k in 0..n {
        writeln!(s, " sync input port i{k}: P\n output port o{k}: P").unwrap();
    }
    s + "}\n"
}

fn comp_match(n: usize) -> String {
    let mut s = format!("{PORT}passive component C {{\n");
    for k in 0..n {
        writeln!(
            s,
            " sync input port i{k}: [2] P\n output port o{k}: [2] P\n match o{k} with i{k}"
        )
        .unwrap();
    }
    s + "}\n"
}

fn iface_fan(n: usize) -> String {
    let mut s = PORT.to_string();
    for k in 0..n {
        writeln!(s, "interface IF{k} {{ sync input port p{k}: P }}").unwrap();
    }
    s += "passive component C {\n";
    for k in 0..n {
        writeln!(s, " import IF{k}").unwrap();
    }
    s + "}\n"
}

fn sm_choice_cycle(n: usize) -> String {
    let mut s = "state machine M {\n guard g\n initial enter C0\n state A\n".to_string();
    for i in 0..n {
        let next = i + 1;
        writeln!(
            s,
            " choice C{i} {{ if g enter C{next} else enter C{next} }}"
        )
        .unwrap();
    }
    s + &format!(" choice C{n} {{ if g enter C0 else enter A }}\n}}\n")
}

fn iface_chain(n: usize) -> String {
    let mut s = format!("{PORT}interface IF0 {{ sync input port p0: P }}\n");
    for k in 1..n {
        let prev = k - 1;
        writeln!(
            s,
            "interface IF{k} {{ import IF{prev}\n sync input port p{k}: P }}"
        )
        .unwrap();
    }
    s + &format!("passive component C {{ import IF{} }}\n", n - 1)
}

fn instances(n: usize) -> String {
    let mut s =
        format!("{PORT}passive component C {{ sync input port i: P\n output port o: P }}\n");
    for k in 0..n {
        writeln!(s, "instance i{k}: C base id {}", k * 16).unwrap();
    }
    s
}

fn topo_import_chain(n: usize) -> String {
    let mut s = instances(n) + "topology T0 { instance i0 }\n";
    for k in 1..n {
        let prev = k - 1;
        writeln!(
            s,
            "topology T{k} {{ import T{prev}\n instance i{k}\n \
             connections C {{ i{k}.o -> i{prev}.i }} }}"
        )
        .unwrap();
    }
    s
}

/// Every level imports both topologies of the level below, which import the
/// same topology twice: an error in the first level (`topo_import_diamond`)
fn topo_import_diamond(n: usize) -> String {
    let mut s = instances(n) + "topology T0 { instance i0 }\n";
    for k in 1..n {
        let (a, b) = if k == 1 {
            ("T0".to_string(), "T0".to_string())
        } else {
            (format!("A{}", k - 1), format!("B{}", k - 1))
        };
        writeln!(
            s,
            "topology A{k} {{ import {a}\n import {b}\n instance i{k} }}\n\
             topology B{k} {{ import {a}\n import {b} }}"
        )
        .unwrap();
    }
    s
}

fn topo_import_diamond_ok(n: usize) -> String {
    let mut s = instances(n)
        + "topology T0 { instance i0 }\ntopology A1 { import T0\n instance i1 }\n\
           topology B1 { import T0 }\n";
    for k in 2..n {
        let prev = k - 1;
        writeln!(
            s,
            "topology A{k} {{ import A{prev}\n import B{prev}\n instance i{k} }}\n\
             topology B{k} {{ import A{prev}\n import B{prev} }}"
        )
        .unwrap();
    }
    s
}

/// The time `fpp-check` takes on `model` within `limit_mb` of address space,
/// the least of three runs, and its exit status
fn time(dir: &std::path::Path, model: &str, limit_mb: usize) -> (Duration, Option<i32>) {
    std::fs::write(dir.join("model.fpp"), model).expect("the model is written");
    let mut best = Duration::MAX;
    let mut status = None;
    for _ in 0..3 {
        let start = Instant::now();
        let output = Command::new("sh")
            .current_dir(dir)
            .arg("-c")
            .arg(format!(
                "ulimit -v {} && exec \"$0\" model.fpp",
                limit_mb * 1024
            ))
            .arg(env!("CARGO_BIN_EXE_fpp-check"))
            .output()
            .expect("the shell runs");
        best = best.min(start.elapsed());
        status = output.status.code();
    }
    (best, status)
}

/// A shape: its name, generator, the smaller size, the factor to the larger
/// size, the greatest ratio of the two times, the address space in MB and the
/// exit status
type Shape = (
    &'static str,
    fn(usize) -> String,
    usize,
    usize,
    f64,
    usize,
    i32,
);

/// Linear shapes run at four times the size and may take 10 times as long (a
/// quadratic one takes 16 times); quadratic shapes run at twice the size and
/// may take 6.5 times as long (a cubic one takes 8 times).
const SHAPES: [Shape; 8] = [
    ("comp_ports", comp_ports, 4000, 4, 10.0, 1024, 0),
    ("comp_match", comp_match, 4000, 4, 10.0, 1024, 0),
    ("iface_fan", iface_fan, 4000, 4, 10.0, 1024, 0),
    ("sm_choice_cycle", sm_choice_cycle, 2000, 4, 10.0, 1024, 1),
    ("iface_chain", iface_chain, 150, 2, 6.5, 1024, 0),
    ("topo_import_chain", topo_import_chain, 200, 2, 6.5, 1024, 0),
    (
        "topo_import_diamond",
        topo_import_diamond,
        2000,
        4,
        10.0,
        1024,
        1,
    ),
    (
        "topo_import_diamond_ok",
        topo_import_diamond_ok,
        150,
        2,
        6.5,
        1024,
        0,
    ),
];

#[test]
fn the_shapes_of_the_fifth_review_grow_no_faster_than_stated() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("growth_rate");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    for (name, generate, n, factor, max_ratio, limit_mb, expected) in SHAPES {
        let (small, status) = time(&dir, &generate(n), limit_mb);
        assert_eq!(status, Some(expected), "{name} at {n}");
        let (large, status) = time(&dir, &generate(n * factor), limit_mb);
        assert_eq!(status, Some(expected), "{name} at {}", n * factor);
        // A run shorter than the start of a process says nothing
        let ratio = large.as_secs_f64() / small.as_secs_f64().max(0.02);
        eprintln!(
            "{name}: {small:?} at {n}, {large:?} at {}: x{ratio:.1}",
            n * factor
        );
        assert!(
            ratio <= max_ratio,
            "{name}: {small:?} at {n}, {large:?} at {}: x{ratio:.1} > x{max_ratio}",
            n * factor
        );
    }
}

/// The generators write what `perf/pg.py` of the review writes (checked
/// against its output when they were written); this pins them.
#[test]
fn the_generators_are_those_of_the_review() {
    assert_eq!(
        topo_import_diamond(3),
        format!(
            "{PORT}passive component C {{ sync input port i: P\n output port o: P }}\n\
             instance i0: C base id 0\ninstance i1: C base id 16\ninstance i2: C base id 32\n\
             topology T0 {{ instance i0 }}\n\
             topology A1 {{ import T0\n import T0\n instance i1 }}\n\
             topology B1 {{ import T0\n import T0 }}\n\
             topology A2 {{ import A1\n import B1\n instance i2 }}\n\
             topology B2 {{ import A1\n import B1 }}\n"
        )
    );
}

/// The error in the first level of `topo_import_diamond` ends the analysis in
/// the reference too: the supplemental test
/// `fpp-check/r5b_topo_import_diamond_first_error` holds this shape at 2000
/// and what the reference writes for it, and `fpp-check` writes the same at
/// 2000 and, with the lines of the larger model, at 8000.
#[test]
fn the_first_error_of_the_diamond_is_that_of_the_reference() {
    let test = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../tests/supplemental/fpp-check/r5b_topo_import_diamond_first_error");
    let read = |file: &str| std::fs::read_to_string(test.join(file)).expect("the file is read");
    assert_eq!(topo_import_diamond(2000), read("a.fpp"));
    let expected_status: i32 = read("expected/status")
        .trim()
        .parse()
        .expect("the status is a number");
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("growth_rate_diamond");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    let path = dir.join("a.fpp");
    let prefix = dir.to_str().expect("the path is UTF-8");
    for (n, expected) in [
        (2000, read("expected/stderr")),
        // The instances of the larger model move the two lines down
        (
            8000,
            read("expected/stderr")
                .replace("a.fpp:2008.", "a.fpp:8008.")
                .replace("a.fpp:2007.", "a.fpp:8007."),
        ),
    ] {
        std::fs::write(&path, topo_import_diamond(n)).expect("the model is written");
        let output = Command::new(env!("CARGO_BIN_EXE_fpp-check"))
            .arg(&path)
            .output()
            .expect("fpp-check runs");
        assert_eq!(output.status.code(), Some(expected_status), "at {n}");
        assert_eq!(
            String::from_utf8_lossy(&output.stderr).replace(prefix, "[ local path prefix ]"),
            expected,
            "at {n}"
        );
        assert!(output.stdout.is_empty(), "at {n}");
    }
}
