//! The file operations of the Java runtime that the Scala implementation
//! of the layout writer calls, with their results on a path that cannot be
//! used.
//!
//! The reference does not catch the exceptions of these operations: it ends
//! with the exception and status 1. Which exception, for which path, and
//! which directories exist afterwards is what a running Java runtime is
//! seen to do.
//!
//! Provenance: written from the API documentation of `java.nio.file.Paths`
//! and `java.nio.file.Files`, and from the answers of the runtime to
//! `scripts/jdk-probe/FilesProbe.java`, which the tests below replay
//! (`tests/files-probe`; `scripts/check-jdk-probes.sh` records them again
//! and compares). No source of the runtime is ported (docs/PROVENANCE.md).

use std::io;
use std::path::Path;

/// An exception of the Java runtime that the reference does not catch: its
/// class and message, as `Throwable.toString` gives them.
#[derive(Debug, PartialEq, Eq)]
pub struct JavaException(pub String);

/// `EACCES`, on every platform that the tools support.
const EACCES: i32 = 13;

/// `ELOOP`.
#[cfg(target_os = "macos")]
const ELOOP: i32 = 62;
/// `ELOOP`.
#[cfg(not(target_os = "macos"))]
const ELOOP: i32 = 40;

impl JavaException {
    /// The exception that the runtime is seen to throw when the operating
    /// system refuses an operation on `path` with `error`.
    fn of(error: &io::Error, path: &str) -> JavaException {
        let class_and_reason = match error.kind() {
            io::ErrorKind::NotFound => ("NoSuchFileException", None),
            io::ErrorKind::AlreadyExists => ("FileAlreadyExistsException", None),
            io::ErrorKind::NotADirectory => ("FileSystemException", Some("Not a directory".into())),
            _ if error.raw_os_error() == Some(EACCES) => ("AccessDeniedException", None),
            _ if error.raw_os_error() == Some(ELOOP) => (
                "FileSystemException",
                Some(
                    "Too many levels of symbolic links or unable to access attributes of \
                     symbolic link"
                        .into(),
                ),
            ),
            _ => ("FileSystemException", Some(reason(error))),
        };
        let (class, reason) = class_and_reason;
        let reason = reason
            .map(|reason| format!(": {reason}"))
            .unwrap_or_default();
        JavaException(format!("java.nio.file.{class}: {path}{reason}"))
    }

    /// The exception for a `path` that exists and is not a directory.
    fn already_exists(path: &str) -> JavaException {
        JavaException(format!("java.nio.file.FileAlreadyExistsException: {path}"))
    }
}

/// The text of the operating system for `error`, without what Rust adds.
fn reason(error: &io::Error) -> String {
    let text = error.to_string();
    match text.rfind(" (os error ") {
        Some(end) => text[..end].to_string(),
        None => text,
    }
}

/// The string of `java.nio.file.Paths.get(parts[0], parts[1..])`: the parts
/// that are not empty, joined by a slash, with one slash where there are
/// several and none at the end. `.` and `..` stay.
pub fn path_of(parts: &[&str]) -> String {
    let joined = parts
        .iter()
        .filter(|part| !part.is_empty())
        .copied()
        .collect::<Vec<_>>()
        .join("/");
    let names = joined.split('/').filter(|name| !name.is_empty());
    let path = names.collect::<Vec<_>>().join("/");
    if joined.starts_with('/') {
        format!("/{path}")
    } else {
        path
    }
}

/// Whether `error` says that a path does not exist: nothing has the name,
/// or a name before it is not a directory.
fn is_absent(error: &io::Error) -> bool {
    matches!(
        error.kind(),
        io::ErrorKind::NotFound | io::ErrorKind::NotADirectory
    )
}

