//! What the language server does where there is no memory for its threads
//! (fifth review of unit A, finding 5; sixth, finding 4): one of three
//! outputs, each with status 1, and never a panic. Before, `thread::spawn`
//! panicked and the status was 101.
#![cfg(target_os = "linux")]

use std::os::unix::process::ExitStatusExt;
use std::process::{Command, Stdio};

/// The server could not start a thread that it needs
const OUT_OF_MEMORY: &str = "fpp_lsp_server: out of memory";

/// The supervisor could not start the thread that follows the worker: the
/// system refuses a thread for want of memory with `EAGAIN`
const NO_WORKER: &str =
    "fpp_lsp_server: cannot start the worker: Resource temporarily unavailable (os error 11)";

/// The supervisor could not start the process of the worker: the system
/// refuses a process for want of memory with `ENOMEM` (seen on an aarch64
/// runner, where the thread was granted and the process was not)
const NO_WORKER_PROCESS: &str =
    "fpp_lsp_server: cannot start the worker: Cannot allocate memory (os error 12)";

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
    let refused = |line: &&str| [NO_WORKER, NO_WORKER_PROCESS, NO_READER].contains(line);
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
        format!("{NO_WORKER_PROCESS}\n{NO_SHUTDOWN}\n"),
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
    // Another error of the system is not the want of memory
    let denied = "fpp_lsp_server: cannot start the worker: Permission denied (os error 13)";
    assert_eq!(outcome(&format!("{denied}\n{NO_SHUTDOWN}\n")), None);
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

/// The signal of `abort`
const SIGABRT: i32 = 6;

