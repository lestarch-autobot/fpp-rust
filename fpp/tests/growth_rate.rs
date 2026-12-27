//! Growth of the time `fpp-check` takes on the shapes of the fifth review of
//! the analysis (findings 2 to 4, generators of `perf/pg.py`): a model of
//! twice or four times the size may take at most the stated multiple of the
//! time, and every run stays within an address space limit (on Linux; the
//! other systems do not enforce `ulimit -v`, so there the run has no limit
//! and only the times and the measured peak memory are checked).
//!
//! The first four shapes were quadratic (each port or import copied the
//! component, the interface or the path of the search) and are linear now.
//! `topo_import_diamond` has an error in its first level, which ends the
//! analysis. The other three are quadratic in the reference as well: an
//! interface or a topology holds its own copy of everything it imports.

// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

use std::fmt::Write;
use std::process::Command;
use std::time::Duration;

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

/// The definitions every shape of `perf/gen.py` (sixth review) starts with
const PORT6: &str = "port P\npassive component C { sync input port i: P\n output port o: P }\n";

/// `gen.py nest`: a chain of topologies, each an instance of the next, that
/// forward two ports
fn nest(n: usize) -> String {
    let mut s = String::from(PORT6);
    s.push_str(
        "instance c0: C base id 0\ntopology T0 { instance c0\n port pi = c0.i\n port po = c0.o }\n",
    );
    for k in 1..n {
        let j = k - 1;
        writeln!(
            s,
            "topology T{k} {{ instance T{j}\n port pi = T{j}.pi\n port po = T{j}.po }}"
        )
        .expect("a string is written");
    }
    let j = n - 1;
    writeln!(
        s,
        "instance d: C base id 0x1000\ntopology Top {{ instance T{j}\n instance d\n \
         connections K {{ d.o -> T{j}.pi\n T{j}.po -> d.i }} }}"
    )
    .expect("a string is written");
    s
}

/// `gen.py nestw`: the chain of `nest` with 20 forwarded ports in each level
fn nestw(n: usize) -> String {
    let mut s = String::from(
        "port P\npassive component C { sync input port i: [20] P\n output port o: [20] P }\n",
    );
    s.push_str("instance c0: C base id 0\ntopology T0 { instance c0\n");
    for j in 0..20 {
        writeln!(s, " port pi{j} = c0.i\n port po{j} = c0.o").expect("a string is written");
    }
    s.push_str("}\n");
    for k in 1..n {
        let p = k - 1;
        writeln!(s, "topology T{k} {{ instance T{p}").expect("a string is written");
        for j in 0..20 {
            writeln!(s, " port pi{j} = T{p}.pi{j}\n port po{j} = T{p}.po{j}")
                .expect("a string is written");
        }
        s.push_str("}\n");
    }
    let p = n - 1;
    writeln!(
        s,
        "instance d: C base id 0x1000\ntopology Top {{ instance T{p}\n instance d\n connections K {{"
    )
    .expect("a string is written");
    for j in 0..20 {
        writeln!(
            s,
            " d.o[{j}] -> T{p}.pi{j}[{j}]\n T{p}.po{j}[{j}] -> d.i[{j}]"
        )
        .expect("a string is written");
    }
    s.push_str("} }\n");
    s
}

/// `gen.py ifacediamond`: each interface imports the one before twice, so
/// the first level has a duplicate port
fn iface_import_diamond(n: usize) -> String {
    let mut s = String::from("port P\ninterface N0 { sync input port p0: P }\n");
    for k in 1..n {
        let j = k - 1;
        writeln!(
            s,
            "interface L{k} {{ import N{j} }}\ninterface R{k} {{ import N{j} }}\n\
             interface N{k} {{ import L{k}\n import R{k}\n sync input port p{k}: P }}"
        )
        .expect("a string is written");
    }
    writeln!(s, "passive component C {{ import N{} }}", n - 1).expect("a string is written");
    s
}

