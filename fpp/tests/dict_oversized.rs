//! `fpp-to-dict`, as a program, on models whose dictionary is too long for
//! the string that the reference builds: it creates the file, leaves it
//! empty, prints the line of the `OutOfMemoryError` and exits with status 1,
//! at once and in constant memory. The arrays are nested, which keeps the
//! test short without optimization: the hash of an array, which orders the
//! dictionary, takes a step for each element of its outer level.
//!
//! The expected lines are those of `fpp_dict_writer::java_string_builder`,
//! not of a run of the reference: on these models the reference runs out of
//! heap in the analysis, before it writes, unless the heap holds some 2^31
//! values (HISTORY.md, "Deviations"). The supplemental test
//! `fpp-to-dict/r5_oversized_utf16` is the case that the reference reaches
//! on a small heap; its expected output comes from the reference.

use std::fs;
use std::path::Path;
use std::process::Command;
use std::time::{Duration, Instant};

const COMPONENT: &str = "
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  MEMBERS
}
instance c: C base id 0x100
deployment topology T { instance c }
";

/// Runs `fpp-to-dict` on a model of `definitions` and a component with
/// `members`, and returns its status, its standard error and the length of
/// the dictionary file
fn run(name: &str, definitions: &str, members: &str) -> (Option<i32>, String, Option<u64>) {
    let dir = std::env::temp_dir().join(format!("fpp-oversized-{}-{name}", std::process::id()));
    let _ = fs::remove_dir_all(&dir);
    fs::create_dir_all(&dir).expect("scratch directory");
    let prelude = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../tests/supplemental/fpp-to-dict/r5_oversized_utf16/prelude.fpp");
    fs::copy(prelude, dir.join("prelude.fpp")).expect("prelude");
    let model = format!("{definitions}\n{}", COMPONENT.replace("MEMBERS", members));
    fs::write(dir.join("model.fpp"), model).expect("model");
    let output = Command::new(env!("CARGO_BIN_EXE_fpp-to-dict"))
        .args(["-i", "prelude.fpp", "model.fpp"])
        .current_dir(&dir)
        .output()
        .expect("run fpp-to-dict");
    let length = fs::metadata(dir.join("TTopologyDictionary.json"))
        .ok()
        .map(|file| file.len());
    let _ = fs::remove_dir_all(&dir);
    (
        output.status.code(),
        String::from_utf8_lossy(&output.stderr).into_owned(),
        length,
    )
}

#[test]
fn an_oversized_dictionary_is_an_out_of_memory_error_and_an_empty_file() {
    for (name, definitions, members, message) in [
        (
            "nested_arrays",
            "array A = [65536] U8\narray B = [65536] A",
            "telemetry T: B",
            "Required length exceeds implementation limit",
        ),
        (
            "bool",
            "array I = [65536] bool\narray A = [65536] I",
            "telemetry T: A",
            "Required length exceeds implementation limit",
        ),
        (
            "four_levels",
            "array A = [1000] U8\narray B = [1000] A\narray C1 = [1000] B\narray D = [1000] C1",
            "telemetry T: D",
            "Required length exceeds implementation limit",
        ),
        (
            "enum",
            "enum E { X, Y }\narray I = [65536] E\narray A = [65536] I",
            "telemetry T: A",
            "Required length exceeds implementation limit",
        ),
        (
            "double",
            "array I = [65536] F64\narray A = [65536] I",
            "telemetry T: A",
            "Required length exceeds implementation limit",
        ),
        (
            "parameter",
            "array I = [65536] U8\narray A = [65536] I",
            "telemetry T: U8\n  param P: A",
            "Required length exceeds implementation limit",
        ),
        (
            "string",
            "array I = [65536] string size 1\narray A = [65536] I",
            "telemetry T: A",
            "Required length exceeds implementation limit",
        ),
        (
            "struct_member",
            "array I = [65536] U8\nstruct S { x: [65536] I }",
            "telemetry T: S",
            "Required length exceeds implementation limit",
        ),
        (
            "array_of_structs",
            "struct S { x: [70000] U8 }\narray A = [70000] S",
            "telemetry T: A",
            "Required length exceeds implementation limit",
        ),
    ] {
        let (status, stderr, length) = run(name, definitions, members);
        assert_eq!(status, Some(1), "{name}");
        assert_eq!(
            stderr,
            format!("Exception in thread \"main\" java.lang.OutOfMemoryError: {message}\n"),
            "{name}"
        );
        assert_eq!(length, Some(0), "{name}");
    }
}

#[test]
fn a_huge_array_that_the_dictionary_does_not_hold_is_no_error() {
    for (name, definitions) in [
        ("unused", "array I = [65536] U8\narray A = [65536] I"),
        (
            "beside_a_constant",
            "array I = [65536] U8\narray A = [65536] I\ndictionary constant K = 1",
        ),
    ] {
        let (status, stderr, length) = run(name, definitions, "telemetry T: U8");
        assert_eq!((status, stderr.as_str()), (Some(0), ""), "{name}");
        assert!(length.is_some_and(|length| length > 0), "{name}");
    }
}

