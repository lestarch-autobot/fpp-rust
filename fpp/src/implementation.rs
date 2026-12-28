//! `fprime-fpp-implementation [fpp-rust]`: which `fprime-fpp` does this
//! environment build with?
//!
//! An executable of the wheel, next to the tools. It prints `fpp-rust` and
//! the nasa/fpp commit that the tools reproduce, after checking that the
//! `fpp-check` first on `PATH` is the one next to it: a build takes its tools
//! from `PATH`. The nasa/fpp package has no such command, so in an
//! environment where that package replaced this one, the command is gone.

use std::ffi::OsStr;
use std::path::{Path, PathBuf};

use crate::version::REFERENCE_COMMIT;

/// The name of this implementation, the one argument the command accepts.
pub const IMPLEMENTATION: &str = "fpp-rust";

/// The tool that a build must find in the directory of this executable.
const TOOL: &str = "fpp-check";

/// Run the command with the arguments of this process; the exit status:
/// 0 after printing the implementation, 1 when the tools first on `PATH` are
/// not those of the package, 2 for arguments other than `fpp-rust`.
pub fn main() -> i32 {
    let arguments: Vec<_> = std::env::args_os().skip(1).collect();
    if !accepts(&arguments) {
        fpp_core::error_line!("usage: fprime-fpp-implementation [{IMPLEMENTATION}]");
        return 2;
    }
    let found = std::env::current_exe()
        .map_err(|error| format!("cannot locate the executable: {error}"))
        .and_then(|this| {
            let path = std::env::var_os("PATH").unwrap_or_default();
            check(&this, first_on_path(&path, TOOL).as_deref())
        });
    match found {
        Ok(()) => {
            let _lost =
                fpp_core::output::text_to_stdout(&format!("{IMPLEMENTATION} {REFERENCE_COMMIT}\n"));
            0
        }
        Err(message) => {
            fpp_core::error_line!("error: {message}");
            1
        }
    }
}

/// Whether the arguments are none or the name of this implementation.
fn accepts<S: AsRef<OsStr>>(arguments: &[S]) -> bool {
    match arguments {
        [] => true,
        [name] => name.as_ref() == IMPLEMENTATION,
        _ => false,
    }
}

/// The first file `name` in the directories of the search path `path`.
fn first_on_path(path: &OsStr, name: &str) -> Option<PathBuf> {
    std::env::split_paths(path)
        .map(|directory| directory.join(name))
        .find(|file| file.is_file())
}

/// An error unless `tool`, the tool first on `PATH`, is in the directory of
/// the executable `this`, links resolved.
fn check(this: &Path, tool: Option<&Path>) -> Result<(), String> {
    let tool = tool.ok_or_else(|| format!("no {TOOL} on PATH"))?;
    let directory = |file: &Path| {
        let file = file.canonicalize().ok()?;
        file.parent().map(Path::to_path_buf)
    };
    match (directory(this), directory(tool)) {
        (Some(ours), Some(theirs)) if ours == theirs => Ok(()),
        (Some(ours), _) => Err(format!(
            "{TOOL} on PATH is {}, not the one of the package fprime-fpp in {}",
            tool.display(),
            ours.display()
        )),
        (None, _) => Err(format!("cannot resolve {}", this.display())),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A fresh directory below the temporary directory, with the given files.
    fn directory(name: &str, files: &[&str]) -> PathBuf {
        let directory =
            std::env::temp_dir().join(format!("fpp-implementation-{}-{name}", std::process::id()));
        let _ = std::fs::remove_dir_all(&directory);
        std::fs::create_dir_all(&directory).unwrap();
        for file in files {
            std::fs::write(directory.join(file), "").unwrap();
        }
        directory
    }

    #[test]
    fn only_the_name_of_this_implementation_is_accepted() {
        assert!(accepts::<&str>(&[]));
        assert!(accepts(&["fpp-rust"]));
        assert!(!accepts(&["nasa"]));
        assert!(!accepts(&["fpp-rust", "fpp-rust"]));
    }

    #[test]
    fn the_tool_next_to_the_executable_passes() {
        let ours = directory("ours", &["fprime-fpp-implementation", TOOL]);
        let path = std::env::join_paths([&ours]).unwrap();
        let tool = first_on_path(&path, TOOL);
        assert_eq!(tool, Some(ours.join(TOOL)));
        assert_eq!(
            check(&ours.join("fprime-fpp-implementation"), tool.as_deref()),
            Ok(())
        );
    }

    #[test]
    fn a_tool_of_another_directory_first_on_path_fails() {
        let ours = directory("shadowed", &["fprime-fpp-implementation", TOOL]);
        let other = directory("other", &[TOOL]);
        let path = std::env::join_paths([&other, &ours]).unwrap();
        let error = check(
            &ours.join("fprime-fpp-implementation"),
            first_on_path(&path, TOOL).as_deref(),
        )
        .unwrap_err();
        assert!(error.contains("not the one of the package"), "{error}");
    }

    #[test]
    fn no_tool_on_path_fails() {
        let ours = directory("alone", &["fprime-fpp-implementation"]);
        let path = std::env::join_paths([&ours]).unwrap();
        assert_eq!(
            check(
                &ours.join("fprime-fpp-implementation"),
                first_on_path(&path, TOOL).as_deref()
            ),
            Err("no fpp-check on PATH".to_string())
        );
    }
}