/// Create one directory. `Ok(false)` says that something has the name
/// already, and that it is not a directory, or is a link to nothing.
fn create_directory(path: &str) -> io::Result<bool> {
    match std::fs::create_dir(path) {
        Err(error) if error.kind() == io::ErrorKind::AlreadyExists => {
            match std::fs::metadata(path) {
                Ok(metadata) => Ok(metadata.is_dir()),
                Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(false),
                Err(error) => Err(error),
            }
        }
        result => result.map(|()| true),
    }
}

/// The names of `names` that are left when `.` is dropped and a name is
/// dropped together with the `..` after it; the `..` at the start stay.
fn normalized<'a>(names: &[&'a str]) -> Vec<&'a str> {
    let mut result: Vec<&str> = Vec::new();
    for name in names {
        match *name {
            "." => {}
            ".." if result.last().is_some_and(|last| *last != "..") => {
                result.pop();
            }
            name => result.push(name),
        }
    }
    result
}

/// `java.nio.file.Files.createDirectories` on the path `dir` (a string of
/// [`path_of`]), as the runtime is seen to do it:
///
/// 1. It creates `dir` itself. A directory that is there already is a
///    success; anything else of that name is an exception that names `dir`
///    as given.
/// 2. If that fails otherwise, it takes the absolute path (the working
///    directory and `dir`, not normalized) and, of the paths that the path
///    begins with, the longest one that exists (one that cannot be looked
///    at, other than for not being there, is the exception). It normalizes the names
///    after that one (so a name that does not exist and the `..` after it
///    are never created), and creates them one by one. The first that
///    cannot be created, or that exists and is not a directory, is the
///    exception, and what was created before it stays.
pub fn create_directories(dir: &str) -> Result<(), JavaException> {
    match std::fs::create_dir(dir) {
        Ok(()) => return Ok(()),
        Err(error) if error.kind() == io::ErrorKind::AlreadyExists => {
            return if Path::new(dir).is_dir() {
                Ok(())
            } else {
                Err(JavaException::already_exists(dir))
            };
        }
        Err(_) => {}
    }
    let absolute = if dir.starts_with('/') {
        dir.to_string()
    } else {
        let working = std::env::current_dir().unwrap_or_default();
        path_of(&[&working.to_string_lossy(), dir])
    };
    let names: Vec<&str> = absolute
        .split('/')
        .filter(|name| !name.is_empty())
        .collect();
    let path_to = |count: usize| format!("/{}", names[..count].join("/"));
    let mut existing = names.len().saturating_sub(1);
    while existing > 0 {
        match std::fs::metadata(path_to(existing)) {
            Ok(_) => break,
            Err(error) if is_absent(&error) => existing -= 1,
            Err(error) => return Err(JavaException::of(&error, &path_to(existing))),
        }
    }
    let mut child = path_to(existing);
    let rest = normalized(&names[existing..]);
    // a path without names is one empty name: the existing path itself
    let rest = if rest.is_empty() { vec![""] } else { rest };
    for name in rest {
        child = path_of(&[&child, name]);
        match create_directory(&child) {
            Ok(true) => {}
            Ok(false) => return Err(JavaException::already_exists(&child)),
            Err(error) => return Err(JavaException::of(&error, &child)),
        }
    }
    Ok(())
}

/// The character set in which the Java runtime reads and writes the names
/// of files (`sun.jnu.encoding`), as far as it matters to the reference: a
/// name that it cannot read is not a file to the reference, and a name that
/// it cannot write is an exception.
///
/// Measured on the runtime that the reference tools are tested with (the
/// cases are those of `scripts/differential-layout-locale.sh`): on Linux
/// the runtime takes the character set of the locale of the environment,
/// and that of the locale `C` (US-ASCII) if the environment names none or
/// one that is not installed. On macOS it is UTF-8 whatever the locale.
/// Character sets other than US-ASCII and UTF-8 are taken to hold every
/// name, which is true of the one-byte sets and was not measured for the
/// others.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PathCharset {
    /// US-ASCII: a byte above 127 is not a character.
    Ascii,
    /// UTF-8: the names that are not UTF-8 have no characters.
    Utf8,
    /// A character set in which every sequence of bytes is taken to be a
    /// name.
    Other,
}

