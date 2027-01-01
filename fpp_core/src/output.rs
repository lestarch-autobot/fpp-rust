//! The standard output of the developer tools (`fpp-diagram`, `fpp-query`,
//! `fpp-format`, `fpp_lsp_parser`, and what `fpp_lsp_server` prints outside
//! the protocol): all of it is written here.
//!
//! `print!` panics when the output cannot be written (a full device, a
//! reader that closed the pipe: fourteenth review, finding 5). A tool ends
//! quietly when its reader is gone, and with an ordinary error otherwise.
//! The compiler tools have their own writer (`fpp/src/output.rs`), which
//! does as the JVM of the reference does.

use std::io::{self, Write};

/// Runs `write` on the standard output and flushes it. A reader that
/// closed the pipe (`fpp-query ... | head -1`) is not an error: what it did
/// not read is not written, and the answer is `Ok`. Any other failure is
/// the error to report.
pub fn to_stdout(write: impl FnOnce(&mut dyn Write) -> io::Result<()>) -> io::Result<()> {
    to(io::stdout().lock(), write)
}

/// [`to_stdout`] for the text `text`
pub fn text_to_stdout(text: &str) -> io::Result<()> {
    to_stdout(|out| out.write_all(text.as_bytes()))
}

/// Ends the run of `tool` that was asked for its help or its version:
/// the text is written as every other output is, so a failure to write it
/// is an error like any other (a message and the status 1; fifteenth
/// review, finding 6), and a reader that is gone a quiet end. `styled` is
/// the text with the escape sequences of a terminal, written to one.
pub fn help_and_exit(tool: &str, plain: &str, styled: &str) -> ! {
    use std::io::IsTerminal;
    let colors = io::stdout().is_terminal() && std::env::var_os("NO_COLOR").is_none();
    match text_to_stdout(if colors { styled } else { plain }) {
        Ok(()) => std::process::exit(0),
        Err(error) => {
            crate::error_line!("{tool}: cannot write the help: {error}");
            std::process::exit(1)
        }
    }
}

/// Writes `text` to the standard error. A standard error that cannot be
/// written (a full device, a reader that is gone) is no second error: there
/// is nowhere to report it, and the run goes on to the status it had
/// (sixteenth review, finding 3: `eprintln!` panics there, status 101).
/// Every message of the developer tools outside a rendered diagnostic is
/// written here, through [`error_line!`](crate::error_line); every crate
/// that a tool links denies the print macros
/// (`every_crate_of_the_tools_denies_the_print_macros`).
pub fn to_stderr(text: &str) {
    let mut out = io::stderr().lock();
    let _ = out.write_all(text.as_bytes()).and_then(|()| out.flush());
}

/// The status of a developer tool whose input is refused or whose input or
/// output fails, as of the compiler tools
pub const FAILED: i32 = 1;

/// The status of a developer tool whose arguments are wrong, as of `clap`
pub const USAGE: i32 = 2;

/// Ends the tool: `tool: message` and [`FAILED`] or [`USAGE`]
pub fn fail(tool: &str, status: i32, message: impl std::fmt::Display) -> ! {
    to_stderr(&format!("{tool}: {message}\n"));
    std::process::exit(status)
}

/// That `what`, a path or `the standard input`, was not read
pub fn cannot_read(what: impl std::fmt::Display, error: &io::Error) -> String {
    format!("cannot read {what}: {error}")
}

/// That `what`, a path or `the standard output`, was not written
pub fn cannot_write(what: impl std::fmt::Display, error: &io::Error) -> String {
    format!("cannot write {what}: {error}")
}

/// A line on the standard error, with the arguments of `format!`:
/// [`to_stderr`](crate::output::to_stderr)
#[macro_export]
macro_rules! error_line {
    ($($argument:tt)*) => {
        $crate::output::to_stderr(&format!("{}\n", format_args!($($argument)*)))
    };
}

fn to(out: impl Write, write: impl FnOnce(&mut dyn Write) -> io::Result<()>) -> io::Result<()> {
    let mut out = io::BufWriter::new(out);
    match write(&mut out).and_then(|()| out.flush()) {
        Err(error) if error.kind() == io::ErrorKind::BrokenPipe => {
            // What is left in the buffer has no reader: dropping the
            // writer must not try it again
            let (_, _) = out.into_parts();
            Ok(())
        }
        result => result,
    }
}

#[cfg(test)]
mod tests {
    use super::to;
    use std::io::{self, Write};

    struct Fails(io::ErrorKind);

    impl Write for Fails {
        fn write(&mut self, _: &[u8]) -> io::Result<usize> {
            Err(self.0.into())
        }
        fn flush(&mut self) -> io::Result<()> {
            Ok(())
        }
    }

