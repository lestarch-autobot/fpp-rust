//! The tools start themselves again without `RUST_BACKTRACE` where it is
//! set (`fpp_core::stack::restart_without_backtrace`; fifth review of unit
//! A, finding 5). Nothing else may change: the name of the program, its
//! standard streams, its exit status, and what a signal does to it.
#![cfg(target_os = "linux")]

use std::io::Write;
use std::os::unix::process::{CommandExt, ExitStatusExt};
use std::process::{Child, Command, Output, Stdio};

const TOOL: &str = env!("CARGO_BIN_EXE_fpp-syntax");
/// The name that the tests give the tool in place of its file name
const NAME: &str = "a name with spaces";
/// A variable that only the tool has: until the tool is the program of the
/// new process, `/proc` shows the environment of this one
const MARK: &str = "FPP_TEST_IS_THE_TOOL";

/// The tool with `arguments`, reading standard input
fn start(backtrace: Option<&str>, arguments: &[&str]) -> Child {
    let mut command = Command::new(TOOL);
    command
        .arg0(NAME)
        .args(arguments)
        .env(MARK, "1")
        .env_remove("RUST_BACKTRACE");
    if let Some(value) = backtrace {
        command.env("RUST_BACKTRACE", value);
    }
    command
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .expect("the tool starts")
}

fn run(backtrace: Option<&str>, arguments: &[&str], input: &str) -> Output {
    let mut child = start(backtrace, arguments);
    let mut stdin = child.stdin.take().expect("there is a pipe");
    stdin
        .write_all(input.as_bytes())
        .expect("the input is written");
    drop(stdin);
    child.wait_with_output().expect("the tool ends")
}

/// A file of `/proc` of the process, split at the NUL bytes; nothing where
/// the file cannot be read
fn proc_strings(child: &Child, file: &str) -> Vec<String> {
    // The file cannot be read while the program is replaced
    let bytes = std::fs::read(format!("/proc/{}/{file}", child.id())).unwrap_or_default();
    bytes
        .split(|byte| *byte == 0)
        .map(|part| String::from_utf8_lossy(part).into_owned())
        .collect()
}

/// Wait until the process has started the program again, if it does: until
/// its environment is without the variable, or `tries` have passed
fn has_restarted(child: &Child, tries: usize) -> bool {
    for _ in 0..tries {
        // While the program is replaced, the process has no environment
        let environment = proc_strings(child, "environ");
        // The new process has the environment of this one, which need not
        // have the variable, until it runs the tool
        let is_there = environment
            .iter()
            .any(|entry| entry == &format!("{MARK}=1"));
        let has_variable = environment
            .iter()
            .any(|entry| entry.starts_with("RUST_BACKTRACE="));
        if is_there && !has_variable {
            return true;
        }
        std::thread::sleep(std::time::Duration::from_millis(10));
    }
    false
}

fn end(mut child: Child) {
    drop(child.stdin.take());
    child.wait().expect("the tool ends");
}

#[test]
fn the_tool_starts_again_whatever_the_value_of_the_variable() {
    for value in ["1", "full", "0", ""] {
        let child = start(Some(value), &[]);
        assert!(has_restarted(&child, 500), "RUST_BACKTRACE={value:?}");
        end(child);
    }
}

#[cfg(all(target_env = "gnu", target_arch = "x86_64"))]
/// How often the program was started in the process: the dynamic loader of
/// glibc reports each start on standard error where `LD_DEBUG` asks for it
fn starts(backtrace: Option<&str>) -> usize {
    let mut command = Command::new(TOOL);
    command
        .env_remove("RUST_BACKTRACE")
        .env("LD_DEBUG", "statistics");
    if let Some(value) = backtrace {
        command.env("RUST_BACKTRACE", value);
    }
    let output = command
        .stdin(Stdio::null())
        .output()
        .expect("the tool runs");
    assert!(output.status.success());
    String::from_utf8_lossy(&output.stderr)
        .matches("total startup time in dynamic loader")
        .count()
}

#[test]
// The loader of glibc writes these statistics on x86-64 only
#[cfg(all(target_env = "gnu", target_arch = "x86_64"))]
fn the_tool_starts_once_without_the_variable_and_twice_with_it() {
    assert_eq!(starts(None), 1);
    assert_eq!(starts(Some("1")), 2);
    assert_eq!(starts(Some("0")), 2);
}