impl PathCharset {
    /// The character set of the runtime in the environment of the tool.
    /// Names of ASCII characters are the same in every character set, so
    /// callers ask only when a name has other bytes.
    pub fn of_environment() -> PathCharset {
        static CHARSET: std::sync::OnceLock<PathCharset> = std::sync::OnceLock::new();
        *CHARSET.get_or_init(|| {
            if cfg!(target_os = "macos") {
                return PathCharset::Utf8;
            }
            let variable = |name| std::env::var(name).ok().filter(|value| !value.is_empty());
            let locale = variable("LC_ALL")
                .or_else(|| variable("LC_CTYPE"))
                .or_else(|| variable("LANG"));
            // What the C library answers for the locale of the environment,
            // which is what the runtime asks it: `locale charmap` prints it
            let charmap = std::process::Command::new("locale")
                .arg("charmap")
                .stderr(std::process::Stdio::null())
                .output()
                .ok()
                .filter(|output| output.status.success())
                .map(|output| String::from_utf8_lossy(&output.stdout).trim().to_string());
            PathCharset::of_locale(locale.as_deref(), charmap.as_deref())
        })
    }

    /// The character set for the `locale` that the environment names and
    /// the `charmap` that the C library reports for it, if it could be
    /// asked. Without an answer, the locale is taken to be installed.
    fn of_locale(locale: Option<&str>, charmap: Option<&str>) -> PathCharset {
        let is_utf8 = |name: &str| {
            let name = name.to_ascii_lowercase();
            name == "utf-8" || name == "utf8"
        };
        match (locale, charmap) {
            (None | Some("C" | "POSIX"), _) => PathCharset::Ascii,
            (_, Some("ANSI_X3.4-1968" | "US-ASCII" | "")) => PathCharset::Ascii,
            (_, Some(charmap)) if is_utf8(charmap) => PathCharset::Utf8,
            (_, Some(_)) => PathCharset::Other,
            (Some(locale), None) => {
                let codeset = locale.split_once('.').map_or("", |(_, codeset)| codeset);
                let codeset = codeset.split('@').next().unwrap_or_default();
                if is_utf8(codeset) {
                    PathCharset::Utf8
                } else {
                    PathCharset::Other
                }
            }
        }
    }

    /// Whether the runtime can read the name of a directory entry. The
    /// reference does not see a file under a name that it cannot read: the
    /// file is not deleted with the layout directory.
    pub fn reads(self, name: &[u8]) -> bool {
        match self {
            PathCharset::Ascii => name.is_ascii(),
            PathCharset::Utf8 => std::str::from_utf8(name).is_ok(),
            PathCharset::Other => true,
        }
    }

    /// The path that `java.io.File` uses for `path`: a character that the
    /// character set does not have is a question mark, one for each byte of
    /// the argument that the runtime could not read as a character.
    pub fn file_path(self, path: &str) -> String {
        match self {
            PathCharset::Ascii => path
                .chars()
                .map(|c| match c.is_ascii() {
                    true => c.to_string(),
                    false => "?".repeat(c.len_utf8()),
                })
                .collect(),
            PathCharset::Utf8 | PathCharset::Other => path.to_string(),
        }
    }
}

/// `java.nio.file.Paths.get(parts[0], parts[1..])`, which unlike
/// `java.io.File` refuses a path with a character that the character set of
/// file names does not have.
pub fn checked_path_of(parts: &[&str]) -> Result<String, JavaException> {
    let path = path_of(parts);
    if path.is_ascii() {
        return Ok(path);
    }
    let charset = PathCharset::of_environment();
    if charset.reads(path.as_bytes()) {
        return Ok(path);
    }
    Err(JavaException(format!(
        "java.nio.file.InvalidPathException: Malformed input or input contains unmappable \
         characters: {}",
        charset.file_path(&path)
    )))
}