/// The processor time in user mode that `fpp-check` takes on `model` within
/// `limit_mb` of address space, the least of three runs, and its exit status.
/// Not the time of a clock: on a machine that runs other things a process
/// waits for a processor, and the test failed one run in ten that way (tenth
/// review). The shell reports the time of the one child it waited for
/// (`times`, in the steps of the clock of the system, 10 ms).
fn time(dir: &std::path::Path, model: &str, limit_mb: usize) -> (Duration, Option<i32>) {
    std::fs::write(dir.join("model.fpp"), model).expect("the model is written");
    let mut best = Duration::MAX;
    let mut status = None;
    for _ in 0..3 {
        let run = "\"$0\" model.fpp >/dev/null; status=$?; times; exit $status";
        let output = Command::new("sh")
            .current_dir(dir)
            .env("LC_ALL", "C")
            .arg("-c")
            .arg(if cfg!(target_os = "linux") {
                format!("ulimit -v {} && {{ {run}; }}", limit_mb * 1024)
            } else {
                run.to_string()
            })
            .arg(env!("CARGO_BIN_EXE_fpp-check"))
            .output()
            .expect("the shell runs");
        best = best.min(user_time_of_children(&String::from_utf8_lossy(
            &output.stdout,
        )));
        status = output.status.code();
    }
    (best, status)
}

/// The user time of the children of a shell in what its `times` prints: the
/// first field of the second line, `0m1.230s` (minutes, seconds)
fn user_time_of_children(times: &str) -> Duration {
    let field = times
        .lines()
        .nth(1)
        .and_then(|line| line.split_whitespace().next())
        .unwrap_or_else(|| panic!("`times` printed {times:?}"));
    let (minutes, seconds) = field
        .trim_end_matches('s')
        .split_once('m')
        .unwrap_or_else(|| panic!("`times` printed {times:?}"));
    let minutes: f64 = minutes.parse().expect("minutes are a number");
    let seconds: f64 = seconds.parse().expect("seconds are a number");
    Duration::from_secs_f64(minutes * 60.0 + seconds)
}

