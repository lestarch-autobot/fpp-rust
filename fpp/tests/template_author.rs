//! The author in the banner of a template is the account that runs the tool,
//! as the Java property `user.name` gives it: the environment has no say.
// A test or an example reports what it measured; the lints are for what a
// tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]
#![cfg(unix)]

use nix::unistd::{Uid, User, getuid};
use std::fs;
use std::process::Command;

/// The author line of the template that `fpp-to-cpp -t` writes when it is
/// started through `wrapper` (a command and its arguments that run the tool
/// as another user; empty to run it directly) with the environment variables
/// `vars` set (`Some`) or removed (`None`). `None` if the wrapper cannot run
/// the tool here.
fn author_line_through(
    case: &str,
    wrapper: &[&str],
    vars: &[(&str, Option<&str>)],
) -> Option<String> {
    let dir = std::env::temp_dir().join(format!("fpp-author-{}-{case}", std::process::id()));
    fs::create_dir_all(&dir).unwrap();
    fs::write(dir.join("c.fpp"), "passive component C {}\n").unwrap();
    let tool = env!("CARGO_BIN_EXE_fpp-to-cpp");
    let mut command = match wrapper.split_first() {
        Some((program, arguments)) => {
            let mut command = Command::new(program);
            command.args(arguments).arg(tool);
            command
        }
        None => Command::new(tool),
    };
    command.args(["-t", "c.fpp"]).current_dir(&dir);
    for (name, value) in vars {
        match value {
            Some(value) => command.env(name, value),
            None => command.env_remove(name),
        };
    }
    let output = command.output();
    let template = fs::read_to_string(dir.join("C.template.hpp"));
    fs::remove_dir_all(&dir).unwrap();
    match output {
        Ok(output) if output.status.success() => {
            let template = template.unwrap();
            let line = template.lines().find(|line| line.contains("\\author"));
            Some(line.unwrap().to_string())
        }
        // Without a wrapper the tool must run
        result if wrapper.is_empty() => panic!("{result:?}"),
        _ => None,
    }
}

/// The author line of the template that `fpp-to-cpp -t` writes with the
/// environment variables `vars` set (`Some`) or removed (`None`).
fn author_line(case: &str, vars: &[(&str, Option<&str>)]) -> String {
    author_line_through(case, &[], vars).unwrap()
}

/// The author line for the user with the real user id `uid`: the name in
/// the password database, and `?` for a user id that is not in it. This is
/// `getpwuid(getuid())`, which is how the JVM sets `user.name`.
fn expected_author(uid: Uid) -> String {
    let name = User::from_uid(uid).unwrap().map(|user| user.name);
    format!("// \\author {}", name.as_deref().unwrap_or("?"))
}

/// Report a case that this machine cannot set up.
#[cfg(target_os = "linux")]
fn skipped(case: &str) {
    eprintln!("skipped: {case} (not permitted on this machine)");
}

#[test]
fn the_author_is_the_account_and_not_the_environment() {
    let expected = expected_author(getuid());
    let names = ["USER", "LOGNAME", "USERNAME"];
    let overridden = names.map(|name| (name, Some("mallory")));
    let empty = names.map(|name| (name, Some("")));
    let removed = names.map(|name| (name, None));
    assert_eq!(author_line("overridden", &overridden), expected);
    assert_eq!(author_line("empty", &empty), expected);
    assert_eq!(author_line("removed", &removed), expected);
}

/// In a user namespace that maps the user to an id without an entry in the
/// password database, the author is `?`, whatever the environment says.
#[cfg(target_os = "linux")]
#[test]
fn a_user_without_a_password_entry_is_a_question_mark() {
    // The first user id from here that has no entry
    let uid = (54321..)
        .map(Uid::from_raw)
        .find(|uid| User::from_uid(*uid).unwrap().is_none());
    let map_user = format!("--map-user={}", uid.unwrap());
    let wrapper = ["unshare", "--user", &map_user];
    let vars = [("USER", Some("mallory")), ("LOGNAME", Some("mallory"))];
    match author_line_through("no-entry", &wrapper, &vars) {
        Some(line) => assert_eq!(line, "// \\author ?"),
        None => skipped("a user id without a password entry"),
    }
}

/// With different real and effective user ids, the author is the real user.
#[cfg(target_os = "linux")]
#[test]
fn the_author_is_the_real_user_and_not_the_effective_user() {
    let Some(nobody) = User::from_name("nobody").unwrap() else {
        return skipped("real user nobody");
    };
    // Real user nobody, effective user root
    let ruid = nobody.uid.to_string();
    let wrapper = ["sudo", "-n", "setpriv", "--ruid", &ruid];
    match author_line_through("real-user", &wrapper, &[]) {
        Some(line) => assert_eq!(line, "// \\author nobody"),
        None => skipped("real user nobody with effective user root"),
    }
}
