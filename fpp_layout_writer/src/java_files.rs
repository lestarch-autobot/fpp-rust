//! The file operations of the Java runtime that the Scala implementation
//! of the layout writer calls, with their results on a path that cannot be
//! used.
//!
//! The reference does not catch the exceptions of these operations: it ends
//! with the exception and status 1. Which exception, and for which path,
//! follows from the algorithm of `java.nio.file.Files.createDirectories`,
//! which this module ports step by step, so that the same directories exist
//! afterwards and the same path is blamed.

use std::io;
use std::path::Path;

/// An uncaught Java exception: its class and its message, as the first line
/// of the report of the Java runtime shows them after
/// `Exception in thread "main" `.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct JavaException(pub String);

impl JavaException {
    /// The exception that `sun.nio.fs.UnixException.translateToIOException`
    /// builds for a failed system call on `path`.
    fn of_io_error(error: &io::Error, path: &str) -> JavaException {
        const EACCES: i32 = 13;
        const ELOOP: i32 = if cfg!(target_os = "macos") { 62 } else { 40 };
        let class_and_message = match error.kind() {
            io::ErrorKind::NotFound => format!("NoSuchFileException: {path}"),
            io::ErrorKind::AlreadyExists => format!("FileAlreadyExistsException: {path}"),
            _ if error.raw_os_error() == Some(EACCES) => {
                format!("AccessDeniedException: {path}")
            }
            _ if error.raw_os_error() == Some(ELOOP) => format!(
                "FileSystemException: {path}: {} or unable to access attributes of symbolic link",
                reason(error)
            ),
            _ => format!("FileSystemException: {path}: {}", reason(error)),
        };
        JavaException(format!("java.nio.file.{class_and_message}"))
    }
}

/// The text of the system error (`strerror`), which the display of an
/// [`io::Error`] follows with the error number in parentheses.
fn reason(error: &io::Error) -> String {
    let text = error.to_string();
    match text.rfind(" (os error ") {
        Some(end) => text[..end].to_string(),
        None => text,
    }
}

/// `java.nio.file.Paths.get(first, more...).toString`: the non-empty parts
/// joined by a slash, without repeated or trailing slashes. Components `.`
/// and `..` stay.
pub fn path_of(parts: &[&str]) -> String {
    let joined = parts
        .iter()
        .filter(|part| !part.is_empty())
        .copied()
        .collect::<Vec<_>>()
        .join("/");
    let names: Vec<&str> = joined.split('/').filter(|name| !name.is_empty()).collect();
    let root = if joined.starts_with('/') { "/" } else { "" };
    format!("{root}{}", names.join("/"))
}

/// `Path.toAbsolutePath`: a relative path is resolved against the working
/// directory, without normalization.
fn absolute(path: &str) -> String {
    if path.starts_with('/') {
        return path.to_string();
    }
    let cwd = std::env::current_dir().unwrap_or_default();
    path_of(&[&cwd.to_string_lossy(), path])
}

/// `Path.getParent` of an absolute path: `None` for the root.
fn parent(path: &str) -> Option<&str> {
    match path.rfind('/')? {
        0 if path.len() == 1 => None,
        0 => Some("/"),
        slash => Some(&path[..slash]),
    }
}

/// The names of `base.relativize(path)` for two absolute paths. As in the
/// Java runtime, both are normalized first (a `..` cancels the name before
/// it, without looking at the file system), and the result climbs with `..`
/// out of the part of `base` that `path` does not share.
fn relativize(base: &str, path: &str) -> Vec<String> {
    let names = |path: &str| -> Vec<String> {
        fpp_core::normalize_path(Path::new(path))
            .components()
            .filter_map(|component| match component {
                std::path::Component::Normal(name) => Some(name.to_string_lossy().into_owned()),
                _ => None,
            })
            .collect()
    };
    let (base, path) = (names(base), names(path));
    let shared = base.iter().zip(&path).take_while(|(a, b)| a == b).count();
    let climb = std::iter::repeat_n("..".to_string(), base.len() - shared);
    climb.chain(path[shared..].iter().cloned()).collect()
}

