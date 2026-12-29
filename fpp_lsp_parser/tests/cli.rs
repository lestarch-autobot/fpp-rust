//! The `fpp_lsp_parser` executable.

use std::io::Write;
use std::process::{Command, Stdio};

/// Writes `input` to a child. One that ended without reading it all (an
/// option it refuses, say) closed the pipe: that is its answer, not a
/// failure of the test, which looks at its status and output next.
fn feed(child: &mut std::process::Child, input: &[u8]) {
    let mut stdin = child.stdin.take().expect("standard input is piped");
    match stdin.write_all(input) {
        Err(error) if error.kind() != std::io::ErrorKind::BrokenPipe => {
            panic!("the input is not written: {error}")
        }
        _ => {}
    }
}

/// Run the executable with `args` on `input`: whether it succeeded, its
/// standard output and its standard error.
fn run(args: &[&str], input: &[u8]) -> (bool, String, String) {
    let mut child = Command::new(env!("CARGO_BIN_EXE_fpp_lsp_parser"))
        .args(args)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .expect("the executable starts");
    feed(&mut child, input);
    let output = child.wait_with_output().expect("the executable ends");
    (
        output.status.success(),
        String::from_utf8_lossy(&output.stdout).into_owned(),
        String::from_utf8_lossy(&output.stderr).into_owned(),
    )
}

/// Input that is not UTF-8 is a syntax error in the tree, not a failure to
/// read the input.
#[test]
fn invalid_utf8_is_a_syntax_error() {
    let (success, stdout, _) = run(&[], b"module M {\xff}");
    assert!(success);
    assert!(stdout.contains("DEF_MODULE@0..14"), "{stdout}");
    assert!(stdout.contains("error 10..13: invalid token"), "{stdout}");
}

/// `--entry` names what the input is a fragment of, in any of three
/// spellings.
#[test]
fn entry_points() {
    let cases: [(&[&str], &str, &str); 7] = [
        (&["module"], "constant a = 1", "DEF_CONSTANT"),
        (&["component"], "sync command C", "SPEC_COMMAND"),
        (&["topology"], "instance a", "SPEC_INSTANCE"),
        (
            &["tlm-packet", "tlm_packet", "tlmPacket"],
            "a.b",
            "TLM_CHANNEL_IDENTIFIER",
        ),
        (
            &["tlm-packet-set", "tlm_packet_set", "tlmPacketSet"],
            "packet P id 0 group 1 { a.b }",
            "SPEC_TLM_PACKET",
        ),
        (
            &["state-machine", "state_machine", "stateMachine"],
            "signal s",
            "DEF_SIGNAL",
        ),
        (&["state"], "entry do { a }", "SPEC_STATE_ENTRY"),
    ];
    for (names, input, node) in cases {
        for name in names {
            let (success, stdout, stderr) = run(&["--entry", name], input.as_bytes());
            assert!(success, "{name}: {stderr}");
            assert!(stdout.contains(node), "{name}: {stdout}");
            assert!(!stdout.contains("error "), "{name}: {stdout}");
        }
    }
}

/// `--help` prints the usage; arguments that mean nothing are an error
/// that says so.
#[test]
fn usage_and_argument_errors() {
    let (success, stdout, _) = run(&["--help"], b"");
    assert!(success);
    assert!(stdout.starts_with("Usage: fpp_lsp_parser"), "{stdout}");

    for (args, message) in [
        (
            &["--entry"][..],
            "fpp_lsp_parser: --entry requires an argument",
        ),
        (
            &["--entry", "port"][..],
            "fpp_lsp_parser: unknown entrypoint: port",
        ),
        (
            &["--verbose"][..],
            "fpp_lsp_parser: unexpected argument: --verbose",
        ),
    ] {
        let (success, _, stderr) = run(args, b"");
        assert!(!success, "{args:?}");
        assert!(stderr.starts_with(message), "{args:?}: {stderr}");
        assert!(
            stderr.contains("Usage: fpp_lsp_parser"),
            "{args:?}: {stderr}"
        );
    }
}
