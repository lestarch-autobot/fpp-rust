//! What the language server does where there is no memory for its threads
//! (fifth review of unit A, finding 5): `fpp_lsp_server: out of memory` and
//! status 1. Before, `thread::spawn` panicked and the status was 101.
#![cfg(target_os = "linux")]

use std::process::{Command, Stdio};

#[test]
fn a_server_without_memory_for_its_threads_says_so_and_exits_with_status_1() {
    let mut reported = 0;
    // From too little to load the program to enough to serve
    for limit in (12_000..40_000).step_by(2_000) {
        let output = Command::new("sh")
            .env("RUST_BACKTRACE", "full")
            .arg("-c")
            .arg(format!("ulimit -v {limit} && exec \"$0\""))
            .arg(env!("CARGO_BIN_EXE_fpp_lsp_server"))
            .stdin(Stdio::null())
            .output()
            .expect("the shell runs");
        let stderr = String::from_utf8_lossy(&output.stderr);
        // The loader, not the server: it has no room for the program
        if output.status.code().is_none() || stderr.contains("shared libraries") {
            continue;
        }
        assert!(
            output.status.code() == Some(1) && !stderr.contains("panicked"),
            "{limit} KB: {:?}\n{stderr}",
            output.status
        );
        reported += usize::from(stderr.contains("out of memory"));
    }
    assert!(reported > 0, "no limit refuses a thread");
}