/// `Files.createAndCheckIsDirectory`: create one directory; it may exist
/// already, unless it is something else than a directory. A symbolic link
/// to a directory counts as a directory, a dangling one does not.
fn create_and_check_is_directory(path: &str) -> Result<(), JavaException> {
    match std::fs::create_dir(path) {
        Ok(()) => Ok(()),
        Err(error) if error.kind() == io::ErrorKind::AlreadyExists => {
            match std::fs::metadata(path) {
                Ok(metadata) if metadata.is_dir() => Ok(()),
                _ => Err(JavaException::of_io_error(&error, path)),
            }
        }
        Err(error) => Err(JavaException::of_io_error(&error, path)),
    }
}

/// `Files.createDirectories(dir)`: create the directory `dir` and its
/// missing parents.
///
/// 1. Try to create `dir` itself. Something that exists there and is not a
///    directory is an error naming `dir` as given; any other failure leads
///    to the next steps.
/// 2. Make `dir` absolute and find its closest parent that exists. A parent
///    that cannot be examined for another reason than its absence (a file
///    on the way, no permission) is an error naming that parent.
/// 3. Create, one by one, the directories of the path from that parent to
///    `dir`. This path is normalized, so with `a/../b`, where `a` is
///    missing, `b` is created and `a` is not.
pub fn create_directories(dir: &str) -> Result<(), JavaException> {
    match create_and_check_is_directory(dir) {
        Ok(()) => return Ok(()),
        Err(exception) if exception.0.contains("FileAlreadyExistsException") => {
            return Err(exception);
        }
        Err(_) => {}
    }
    let dir = absolute(dir);
    let mut existing = parent(&dir);
    while let Some(candidate) = existing {
        match std::fs::metadata(candidate) {
            Ok(_) => break,
            Err(error) if error.kind() == io::ErrorKind::NotFound => {}
            Err(error) => return Err(JavaException::of_io_error(&error, candidate)),
        }
        existing = parent(candidate);
    }
    let Some(existing) = existing else {
        return Err(JavaException(format!(
            "java.nio.file.FileSystemException: {dir}: Unable to determine if root directory exists"
        )));
    };
    let mut child = existing.to_string();
    for name in relativize(existing, &dir) {
        child = path_of(&[&child, &name]);
        create_and_check_is_directory(&child)?;
    }
    Ok(())
}

