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
//! values (STATUS.md, "Deviations"). The supplemental test
//! `fpp-to-dict/r5_oversized_utf16` is the case that the reference reaches
//! on a small heap; its expected output comes from the reference.

use std::fs;
use std::path::Path;
use std::process::Command;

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
            "Required array length 2147483639 + 12 is too large",
        ),
        (
            "bool",
            "array I = [65536] bool\narray A = [65536] I",
            "telemetry T: A",
            "Required array length 2147483640 + 12 is too large",
        ),
        (
            "four_levels",
            "array A = [1000] U8\narray B = [1000] A\narray C1 = [1000] B\narray D = [1000] C1",
            "telemetry T: D",
            "Required array length 2147483642 + 14 is too large",
        ),
        (
            "enum",
            "enum E { X, Y }\narray I = [65536] E\narray A = [65536] I",
            "telemetry T: A",
            "Required array length 2147483645 + 3 is too large",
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
            "Required array length 2147483639 + 10 is too large",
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
            "Required array length 2147483639 + 11 is too large",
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