#[test]
fn a_server_without_memory_for_its_threads_says_so_and_exits_with_status_1() {
    let mut seen = std::collections::HashSet::new();
    // Whether the program ran at a lower limit
    let mut loaded = false;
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
        let (signal, status) = (output.status.signal(), output.status.code());
        match judge(loaded, signal, status, &stderr) {
            Ok(End::Loader) => {}
            Ok(End::Runtime) => loaded = true,
            Ok(End::Server(outcome)) => {
                loaded = true;
                seen.insert(outcome);
            }
            Err(why) => panic!("{limit} KB: {why}\nsignal {signal:?}, status {status:?}\n{stderr}"),
        }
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

/// How a run ended that the test accepts
#[derive(Debug, PartialEq, Eq)]
enum End {
    /// The loader had no room for the program: no code of the server ran
    Loader,
    /// The runtime or the C library ended the process for want of memory,
    /// with its message
    Runtime,
    /// The server ended itself
    Server(Outcome),
}

/// The end of a run by its signal, status and standard error, or why it is
/// none that the test accepts. `loaded` says whether the program ran at a
/// lower limit.
///
/// The loader says that it has no room, or ends by a signal without a word,
/// and only at limits below the first one at which the program ran. Any
/// other end by a signal is by SIGABRT with the message of the runtime that
/// ended the process; a signal with anything else is a crash of the server.
fn judge(
    loaded: bool,
    signal: Option<i32>,
    status: Option<i32>,
    stderr: &str,
) -> Result<End, String> {
    if stderr.contains("shared libraries") || (signal.is_some() && stderr.is_empty()) {
        return match loaded {
            false => Ok(End::Loader),
            true => Err("the end of the loader, after the program ran".to_string()),
        };
    }
    if !matches!(signal, None | Some(SIGABRT)) {
        return Err("ended by a signal that is not of `abort`".to_string());
    }
    // A thread was started and the runtime had no memory for the stack on
    // which that thread handles signals: the runtime ends the process, the
    // server or its worker (which writes to the same standard error),
    // before any code of the server runs in the thread. Seen on a runner
    // at 38,000 KB, in the worker. Every panic of such a run must be that
    // one.
    let panics = stderr.lines().filter(|line| line.contains("panicked"));
    if stderr.contains(NO_SIGNAL_STACK) && panics.count() == stderr.matches(NO_SIGNAL_STACK).count()
    {
        return Ok(End::Runtime);
    }
    if stderr.contains("panicked") {
        return Err("a panic of the server".to_string());
    }
    // An allocation of one of its threads failed, which ends the process
    // by SIGABRT, or the main thread was refused a thread and exited
    // first: the same end, by race. Or the C library had no memory for
    // what it keeps for a new thread and ended the process (seen on a
    // runner at 38,000 KB, in the worker): no code of the server.
    if stderr.contains("memory allocation of ") || stderr.contains(NO_THREAD_DATA) {
        return Ok(End::Runtime);
    }
    if signal.is_some() {
        return Err("ended by a signal without a message of the runtime".to_string());
    }
    // Never 101, the status of a panic of the server
    if status != Some(1) {
        return Err("a status other than 1".to_string());
    }
    outcome(stderr)
        .map(End::Server)
        .ok_or_else(|| "standard error is not that of an outcome".to_string())
}

#[test]
fn a_crash_of_the_server_is_no_end_of_the_loader() {
    const SIGSEGV: i32 = 11;
    let served = format!("{NO_SHUTDOWN}\n");
    // The loader, only before the program ran
    assert_eq!(judge(false, Some(SIGSEGV), None, ""), Ok(End::Loader));
    assert_eq!(
        judge(
            false,
            None,
            Some(127),
            "error while loading shared libraries"
        ),
        Ok(End::Loader)
    );
    assert!(judge(true, Some(SIGSEGV), None, "").is_err());
    assert!(judge(true, Some(SIGABRT), None, "").is_err());
    assert!(
        judge(
            true,
            None,
            Some(127),
            "error while loading shared libraries"
        )
        .is_err()
    );
    // A signal with words that are not of the runtime, at any limit
    for loaded in [false, true] {
        assert!(judge(loaded, Some(SIGSEGV), None, &served).is_err());
        assert!(judge(loaded, Some(SIGABRT), None, &served).is_err());
        assert!(judge(loaded, Some(SIGABRT), None, "free(): invalid pointer\n").is_err());
        assert!(judge(loaded, Some(SIGSEGV), None, NO_SIGNAL_STACK).is_err());
        assert!(
            judge(
                loaded,
                Some(SIGSEGV),
                None,
                "memory allocation of 8 bytes failed"
            )
            .is_err()
        );
        assert!(
            judge(
                loaded,
                Some(SIGABRT),
                None,
                "thread 'main' panicked at src/main.rs:1:1:\n"
            )
            .is_err()
        );
        assert!(judge(loaded, None, Some(101), &served).is_err());
        assert_eq!(
            judge(
                loaded,
                Some(SIGABRT),
                None,
                "memory allocation of 8 bytes failed"
            ),
            Ok(End::Runtime)
        );
        assert_eq!(
            judge(loaded, None, Some(1), &served),
            Ok(End::Server(Outcome::Served))
        );
    }
}

/// A process that really ends by `abort`, as a server with a defect would:
/// it fails, whatever it wrote, unless that is the message of the runtime
/// (eleventh review of unit F, finding 7).
#[test]
fn a_process_that_aborts_is_judged_by_what_it_wrote() {
    let aborted = |words: &str| {
        let output = Command::new("sh")
            .arg("-c")
            .arg("printf '%s' \"$0\" >&2; kill -ABRT $$")
            .arg(words)
            .stdin(Stdio::null())
            .output()
            .expect("the shell runs");
        assert_eq!(output.status.signal(), Some(SIGABRT));
        let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
        judge(true, output.status.signal(), output.status.code(), &stderr)
    };
    assert!(aborted("").is_err());
    assert!(aborted(&format!("{NO_SHUTDOWN}\n")).is_err());
    assert!(aborted(&format!("{OUT_OF_MEMORY}\n")).is_err());
    assert!(aborted("free(): invalid pointer\n").is_err());
    assert!(aborted("thread 'main' panicked at src/main.rs:1:1:\n").is_err());
    assert_eq!(
        aborted("memory allocation of 8 bytes failed\n"),
        Ok(End::Runtime)
    );
}
