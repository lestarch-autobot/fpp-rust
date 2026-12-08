//! The character set of the locale, where it decides what the Java runtime
//! of the reference tools does.
//!
//! The runtime decodes the arguments of the process, encodes and decodes
//! file names, and encodes what it writes to the standard streams in the
//! character set of the locale (its properties `sun.jnu.encoding`,
//! `stdout.encoding` and `stderr.encoding`). The files that the tools read
//! and write are UTF-8 in any locale. In a locale of UTF-8 none of this is
//! visible. In another locale:
//!
//! - what is not a character of the character set in an argument is U+FFFD
//!   (in US-ASCII, every byte above 0x7F);
//! - a file name that has a character outside the character set is an error
//!   of the option parser, or ends the tool with `InvalidPathException` of
//!   the runtime, where the reference makes a `java.nio.file.Path` of it;
//! - a character outside the character set is written as `?` to standard
//!   output and standard error.
//!
//! The locale `C` or `POSIX`, which a process has if no locale is set or the
//! one that is set is not installed, has US-ASCII. The other character sets
//! are those of `native_codesets.txt`: the name that the C library has for
//! the character set of a locale (`nl_langinfo(CODESET)`), and the canonical
//! name of the character set that the runtime of the reference then starts
//! with, recorded for every character map that `localedef` of the GNU C
//! library can make a locale of (a black-box probe of the runtime; the tools
//! are compared in such locales by `scripts/differential-locales.py`). With
//! any other name the runtime starts with UTF-8.
//!
//! This module follows the runtime on Linux, where the expected output of
//! the tests is generated, on every platform.
//!
//! Provenance: written from the documented behaviour of the Java runtime
//! (the system properties above, `java.lang.String`, `java.nio.file.Path`)
//! and from what a running JVM does in locales made with `localedef`.

use fpp_xml_fpp_writer::xml::native_charset::NativeCharset;
use std::ffi::OsStr;
use std::sync::OnceLock;

/// The message of the exception of the Java runtime for a file name that it
/// cannot encode, without the name.
pub const INVALID_FILE_NAME: &str = "Malformed input or input contains unmappable characters";

/// The names that the C library has for a character set, and the name of
/// the character set that the Java runtime starts with.
static CODESETS: &str = include_str!("native_codesets.txt");

/// The character set of the locale.
enum Native {
    Utf8,
    Ascii,
    Other(Box<NativeCharset>),
}

/// The character set of the locale. The locale is asked for once, and only
/// when there is something outside US-ASCII to handle.
fn native() -> &'static Native {
    static NATIVE: OnceLock<Native> = OnceLock::new();
    NATIVE.get_or_init(|| {
        if !cfg!(unix) {
            return Native::Utf8;
        }
        let variable = |name| std::env::var_os(name).filter(|value| !value.is_empty());
        // the first that is set names the locale of characters
        match ["LC_ALL", "LC_CTYPE", "LANG"]
            .into_iter()
            .find_map(variable)
        {
            None => Native::Ascii,
            Some(name) if name == "C" || name == "POSIX" => Native::Ascii,
            // the C library knows whether the locale is installed and which
            // character set it has
            Some(name) => match character_map(&name) {
                Some(codeset) => of_codeset(&codeset),
                None => without_utility(&name, codeset_in_locale_path(&name)),
            },
        }
    })
}

/// The name of the character set of the locale `locale`, from the utility
/// `locale` of the C library (`nl_langinfo(CODESET)`, which the Java
/// runtime asks). The utility warns if it cannot set a category of the
/// locale; the runtime, which sets all at once, is then in the locale `C`.
///
/// The utility does not always see what the runtime sees: Ubuntu 26.04
/// confines `/usr/bin/locale` with an AppArmor profile
/// (`/etc/apparmor.d/locale`) that lets it read the locales of the system
/// and no directory of `LOCPATH` elsewhere, so it says "No such file or
/// directory" of a locale that the runtime, which is not confined, finds.
/// The locale is then read from `LOCPATH` as the C library of the runtime
/// reads it.
fn character_map(locale: &std::ffi::OsStr) -> Option<String> {
    let output = std::process::Command::new("locale")
        .arg("charmap")
        .output()
        .ok()?;
    // "locale: Cannot set LC_CTYPE to default locale: ..."
    if String::from_utf8_lossy(&output.stderr).contains("Cannot set LC_") {
        return Some(codeset_in_locale_path(locale).unwrap_or_else(|| "US-ASCII".to_string()));
    }
    Some(String::from_utf8_lossy(&output.stdout).trim().to_string())
}

/// The character set of the locale `locale` where the utility `locale`
/// cannot be run (it is looked up through `PATH`): that of the locale in
/// `LOCPATH` (`in_locale_path`) if it is there, else UTF-8 if the locale is
/// named so. Any other locale is taken for one of US-ASCII, in which the
/// tools write no file and delete no file that has a name outside US-ASCII:
/// the runtime, in the character set that could not be found, may do more,
/// never something else.
fn without_utility(locale: &OsStr, in_locale_path: Option<String>) -> Native {
    if let Some(codeset) = in_locale_path {
        return of_codeset(&codeset);
    }
    let name = locale.to_string_lossy().to_ascii_lowercase();
    let codeset = name.split_once('.').map(|(_, codeset)| codeset);
    match codeset.map(|codeset| codeset.split('@').next().unwrap_or(codeset)) {
        Some("utf-8" | "utf8") => Native::Utf8,
        _ => Native::Ascii,
    }
}