    /// Every crate of the workspace that a developer tool links (asked of
    /// `cargo metadata`, not listed here) takes the lints of the workspace,
    /// which deny the macros that panic when the stream cannot be written
    /// (`println!`, `eprintln!`, `print!`, `eprint!`, `dbg!`), and no file
    /// of it allows them again or uses one by another path
    /// (the ones of `anstream`, which Clippy does not see). Clippy, which CI
    /// runs with `-D warnings` on every target, then refuses a use; tests
    /// print as they like (`clippy.toml`).
    #[test]
    fn every_crate_of_the_tools_denies_the_print_macros() {
        let workspace = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
        let cargo = std::env::var_os("CARGO").unwrap_or("cargo".into());
        // The packages of the workspace alone (`--no-deps`): with the
        // resolved graph, Cargo needs the packages of every platform in
        // its registry, and a build downloads only those of its own. The
        // registry here is an empty directory, so the test is the same on
        // every machine.
        let registry = std::env::temp_dir().join(format!("fpp-no-registry-{}", std::process::id()));
        std::fs::create_dir(&registry).unwrap();
        let metadata = std::process::Command::new(cargo)
            .args(["metadata", "--format-version", "1", "--offline", "--locked"])
            .arg("--no-deps")
            .env("CARGO_HOME", &registry)
            .current_dir(&workspace)
            .output()
            .unwrap();
        // Cargo writes nothing there: a directory that is not empty stays
        let _ = std::fs::remove_dir(&registry);
        assert!(
            metadata.status.success(),
            "{}",
            String::from_utf8_lossy(&metadata.stderr)
        );
        let metadata: serde_json::Value = serde_json::from_slice(&metadata.stdout).unwrap();
        let text = |value: &serde_json::Value| value.as_str().unwrap().to_string();
        let members: Vec<String> = (metadata["workspace_members"].as_array().unwrap().iter())
            .map(text)
            .collect();
        let package = |id: &str| {
            (metadata["packages"].as_array().unwrap().iter())
                .find(|package| package["id"] == id)
                .unwrap()
        };
        let tools = [
            "fpp_lsp_server",
            "fpp_lsp_parser",
            "fpp_format",
            "fpp_diagram",
            "fpp_query",
        ];
        let mut linked: Vec<String> = (members.iter())
            .filter(|id| tools.contains(&package(id)["name"].as_str().unwrap()))
            .cloned()
            .collect();
        assert_eq!(linked.len(), tools.len());
        let mut next = 0;
        while next < linked.len() {
            let dependencies = package(&linked[next])["dependencies"].clone();
            for dependency in dependencies.as_array().unwrap() {
                // What is built into the tool or runs to build it, not what
                // its tests use; a crate of the workspace is named by a path
                if dependency["kind"] == "dev" || dependency["path"].is_null() {
                    continue;
                }
                let id = (members.iter())
                    .find(|id| package(id)["name"] == dependency["name"])
                    .unwrap_or_else(|| panic!("{} is not of the workspace", dependency["name"]))
                    .clone();
                if !linked.contains(&id) {
                    linked.push(id);
                }
            }
            next += 1;
        }
        let lints = std::fs::read_to_string(workspace.join("Cargo.toml")).unwrap();
        let lints = lints
            .split("[workspace.lints.clippy]")
            .nth(1)
            .expect("lints");
        let lints = lints.split("\n[").next().unwrap();
        for lint in ["print_stdout", "print_stderr", "dbg_macro"] {
            assert!(lints.contains(&format!("\n{lint} = \"deny\"\n")), "{lint}");
        }
        let mut names = Vec::new();
        for id in &linked {
            let package = package(id);
            let name = text(&package["name"]);
            let manifest = std::path::PathBuf::from(text(&package["manifest_path"]));
            let said = std::fs::read_to_string(&manifest).unwrap();
            assert!(
                said.contains("\n[lints]\nworkspace = true\n"),
                "{name} does not take the lints of the workspace"
            );
            let mut files = vec![manifest.with_file_name("build.rs")];
            let mut directories = vec![manifest.with_file_name("src")];
            while let Some(directory) = directories.pop() {
                for entry in std::fs::read_dir(directory).unwrap() {
                    let path = entry.unwrap().path();
                    if path.is_dir() {
                        directories.push(path);
                    } else {
                        files.push(path);
                    }
                }
            }
            for file in files {
                let Ok(source) = std::fs::read_to_string(&file) else {
                    continue;
                };
                // (written so that this file does not name them itself)
                for macro_name in ["println", "eprintln", "print", "eprint", "dbg"] {
                    let by_a_path = format!("::{macro_name}!");
                    assert!(
                        !source.contains(&by_a_path),
                        "{}: {by_a_path}",
                        file.display()
                    );
                }
                for lint in ["print_stdout", "print_stderr", "dbg_macro"] {
                    let named = format!("clippy::{lint}");
                    assert!(!source.contains(&named), "{}: {named}", file.display());
                }
            }
            names.push(name);
        }
        names.sort();
        // (not what is checked: that the walk found the crates below the
        // tools at all)
        for below in [
            "fpp_analysis",
            "fpp_errors",
            "fpp_lexer",
            "fpp_parser",
            "fpp_core",
        ] {
            assert!(names.iter().any(|name| name == below), "{below}: {names:?}");
        }
    }

    #[test]
    fn a_closed_pipe_is_a_quiet_end() {
        assert!(
            to(Fails(io::ErrorKind::BrokenPipe), |out| out
                .write_all(b"text"))
            .is_ok()
        );
    }

    #[test]
    fn a_full_device_is_an_error() {
        let error = to(Fails(io::ErrorKind::StorageFull), |out| {
            out.write_all(b"text")
        });
        assert_eq!(error.unwrap_err().kind(), io::ErrorKind::StorageFull);
    }

    #[test]
    fn what_is_written_arrives() {
        let mut written = vec![];
        to(&mut written, |out| out.write_all(b"text")).unwrap();
        assert_eq!(written, b"text");
    }
}
