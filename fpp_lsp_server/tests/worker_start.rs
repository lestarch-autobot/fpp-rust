//! A worker that is stopped before its program runs does not outlive the
//! supervisor. Linux makes the process of a worker before the program runs
//! in it; a process stopped just then (`SIGSTOP`) is not yet known to the
//! supervisor as its worker and has not yet asked to end with its parent.
//! It was left behind, stopped, when the supervisor ended (found by the
//! state tests once under load: `workers outlive the server`).
#![cfg(target_os = "linux")]

use nix::sys::signal::{Signal, kill};
use nix::unistd::Pid;
use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

/// The children of a process, of whichever thread
fn children(process: u32) -> Vec<u32> {
    let Ok(tasks) = std::fs::read_dir(format!("/proc/{process}/task")) else {
        return Vec::new();
    };
    let lists = tasks
        .flatten()
        .filter_map(|task| std::fs::read_to_string(task.path().join("children")).ok());
    let lists = lists.collect::<Vec<_>>();
    let children = lists.iter().flat_map(|list| list.split_whitespace());
    children.filter_map(|child| child.parse().ok()).collect()
}

/// Not through a program: the worker must be stopped at once
fn signal(process: u32, signal: Signal) {
    let _ = kill(Pid::from_raw(process as i32), signal);
}

/// Whether the process is there and has not ended
fn is_running(process: u32) -> bool {
    let Ok(stat) = std::fs::read_to_string(format!("/proc/{process}/stat")) else {
        return false;
    };
    let state = stat.rsplit(')').next().unwrap_or_default();
    !state.trim_start().starts_with('Z')
}

/// One server: its worker is stopped as soon as it is there, then the server
/// is ended. Returns whether the worker was stopped before its program ran,
/// or nothing if no worker was seen.
fn run(by_signal: bool) -> Option<bool> {
    let mut server = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_server"))
        .arg("--stdio")
        .stdin(Stdio::piped())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let start = Instant::now();
    let worker = loop {
        if let Some(worker) = children(server.id()).first() {
            break *worker;
        }
        if start.elapsed() > Duration::from_secs(10) {
            let _ = server.kill();
            let _ = server.wait();
            return None;
        }
    };
    signal(worker, Signal::SIGSTOP);
    let line = std::fs::read(format!("/proc/{worker}/cmdline")).unwrap_or_default();
    let before = !String::from_utf8_lossy(&line).contains("--worker");
    if by_signal {
        signal(server.id(), Signal::SIGTERM);
    } else {
        drop(server.stdin.take());
    }
    let until = Instant::now() + Duration::from_secs(30);
    while matches!(server.try_wait(), Ok(None)) {
        if Instant::now() > until {
            let _ = server.kill();
            signal(worker, Signal::SIGKILL);
            panic!("the server does not end");
        }
        std::thread::sleep(Duration::from_millis(5));
    }
    // As the state tests: a worker has a moment to find its parent gone
    std::thread::sleep(Duration::from_millis(100));
    if is_running(worker) {
        signal(worker, Signal::SIGKILL);
        panic!("the worker outlives the server (stopped before its program ran: {before})");
    }
    Some(before)
}

fn none_is_left(by_signal: bool) {
    let mut before = 0;
    for _ in 0..40 {
        before += usize::from(run(by_signal) == Some(true));
    }
    // The case must have been there, or the test has shown nothing
    assert!(before > 0, "no worker was stopped before its program ran");
}

#[test]
fn a_worker_stopped_before_its_program_runs_ends_with_the_input() {
    none_is_left(false);
}

#[test]
fn a_worker_stopped_before_its_program_runs_ends_with_a_signal() {
    none_is_left(true);
}
