//! The memory the tools need for the default values of nested types (fifth
//! review of unit S, finding 5, input `perf_dag`): a chain of struct types
//! that each have two members of the previous one. The reference shares the
//! default value of a member type; a copy per member is 2^n values, which
//! at a length of 24 ended the tools near 2.9 GB where the reference needs
//! 139 MB.
#![cfg(target_os = "linux")]

use std::process::Command;

/// The address space a tool may use, in kilobytes: the reference needs about
/// 140 MB of resident memory on the model below.
const LIMIT_KB: usize = 256 * 1024;

/// A chain of `length` struct types, each with two members of the previous
fn model(length: usize) -> String {
    let mut src = String::from("struct S0 { a: U32 }\n");
    for i in 1..=length {
        let member = format!("S{}", i - 1);
        src.push_str(&format!("struct S{i} {{ a: {member}, b: {member} }}\n"));
    }
    src.push_str(&format!("array A = [3] S{length}\n"));
    src
}

/// Run a tool in `dir` with an address space of `LIMIT_KB`
fn run_bounded(tool: &str, args: &str, dir: &std::path::Path) {
    let output = Command::new("sh")
        .current_dir(dir)
        .arg("-c")
        .arg(format!("ulimit -v {LIMIT_KB} && exec \"$0\" {args}"))
        .arg(tool)
        .output()
        .expect("the shell runs");
    assert!(
        output.status.success(),
        "{tool} {args}: {:?}\n{}",
        output.status,
        String::from_utf8_lossy(&output.stderr)
    );
}

#[test]
fn nested_struct_defaults_stay_within_the_memory_of_the_reference() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("default_value_memory");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("out")).expect("the directory is created");
    std::fs::write(dir.join("model.fpp"), model(40)).expect("the model is written");
    run_bounded(env!("CARGO_BIN_EXE_fpp-check"), "model.fpp", &dir);
    run_bounded(env!("CARGO_BIN_EXE_fpp-depend"), "model.fpp", &dir);
    run_bounded(env!("CARGO_BIN_EXE_fpp-to-cpp"), "-d out model.fpp", &dir);
    assert!(dir.join("out/S40SerializableAc.cpp").exists());
}