#[test]
fn the_tool_that_started_again_has_the_same_name_and_arguments() {
    // Options only, so that the tool waits for standard input
    let arguments = ["-a", "-e"];
    let child = start(Some("1"), &arguments);
    assert!(has_restarted(&child, 500));
    let mut expected = vec![NAME.to_string()];
    expected.extend(arguments.map(String::from));
    // The last string of the file ends in a NUL byte
    expected.push(String::new());
    assert_eq!(proc_strings(&child, "cmdline"), expected);
    end(child);
}

#[test]
fn the_streams_and_the_status_are_those_of_the_tool_that_did_not_start_again() {
    let inputs = [
        (&["-a"][..], "constant a = 1\n"),
        (&[][..], "constant a = \n"),
        (&[][..], "<\n"),
        (&["missing file.fpp"][..], ""),
        (&["--no-such-option"][..], ""),
    ];
    for (arguments, input) in inputs {
        let plain = run(None, arguments, input);
        for value in ["1", "full"] {
            let restarted = run(Some(value), arguments, input);
            assert_eq!(restarted.status, plain.status, "{arguments:?} {input:?}");
            assert_eq!(restarted.stdout, plain.stdout, "{arguments:?} {input:?}");
            assert_eq!(restarted.stderr, plain.stderr, "{arguments:?} {input:?}");
        }
    }
    // The cases are not all the same one
    let accepted = run(Some("1"), &["-a"], "constant a = 1\n");
    assert!(accepted.status.success() && !accepted.stdout.is_empty());
    assert_eq!(run(Some("1"), &[], "<\n").status.code(), Some(1));
}

#[test]
fn closed_standard_input_is_still_seen_as_closed() {
    for backtrace in [None, Some("1")] {
        let mut command = Command::new("sh");
        command.env_remove("RUST_BACKTRACE");
        if let Some(value) = backtrace {
            command.env("RUST_BACKTRACE", value);
        }
        let closed = command
            .args([
                "-c",
                "\"$0\" <&-; echo $?; \"$0\" 0<>/dev/null; echo $?",
                TOOL,
            ])
            .output()
            .expect("the shell runs");
        assert_eq!(String::from_utf8_lossy(&closed.stdout), "1\n0\n");
        assert_eq!(
            String::from_utf8_lossy(&closed.stderr),
            "fpp-syntax\nerror: cannot open file stdin\n"
        );
    }
}

/// The variable by which a launcher names a closed standard input is not
/// believed from the environment of a user (sixth review, finding 2), nor
/// where the input is not the descriptor that the runtime opens.
#[test]
fn a_user_cannot_name_standard_input_closed() {
    for backtrace in [None, Some("1")] {
        for value in ["1", "$$"] {
            for (input, status, stderr) in [
                ("0<>/dev/null", "0", ""),
                ("0</dev/null", "0", ""),
                (
                    "0>/dev/null",
                    "1",
                    "fpp-syntax\nerror: cannot open file stdin\n",
                ),
            ] {
                let mut command = Command::new("sh");
                command.env_remove("RUST_BACKTRACE");
                if let Some(value) = backtrace {
                    command.env("RUST_BACKTRACE", value);
                }
                let script = format!("FPP_LAUNCHER_STDIN_CLOSED={value} \"$0\" {input}; echo $?");
                let output = command.args(["-c", &script, TOOL]).output().expect("sh");
                let case = format!("{value} {input} {backtrace:?}");
                assert_eq!(
                    String::from_utf8_lossy(&output.stdout),
                    format!("{status}\n"),
                    "{case}"
                );
                assert_eq!(String::from_utf8_lossy(&output.stderr), stderr, "{case}");
            }
        }
    }
}

#[test]
fn a_signal_ends_the_tool_that_started_again_as_it_ends_the_other() {
    for backtrace in [None, Some("1")] {
        // Signals that no shell or `nohup` above the tests sets to be ignored
        for (name, number) in [("TERM", 15), ("USR1", 10), ("KILL", 9)] {
            let mut child = start(backtrace, &[]);
            if backtrace.is_some() {
                assert!(has_restarted(&child, 500));
            } else {
                std::thread::sleep(std::time::Duration::from_millis(100));
            }
            // The process is the one that was started: it has not forked
            let sent = Command::new("kill")
                .args([format!("-{name}"), child.id().to_string()])
                .status()
                .expect("kill runs");
            assert!(sent.success());
            let status = child.wait().expect("the tool ends");
            assert_eq!(status.signal(), Some(number), "{backtrace:?} SIG{name}");
        }
    }
}
