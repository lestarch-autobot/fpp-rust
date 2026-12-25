//! What a developer tool does when its standard output cannot be written
//! (fourteenth review, finding 5). Included by the test `output` of every
//! crate that has an executable of the developer tools, so that the rule is
//! one text: `fpp_diagram`, `fpp_query`, `fpp_format`, `fpp_lsp_parser`,
//! `fpp_lsp_server`.

use std::io::Write;
use std::process::{Command, Output, Stdio};

/// What is required of a run whose output has no place to go
// Not every crate that includes this file has both kinds of run
#[allow(dead_code)]
#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Required {
    /// An ordinary error: a status that is not 0 and a message on standard
    /// error
    Error,
    /// The help and the version, which `clap` writes: it ends quietly
    Quiet,
}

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

/// Runs `exe` with `args` and `input`, which writes to its standard output
/// when it can, with an output that is full (`/dev/full`, Linux) and with
/// one whose reader is gone (a pipe closed at the other end)
pub fn cannot_be_written(exe: &str, tool: &str, args: &[&str], input: &[u8], required: Required) {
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
    #[cfg(target_os = "linux")]
    {
        let full = std::fs::OpenOptions::new()
            .write(true)
            .open("/dev/full")
            .expect("/dev/full opens");
        let mut command = command();
        command.stdout(full);
        let output = run(command, input);
        let what = format!("{tool} {args:?} > /dev/full");
        let (status, stderr) = ended_in_order(&output, &what);
        if required == Required::Error {
            assert_ne!(status, 0, "{what}: {stderr}");
            assert!(!stderr.trim().is_empty(), "{what}: {stderr}");
        }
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
