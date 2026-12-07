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

/// The shapes of the fifth review of the language server (findings 4 and 5):
/// chains of definitions that each use the next. The reference finalizes a
/// used definition again at every use, which for a chain of n is n^2 / 2
/// types (the tools needed 9.3 GB at 500 struct types), and takes every path
/// through a chain of choices, which are 2^n.
fn chain_models(length: usize) -> Vec<(&'static str, String)> {
    let chain = |def: &dyn Fn(usize, String) -> String| {
        let mut src = String::new();
        for i in 0..length {
            src.push_str(&def(i, format!("{}", i + 1)));
        }
        src
    };
    let structs = chain(&|i, next| format!("struct S{i} {{ x: S{next} }}\n"))
        + &format!("struct S{length} {{ x: U32 }}\n");
    let arrays = chain(&|i, next| format!("array A{i} = [1] A{next}\n"))
        + &format!("array A{length} = [1] U32\n");
    let aliases =
        chain(&|i, next| format!("type T{i} = T{next}\n")) + &format!("type T{length} = U32\n");
    let struct_default = format!(
        "{structs}constant v = {}{{ x = 1 }}{}\n",
        "{ x = ".repeat(length.min(100)),
        " }".repeat(length.min(100))
    );
    let choices = format!(
        "state machine M {{ initial enter C0\n{}guard g\nstate T\n\
         choice C{length} {{ if g enter T else enter T }}\n}}\n",
        chain(&|i, next| format!("choice C{i} {{ if g enter C{next} else enter C{next} }}\n"))
    );
    vec![
        ("struct_type_chain", structs),
        ("array_type_chain", arrays),
        ("alias_chain", aliases),
        ("struct_default_deep", struct_default),
        ("choice_chain", choices),
    ]
}

#[test]
fn chains_of_definitions_stay_within_bounded_memory_and_time() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("chain_memory");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    let start = std::time::Instant::now();
    for (name, model) in chain_models(600) {
        let file = format!("{name}.fpp");
        std::fs::write(dir.join(&file), model).expect("the model is written");
        run_bounded(env!("CARGO_BIN_EXE_fpp-check"), &file, &dir);
        run_bounded(env!("CARGO_BIN_EXE_fpp-depend"), &file, &dir);
    }
    assert!(
        start.elapsed() < std::time::Duration::from_secs(60),
        "the chains took {:?}",
        start.elapsed()
    );
}
