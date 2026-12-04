//! The author in the banner of a template is the account that runs the tool,
//! as the Java property `user.name` gives it: the environment has no say.
#![cfg(unix)]

use std::fs;
use std::process::Command;

/// The author line of the template that `fpp-to-cpp -t` writes with the
/// environment variables `vars` set (`Some`) or removed (`None`).
fn author_line(case: &str, vars: &[(&str, Option<&str>)]) -> String {
    let dir = std::env::temp_dir().join(format!("fpp-author-{}-{case}", std::process::id()));
    fs::create_dir_all(&dir).unwrap();
    fs::write(dir.join("c.fpp"), "passive component C {}\n").unwrap();
    let mut command = Command::new(env!("CARGO_BIN_EXE_fpp-to-cpp"));
    command.args(["-t", "c.fpp"]).current_dir(&dir);
    for (name, value) in vars {
        match value {
            Some(value) => command.env(name, value),
            None => command.env_remove(name),
        };
    }
    let output = command.output().unwrap();
    assert!(output.status.success(), "{output:?}");
    let template = fs::read_to_string(dir.join("C.template.hpp")).unwrap();
    fs::remove_dir_all(&dir).unwrap();
    let line = template.lines().find(|line| line.contains("\\author"));
    line.unwrap().to_string()
}

/// The name of the account, from the password database.
fn account_name() -> String {
    let output = Command::new("id").arg("-un").output().unwrap();
    String::from_utf8(output.stdout).unwrap().trim().to_string()
}

#[test]
fn the_author_is_the_account_and_not_the_environment() {
    let expected = format!("// \\author {}", account_name());
    let names = ["USER", "LOGNAME", "USERNAME"];
    let overridden = names.map(|name| (name, Some("mallory")));
    let empty = names.map(|name| (name, Some("")));
    let removed = names.map(|name| (name, None));
    assert_eq!(author_line("overridden", &overridden), expected);
    assert_eq!(author_line("empty", &empty), expected);
    assert_eq!(author_line("removed", &removed), expected);
}