/// The character set of the locale `locale` if a directory of `LOCPATH`
/// holds it under that name.
fn codeset_in_locale_path(locale: &std::ffi::OsStr) -> Option<String> {
    let path = std::env::var_os("LOCPATH")?;
    std::env::split_paths(&path)
        .filter(|directory| !directory.as_os_str().is_empty())
        .find_map(|directory| {
            let locale = directory.join(locale);
            // the runtime sets every category: one that is missing fails
            let complete = CATEGORIES
                .iter()
                .all(|category| locale.join(category).is_file() || locale.join(category).is_dir());
            let ctype = std::fs::read(locale.join("LC_CTYPE")).ok()?;
            complete.then(|| codeset_of_ctype(&ctype)).flatten()
        })
}

/// The files of a locale of the GNU C library (`LC_MESSAGES` is a directory).
const CATEGORIES: [&str; 12] = [
    "LC_ADDRESS",
    "LC_COLLATE",
    "LC_CTYPE",
    "LC_IDENTIFICATION",
    "LC_MEASUREMENT",
    "LC_MESSAGES",
    "LC_MONETARY",
    "LC_NAME",
    "LC_NUMERIC",
    "LC_PAPER",
    "LC_TELEPHONE",
    "LC_TIME",
];

/// The name of the character set in the file `LC_CTYPE` of a locale of the
/// GNU C library: the file starts with a magic number, the number of its
/// fields and the offset of each; the name is the text of field 14
/// (`_NL_CTYPE_CODESET_NAME` of `langinfo.h`).
fn codeset_of_ctype(file: &[u8]) -> Option<String> {
    const MAGIC: u32 = 0x2009_0720;
    const CODESET_NAME: usize = 14;
    let word = |index: usize| {
        let bytes = file.get(4 * index..4 * index + 4)?;
        Some(u32::from_ne_bytes(bytes.try_into().ok()?))
    };
    if word(0)? != MAGIC || usize::try_from(word(1)?).ok()? <= CODESET_NAME {
        return None;
    }
    let name = file.get(usize::try_from(word(2 + CODESET_NAME)?).ok()?..)?;
    let end = name.iter().position(|byte| *byte == 0)?;
    String::from_utf8(name[..end].to_vec()).ok()
}

/// Whether `name` is a name of US-ASCII in a C library.
fn is_ascii_name(name: &str) -> bool {
    ["ANSI_X3.4-1968", "US-ASCII", "ASCII", "646"].contains(&name)
}

/// The character set that the Java runtime starts with where the C library
/// names the character set of the locale `codeset`.
fn of_codeset(codeset: &str) -> Native {
    if is_ascii_name(codeset) {
        return Native::Ascii;
    }
    let mut known = CODESETS.lines().filter_map(|line| line.split_once(' '));
    known
        .find(|(name, _)| *name == codeset)
        .and_then(|(_, charset)| NativeCharset::of_name(charset))
        .map_or(Native::Utf8, |charset| Native::Other(Box::new(charset)))
}

/// An argument of the process as the Java runtime decodes it: what is not a
/// character of the character set of the locale is U+FFFD.
pub fn decode_argument(argument: &OsStr) -> String {
    decode(argument.as_encoded_bytes())
}

