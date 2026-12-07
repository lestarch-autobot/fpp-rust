//! The character set of the locale, where it decides what the Java runtime
//! of the reference tools does.
//!
//! The runtime decodes the arguments of the process and encodes file names
//! and what it writes to the standard streams in the character set of the
//! locale (its properties `sun.jnu.encoding`, `stdout.encoding` and
//! `stderr.encoding`). The files that the tools read and write are UTF-8 in
//! any locale. In a locale of UTF-8 none of this is visible. In the locale
//! `C` or `POSIX`, which a process has if no locale is set or the one that
//! is set is not installed, the character set is US-ASCII:
//!
//! - every byte above 0x7F of an argument is U+FFFD;
//! - a file name that has a character outside US-ASCII is an error of the
//!   option parser (`InvalidPathException` of the runtime);
//! - every character outside US-ASCII is written as `?` to standard output
//!   and standard error.
//!
//! This module follows the runtime on Linux, where the expected output of
//! the tests is generated, on every platform. The other character sets that
//! are not UTF-8 (ISO-8859-1, EUC-JP, ...) are handled as UTF-8: see
//! `STATUS.md`.

use std::borrow::Cow;
use std::ffi::OsStr;
use std::sync::OnceLock;

/// The message of the exception of the Java runtime for a file name that it
/// cannot encode, without the name.
pub const INVALID_FILE_NAME: &str = "Malformed input or input contains unmappable characters";

/// Whether the character set of the locale is US-ASCII. The locale is asked
/// for once, and only when there is something outside US-ASCII to handle.
fn is_ascii() -> bool {
    static IS_ASCII: OnceLock<bool> = OnceLock::new();
    *IS_ASCII.get_or_init(|| {
        let variable = |name| std::env::var_os(name).filter(|value| !value.is_empty());
        // the first that is set names the locale of characters
        match ["LC_ALL", "LC_CTYPE", "LANG"]
            .into_iter()
            .find_map(variable)
        {
            None => cfg!(unix),
            Some(name) if name == "C" || name == "POSIX" => cfg!(unix),
            // the C library knows whether the locale is installed and which
            // character set it has
            Some(_) => cfg!(unix) && character_map().is_some_and(|name| is_ascii_name(&name)),
        }
    })
}

/// The name of the character set of the locale, from the utility `locale`
/// of the C library (`nl_langinfo(CODESET)`, which the Java runtime asks).
/// The utility warns if it cannot set a category of the locale; the runtime,
/// which sets all at once, is then in the locale `C`.
fn character_map() -> Option<String> {
    let output = std::process::Command::new("locale")
        .arg("charmap")
        .output()
        .ok()?;
    if !output.stderr.is_empty() {
        return Some("US-ASCII".to_string());
    }
    Some(String::from_utf8_lossy(&output.stdout).trim().to_string())
}

/// Whether `name` is a name of US-ASCII in a C library.
fn is_ascii_name(name: &str) -> bool {
    ["ANSI_X3.4-1968", "US-ASCII", "ASCII", "646"].contains(&name)
}

/// An argument of the process as the Java runtime decodes it: malformed
/// parts are U+FFFD, and so is every byte above 0x7F if the character set
/// of the locale is US-ASCII.
pub fn decode_argument(argument: &OsStr) -> String {
    let bytes = argument.as_encoded_bytes();
    if bytes.is_ascii() || !is_ascii() {
        return argument.to_string_lossy().into_owned();
    }
    decode_ascii(bytes)
}

fn decode_ascii(bytes: &[u8]) -> String {
    let character = |&byte: &u8| {
        if byte.is_ascii() {
            char::from(byte)
        } else {
            '\u{FFFD}'
        }
    };
    bytes.iter().map(character).collect()
}

/// Whether the Java runtime can encode `name` as a file name.
pub fn is_file_name(name: &str) -> bool {
    name.is_ascii() || !is_ascii()
}

/// The bytes that the Java runtime writes to a standard stream for the
/// UTF-8 text `text`, which may start or end inside a character.
pub fn encode(text: &[u8]) -> Cow<'_, [u8]> {
    if text.is_ascii() || !is_ascii() {
        return Cow::Borrowed(text);
    }
    Cow::Owned(encode_ascii(text))
}

/// `?` for every character outside US-ASCII: for its first byte, the
/// bytes that continue it are dropped.
fn encode_ascii(text: &[u8]) -> Vec<u8> {
    let is_first = |byte: &&u8| !(0x80..0xC0).contains(*byte);
    let ascii = |&byte: &u8| if byte.is_ascii() { byte } else { b'?' };
    text.iter().filter(is_first).map(ascii).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_byte_above_0x7f_of_an_argument_is_replaced() {
        assert_eq!(
            decode_ascii(b"a\xC3\xA9.xml\xFF"),
            "a\u{FFFD}\u{FFFD}.xml\u{FFFD}"
        );
    }

    #[test]
    fn every_character_outside_ascii_is_written_as_a_question_mark() {
        let text = "caf\u{E9} \u{3042} \u{1F600}\u{FFFD}\n";
        assert_eq!(encode_ascii(text.as_bytes()), b"caf? ? ??\n");
        // a block that ends inside a character, and the next block
        assert_eq!(encode_ascii(b"a\xE3\x81"), b"a?");
        assert_eq!(encode_ascii(b"\x82b"), b"b");
    }

    #[test]
    fn the_names_of_ascii_are_those_of_the_c_libraries() {
        assert!(is_ascii_name("ANSI_X3.4-1968"));
        assert!(is_ascii_name("US-ASCII"));
        assert!(!is_ascii_name("UTF-8"));
        assert!(!is_ascii_name("ISO-8859-1"));
    }
}
