//! `fpp-to-layout`, as a program, on file names outside ASCII in the
//! locales `C` and `C.UTF-8`: the character set of the locale decides which
//! stale files it sees and which directories it can name. The expected
//! results are those of the reference tools at the pinned commit on Linux
//! (`scripts/differential-layout-locale.sh` compares more cases live); on
//! macOS the runtime reads file names as UTF-8 in every locale.
#![cfg(target_os = "linux")]

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

const MODEL: &str = "
module M {
  port P
  passive component C {
    output port o: P
    sync input port i: P
  }
  instance a: C base id 0x100
  instance b: C base id 0x200
  topology T {
    instance a
    instance b
    connections Z { a.o -> b.i }
  }
}
";

/// A scratch directory with the model
fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("fpp-layout-locale-{}-{name}", std::process::id()));
    let _ = fs::remove_dir_all(&dir);
    fs::create_dir_all(&dir).expect("scratch directory");
    fs::write(dir.join("model.fpp"), MODEL).expect("model");
    dir
}

/// Runs `fpp-to-layout` in `dir` under `locale` and returns its status, the
/// first line of its standard error and the files below `dir` afterwards
fn run(dir: &Path, locale: &str, arguments: &[&str]) -> (Option<i32>, String, Vec<String>) {
    let output = Command::new(env!("CARGO_BIN_EXE_fpp-to-layout"))
        .args(arguments)
        .current_dir(dir)
        .env("LC_ALL", locale)
        .output()
        .expect("fpp-to-layout runs");
    let stderr = String::from_utf8_lossy(&output.stderr);
    let line = stderr.lines().next().unwrap_or_default().to_string();
    let mut files = Vec::new();
    list(dir, dir, &mut files);
    files.sort();
    let _ = fs::remove_dir_all(dir);
    (output.status.code(), line, files)
}

fn list(root: &Path, dir: &Path, files: &mut Vec<String>) {
    for entry in fs::read_dir(dir).expect("directory").flatten() {
        let path = entry.path();
        // A tool built for coverage may leave its profile where it ran
        if path
            .extension()
            .is_some_and(|extension| extension == "profraw")
        {
            continue;
        }
        files.push(
            path.strip_prefix(root)
                .expect("below the root")
                .to_string_lossy()
                .into_owned(),
        );
        if path.is_dir() {
            list(root, &path, files);
        }
    }
}

fn stale(dir: &Path) {
    fs::create_dir(dir.join("M_TLayout")).expect("layout directory");
    fs::write(dir.join("M_TLayout/é.txt"), "").expect("stale file");
}

#[test]
fn a_stale_file_outside_ascii_stays_in_the_c_locale() {
    let dir = scratch("c-stale");
    stale(&dir);
    let (status, line, files) = run(&dir, "C", &["model.fpp"]);
    assert_eq!((status, line.as_str()), (Some(0), ""));
    assert_eq!(
        files,
        [
            "M_TLayout",
            "M_TLayout/Z.txt",
            "M_TLayout/é.txt",
            "model.fpp"
        ]
    );
}

#[test]
fn a_stale_file_outside_ascii_is_deleted_in_a_utf8_locale() {
    let dir = scratch("utf8-stale");
    stale(&dir);
    let (status, line, files) = run(&dir, "C.UTF-8", &["model.fpp"]);
    assert_eq!((status, line.as_str()), (Some(0), ""));
    assert_eq!(files, ["M_TLayout", "M_TLayout/Z.txt", "model.fpp"]);
}

#[test]
fn a_directory_outside_ascii_is_no_path_in_the_c_locale() {
    let dir = scratch("c-directory");
    let (status, line, files) = run(&dir, "C", &["-d", "dé", "model.fpp"]);
    assert_eq!(status, Some(1));
    assert_eq!(
        line,
        "Exception in thread \"main\" java.nio.file.InvalidPathException: Malformed input or \
         input contains unmappable characters: d??/M_TLayout"
    );
    assert_eq!(files, ["model.fpp"]);
}

#[test]
fn a_directory_outside_ascii_is_created_in_a_utf8_locale() {
    let dir = scratch("utf8-directory");
    let (status, line, files) = run(&dir, "C.UTF-8", &["-d", "dé", "model.fpp"]);
    assert_eq!((status, line.as_str()), (Some(0), ""));
    assert_eq!(
        files,
        ["dé", "dé/M_TLayout", "dé/M_TLayout/Z.txt", "model.fpp"]
    );
}