#[test]
fn the_time_of_a_run_is_read_from_what_the_shell_prints() {
    // dash and bash
    for (printed, seconds) in [
        ("0m0.000000s 0m0.000000s\n0m1.230000s 0m0.050000s\n", 1.23),
        ("0m0.001s 0m0.002s\n2m3.500s 0m0.050s\n", 123.5),
    ] {
        assert_eq!(
            user_time_of_children(printed),
            Duration::from_secs_f64(seconds)
        );
    }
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

/// The valid import chain of the eighth review (`perf/ach/achain_<n>.fpp`):
/// every topology imports the one before it and connects its instance to
/// the instance of that one
fn achain(n: usize) -> String {
    let mut s =
        String::from("port P\npassive component C { output port o: P\n sync input port i: P }\n");
    for k in 0..n {
        writeln!(s, "instance c{k}: C base id {}", k * 16).unwrap();
    }
    s += "topology T0 {\n instance c0\n}\n";
    for k in 1..n {
        let prev = k - 1;
        writeln!(
            s,
            "topology T{k} {{\n import T{prev}\n instance c{k}\n \
             connections G {{ c{k}.o -> c{prev}.i }}\n}}"
        )
        .unwrap();
    }
    s
}

/// The processor time in user mode that `fpp-check` takes on `model`, its
/// peak resident memory in KB and its exit status. Python reports the memory of the one child it waits for
/// (in KB; macOS counts it in bytes).
fn time_and_memory(dir: &std::path::Path, model: &str) -> (Duration, usize, Option<i32>) {
    std::fs::write(dir.join("model.fpp"), model).expect("the model is written");
    let output = Command::new("python3")
        .current_dir(dir)
        .arg("-c")
        .arg(
            "import resource, subprocess, sys\n\
             status = subprocess.run(sys.argv[1:], stderr=subprocess.DEVNULL).returncode\n\
             used = resource.getrusage(resource.RUSAGE_CHILDREN)\n\
             peak = used.ru_maxrss\n\
             print(peak // 1024 if sys.platform == 'darwin' else peak, used.ru_utime)\n\
             sys.exit(status)",
        )
        .arg(env!("CARGO_BIN_EXE_fpp-check"))
        .arg("model.fpp")
        .output()
        .expect("python3 runs");
    let printed = String::from_utf8_lossy(&output.stdout);
    let (peak_kb, seconds) = printed
        .trim()
        .split_once(' ')
        .expect("the peak memory and the time are printed");
    let peak_kb = peak_kb.parse().expect("the peak memory is a number");
    let seconds: f64 = seconds.parse().expect("the time is a number");
    (
        Duration::from_secs_f64(seconds),
        peak_kb,
        output.status.code(),
    )
}

/// The shapes of the sixth review (`perf/gen.py`) and `achain` of the
/// eighth: the size, the greatest
/// ratio of the time at twice the size to the time at the size, and the peak
/// resident memory of the native image of the reference at the size and at
/// twice the size, in KB, as measured for `HISTORY.md`. `fpp-check` must stay
/// below both.
///
/// The chains are quadratic in the reference as well (each topology holds
/// the set of the topologies below it); the erroring diamond ends at its
/// first error. Quadratic is the count of the members resolved, which
/// `fpp_analysis/tests/import_chain_work.rs` asserts without a clock. The
/// time grows faster than that count: `achain` took x5.1, x4.9 and x4.8 at
/// each doubling from 500 to 4,000 links (about n^2.3; 641 MB at 2,000), so
/// the ratio here is a coarse limit that only a curve near cubic exceeds.
/// The memory limit is the tighter one.
type Shape6 = (
    &'static str,
    fn(usize) -> String,
    usize,
    f64,
    [usize; 2],
    i32,
);

const SHAPES6: [Shape6; 4] = [
    ("nest", nest, 1000, 6.5, [113_452, 210_824], 0),
    ("nestw", nestw, 400, 6.5, [106_172, 188_440], 0),
    // Eighth review: a topology gives back what building its maps of
    // connections left unused, and stays below the native image at 2000
    // (867 MB against 812 MB before)
    ("achain", achain, 1000, 6.5, [254_012, 820_516], 0),
    (
        "ifacediamond",
        iface_import_diamond,
        2000,
        4.0,
        [88_176, 102_464],
        1,
    ),
];

/// The shortest run whose time is compared with another
const MEASURABLE: Duration = Duration::from_secs(1);

#[test]
fn the_shapes_of_the_sixth_review_stay_below_the_native_image() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("growth_rate6");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    for (name, generate, n, max_ratio, native_kb, expected) in SHAPES6 {
        let measure = || {
            let mut times = [Duration::ZERO; 2];
            for (i, size) in [n, n * 2].into_iter().enumerate() {
                let (time, peak_kb, status) = time_and_memory(&dir, &generate(size));
                assert_eq!(status, Some(expected), "{name} at {size}");
                eprintln!("{name} at {size}: {time:?}, {peak_kb} KB");
                // The native image was measured on Linux x86-64; no other
                // platform has a figure of its own (macOS arm64 took 189,824 KB
                // for `nestw` at 800 against these 188,440 KB)
                assert!(
                    !cfg!(target_os = "linux") || peak_kb < native_kb[i],
                    "{name} at {size}: {peak_kb} KB, the native image of the reference {} KB",
                    native_kb[i]
                );
                times[i] = time;
            }
            times
        };
        // A ratio of times is asserted only when the shorter run is long
        // enough to measure on a loaded runner; the shapes that are shorter
        // are held by their memory and by the counted work
        let ratio = |times: [Duration; 2]| {
            (times[0] >= MEASURABLE).then(|| times[1].as_secs_f64() / times[0].as_secs_f64())
        };
        let mut times = measure();
        // One measurement over the limit may be the load of the runner
        // (x6.6 once on macOS, x4.9 on an idle machine): the least of two
        // decides
        if ratio(times).is_some_and(|ratio| ratio > max_ratio) {
            let again = measure();
            times = [times[0].min(again[0]), times[1].min(again[1])];
        }
        if let Some(ratio) = ratio(times) {
            assert!(
                ratio <= max_ratio,
                "{name}: {:?} at {n}, {:?} at {}: x{ratio:.1} > x{max_ratio}",
                times[0],
                times[1],
                n * 2
            );
        }
    }
}

/// The generators write what `perf/gen.py` of the sixth review writes
/// (compared with its output at 7 when they were written); this pins one.
#[test]
fn the_generators_are_those_of_the_sixth_review() {
    assert_eq!(
        nest(2),
        "port P\npassive component C { sync input port i: P\n output port o: P }\n\
         instance c0: C base id 0\ntopology T0 { instance c0\n port pi = c0.i\n port po = c0.o }\n\
         topology T1 { instance T0\n port pi = T0.pi\n port po = T0.po }\n\
         instance d: C base id 0x1000\ntopology Top { instance T1\n instance d\n \
         connections K { d.o -> T1.pi\n T1.po -> d.i } }\n"
    );
}

/// `achain` writes the model of the eighth review (compared with
/// `perf/ach/achain_250.fpp` when it was written); this pins it.
#[test]
fn the_generator_is_that_of_the_eighth_review() {
    assert_eq!(
        achain(2),
        "port P\npassive component C { output port o: P\n sync input port i: P }\n\
         instance c0: C base id 0\ninstance c1: C base id 16\n\
         topology T0 {\n instance c0\n}\n\
         topology T1 {\n import T0\n instance c1\n connections G { c1.o -> c0.i }\n}\n"
    );
}