/// `levels` arrays of two elements, each of the one before: a type of
/// 2^`levels` bytes, whose default value the dictionary holds (the sixth
/// review, `r6b_sizeof_dict_126`).
fn nested_pairs(levels: usize) -> String {
    let mut model = String::from("array A0 = [2] U8\n");
    for level in 1..levels {
        model.push_str(&format!("array A{level} = [2] A{}\n", level - 1));
    }
    model.push_str(&format!(
        "dictionary constant c = sizeof(A{})\ndeployment topology T {{}}\n",
        levels - 1
    ));
    model
}

/// Runs `fpp-to-dict` on `model` under Python, which reports the peak
/// resident memory of the child in KB (macOS counts it in bytes): the status, the standard error, the
/// length of the dictionary file, the time and the memory.
fn run_measured(name: &str, model: &str) -> (Option<i32>, String, Option<u64>, Duration, u64) {
    let dir = std::env::temp_dir().join(format!("fpp-oversized-{}-{name}", std::process::id()));
    let _ = fs::remove_dir_all(&dir);
    fs::create_dir_all(&dir).expect("scratch directory");
    let prelude = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../tests/supplemental/fpp-to-dict/r5_oversized_utf16/prelude.fpp");
    fs::copy(prelude, dir.join("prelude.fpp")).expect("prelude");
    fs::write(dir.join("model.fpp"), model).expect("model");
    let start = Instant::now();
    let output = Command::new("python3")
        .current_dir(&dir)
        .arg("-c")
        .arg(
            "import resource, subprocess, sys\n\
             status = subprocess.run(sys.argv[1:]).returncode\n\
             peak = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss\n\
             print(peak // 1024 if sys.platform == 'darwin' else peak)\n\
             sys.exit(status)",
        )
        .arg(env!("CARGO_BIN_EXE_fpp-to-dict"))
        .args(["-i", "prelude.fpp", "model.fpp"])
        .output()
        .expect("python3 runs");
    let elapsed = start.elapsed();
    let length = fs::metadata(dir.join("TTopologyDictionary.json"))
        .ok()
        .map(|file| file.len());
    let _ = fs::remove_dir_all(&dir);
    let peak_kb = String::from_utf8_lossy(&output.stdout)
        .trim()
        .parse()
        .expect("the peak memory is a number");
    (
        output.status.code(),
        String::from_utf8_lossy(&output.stderr).into_owned(),
        length,
        elapsed,
        peak_kb,
    )
}

/// The peak resident memory allowed for a dictionary that is not built: 32
/// MB, between three and four times the 9 MB measured (HISTORY.md).
const PEAK_KB: u64 = 32 * 1024;

/// A dictionary of more JSON values than a heap of the Java runtime holds
/// (2^43, HISTORY.md) ends as the
/// reference does on any heap: `Java heap space`, status 1, no file (the
/// reference builds the values before it opens the file). Not generated by
/// the reference: the frames of its stack trace differ from run to run, so
/// the Differential check could not regenerate the expected output; the
/// first line, the status and the absent file are those of the jar with
/// `-Xmx256m` and with its default heap (HISTORY.md).
#[test]
fn a_dictionary_of_unaddressable_size_is_a_heap_error_at_once() {
    for levels in [44, 50, 64, 126, 127, 128, 256] {
        let name = format!("pairs{levels}");
        let (status, stderr, length, elapsed, peak_kb) = run_measured(&name, &nested_pairs(levels));
        assert_eq!(status, Some(1), "{name}");
        assert_eq!(
            stderr, "Exception in thread \"main\" java.lang.OutOfMemoryError: Java heap space\n",
            "{name}"
        );
        assert_eq!(length, None, "{name}");
        assert!(elapsed < Duration::from_secs(10), "{name}: {elapsed:?}");
        assert!(peak_kb < PEAK_KB, "{name}: {peak_kb} KB");
    }
}

/// Nested arrays below that size are printed or end with the limit of the
/// Java string, without a step for each element of the innermost level.
#[test]
fn nested_pairs_take_no_step_for_each_element() {
    for (levels, message) in [
        (30, "Required length exceeds implementation limit"),
        (36, "Required length exceeds implementation limit"),
    ] {
        let name = format!("pairs{levels}");
        let (status, stderr, length, elapsed, peak_kb) = run_measured(&name, &nested_pairs(levels));
        assert_eq!(status, Some(1), "{name}");
        assert_eq!(
            stderr,
            format!("Exception in thread \"main\" java.lang.OutOfMemoryError: {message}\n"),
            "{name}"
        );
        assert_eq!(length, Some(0), "{name}");
        assert!(elapsed < Duration::from_secs(10), "{name}: {elapsed:?}");
        assert!(peak_kb < PEAK_KB, "{name}: {peak_kb} KB");
    }
}