/// The string that the Java runtime makes of bytes of the operating system.
fn decode(bytes: &[u8]) -> String {
    if bytes.is_ascii() {
        return String::from_utf8_lossy(bytes).into_owned();
    }
    match native() {
        Native::Utf8 => String::from_utf8_lossy(bytes).into_owned(),
        Native::Ascii => decode_ascii(bytes),
        Native::Other(charset) => charset.decode(bytes),
    }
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

/// The bytes of the file name `name` for the operating system, if the Java
/// runtime can encode it.
fn encode_file_name(name: &str) -> Option<Vec<u8>> {
    if name.is_ascii() {
        return Some(name.into());
    }
    match native() {
        Native::Utf8 => Some(name.into()),
        Native::Ascii => None,
        Native::Other(charset) => charset.encode(name),
    }
}

/// Whether the Java runtime can encode `name` as a file name.
pub fn is_file_name(name: &str) -> bool {
    encode_file_name(name).is_some()
}

/// The bytes that the Java runtime writes for `text`: `?` for a character
/// that the character set of the locale does not have.
fn encode_lossy(text: &str) -> Vec<u8> {
    if text.is_ascii() {
        return text.into();
    }
    match native() {
        Native::Utf8 => text.into(),
        Native::Ascii => encode_ascii(text),
        Native::Other(charset) => charset.encode_lossy(text),
    }
}

fn encode_ascii(text: &str) -> Vec<u8> {
    let ascii = |character: char| {
        if character.is_ascii() {
            character as u8
        } else {
            b'?'
        }
    };
    text.chars().map(ascii).collect()
}

/// Make the parts of the tools that open files encode and decode their
/// names as the Java runtime does in the locale.
pub fn install() {
    fpp_core::set_native_paths(fpp_core::NativePaths {
        encode: encode_file_name,
        encode_lossy,
        decode,
    });
}

/// What the Java runtime writes to a standard stream for UTF-8 text that
/// comes in blocks, which may start or end inside a character.
#[derive(Default)]
pub struct Encoder {
    /// The bytes of a character that the last block did not end
    pending: Vec<u8>,
}

impl Encoder {
    /// The bytes to write for the next block, `text`.
    pub fn encode(&mut self, text: &[u8]) -> Vec<u8> {
        if self.pending.is_empty() && text.is_ascii() {
            return text.to_vec();
        }
        self.pending.extend_from_slice(text);
        let complete = match std::str::from_utf8(&self.pending) {
            Ok(_) => self.pending.len(),
            // an incomplete character at the end waits for the next block
            Err(error) if error.error_len().is_none() => error.valid_up_to(),
            Err(_) => self.pending.len(),
        };
        let rest = self.pending.split_off(complete);
        let text = String::from_utf8_lossy(&self.pending);
        let bytes = encode_lossy(&text);
        self.pending = rest;
        bytes
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_locale_that_cannot_be_asked_for_is_utf8_by_name_or_ascii() {
        let of = |locale: &str| without_utility(OsStr::new(locale), None);
        assert!(matches!(of("en_US.UTF-8"), Native::Utf8));
        assert!(matches!(of("en_US.utf8@euro"), Native::Utf8));
        assert!(matches!(of("en_US.ISO-8859-1"), Native::Ascii));
        assert!(matches!(of("de_DE"), Native::Ascii));
        let found = Some("UTF-8".to_string());
        assert!(matches!(
            without_utility(OsStr::new("de_DE"), found),
            Native::Utf8
        ));
    }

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
        assert_eq!(encode_ascii(text), b"caf? ? ??\n");
    }

    #[test]
    fn a_block_that_ends_inside_a_character_waits_for_the_next() {
        let mut encoder = Encoder::default();
        assert_eq!(encoder.encode(b"a\xE3\x81"), b"a");
        assert_eq!(encoder.pending, b"\xE3\x81");
        encoder.pending.clear();
        assert_eq!(encoder.encode(b"plain"), b"plain");
    }

    #[test]
    fn the_character_set_is_read_from_the_ctype_file_of_a_locale() {
        // magic number, 15 fields, the offsets of fields 0 to 14, the name
        let mut file = Vec::new();
        for word in [0x2009_0720_u32, 15].into_iter().chain([68; 15]) {
            file.extend(word.to_ne_bytes());
        }
        file.extend(b"EUC-JP\0");
        assert_eq!(codeset_of_ctype(&file).as_deref(), Some("EUC-JP"));
        assert_eq!(codeset_of_ctype(&file[..70]), None);
        assert_eq!(codeset_of_ctype(&file[4..]), None);
        assert_eq!(codeset_of_ctype(b""), None);
    }

    #[test]
    fn the_names_of_ascii_are_those_of_the_c_libraries() {
        assert!(is_ascii_name("ANSI_X3.4-1968"));
        assert!(is_ascii_name("US-ASCII"));
        assert!(!is_ascii_name("UTF-8"));
        assert!(!is_ascii_name("ISO-8859-1"));
    }

    #[test]
    fn the_character_sets_of_the_c_library_are_those_of_the_runtime() {
        assert!(matches!(of_codeset("ANSI_X3.4-1968"), Native::Ascii));
        assert!(matches!(of_codeset("UTF-8"), Native::Utf8));
        // a character set that the runtime does not have
        assert!(matches!(of_codeset("ARMSCII-8"), Native::Utf8));
        let Native::Other(latin1) = of_codeset("ISO-8859-1") else {
            panic!("ISO-8859-1 is a character set of the runtime");
        };
        assert_eq!(latin1.decode(b"caf\xE9"), "caf\u{E9}");
        assert_eq!(latin1.encode("caf\u{E9}"), Some(b"caf\xE9".to_vec()));
        assert_eq!(latin1.encode("\u{65E5}"), None);
        assert_eq!(latin1.encode_lossy("caf\u{E9} \u{65E5}"), b"caf\xE9 ?");
        let Native::Other(euc_jp) = of_codeset("EUC-JP") else {
            panic!("EUC-JP is a character set of the runtime");
        };
        assert_eq!(euc_jp.encode_lossy("caf\u{E9} \u{65E5}"), b"caf? \xC6\xFC");
        for line in CODESETS.lines() {
            let (codeset, _) = line.split_once(' ').expect("two names");
            assert!(matches!(of_codeset(codeset), Native::Other(_)), "{codeset}");
        }
    }
}
