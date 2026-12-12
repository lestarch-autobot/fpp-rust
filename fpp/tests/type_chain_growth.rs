//! Time of the tools that take the Scala hash of a type, or compare default
//! values, on chains of type definitions (eighth review of the developer
//! tools, finding 5).
//!
//! A type holds its default value, which holds the default values of the
//! member types, which hold their types: hashing each part where it is met
//! took 2^n steps for a chain of n structs or arrays. A chain of 18 is a
//! minute then and a chain of 40 never ends, so the timed test runs chains
//! of 40 within seconds, and the growth test runs long chains at two sizes:
//! a chain of four times the length may take at most 10 times as long (16
//! times if the time were quadratic).
//!
//! The two models reach the hash through the two tools that use it:
//! `fpp-to-cpp` tells the signal types of a state machine apart by it, and
//! `fpp-check` orders the component instances of a matched connection by
//! the hash of their component, which covers its telemetry channel types.
#![cfg(target_os = "linux")]

use std::fmt::Write;
use std::path::Path;
use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

/// A chain of `n` type definitions `T0` to `T{n-1}`, each made of the next
/// one, that ends in `U32`
fn chain(shape: &str, n: usize) -> String {
    let mut s = String::new();
    for k in 0..n {
        let next = k + 1;
        let kind = if shape == "mixed" {
            ["structs", "arrays", "aliases"][k % 3]
        } else {
            shape
        };
        match kind {
            "structs" => writeln!(s, "struct T{k} {{ x: T{next}, y: T{next} }}"),
            "arrays" => writeln!(s, "array T{k} = [2] T{next}"),
            "aliases" => writeln!(s, "type T{k} = T{next}"),
            // A default value that an array expression gives: two
            // conversions of one constant, which are equal and not shared
            "defaults" => writeln!(
                s,
                "constant c{k} = [c{next}, c{next}]\narray T{k} = [2] T{next} default c{k}"
            ),
            _ => unreachable!("{kind}"),
        }
        .unwrap();
    }
    if shape == "defaults" {
        writeln!(s, "constant c{n} = 1").unwrap();
    }
    s + &format!("type T{n} = U32\n")
}

/// `T0` as the type of a signal of a state machine: `fpp-to-cpp`
fn signal(shape: &str, n: usize) -> String {
    chain(shape, n)
        + "active component C {\n state machine M {\n  signal s: T0\n  initial enter S\n  \
           state S { on s enter S }\n }\n state machine instance m: M\n}\n"
}

/// `T0` as the type of a telemetry channel of a component with matched
/// ports, seven instances of which are connected: `fpp-check`
fn matched(shape: &str, n: usize) -> String {
    let mut s = chain(shape, n)
        + "port P\nmodule Fw { port Tlm\n port Time }\npassive component C {\n \
           sync input port i: [8] P\n output port o: [8] P\n match o with i\n \
           telemetry port tlmOut\n time get port timeGetOut\n telemetry t: T0\n}\n";
    for k in 0..7 {
        writeln!(s, "instance a{k}: C base id {}", 0x100 * (k + 1)).unwrap();
    }
    s += "topology Top {\n";
    for k in 0..7 {
        writeln!(s, " instance a{k}").unwrap();
    }
    s += " connections X {\n";
    for k in 1..7 {
        writeln!(s, "  a0.o -> a{k}.i\n  a{k}.o -> a0.i").unwrap();
    }
    s + " }\n}\n"
}

const SHAPES: [&str; 5] = ["structs", "arrays", "aliases", "defaults", "mixed"];

/// A use of the hash: its name, the model and the tool with its arguments
type Use = (
    &'static str,
    fn(&str, usize) -> String,
    &'static str,
    &'static [&'static str],
);

const USES: [Use; 2] = [
    (
        "signal",
        signal,
        env!("CARGO_BIN_EXE_fpp-to-cpp"),
        &["-d", "out"],
    ),
    ("matched", matched, env!("CARGO_BIN_EXE_fpp-check"), &[]),
];

/// The time the tool takes on the model, the best of `runs`. A run that
/// fails or takes longer than `limit` is ended and fails the test.
fn time(
    dir: &Path,
    what: &str,
    model: &str,
    tool: &str,
    args: &[&str],
    runs: usize,
    limit: Duration,
) -> Duration {
    std::fs::write(dir.join("model.fpp"), model).expect("the model is written");
    let mut best = Duration::MAX;
    for _ in 0..runs {
        let _ = std::fs::remove_dir_all(dir.join("out"));
        std::fs::create_dir_all(dir.join("out")).expect("the directory is created");
        let start = Instant::now();
        let mut child = Command::new(tool)
            .current_dir(dir)
            .args(args)
            .arg("model.fpp")
            .stdout(Stdio::null())
            .stderr(Stdio::inherit())
            .spawn()
            .expect("the tool starts");
        let status = loop {
            if let Some(status) = child.try_wait().expect("the tool is waited for") {
                break status;
            }
            if start.elapsed() > limit {
                let _ = child.kill();
                let _ = child.wait();
                panic!("{what}: no result within {limit:?}");
            }
            std::thread::sleep(Duration::from_millis(2));
        };
        assert!(status.success(), "{what}: {status}");
        best = best.min(start.elapsed());
    }
    best
}

fn directory(name: &str) -> std::path::PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    dir
}

#[test]
fn a_chain_of_forty_types_is_hashed_within_seconds() {
    let dir = directory("type_chain_timed");
    for (name, model, tool, args) in USES {
        for shape in SHAPES {
            let what = format!("{name} of 40 {shape}");
            let taken = time(
                &dir,
                &what,
                &model(shape, 40),
                tool,
                args,
                1,
                Duration::from_secs(10),
            );
            eprintln!("{what}: {taken:?}");
        }
    }
}

#[test]
fn the_time_grows_with_the_length_of_the_chain_and_no_faster() {
    let dir = directory("type_chain_growth");
    for (name, model, tool, args) in USES {
        for shape in SHAPES {
            // The default value of each array type is its own conversion
            // of the constant, n levels deep, so the values of that shape
            // are n^2 objects (2^n in the reference, which has no result
            // for a chain of 28): twice the length may take 6.5 times as
            // long
            let (n, factor, max_ratio) = if shape == "defaults" {
                (200, 2, 6.5)
            } else {
                (500, 4, 10.0)
            };
            let limit = Duration::from_secs(60);
            let what = format!("{name} of {n} {shape}");
            let small = time(&dir, &what, &model(shape, n), tool, args, 3, limit);
            let what = format!("{name} of {} {shape}", n * factor);
            let large = time(&dir, &what, &model(shape, n * factor), tool, args, 3, limit);
            // A run shorter than the start of a process says nothing
            let ratio = large.as_secs_f64() / small.as_secs_f64().max(0.02);
            eprintln!(
                "{name} {shape}: {small:?} at {n}, {large:?} at {}: x{ratio:.1}",
                n * factor
            );
            assert!(
                ratio <= max_ratio,
                "{name} {shape}: {small:?} at {n}, {large:?} at {}: x{ratio:.1} > x{max_ratio}",
                n * factor
            );
        }
    }
}
