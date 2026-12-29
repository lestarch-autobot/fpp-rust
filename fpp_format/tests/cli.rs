//! The arguments and the exit status of `fpp-format`.

use std::process::{Command, Output, Stdio};

fn run(args: &[&str]) -> Output {
    Command::new(env!("CARGO_BIN_EXE_fpp-format"))
        .args(args)
        .stdin(Stdio::null())
        .output()
        .unwrap()
}

/// `--stdin` with a file is refused, not run without the file.
#[test]
fn stdin_and_a_file_are_refused() {
    let out = run(&["--stdin", "a.fpp"]);
    assert_eq!(out.status.code(), Some(2));
    assert!(out.stdout.is_empty());
    let error = String::from_utf8_lossy(&out.stderr);
    assert!(error.contains("--stdin"), "{error}");
    assert_eq!(run(&["--stdin"]).status.code(), Some(0));
}

/// A file that cannot be read is no usage error: status 1, in one line.
#[test]
fn a_file_that_cannot_be_read_exits_one() {
    let out = run(&["/nonexistent/a.fpp"]);
    assert_eq!(out.status.code(), Some(1));
    let error = String::from_utf8_lossy(&out.stderr);
    let start = "fpp-format: cannot read /nonexistent/a.fpp: ";
    assert!(error.starts_with(start), "{error}");
    assert_eq!(error.lines().count(), 1, "{error}");
}
