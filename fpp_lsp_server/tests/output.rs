//! `fpp_lsp_server` when its standard output cannot be written: what it
//! prints outside the protocol

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::cannot_be_written;

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp_lsp_server");
    for args in [["--help"], ["--version"]] {
        cannot_be_written(exe, "fpp_lsp_server", &args, b"");
    }
}

/// `--generate-config` says what it wrote: each run is in a directory of
/// its own, since the second run in one refuses to write the file again
#[test]
fn the_written_configuration_cannot_be_told() {
    use std::process::{Command, Stdio};
    let exe = env!("CARGO_BIN_EXE_fpp_lsp_server");
    let directory = |name: &str| {
        let directory =
            std::env::temp_dir().join(format!("fpp-lsp-output-{}-{name}", std::process::id()));
        let _ = std::fs::remove_dir_all(&directory);
        std::fs::create_dir_all(&directory).unwrap();
        directory
    };
    let run = |name: &str, stdout: Stdio| {
        let directory = directory(name);
        let output = Command::new(exe)
            .arg("--generate-config")
            .current_dir(&directory)
            .stdin(Stdio::null())
            .stdout(stdout)
            .stderr(Stdio::piped())
            .spawn()
            .unwrap()
            .wait_with_output()
            .unwrap();
        assert!(directory.join(".fpp-lsp").exists(), "{name}");
        std::fs::remove_dir_all(&directory).unwrap();
        let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
        assert!(
            output.status.code().is_some_and(|status| status != 101)
                && !stderr.contains("panicked"),
            "{name}: {:?}\n{stderr}",
            output.status
        );
        (output.status.code().unwrap(), stderr, output.stdout)
    };
    let (status, _, stdout) = run("plain", Stdio::piped());
    assert!(status == 0 && stdout.starts_with(b"Wrote "), "{stdout:?}");
    #[cfg(target_os = "linux")]
    {
        let full = std::fs::OpenOptions::new()
            .write(true)
            .open("/dev/full")
            .unwrap();
        let (status, stderr, _) = run("full", full.into());
        assert!(
            status != 0 && stderr.lines().count() == 1,
            "{status}: {stderr}"
        );
    }
    let (reader, writer) = std::io::pipe().unwrap();
    drop(reader);
    let (status, stderr, _) = run("closed", writer.into());
    assert!(status == 0 && stderr.is_empty(), "{status}: {stderr}");
}

/// What `fpp_lsp_server` says on its standard error, where that cannot be
/// written: a client that ends the connection without `shutdown`
#[test]
fn the_error_cannot_be_written() {
    use output::error_cannot_be_written;
    let exe = env!("CARGO_BIN_EXE_fpp_lsp_server");
    error_cannot_be_written(exe, "fpp_lsp_server", &[], b"");
}
