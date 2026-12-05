//! The `fpp_lsp_parser` executable.

use std::io::Write;
use std::process::{Command, Stdio};

/// Input that is not UTF-8 is a syntax error in the tree, not a failure to
/// read the input.
#[test]
fn invalid_utf8_is_a_syntax_error() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_parser"))
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .expect("the executable starts");
    child
        .stdin
        .take()
        .expect("standard input is piped")
        .write_all(b"module M {\xff}")
        .expect("the input is written");
    let output = child.wait_with_output().expect("the executable ends");
    let stdout = String::from_utf8_lossy(&output.stdout);
    assert!(output.status.success());
    assert!(stdout.contains("DEF_MODULE@0..14"), "{stdout}");
    assert!(stdout.contains("error 10..13: invalid token"), "{stdout}");
}
