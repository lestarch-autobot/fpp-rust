//! What `fpp-format` does where memory runs out (fourth review of unit A,
//! finding 4): the message of the runtime and status 1, as the compiler
//! tools. Before, nested module templates ended it with a panic of the stack
//! library and status 101.
#![cfg(target_os = "linux")]

use std::process::Command;

/// Address spaces, in kilobytes, in which the tool starts and in which
/// 3,000 nested definitions do not fit
const LIMITS_KB: [usize; 3] = [60_000, 100_000, 150_000];

fn nested(open: &str, depth: usize) -> String {
    format!("{}{}\n", open.repeat(depth), "}".repeat(depth))
}

#[test]
fn running_out_of_memory_is_reported_once_with_status_1() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("out_of_memory");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    let models = [
        ("modules.fpp", "module M {"),
        ("templates.fpp", "module template T(constant c: U32) {"),
    ];
    let mut failures = 0;
    for (file, open) in models {
        std::fs::write(dir.join(file), nested(open, 3000)).expect("the model is written");
        for limit in LIMITS_KB {
            let output = Command::new("sh")
                // A backtrace is not part of the message, even where the
                // variable asks the runtime for one (fifth review, finding 5)
                .env("RUST_BACKTRACE", "full")
                .current_dir(&dir)
                .arg("-c")
                .arg(format!("ulimit -v {limit} && exec \"$0\" --check {file}"))
                .arg(env!("CARGO_BIN_EXE_fpp-format"))
                .output()
                .expect("the shell runs");
            let stderr = String::from_utf8_lossy(&output.stderr);
            let mut lines = stderr.lines();
            let message = lines.next().unwrap_or_default();
            if !message.starts_with("memory allocation of ") {
                assert!(
                    !stderr.contains("panicked") && output.status.code() <= Some(1),
                    "{file} with {limit} KB: {:?}\n{stderr}",
                    output.status
                );
                continue;
            }
            failures += 1;
            assert!(
                output.status.code() == Some(1)
                    && message.ends_with(" bytes failed")
                    && lines.all(|line| line.starts_with("note: ")),
                "{file} with {limit} KB: {:?}\n{stderr}",
                output.status
            );
        }
    }
    assert!(failures > 0, "no limit is small enough to test with");
}
