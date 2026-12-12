//! A run that handles nothing outside US-ASCII reads no file of locales:
//! the locale of the process is looked up only for a text that the
//! character set of the locale decides (`native_encoding`).
//!
//! The file of the locale is a named pipe that nobody writes to: a tool
//! that opens it never ends. With a file name outside US-ASCII the tool
//! must open it, which shows that the pipe is where the tool looks.
#![cfg(target_os = "linux")]

use std::path::Path;
use std::process::{Child, Command, Stdio};
use std::time::{Duration, Instant};

/// `fpp-check` on `model` in the locale whose file is a pipe.
fn check(directory: &Path, model: &str) -> Child {
    Command::new(env!("CARGO_BIN_EXE_fpp-check"))
        .arg(model)
        .current_dir(directory)
        .env_clear()
        .env("LC_ALL", "tr_TR.UTF-8")
        .env("LOCPATH", directory.join("locales"))
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap()
}

/// Whether `tool` ends within `limit`; it is killed if not.
fn ends_within(mut tool: Child, limit: Duration) -> bool {
    let start = Instant::now();
    while start.elapsed() < limit {
        if tool.try_wait().unwrap().is_some() {
            return true;
        }
        std::thread::sleep(Duration::from_millis(10));
    }
    tool.kill().unwrap();
    tool.wait().unwrap();
    false
}

#[test]
fn a_run_of_ascii_alone_opens_no_file_of_locales() {
    let directory =
        std::env::temp_dir().join(format!("fpp-ascii-no-locale-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&directory);
    let locale = directory.join("locales/tr_TR.UTF-8");
    std::fs::create_dir_all(&locale).unwrap();
    let pipe = Command::new("mkfifo").arg(locale.join("LC_CTYPE")).status();
    assert!(pipe.unwrap().success());
    std::fs::write(directory.join("model.fpp"), "constant pin = 1\n").unwrap();
    std::fs::write(directory.join("modèle.fpp"), "constant pin = 1\n").unwrap();

    assert!(ends_within(
        check(&directory, "model.fpp"),
        Duration::from_secs(60)
    ));
    // the control: a name that the character set of the locale decides
    assert!(!ends_within(
        check(&directory, "modèle.fpp"),
        Duration::from_secs(2)
    ));
    std::fs::remove_dir_all(&directory).unwrap();
}
