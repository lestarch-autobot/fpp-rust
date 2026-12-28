//! What a developer tool does when its standard output cannot be written
//! (fourteenth review, finding 5). Included by the test `output` of every
//! crate that has an executable of the developer tools, so that the rule is
//! one text: `fpp_diagram`, `fpp_query`, `fpp_format`, `fpp_lsp_parser`,
//! `fpp_lsp_server`.

use std::io::Write;
use std::process::{Command, Output, Stdio};

fn run(mut command: Command, input: &[u8]) -> Output {
    let mut child = command
        .stdin(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .expect("the tool starts");
    // The tool holds the only end of its output from here on
    drop(command);
    let mut stdin = child.stdin.take().expect("standard input is piped");
    match stdin.write_all(input) {
        Err(error) if error.kind() != std::io::ErrorKind::BrokenPipe => {
            panic!("the input is not written: {error}")
        }
        _ => {}
    }
    drop(stdin);
    child.wait_with_output().expect("the tool ends")
}

/// No panic (status 101, the word on standard error), and no death by a
/// signal
fn ended_in_order(output: &Output, what: &str) -> (i32, String) {
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    let status = output.status.code();
    assert!(
        status.is_some_and(|status| status != 101) && !stderr.contains("panicked"),
        "{what}: {:?}\n{stderr}",
        output.status
    );
    (status.unwrap_or_default(), stderr)
}

/// Outputs that take no byte, with the name of each: the full device
/// `/dev/full`, which only Linux has. Elsewhere there is none, and
/// `the_full_device_of_this_system` shows in the list of tests, as ignored,
/// that this half did not run. A descriptor that is not open for writing
/// is no substitute: the standard library of Rust takes `EBADF` on a
/// standard stream for success (a tool so started ends with status 0).
pub fn no_byte_is_taken() -> Option<(&'static str, std::fs::File)> {
    cfg!(target_os = "linux").then(|| {
        let full = std::fs::OpenOptions::new().write(true).open("/dev/full");
        ("/dev/full", full.expect("/dev/full opens"))
    })
}

#[test]
#[cfg_attr(
    not(target_os = "linux"),
    ignore = "this system has no /dev/full: the tests of this file run with a closed pipe only"
)]
fn the_full_device_of_this_system() {
    assert!(no_byte_is_taken().is_some());
}

/// Runs `exe` with `args` and `input`, which writes to its standard output
/// when it can, with an output that takes no byte ([`no_byte_is_taken`]) and with
/// one whose reader is gone (a pipe closed at the other end)
pub fn cannot_be_written(exe: &str, tool: &str, args: &[&str], input: &[u8]) {
    let command = || {
        let mut command = Command::new(exe);
        command.args(args);
        command
    };
    // First: the run does write to its standard output
    let mut plain = command();
    plain.stdout(Stdio::piped());
    let plain = run(plain, input);
    assert!(
        plain.status.success() && !plain.stdout.is_empty(),
        "{tool} {args:?} writes nothing: {plain:?}"
    );

    // A full device: an error like any other
    if let Some((name, full)) = no_byte_is_taken() {
        let mut command = command();
        command.stdout(full);
        let output = run(command, input);
        let what = format!("{tool} {args:?} > {name}");
        let (status, stderr) = ended_in_order(&output, &what);
        assert_ne!(status, 0, "{what}: {stderr}");
        assert!(!stderr.trim().is_empty(), "{what}: {stderr}");
    }

    // A reader that is gone: a quiet end
    let (reader, writer) = std::io::pipe().expect("a pipe");
    drop(reader);
    let mut command = command();
    command.stdout(writer);
    let output = run(command, input);
    let what = format!("{tool} {args:?} into a closed pipe");
    let (status, stderr) = ended_in_order(&output, &what);
    assert!(
        status == 0 && stderr.is_empty(),
        "{what}: {status}\n{stderr}"
    );
}

/// Runs `exe` with `args` and `input`, which writes to its standard error,
/// with a standard error that takes no byte ([`no_byte_is_taken`]) and with one
/// whose reader is gone: the run ends with the status it has when the
/// message can be written, and not by a panic (status 101) nor by a signal
/// (sixteenth review, finding 3).
#[allow(dead_code)]
pub fn error_cannot_be_written(exe: &str, tool: &str, args: &[&str], input: &[u8]) {
    let end = |stderr: Stdio, what: &str| {
        let mut child = Command::new(exe)
            .args(args)
            .stdin(Stdio::piped())
            .stdout(Stdio::null())
            .stderr(stderr)
            .spawn()
            .expect("the tool starts");
        let mut stdin = child.stdin.take().expect("standard input is piped");
        let _ = stdin.write_all(input);
        drop(stdin);
        let output = child.wait_with_output().expect("the tool ends");
        let status = output.status.code();
        assert!(
            status.is_some_and(|status| status != 101),
            "{tool} {args:?} {what}: {:?}",
            output.status
        );
        (status.unwrap_or_default(), output.stderr)
    };
    let (status, stderr) = end(Stdio::piped(), "");
    assert!(
        !stderr.is_empty(),
        "{tool} {args:?} writes nothing to its standard error"
    );
    if let Some((name, full)) = no_byte_is_taken() {
        assert_eq!(
            end(full.into(), name).0,
            status,
            "{tool} {args:?} 2> {name}"
        );
    }
    let (reader, writer) = std::io::pipe().expect("a pipe");
    drop(reader);
    assert_eq!(
        end(writer.into(), "2>&-").0,
        status,
        "{tool} {args:?} with no reader of its standard error"
    );
}