/// The duplicate port in the first level of `ifacediamond` ends the analysis
/// in the reference too: the supplemental test
/// `fpp-check/r6b_iface_import_diamond_first_error` holds this shape at 2000
/// and what the reference writes for it. The error is in the first lines, so
/// `fpp-check` writes the same at 8000.
#[test]
fn the_first_error_of_the_interface_diamond_is_that_of_the_reference() {
    let test = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../tests/supplemental/fpp-check/r6b_iface_import_diamond_first_error");
    let read = |file: &str| std::fs::read_to_string(test.join(file)).expect("the file is read");
    assert_eq!(iface_import_diamond(2000), read("a.fpp"));
    let expected_status: i32 = read("expected/status")
        .trim()
        .parse()
        .expect("the status is a number");
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("growth_rate_iface_diamond");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    let path = dir.join("a.fpp");
    let prefix = dir.to_str().expect("the path is UTF-8");
    for n in [2000, 8000] {
        std::fs::write(&path, iface_import_diamond(n)).expect("the model is written");
        let output = Command::new(env!("CARGO_BIN_EXE_fpp-check"))
            .arg(&path)
            .output()
            .expect("fpp-check runs");
        assert_eq!(output.status.code(), Some(expected_status), "at {n}");
        assert_eq!(
            String::from_utf8_lossy(&output.stderr).replace(prefix, "[ local path prefix ]"),
            read("expected/stderr"),
            "at {n}"
        );
        assert!(output.stdout.is_empty(), "at {n}");
    }
}

/// What a stop of the analysis protects (ninth review, finding 4): a model
/// whose first error is in the first level of a diamond of imports ends at
/// that error, in time linear in its size and in little memory. Without the
/// stop the analysis goes on to the levels above, each of which holds what
/// it imports twice: at 2000 levels the interface diamond takes 1.8 GB and
/// the topology diamond 15 s (`HISTORY.md`, "Stops").
fn a_diamond_ends_at_its_first_error(name: &str, generate: fn(usize) -> String, error: &str) {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    // On Linux the run has 384 MB of address space. A tool that runs out of
    // it ends with status 1 as well, so the error is asserted
    let run = |n: usize| {
        let (elapsed, status) = time(&dir, &generate(n), 384);
        assert_eq!(status, Some(1), "{name} at {n}");
        let output = Command::new("sh")
            .current_dir(&dir)
            .arg("-c")
            .arg(if cfg!(target_os = "linux") {
                "ulimit -v 393216 && exec \"$0\" model.fpp"
            } else {
                "exec \"$0\" model.fpp"
            })
            .arg(env!("CARGO_BIN_EXE_fpp-check"))
            .output()
            .expect("the shell runs");
        let stderr = String::from_utf8_lossy(&output.stderr);
        assert!(
            stderr.contains(error),
            "{name} at {n}: no `{error}` in {}",
            stderr.chars().take(400).collect::<String>()
        );
        elapsed
    };
    // The shortest of three runs (each the least of three in `time`)
    let shortest = |n: usize| (0..3).map(|_| run(n)).min().expect("three runs");
    let small = shortest(1000);
    let large = shortest(4000);
    // A run shorter than the start of a process says nothing
    let ratio = large.as_secs_f64() / small.as_secs_f64().max(0.05);
    eprintln!("{name}: {small:?} at 1000, {large:?} at 4000: x{ratio:.1}");
    assert!(
        ratio <= 10.0,
        "{name}: {small:?} at 1000, {large:?} at 4000: x{ratio:.1} > x10"
    );
}

/// Fails without the stop after the resolution of an interface
/// (`check_interface_defs.rs`, `scripts/mutate-stops.py`)
#[test]
fn an_interface_diamond_ends_at_its_first_error() {
    a_diamond_ends_at_its_first_error(
        "stop_interface",
        iface_import_diamond,
        "error: duplicate port instance p0",
    );
}

/// Fails without the stop after the resolution of a topology
/// (`check_topology_defs.rs`, `scripts/mutate-stops.py`)
#[test]
fn a_topology_diamond_ends_at_its_first_error() {
    a_diamond_ends_at_its_first_error(
        "stop_topology",
        topo_import_diamond,
        "error: duplicate instance",
    );
}
