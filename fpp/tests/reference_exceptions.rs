//! Where the reference ends with an uncaught exception, the tools print its
//! first line of standard error and exit with its status. The JVM stack
//! trace that follows in the reference is not reproduced, so the conformance
//! harness lists these supplemental tests as known failures; this test
//! checks the part that is reproduced.

use std::fs;
use std::path::Path;
use std::process::Command;

const PREFIX: &str = "Exception in thread \"main\" ";

/// Runs `tool` on the supplemental tests of `tool` whose expected standard
/// error is an uncaught exception, and returns the number of tests run
fn check_tool(tool: &str, exe: &str) -> usize {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../tests/supplemental")
        .join(tool);
    let mut count = 0;
    for entry in fs::read_dir(dir).expect("supplemental tests") {
        let test = entry.expect("directory entry").path();
        let Ok(stderr) = fs::read_to_string(test.join("expected/stderr")) else {
            continue;
        };
        let first_line = stderr.lines().next().unwrap_or_default();
        let Ok(args) = fs::read_to_string(test.join("args")) else {
            continue;
        };
        // Arguments that need the expansion of the harness are left to it
        if !first_line.starts_with(PREFIX) || args.contains('$') {
            continue;
        }
        let output = Command::new(exe)
            .args(args.split_whitespace())
            .current_dir(&test)
            .output()
            .expect("run the tool");
        let status = fs::read_to_string(test.join("expected/status")).expect("expected status");
        assert_eq!(
            String::from_utf8_lossy(&output.stderr),
            format!("{first_line}\n"),
            "{}",
            test.display()
        );
        assert_eq!(
            output.status.code(),
            status.trim().parse().ok(),
            "{}",
            test.display()
        );
        count += 1;
    }
    count
}

#[test]
fn fpp_check_prints_the_exception_line_of_the_reference() {
    assert!(check_tool("fpp-check", env!("CARGO_BIN_EXE_fpp-check")) >= 28);
}

#[test]
fn fpp_syntax_prints_the_exception_line_of_the_reference() {
    assert!(check_tool("fpp-syntax", env!("CARGO_BIN_EXE_fpp-syntax")) >= 2);
}
