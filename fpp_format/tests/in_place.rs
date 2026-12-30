//! Formatting in place leaves the source as it was or formatted as a whole
//! (flush-out review of the editor unit, finding 4.F1).
#![cfg(unix)]

use std::fs;
use std::os::unix::fs::{MetadataExt, PermissionsExt, symlink};
use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn directory(name: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"))
        .join("in_place")
        .join(name);
    // A run that ended early may have left the directory read-only
    let _ = fs::set_permissions(&dir, fs::Permissions::from_mode(0o755));
    let _ = fs::remove_dir_all(&dir);
    fs::create_dir_all(&dir).expect("the directory is created");
    dir
}

/// A valid model of about 32 kB that is not formatted
fn model() -> String {
    let constants: String = (0..900)
        .map(|i| format!("constant   c{i}={i}   # comment {i}\n"))
        .collect();
    format!("module M {{\n{constants}}}\n")
}

fn format(dir: &Path, limit: &str, arguments: &str) -> Output {
    Command::new("sh")
        .current_dir(dir)
        .arg("-c")
        .arg(format!("{limit} exec \"$0\" {arguments}"))
        .arg(env!("CARGO_BIN_EXE_fpp-format"))
        .output()
        .expect("the shell runs")
}

fn names(dir: &Path) -> Vec<String> {
    let mut names: Vec<_> = fs::read_dir(dir)
        .expect("the directory is read")
        .map(|entry| {
            entry
                .expect("an entry")
                .file_name()
                .into_string()
                .expect("a name")
        })
        .collect();
    names.sort();
    names
}

/// Each write past 8 kB fails, as on a disk that is full
const NO_SPACE: &str = "trap '' XFSZ; ulimit -f 16;";

#[test]
fn a_failed_write_leaves_the_source_as_it_was() {
    let dir = directory("failed_write");
    fs::write(dir.join("part.fppi"), model()).expect("the model is written");
    fs::write(dir.join("x.fpp"), "include   \"part.fppi\"\n").expect("the model is written");
    for arguments in ["part.fppi", "--recursive-includes x.fpp"] {
        let output = format(&dir, NO_SPACE, arguments);
        let stderr = String::from_utf8_lossy(&output.stderr);
        assert_eq!(output.status.code(), Some(1), "{arguments}: {stderr}");
        assert!(
            stderr.contains("fpp-format: cannot write "),
            "{arguments}: {stderr}"
        );
        let after = fs::read_to_string(dir.join("part.fppi")).expect("the source is read");
        assert!(
            after == model(),
            "{arguments}: the source is {} bytes",
            after.len()
        );
        assert_eq!(names(&dir), ["part.fppi", "x.fpp"], "{arguments}");
    }
}

#[test]
fn a_directory_or_a_source_that_is_read_only_is_refused() {
    let dir = directory("read_only");
    let source = dir.join("x.fpp");
    fs::write(&source, model()).expect("the model is written");
    // The administrator may write everywhere
    if fs::metadata(&dir).expect("the directory").uid() == 0 {
        return;
    }
    for (path, mode, back) in [(&dir, 0o555, 0o755), (&source, 0o444, 0o644)] {
        fs::set_permissions(path, fs::Permissions::from_mode(mode)).expect("the mode is set");
        let output = format(&dir, "", "x.fpp");
        fs::set_permissions(path, fs::Permissions::from_mode(back)).expect("the mode is set");
        let stderr = String::from_utf8_lossy(&output.stderr);
        assert_eq!(
            output.status.code(),
            Some(1),
            "{}: {stderr}",
            path.display()
        );
        assert!(stderr.contains("Permission denied"), "{stderr}");
        assert!(fs::read_to_string(&source).expect("the source is read") == model());
        assert_eq!(names(&dir), ["x.fpp"]);
    }
}

#[test]
fn a_link_stays_a_link_and_the_permissions_stay() {
    let dir = directory("link");
    fs::create_dir(dir.join("real")).expect("the directory is created");
    let source = dir.join("real/x.fpp");
    fs::write(&source, model()).expect("the model is written");
    fs::set_permissions(&source, fs::Permissions::from_mode(0o640)).expect("the mode is set");
    symlink("real/x.fpp", dir.join("link.fpp")).expect("the link is made");
    let output = format(&dir, "", "link.fpp");
    assert_eq!(output.status.code(), Some(0), "{output:?}");
    let link = fs::symlink_metadata(dir.join("link.fpp")).expect("the link");
    assert!(link.file_type().is_symlink());
    let text = fs::read_to_string(&source).expect("the source is read");
    assert!(text.contains("\n    constant c899 = 899 "), "not formatted");
    let mode = fs::metadata(&source)
        .expect("the source")
        .permissions()
        .mode();
    assert_eq!(mode & 0o7777, 0o640);
    assert_eq!(names(&dir), ["link.fpp", "real"]);
    assert_eq!(names(&dir.join("real")), ["x.fpp"]);
}
