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

/// The supervisor started the worker and could not start the thread that
/// reads its output, so it stops the worker
const NO_READER: &str =
    "fpp_lsp_server: cannot read from the worker: Resource temporarily unavailable (os error 11)";

/// The supervisor stopped its worker; the line goes on with how it ended
const WORKER_STOPPED: &str = "fpp_lsp_server: the worker was stopped: ";

/// The input ended while the supervisor was starting a worker
const NO_INITIALIZATION: &str = "fpp_lsp_server: the connection ended during the initialization";

/// The supervisor starts no further worker until the client changes something
const KEEPS_FAILING: &str = "fpp_lsp_server: the worker keeps failing; waiting for a change";

/// The server had the memory to serve, and its input was empty
const NO_SHUTDOWN: &str = "fpp_lsp_server: the connection ended without a shutdown request";

/// The runtime could not give a new thread its stack for signals
const NO_SIGNAL_STACK: &str = "failed to allocate an alternative stack";

/// The C library could not record what to free at the end of a new thread
const NO_THREAD_DATA: &str = "Fatal glibc error: failed to register TLS destructor: out of memory";

/// What the server wrote to standard error, by what it had memory for
#[derive(Debug, PartialEq, Eq, Hash, Clone, Copy)]
enum Outcome {
    OutOfMemory,
    NoWorker,
    Served,
}

/// The outcome that `stderr` is the whole output of, if it is one. A
/// supervisor that is refused a thread for its worker says so, once per
/// worker that it tries, and what else it says depends on which thread was
/// refused and on whether the input ended first: every line must be one of
/// its own
fn outcome(stderr: &str) -> Option<Outcome> {
    let lines = stderr.lines().collect::<Vec<_>>();
    let refused = |line: &&str| [NO_WORKER, NO_READER].contains(line);
    let supervisor = |line: &&str| {
        refused(line)
            || [NO_INITIALIZATION, KEEPS_FAILING, NO_SHUTDOWN].contains(line)
            || line.starts_with(WORKER_STOPPED)
    };
    match lines[..] {
        [OUT_OF_MEMORY] => Some(Outcome::OutOfMemory),
        [NO_SHUTDOWN] => Some(Outcome::Served),
        _ if lines.first().is_some_and(refused) && lines.iter().all(supervisor) => {
            Some(Outcome::NoWorker)
        }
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
    // Seen on the runners: which thread is refused, and when, is a race
    for seen in [
        format!("{NO_READER}\n{NO_SHUTDOWN}\n"),
        format!("{NO_READER}\n{NO_INITIALIZATION}\n{NO_SHUTDOWN}\n"),
        format!(
            "{NO_READER}\n{WORKER_STOPPED}it ended unexpectedly (signal: 9 (SIGKILL))\n{NO_SHUTDOWN}\n"
        ),
        format!(
            "{NO_READER}\n{WORKER_STOPPED}it ended unexpectedly (signal: 9 (SIGKILL))\n{NO_WORKER}\n"
        ),
    ] {
        assert_eq!(outcome(&seen), Some(Outcome::NoWorker), "{seen}");
    }
    assert_eq!(outcome(&format!("{NO_SHUTDOWN}\n")), Some(Outcome::Served));
    assert_eq!(outcome(&format!("{NO_SHUTDOWN}\n{NO_SHUTDOWN}\n")), None);
    assert_eq!(
        outcome(&format!("{NO_INITIALIZATION}\n{NO_SHUTDOWN}\n")),
        None
    );
    let panic = "thread 'main' panicked at src/main.rs:1:1:\n";
    assert_eq!(outcome(&format!("{OUT_OF_MEMORY}\n{panic}")), None);
    assert_eq!(outcome(&format!("{panic}{NO_SHUTDOWN}\n")), None);
    assert_eq!(
        outcome(&format!("{NO_READER}\n{panic}{NO_SHUTDOWN}\n")),
        None
    );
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
        // A thread was started and the runtime had no memory for the stack
        // on which that thread handles signals: the runtime ends the
        // process, the server or its worker (which writes to the same
        // standard error), before any code of the server runs in the
        // thread, as it does where an allocation fails (below). Seen on a
        // runner at 38,000 KB, in the worker. Every panic of such a run
        // must be that one.
        let panics = stderr.lines().filter(|line| line.contains("panicked"));
        if stderr.contains(NO_SIGNAL_STACK)
            && panics.count() == stderr.matches(NO_SIGNAL_STACK).count()
        {
            continue;
        }
        assert!(!stderr.contains("panicked"), "{limit} KB\n{stderr}");
        // The loader, not the server: it has no room for the program
        if output.status.code().is_none() || stderr.contains("shared libraries") {
            continue;
        }
        // An allocation of one of its threads failed, which ends the
        // process by a signal (the case above), while the main thread was
        // refused a thread and exited first: the same end, by race
        if stderr.contains("memory allocation of ") {
            continue;
        }
        // The C library had no memory for what it keeps for a new thread
        // and ended the process (seen on a runner at 38,000 KB, in the
        // worker): as above, no code of the server
        if stderr.contains(NO_THREAD_DATA) {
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
