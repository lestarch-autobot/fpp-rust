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

/// The README has a command for every rule that `--entry` takes (area 4 of
/// the close-out review, F7: it said that two of them did not exist)
#[test]
fn the_readme_has_every_entry() {
    let help = String::from_utf8(run(&["--help"]).stdout).unwrap();
    let help = help.split_whitespace().collect::<Vec<_>>().join(" ");
    let (_, rules) = help.split_once("One of: module (default),").unwrap();
    let (rules, _) = rules.split_once('.').unwrap();
    let rules: Vec<&str> = (rules.split([',', ' ']))
        .filter(|rule| !rule.is_empty() && *rule != "or" && *rule != "and")
        .collect();
    assert_eq!(rules.len(), 6, "{rules:?}");
    let readme = include_str!("../README.md");
    for rule in rules.into_iter().chain(["module"]) {
        let command = format!("fpp-format --entry {rule} ");
        assert!(readme.contains(&command), "no `{command}` in the README");
    }
}