/// The exception of `d.listFiles.filter(...)` in the Scala implementation
/// when `listFiles` returns `null`, as it does for a directory that cannot
/// be read.
pub fn list_files_is_null() -> JavaException {
    JavaException(
        "java.lang.NullPointerException: Cannot invoke \"Object.getClass()\" because \"$this\" is null"
            .to_string(),
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A fresh scratch directory for one test.
    fn scratch(test: &str) -> String {
        let dir =
            std::env::temp_dir().join(format!("fpp-java-files-{}-{test}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).expect("scratch directory");
        dir.to_string_lossy().into_owned()
    }

    fn exception(class: &str, path: &str) -> Result<(), JavaException> {
        Err(JavaException(format!("java.nio.file.{class}: {path}")))
    }

    #[test]
    fn paths_join_like_paths_get() {
        assert_eq!(path_of(&["", "TLayout"]), "TLayout");
        assert_eq!(path_of(&[".", "TLayout", "G.txt"]), "./TLayout/G.txt");
        assert_eq!(path_of(&["a//b/", "T"]), "a/b/T");
        assert_eq!(path_of(&["/", "T"]), "/T");
        assert_eq!(path_of(&["./x/../y/", "T"]), "./x/../y/T");
    }

    #[test]
    fn parents_end_at_the_root() {
        assert_eq!(parent("/a/b"), Some("/a"));
        assert_eq!(parent("/a"), Some("/"));
        assert_eq!(parent("/"), None);
    }

    #[test]
    fn relative_paths_are_normalized_and_climb() {
        assert_eq!(relativize("/w", "/w/a/b"), ["a", "b"]);
        assert_eq!(relativize("/w/.", "/w/./x/../q/T"), ["q", "T"]);
        assert_eq!(relativize("/w", "/w/x/../../y/T"), ["..", "y", "T"]);
        assert!(relativize("/w", "/w/x/..").is_empty());
    }

    #[test]
    fn creates_missing_parents() {
        let dir = scratch("parents");
        assert_eq!(create_directories(&format!("{dir}/a/b/c")), Ok(()));
        assert_eq!(create_directories(&format!("{dir}/a/b/c")), Ok(()));
        assert!(Path::new(&dir).join("a/b/c").is_dir());
    }

    #[test]
    fn creates_the_normalized_path() {
        let dir = scratch("dotdot");
        assert_eq!(
            create_directories(&format!("{dir}/./missing/../q/T")),
            Ok(())
        );
        assert!(Path::new(&dir).join("q/T").is_dir());
        assert!(!Path::new(&dir).join("missing").exists());
    }

    #[test]
    fn something_else_than_a_directory_already_exists() {
        let dir = scratch("exists");
        let (file, link) = (format!("{dir}/file"), format!("{dir}/link"));
        std::fs::write(&file, "").unwrap();
        assert_eq!(
            create_directories(&file),
            exception("FileAlreadyExistsException", &file)
        );
        #[cfg(unix)]
        {
            std::os::unix::fs::symlink("nowhere", &link).unwrap();
            assert_eq!(
                create_directories(&link),
                exception("FileAlreadyExistsException", &link)
            );
            std::fs::remove_file(&link).unwrap();
            std::os::unix::fs::symlink(".", &link).unwrap();
            assert_eq!(create_directories(&link), Ok(()));
        }
    }

    #[cfg(unix)]
    #[test]
    fn a_loop_of_symbolic_links_has_the_message_of_the_java_runtime() {
        let dir = scratch("loop");
        let (this, that) = (format!("{dir}/this"), format!("{dir}/that"));
        std::os::unix::fs::symlink("this", &this).unwrap();
        let message = "Too many levels of symbolic links \
                       or unable to access attributes of symbolic link";
        assert_eq!(
            create_directories(&format!("{this}/below")),
            Err(JavaException(format!(
                "java.nio.file.FileSystemException: {this}: {message}"
            )))
        );
        // The link itself exists and is not a directory
        assert_eq!(
            create_directories(&this),
            exception("FileAlreadyExistsException", &this)
        );
        // A loop of two links
        std::fs::remove_file(&this).unwrap();
        std::os::unix::fs::symlink("that", &this).unwrap();
        std::os::unix::fs::symlink("this", &that).unwrap();
        assert_eq!(
            create_directories(&format!("{that}/below")),
            Err(JavaException(format!(
                "java.nio.file.FileSystemException: {that}: {message}"
            )))
        );
    }

    #[cfg(unix)]
    #[test]
    fn a_file_on_the_way_is_not_a_directory() {
        let dir = scratch("notdir");
        let file = format!("{dir}/file");
        std::fs::write(&file, "").unwrap();
        assert_eq!(
            create_directories(&format!("{file}/T")),
            exception("FileSystemException", &format!("{file}/T: Not a directory"))
        );
        assert_eq!(
            create_directories(&format!("{file}/x/T")),
            exception("FileSystemException", &format!("{file}/x: Not a directory"))
        );
    }

    #[cfg(unix)]
    #[test]
    fn a_read_only_parent_denies_access() {
        use std::os::unix::fs::PermissionsExt;
        let dir = scratch("readonly");
        let read_only = format!("{dir}/ro");
        std::fs::create_dir(&read_only).unwrap();
        std::fs::set_permissions(&read_only, std::fs::Permissions::from_mode(0o555)).unwrap();
        // The superuser may write anywhere: nothing to test then
        if std::fs::create_dir(format!("{read_only}/probe")).is_err() {
            assert_eq!(
                create_directories(&format!("{read_only}/a/T")),
                exception("AccessDeniedException", &format!("{read_only}/a"))
            );
        }
        std::fs::set_permissions(&read_only, std::fs::Permissions::from_mode(0o755)).unwrap();
    }
}
