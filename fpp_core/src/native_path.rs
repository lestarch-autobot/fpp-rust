//! File names as the Java runtime of the reference tools has them.
//!
//! The runtime keeps a file name as a string and encodes it in the character
//! set of the locale when it asks the operating system for the file; it
//! decodes the names that the operating system gives it the same way. In a
//! locale of UTF-8, and for the developer tools, the two are the same. The
//! compiler tools install the character set of the locale here
//! ([`set_native_paths`]), and every part that opens a file by a name of the
//! model or of the command line goes through [`os_path`].

use std::ffi::OsStr;
use std::path::{Path, PathBuf};
use std::sync::OnceLock;

/// How file names are encoded for the operating system.
#[derive(Clone, Copy, Debug)]
pub struct NativePaths {
    /// The bytes of a name, `None` if the character set of the locale does
    /// not have one of its characters (`java.nio.file.Path` refuses it)
    pub encode: fn(&str) -> Option<Vec<u8>>,
    /// The bytes of a name, `?` for a character that the character set does
    /// not have (`java.io.File`)
    pub encode_lossy: fn(&str) -> Vec<u8>,
    /// The name that the bytes stand for
    pub decode: fn(&[u8]) -> String,
}

static NATIVE: OnceLock<NativePaths> = OnceLock::new();

/// Encode file names with `paths` from now on. Only the first call counts.
pub fn set_native_paths(paths: NativePaths) {
    let _ = NATIVE.set(paths);
}

/// The path of the operating system for the file name `name`.
pub fn os_path(name: impl AsRef<Path>) -> PathBuf {
    let name = name.as_ref();
    match (NATIVE.get(), name.to_str()) {
        (Some(native), Some(text)) => {
            from_bytes((native.encode_lossy)(text)).unwrap_or(name.into())
        }
        _ => name.to_path_buf(),
    }
}

/// Whether the Java runtime can make a `java.nio.file.Path` of `name`. If it
/// cannot, the reference ends with [`invalid_path_exception`].
pub fn is_native_path(name: &str) -> bool {
    NATIVE
        .get()
        .is_none_or(|native| (native.encode)(name).is_some())
}

/// The class and message of the exception of the Java runtime for the file
/// name `name`, which the character set of the locale cannot encode.
pub fn invalid_path_exception(name: &str) -> String {
    format!(
        "java.nio.file.InvalidPathException: Malformed input or input contains unmappable characters: {name}"
    )
}

/// The payload of the panic that stands for an uncaught exception of the
/// Java runtime of the reference: its class and message. A tool that ends
/// with it prints `Exception in thread "main" <class>: <message>` and exits
/// with status 1, as the reference does (without the stack trace).
#[derive(Debug)]
pub struct UncaughtException(pub String);

/// End as the reference does where it makes a `java.nio.file.Path` of
/// `name` and the character set of the locale cannot encode it: the Scala
/// code does not catch the exception, so no caller here handles it either.
pub fn require_native_path(name: &str) {
    if !is_native_path(name) {
        std::panic::panic_any(UncaughtException(invalid_path_exception(name)));
    }
}

/// The file name that the Java runtime makes of a name of the operating
/// system.
pub fn native_name(name: &OsStr) -> String {
    match NATIVE.get() {
        Some(native) => (native.decode)(name.as_encoded_bytes()),
        None => name.to_string_lossy().into_owned(),
    }
}

#[cfg(unix)]
fn from_bytes(bytes: Vec<u8>) -> Option<PathBuf> {
    use std::os::unix::ffi::OsStringExt;
    Some(std::ffi::OsString::from_vec(bytes).into())
}

#[cfg(not(unix))]
fn from_bytes(_: Vec<u8>) -> Option<PathBuf> {
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A developer tool installs no character set, so it never ends with
    /// [`UncaughtException`] (`scripts/check-no-raise.py`)
    #[test]
    fn no_name_is_refused_unless_a_character_set_is_installed() {
        require_native_path("\u{e9}\u{0}\u{10ffff}");
        let _ = crate::File::get_path("\u{e9}");
    }

    #[test]
    fn names_are_those_of_the_operating_system_unless_a_character_set_is_installed() {
        assert_eq!(os_path("a/\u{e9}.fpp"), PathBuf::from("a/\u{e9}.fpp"));
        assert!(is_native_path("\u{e9}"));
        assert_eq!(native_name(OsStr::new("\u{e9}")), "\u{e9}");
        assert_eq!(
            invalid_path_exception("d?"),
            "java.nio.file.InvalidPathException: Malformed input or input contains unmappable characters: d?"
        );
    }
}