/// The exception of the reference on a layout directory that exists and
/// cannot be listed: `java.io.File.listFiles` returns `null` then, and the
/// reference calls a method of the result.
///
/// The text is what the reference tool prints for such a directory.
pub fn list_files_is_null() -> JavaException {
    JavaException(
        "java.lang.NullPointerException: Cannot invoke \"Object.getClass()\" because \"$this\" \
         is null"
            .to_string(),
    )
}

/// The answers of the runtime, replayed. They are recorded on Linux: the
/// texts of the operating system and what it allows on a directory differ
/// on macOS.
#[cfg(all(test, target_os = "linux"))]
mod probe_tests {
    use super::*;
    use std::fs;
    use std::os::unix::fs::PermissionsExt;

    /// The scratch directory of the probe, relative to the directory of the
    /// crate, where the tests run: the same as in `check-jdk-probes.sh`.
    const ROOT: &str = "../target/files-probe";

    /// The permission bits of `rwxr-xr-x` and the like.
    fn mode(text: &str) -> u32 {
        text.bytes()
            .fold(0, |mode, byte| mode << 1 | u32::from(byte != b'-'))
    }

    /// What is below `directory`, as the probe lists it.
    fn tree(directory: &Path, base: &Path, lines: &mut Vec<(String, String)>) {
        for entry in fs::read_dir(directory).unwrap().flatten() {
            let path = entry.path();
            let name = path
                .strip_prefix(base)
                .unwrap()
                .to_string_lossy()
                .into_owned();
            let kind = entry.file_type().unwrap();
            if kind.is_symlink() {
                let target = fs::read_link(&path).unwrap();
                lines.push((name.clone(), format!("  l {name} -> {}", target.display())));
            } else if kind.is_dir() {
                lines.push((name.clone(), format!("  d {name}")));
                tree(&path, base, lines);
            } else {
                lines.push((name.clone(), format!("  f {name}")));
            }
        }
    }

    /// Whether the user may write where the permissions say no (root may),
    /// so that the cases about permissions say nothing.
    fn permissions_are_ignored() -> bool {
        let directory = format!("{ROOT}/locked");
        fs::create_dir(&directory).unwrap();
        fs::set_permissions(&directory, fs::Permissions::from_mode(0o555)).unwrap();
        fs::create_dir(format!("{directory}/x")).is_ok()
    }

    /// The answers of the Rust code to the cases of the probe.
    fn answers(cases: &str) -> String {
        let _ = fs::remove_dir_all(ROOT);
        fs::create_dir_all(ROOT).unwrap();
        let working = std::env::current_dir().unwrap();
        let long = "x".repeat(300);
        let mut out = String::new();
        let lines = cases
            .lines()
            .filter(|line| !line.is_empty() && !line.starts_with('#'));
        for (number, line) in lines.enumerate() {
            let base = format!("{ROOT}/c{number}");
            fs::create_dir(&base).unwrap();
            let (steps, parts) = line.split_once('|').unwrap();
            let mut restricted = Vec::new();
            for step in steps.split(';') {
                let words: Vec<&str> = step.split_whitespace().collect();
                match words[..] {
                    ["d", path] => fs::create_dir_all(format!("{base}/{path}")).unwrap(),
                    ["f", path] => fs::write(format!("{base}/{path}"), "").unwrap(),
                    ["l", target, path] => {
                        std::os::unix::fs::symlink(target, format!("{base}/{path}")).unwrap()
                    }
                    ["m", bits, path] => {
                        let path = format!("{base}/{path}");
                        fs::set_permissions(&path, fs::Permissions::from_mode(mode(bits))).unwrap();
                        restricted.push(path);
                    }
                    _ => {}
                }
            }
            let parts: Vec<String> = parts
                .split_whitespace()
                .map(|part| {
                    if part == "_" {
                        String::new()
                    } else {
                        part.replace("LONG", &long)
                    }
                })
                .collect();
            let mut arguments = vec![format!("{base}/{}", parts[0])];
            arguments.extend(parts[1..].iter().cloned());
            let arguments: Vec<&str> = arguments.iter().map(String::as_str).collect();
            let path = path_of(&arguments);
            let result = match create_directories(&path) {
                Ok(()) => "ok".to_string(),
                Err(exception) => exception.0.replace(&*working.to_string_lossy(), "$PWD"),
            };
            for path in restricted {
                fs::set_permissions(path, fs::Permissions::from_mode(0o755)).unwrap();
            }
            out += &format!("case {line}\n  path {}\n", &path[base.len()..]);
            out += &format!("  result {result}\n").replace(&long, "LONG");
            let mut entries = Vec::new();
            tree(Path::new(&base), Path::new(&base), &mut entries);
            entries.sort();
            for (_, entry) in entries {
                out += &entry;
                out.push('\n');
            }
        }
        out.replace(&long, "LONG")
    }

