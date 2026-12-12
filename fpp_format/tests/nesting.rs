//! Nesting and a closed output (eighth review of unit F, findings 3 and 12).

use std::io::Write;
use std::process::{Command, Stdio};

fn nested_arrays(depth: usize) -> String {
    format!("constant a = {}1{}\n", "[".repeat(depth), "]".repeat(depth))
}

/// The output for n nested brackets is linear in n. Indentation of every
/// level would be n * n / 2 levels of spaces (1.6 GB for 20,000 levels).
/// 200,000 levels are those of the review (31 GB then); the writer is called
/// without the depth bound of the tool, which would refuse them. They run
/// in a release build (Developer tools workflow): a build without
/// optimization takes 17 KB of stack per level, 3.3 GB, and runs a tenth of
/// the levels.
#[test]
fn the_output_is_linear_in_the_nesting() {
    let depths = match cfg!(debug_assertions) {
        true => [10_000, 20_000],
        false => [100_000, 200_000],
    };
    let sizes = fpp_core::stack::with_large_stack(|| {
        depths.map(|depth| {
            let text = nested_arrays(depth);
            let formatted = fpp_format::format_text(
                &text,
                fpp_lsp_parser::TopEntryPoint::Module,
                fpp_format::FormatOptions::default(),
            )
            .expect("the model is formatted");
            assert_eq!(formatted.matches('[').count(), depth);
            assert_eq!(formatted.matches(']').count(), depth);
            (text.len(), formatted.len())
        })
    })
    .expect("the stack is made");
    let [(small_in, small_out), (large_in, large_out)] = sizes;
    assert!(
        large_out < 256 * large_in,
        "{large_out} bytes for {large_in}"
    );
    // Twice the input, at most three times the output
    assert!(large_in <= 2 * small_in + 64);
    assert!(
        large_out <= 3 * small_out,
        "{small_out} bytes for {small_in}, {large_out} for {large_in}"
    );
}

/// A reader that closes its end early ends the output: status 0, nothing on
/// standard error.
#[cfg(unix)]
#[test]
fn a_closed_standard_output_is_no_error() {
    // More than a pipe holds, so the tool is still writing when the reader
    // has gone
    let text = "constant a = 1\n".repeat(200_000);
    let mut child = Command::new(env!("CARGO_BIN_EXE_fpp-format"))
        .arg("--stdin")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .expect("fpp-format starts");
    drop(child.stdout.take());
    let mut stdin = child.stdin.take().expect("standard input is piped");
    let writer = std::thread::spawn(move || {
        let _ = stdin.write_all(text.as_bytes());
    });
    let output = child.wait_with_output().expect("fpp-format ends");
    writer.join().expect("the writer ends");
    let stderr = String::from_utf8_lossy(&output.stderr);
    assert_eq!(output.status.code(), Some(0), "{stderr}");
    assert_eq!(stderr, "");
}
