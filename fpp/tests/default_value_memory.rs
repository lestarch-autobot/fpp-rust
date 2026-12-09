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

/// A string that doubles `doublings` times, starting from `text`
fn doubling_model(text: &str, doublings: usize) -> String {
    let mut src = format!("constant c0 = \"{text}\"\n");
    for i in 1..=doublings {
        src.push_str(&format!("constant c{i} = c{} + c{}\n", i - 1, i - 1));
    }
    src
}

/// Fifth review of the analysis, finding 6: a string value is at most as
/// long as a string of the Java runtime (2^31 - 1 code units when every
/// character is below U+0100, 2^30 - 1 otherwise). The reference ends with
/// an `OutOfMemoryError` at the addition that exceeds it; the tools grew
/// without bound (30 GB at 34 doublings). A long string is kept as its two
/// operands, so every case runs in 256 MB.
#[test]
fn string_values_end_at_the_limit_of_the_java_runtime() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("string_limit");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    // (text, doublings that still fit)
    for (name, text, fits) in [("ascii", "aaaa", 28), ("wide", "€€€€", 27)] {
        for (doublings, overflows) in [(fits, false), (fits + 1, true), (fits + 6, true)] {
            let model = format!("{name}{doublings}.fpp");
            std::fs::write(dir.join(&model), doubling_model(text, doublings))
                .expect("the model is written");
            let output = Command::new("sh")
                .current_dir(&dir)
                .arg("-c")
                .arg(format!("ulimit -v {} && exec \"$0\" {model}", 256 * 1024))
                .arg(env!("CARGO_BIN_EXE_fpp-check"))
                .output()
                .expect("the shell runs");
            let stderr = String::from_utf8_lossy(&output.stderr);
            if overflows {
                assert_eq!(output.status.code(), Some(1), "{model}: {stderr}");
                assert_eq!(
                    stderr,
                    "Exception in thread \"main\" java.lang.OutOfMemoryError: \
                     Overflow: String length out of range\n",
                    "{model}"
                );
            } else {
                assert!(output.status.success(), "{model}: {stderr}");
            }
        }
    }
}

/// The shapes of the sixth review of the language server (finding 4), from
/// its `gen6.py`: definitions that each use the next one twice, so a chain of
/// n has 2^n uses of the last. The reference does not end on them at 30
/// (100 s); a tool that visits every use does not either.
fn diamond_models(n: usize) -> Vec<(&'static str, String)> {
    let chain = |def: &dyn Fn(usize, usize) -> String, last: String| {
        (0..n).map(|i| def(i, i + 1)).collect::<String>() + &last
    };
    let last_struct = format!("struct S{n} {{ a: U32 }}\n");
    vec![
        (
            "struct_diamond",
            chain(
                &|i, k| format!("struct S{i} {{ a: S{k}, b: S{k} }}\n"),
                last_struct.clone(),
            ),
        ),
        (
            "const_diamond_arr",
            chain(
                &|i, k| format!("constant c{i} = [c{k}, c{k}]\n"),
                format!("constant c{n} = 1\n"),
            ),
        ),
        (
            "const_diamond_struct",
            chain(
                &|i, k| format!("constant c{i} = {{ a = c{k}, b = c{k} }}\n"),
                format!("constant c{n} = 1\n"),
            ),
        ),
        (
            "const_diamond_add",
            chain(
                &|i, k| format!("constant c{i} = c{k} + c{k}\n"),
                format!("constant c{n} = 1\n"),
            ),
        ),
        (
            "array_pow",
            chain(
                &|i, k| format!("array A{i} = [100] A{k}\n"),
                format!("array A{n} = [100] U8\n"),
            ),
        ),
        (
            "array_diamond_struct",
            chain(
                &|i, k| format!("struct S{i} {{ a: [50] S{k} }}\n"),
                last_struct.clone(),
            ),
        ),
        (
            "alias_diamond",
            chain(
                &|i, k| format!("struct S{i} {{ a: T{i}, b: T{i} }}\ntype T{i} = S{k}\n"),
                last_struct,
            ),
        ),
    ]
}

#[test]
fn diamonds_of_definitions_stay_within_bounded_memory_and_time() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("diamond_memory");
    let _ = std::fs::remove_dir_all(&dir);
    let start = std::time::Instant::now();
    for (name, model) in diamond_models(60) {
        std::fs::create_dir_all(dir.join(name)).expect("the directory is created");
        let file = format!("{name}.fpp");
        std::fs::write(dir.join(&file), model).expect("the model is written");
        run_bounded(env!("CARGO_BIN_EXE_fpp-check"), &file, &dir);
        for tool in [
            env!("CARGO_BIN_EXE_fpp-to-cpp"),
            env!("CARGO_BIN_EXE_fpp-to-dict"),
            env!("CARGO_BIN_EXE_fpp-to-layout"),
        ] {
            run_bounded(tool, &format!("-d {name} {file}"), &dir);
        }
    }
    assert!(
        start.elapsed() < std::time::Duration::from_secs(60),
        "the diamonds took {:?}",
        start.elapsed()
    );
}

/// Same review: an integer is at most as large as a `BigInteger` of the Java
/// runtime (a magnitude of 2^31 - 1 bits). The reference ends with an
/// `ArithmeticException` at the operation that exceeds it; the tools grew to
/// 10 GB on 400 squarings. A product that cannot fit is not computed.
#[test]
fn integer_values_end_at_the_limit_of_the_java_runtime() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("integer_limit");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    // 2 squared 400 times: the 31st square has 2^31 bits
    let mut model = String::from("constant p0 = 2\n");
    for i in 1..=400 {
        model.push_str(&format!("constant p{i} = p{} * p{}\n", i - 1, i - 1));
    }
    std::fs::write(dir.join("model.fpp"), model).expect("the model is written");
    let output = Command::new("sh")
        .current_dir(&dir)
        .arg("-c")
        .arg(format!(
            "ulimit -v {} && exec \"$0\" model.fpp",
            4 * 1024 * 1024
        ))
        .arg(env!("CARGO_BIN_EXE_fpp-check"))
        .output()
        .expect("the shell runs");
    assert_eq!(output.status.code(), Some(1));
    assert_eq!(
        String::from_utf8_lossy(&output.stderr),
        "Exception in thread \"main\" java.lang.ArithmeticException: \
         BigInteger would overflow supported range\n"
    );
}
