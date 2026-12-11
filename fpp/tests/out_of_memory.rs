//! What the tools do where memory runs out (fourth review of unit A,
//! finding 4): one message of the runtime and status 1, whether the heap or
//! a segment of the stack was refused. Before, the same input ended in an
//! abort (status 134), in a panic of the stack library reported as an
//! internal error, or in status 101, depending on the tool and the limit.
#![cfg(target_os = "linux")]

use std::process::Command;

/// Address spaces, in kilobytes, in which the tools start and in which 3,000
/// nested modules do not fit
const LIMITS_KB: [usize; 3] = [60_000, 100_000, 150_000];

fn nested_modules(depth: usize) -> String {
    format!("{}{}\n", "module M {".repeat(depth), "}".repeat(depth))
}

#[test]
fn a_tool_that_runs_out_of_memory_says_so_once_and_exits_with_status_1() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("out_of_memory");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    std::fs::write(dir.join("model.fpp"), nested_modules(3000)).expect("the model is written");
    let tools = [
        env!("CARGO_BIN_EXE_fpp-syntax"),
        env!("CARGO_BIN_EXE_fpp-check"),
        env!("CARGO_BIN_EXE_fpp-depend"),
        env!("CARGO_BIN_EXE_fpp-to-fpp"),
        env!("CARGO_BIN_EXE_fpp-locate-defs"),
        env!("CARGO_BIN_EXE_fpp-locate-uses"),
        env!("CARGO_BIN_EXE_fpp-filenames"),
        env!("CARGO_BIN_EXE_fpp-to-cpp"),
        env!("CARGO_BIN_EXE_fpp-to-dict"),
        env!("CARGO_BIN_EXE_fpp-to-layout"),
    ];
    let mut failures = 0;
    for tool in tools {
        for limit in LIMITS_KB {
            let output = Command::new("sh")
                // A backtrace is not part of the message, even where the
                // variable asks the runtime for one (fifth review, finding 5)
                .env("RUST_BACKTRACE", "full")
                .current_dir(&dir)
                .arg("-c")
                .arg(format!("ulimit -v {limit} && exec \"$0\" model.fpp"))
                .arg(tool)
                .output()
                .expect("the shell runs");
            if output.status.success() {
                continue;
            }
            failures += 1;
            let stderr = String::from_utf8_lossy(&output.stderr);
            let mut lines = stderr.lines();
            let message = lines.next().unwrap_or_default();
            assert!(
                output.status.code() == Some(1)
                    && message.starts_with("memory allocation of ")
                    && message.ends_with(" bytes failed")
                    && lines.all(|line| line.starts_with("note: ")),
                "{tool} with {limit} KB: {:?}\n{stderr}",
                output.status
            );
        }
    }
    assert!(failures > 0, "no limit is small enough to test with");
}
