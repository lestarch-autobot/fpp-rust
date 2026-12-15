//! The memory of the supervisor when the client asks without reading the
//! answers (ninth review of unit F, finding 7: 1.24 million requests for
//! semantic tokens, a resident set of 785 MiB).
//!
//! The figures of `docs/lsp-robustness.md` are bytes counted by the
//! allocator. The hold (768 MiB, or a queue over its budget) is not a cap:
//! the client is always read, and each request that is refused while the
//! flow is held leaves its refusal in the queue to the client. The cap is
//! the end of the session: at 1 GiB counted, or before, when 256 MiB of
//! the supervisor's own answers wait for the client. On top comes what the
//! two reading threads read, at most 64 MiB each. This flood ends by the
//! queue; the test holds the count and the resident set to the cap.
#![cfg(target_os = "linux")]

use std::io::{Read, Write};
use std::process::{Command, Stdio};
use std::sync::Arc;
use std::sync::atomic::{AtomicU64, Ordering};

/// The count at which the session ends (`MOST` of the supervisor) and what
/// the two reading threads may hold on top
const MOST_MIB: u64 = 1024 + 2 * 64;

fn frame(body: &str) -> Vec<u8> {
    format!("Content-Length: {}\r\n\r\n{body}", body.len()).into_bytes()
}

fn peak_resident_kb(pid: u32) -> Option<u64> {
    let status = std::fs::read_to_string(format!("/proc/{pid}/status")).ok()?;
    let line = status.lines().find(|line| line.starts_with("VmHWM:"))?;
    line.split_whitespace().nth(1)?.parse().ok()
}

#[test]
fn a_flood_that_is_not_read_ends_the_session_within_the_stated_memory() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("unread_flood");
    std::fs::create_dir_all(&dir).expect("the directory is made");
    let root = format!("file://{}", dir.display());
    let uri = format!("{root}/a.fpp");
    let mut server = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_server"))
        .arg("--fault-injection")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .expect("the server starts");
    let pid = server.id();
    let peak = Arc::new(AtomicU64::new(0));
    let sampled = peak.clone();
    let sampler = std::thread::spawn(move || {
        while let Some(kb) = peak_resident_kb(pid) {
            sampled.fetch_max(kb, Ordering::Relaxed);
            std::thread::sleep(std::time::Duration::from_millis(20));
        }
    });
    let mut errors = server.stderr.take().expect("standard error is piped");
    let errors = std::thread::spawn(move || {
        let mut text = String::new();
        let _ = errors.read_to_string(&mut text);
        text
    });
    // Standard output is a pipe that nothing reads
    let _unread = server.stdout.take();
    let mut input = server.stdin.take().expect("standard input is piped");
    let text = "module M { constant c = 1 }\\n".repeat(2000);
    let mut start = frame(&format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"initialize","params":{{"processId":null,"rootUri":"{root}","capabilities":{{}}}}}}"#
    ));
    start.extend(frame(
        r#"{"jsonrpc":"2.0","method":"initialized","params":{}}"#,
    ));
    start.extend(frame(&format!(
        r#"{{"jsonrpc":"2.0","method":"textDocument/didOpen","params":{{"textDocument":{{"uri":"{uri}","languageId":"fpp","version":1,"text":"{text}"}}}}}}"#
    )));
    input.write_all(&start).expect("the session is opened");
    let mut sent = 0u64;
    let began = std::time::Instant::now();
    'flood: loop {
        let mut batch = Vec::new();
        for _ in 0..1000 {
            sent += 1;
            batch.extend(frame(&format!(
                r#"{{"jsonrpc":"2.0","id":{},"method":"textDocument/semanticTokens/full","params":{{"textDocument":{{"uri":"{uri}"}}}}}}"#,
                sent + 1
            )));
        }
        // The supervisor always reads the client: a write fails only when
        // the session has ended
        if input.write_all(&batch).is_err() {
            break 'flood;
        }
        assert!(
            began.elapsed() < std::time::Duration::from_secs(1800),
            "the session has not ended after {sent} requests"
        );
    }
    drop(input);
    let status = server.wait().expect("the server ends");
    sampler.join().expect("the sampler ends");
    let errors = errors.join().expect("standard error is read");
    let last: String = errors.lines().rev().take(4).collect::<Vec<_>>().join("\n");
    assert_eq!(status.code(), Some(1), "{last}");
    assert!(errors.contains("the client does not read"), "{last}");
    let counted: u64 = errors
        .lines()
        .find_map(|line| line.strip_prefix("fpp_lsp_server: counted at most "))
        .and_then(|rest| rest.strip_suffix(" MiB"))
        .and_then(|mib| mib.parse().ok())
        .unwrap_or_else(|| panic!("the server did not say what it counted: {last}"));
    let resident = peak.load(Ordering::Relaxed) >> 10;
    eprintln!(
        "{sent} requests in {:.0?}: counted at most {counted} MiB, resident at most {resident} MiB",
        began.elapsed()
    );
    assert!(
        errors.contains("flow: Held"),
        "the flow was never held: {last}"
    );
    assert!(counted <= MOST_MIB, "counted {counted} MiB");
    assert!(
        resident > 0 && resident <= MOST_MIB,
        "resident {resident} MiB"
    );
}
