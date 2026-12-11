//! What the language server does where there is no memory for its threads
//! (fifth review of unit A, finding 5; sixth, finding 4): one of three
//! outputs, each with status 1, and never a panic. Before, `thread::spawn`
//! panicked and the status was 101.
#![cfg(target_os = "linux")]

use std::process::{Command, Stdio};

/// The server could not start a thread that it needs
const OUT_OF_MEMORY: &str = "fpp_lsp_server: out of memory";

/// The supervisor could not start the thread that follows the worker: the
/// system refuses a thread for want of memory with `EAGAIN`
const NO_WORKER: &str =
    "fpp_lsp_server: cannot start the worker: Resource temporarily unavailable (os error 11)";

/// The server had the memory to serve, and its input was empty
const NO_SHUTDOWN: &str = "fpp_lsp_server: the connection ended without a shutdown request";

/// What the server wrote to standard error, by what it had memory for
#[derive(Debug, PartialEq, Eq, Hash, Clone, Copy)]
enum Outcome {
    OutOfMemory,
    NoWorker,
    Served,
}

/// The outcome that `stderr` is the whole output of, if it is one
fn outcome(stderr: &str) -> Option<Outcome> {
    match stderr.lines().collect::<Vec<_>>()[..] {
        [OUT_OF_MEMORY] => Some(Outcome::OutOfMemory),
        [NO_WORKER, NO_SHUTDOWN] => Some(Outcome::NoWorker),
        [NO_SHUTDOWN] => Some(Outcome::Served),
        _ => None,
    }
}

#[test]
fn the_outcomes_are_told_apart_by_the_whole_of_standard_error() {
    assert_eq!(
        outcome(&format!("{OUT_OF_MEMORY}\n")),
        Some(Outcome::OutOfMemory)
    );
    assert_eq!(
        outcome(&format!("{NO_WORKER}\n{NO_SHUTDOWN}\n")),
        Some(Outcome::NoWorker)
    );
    assert_eq!(outcome(&format!("{NO_SHUTDOWN}\n")), Some(Outcome::Served));
    let panic = "thread 'main' panicked at src/main.rs:1:1:\n";
    assert_eq!(outcome(&format!("{OUT_OF_MEMORY}\n{panic}")), None);
    assert_eq!(outcome(&format!("{panic}{NO_SHUTDOWN}\n")), None);
    assert_eq!(outcome(""), None);
}

#[test]
fn a_server_without_memory_for_its_threads_says_so_and_exits_with_status_1() {
    let mut seen = std::collections::HashSet::new();
    // From too little to load the program to enough to serve
    for limit in (12_000..80_000).step_by(2_000) {
        let output = Command::new("sh")
            .env("RUST_BACKTRACE", "full")
            // An instrumented server writes its coverage profile as it
            // exits: apart from the report, which cannot read half a profile
            .env(
                "LLVM_PROFILE_FILE",
                concat!(env!("CARGO_TARGET_TMPDIR"), "/out_of_memory.coverage"),
            )
            .arg("-c")
            .arg(format!("ulimit -v {limit} && exec \"$0\""))
            .arg(env!("CARGO_BIN_EXE_fpp_lsp_server"))
            .stdin(Stdio::null())
            .output()
            .expect("the shell runs");
        let stderr = String::from_utf8_lossy(&output.stderr);
        assert!(!stderr.contains("panicked"), "{limit} KB\n{stderr}");
        // The loader, not the server: it has no room for the program
        if output.status.code().is_none() || stderr.contains("shared libraries") {
            continue;
        }
        // Never 101, the status of a panic of the server
        assert_eq!(output.status.code(), Some(1), "{limit} KB\n{stderr}");
        let outcome = outcome(&stderr);
        assert!(outcome.is_some(), "{limit} KB\n{stderr}");
        seen.extend(outcome);
    }
    assert!(
        seen.contains(&Outcome::OutOfMemory),
        "no limit refuses a thread"
    );
    assert!(
        seen.contains(&Outcome::Served),
        "no limit leaves the memory to serve"
    );
}