    #[test]
    fn create_directories_does_what_the_runtime_does() {
        let cases = include_str!("../tests/files-probe/cases.txt");
        let expected = include_str!("../tests/files-probe/expected.txt");
        let _ = fs::remove_dir_all(ROOT);
        fs::create_dir_all(ROOT).unwrap();
        if permissions_are_ignored() {
            return;
        }
        let answers = answers(cases);
        let difference = answers
            .lines()
            .zip(expected.lines())
            .find(|(ours, theirs)| ours != theirs);
        assert_eq!(
            difference, None,
            "the first line that differs, ours and the runtime's"
        );
        assert_eq!(answers.len(), expected.len());
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn paths_are_joined_as_the_runtime_joins_them() {
        assert_eq!(path_of(&["", ""]), "");
        assert_eq!(path_of(&["/", ""]), "/");
        assert_eq!(path_of(&["//a//", "/b/"]), "/a/b");
        assert_eq!(path_of(&[".", "T"]), "./T");
    }
}

#[cfg(test)]
mod charset_tests {
    use super::PathCharset::{self, *};

    #[test]
    fn the_character_set_is_that_of_the_locale_if_it_is_installed() {
        for (locale, charmap, charset) in [
            (None, Some("ANSI_X3.4-1968"), Ascii),
            (None, None, Ascii),
            (Some("C"), Some("ANSI_X3.4-1968"), Ascii),
            (Some("POSIX"), None, Ascii),
            (Some("C.UTF-8"), Some("UTF-8"), Utf8),
            (Some("en_US.utf8"), Some("UTF-8"), Utf8),
            // Not installed: the C library falls back to the locale C
            (Some("xx_YY.UTF-8"), Some("ANSI_X3.4-1968"), Ascii),
            (Some("en_US.ISO-8859-1"), Some("ISO-8859-1"), Other),
            // The C library could not be asked
            (Some("en_US.UTF-8"), None, Utf8),
            (Some("en_US.utf8@euro"), None, Utf8),
            (Some("de_DE"), None, Other),
        ] {
            let found = PathCharset::of_locale(locale, charmap);
            assert_eq!(found, charset, "{locale:?} {charmap:?}");
        }
    }

    #[test]
    fn a_name_outside_the_character_set_is_not_read_and_not_written() {
        assert!(Ascii.reads(b"a.txt"));
        assert!(!Ascii.reads("\u{e9}.txt".as_bytes()));
        assert!(Utf8.reads("\u{e9}.txt".as_bytes()));
        assert!(!Utf8.reads(b"\xff.txt"));
        assert!(Other.reads(b"\xff.txt"));
        assert_eq!(Ascii.file_path("\u{e9}/\u{fc}/x"), "??/??/x");
        assert_eq!(Ascii.file_path("\u{2603}"), "???");
        assert_eq!(Utf8.file_path("\u{e9}/x"), "\u{e9}/x");
    }
}
