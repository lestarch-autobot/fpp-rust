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
//! That is the runtime on Linux, where the expected output of the tests is
//! generated. On macOS the runtime differs (`scripts/macos-streams.sh`
//! records it, `fpp/tests/macos-streams` is the record, and
//! `scripts/differential-locales.py --system` compares the tools there):
//!
//! - arguments and file names are UTF-8 in every locale, so no file name is
//!   refused; only the standard streams have the character set of the
//!   locale;
//! - which character set that is follows the settings of the user too:
//!   `Locale::codeset`;
//! - in a locale of a character set of more than one byte the streams are
//!   UTF-8, and so in every other that the runtime has no character set
//!   for: [`MACOS_CODESETS`] has each character set of macOS.
//!
//! The C library of macOS writes `ISO8859-N` for `ISO-8859-N`; its other
//! names that differ from those of the GNU C library are not recorded, and
//! the tools write UTF-8 in such a locale.
//!
//! The locale also has a language, by whose rules the runtime converts
//! text to upper and lower case where the reference names no locale
//! (`fpp_core::to_upper_case`): [`case_language`].
//!
//! Provenance: written from the documented behaviour of the Java runtime
//! (the system properties above, `java.lang.String`, `java.nio.file.Path`)
//! and from what a running JVM does in locales made with `localedef`.

use crate::locale::Locale;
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

/// The character set in which the runtime writes to the standard streams.
/// The locale is asked for once, and only when there is something outside
/// US-ASCII to handle.
fn streams() -> &'static Native {
    static NATIVE: OnceLock<Native> = OnceLock::new();
    NATIVE.get_or_init(|| {
        if !cfg!(unix) {
            return Native::Utf8;
        }
        match Locale::of_process().codeset() {
            Some(codeset) => of_codeset(&codeset, cfg!(target_os = "macos")),
            None => Native::Ascii,
        }
    })
}

/// The character set in which the runtime decodes the arguments of the
/// process and encodes and decodes file names: that of the standard
/// streams, but on macOS UTF-8 in every locale.
fn paths() -> &'static Native {
    if cfg!(target_os = "macos") {
        &Native::Utf8
    } else {
        streams()
    }
}

/// Whether `name` is a name of US-ASCII in a C library.
fn is_ascii_name(name: &str) -> bool {
    ["ANSI_X3.4-1968", "US-ASCII", "ASCII", "646"].contains(&name)
}

/// Every character set of the locales of macOS 26 (`locale -a`), by the
/// name that its C library has for it (`locale charmap`), and the
/// character set in which the Java runtime writes the standard streams in
/// such a locale. Measured, a locale of each
/// (`fpp/tests/macos-streams`): the runtime has the name of the C library
/// in its property `stdout.encoding`, and writes UTF-8 where it has no
/// character set for that name, as for `GBK` and `SJIS`.
static MACOS_CODESETS: &str = include_str!("macos_codesets.txt");

/// The character set of the streams of the runtime on macOS for the name
/// `codeset` of the C library, or `None` for a name that is not in
/// [`MACOS_CODESETS`]: a character set that macOS 26 does not have.
fn of_macos(codeset: &str) -> Option<Native> {
    let mut listed = MACOS_CODESETS
        .lines()
        .filter_map(|line| line.split_once(' '));
    let (_, charset) = listed.find(|(name, _)| *name == codeset)?;
    Some(match charset {
        "UTF-8" => Native::Utf8,
        "US-ASCII" => Native::Ascii,
        charset => Native::Other(Box::new(NativeCharset::of_name(charset)?)),
    })
}

/// The character set of the streams for a name of the C library of macOS
/// that is not listed. Every listed name that the runtime has no character
/// set for is UTF-8 (13 of 13), so this is too; it is not measured, and
/// `scripts/macos-streams.sh` fails on a system that has such a name.
fn of_unlisted_on_macos() -> Native {
    Native::Utf8
}

/// The character set that the Java runtime starts with where the C library
/// names the character set of the locale `codeset`, on macOS or on Linux.
fn of_codeset(codeset: &str, macos: bool) -> Native {
    if macos {
        return of_macos(codeset).unwrap_or_else(of_unlisted_on_macos);
    }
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
    match paths() {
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
    match paths() {
        Native::Utf8 => Some(name.into()),
        Native::Ascii => None,
        Native::Other(charset) => charset.encode(name),
    }
}

/// Whether the Java runtime can encode `name` as a file name.
pub fn is_file_name(name: &str) -> bool {
    encode_file_name(name).is_some()
}

/// The bytes that the Java runtime writes to a standard stream for
/// `text`: `?` for a character that the character set of the locale does
/// not have.
fn encode_lossy(text: &str) -> Vec<u8> {
    encode_lossy_in(streams, text)
}

/// The bytes of the file name `name` for the operating system, `?` for a
/// character that the Java runtime cannot encode (`java.io.File`).
fn encode_file_name_lossy(name: &str) -> Vec<u8> {
    encode_lossy_in(paths, name)
}

/// `text` in the character set that `native` gives, which is asked for
/// only if `text` is not of US-ASCII alone: every character set of a
/// locale has US-ASCII as it is, and finding the locale reads its files.
fn encode_lossy_in(native: fn() -> &'static Native, text: &str) -> Vec<u8> {
    if text.is_ascii() {
        return text.into();
    }
    native().encode_lossy(text)
}

impl Native {
    /// `text` in the character set, `?` for a character that it does not
    /// have.
    fn encode_lossy(&self, text: &str) -> Vec<u8> {
        match self {
            Native::Utf8 => text.into(),
            Native::Ascii => encode_ascii(text),
            Native::Other(charset) => charset.encode_lossy(text),
        }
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
/// names as the Java runtime does in the locale, and those that convert
/// case convert as it does in the language of the locale.
pub fn install() {
    fpp_core::set_case_language(|| Locale::of_process().case_language());
    fpp_core::set_native_paths(fpp_core::NativePaths {
        encode: encode_file_name,
        encode_lossy: encode_file_name_lossy,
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
    fn the_names_of_ascii_are_those_of_the_c_libraries() {
        assert!(is_ascii_name("ANSI_X3.4-1968"));
        assert!(is_ascii_name("US-ASCII"));
        assert!(!is_ascii_name("UTF-8"));
        assert!(!is_ascii_name("ISO-8859-1"));
    }

    #[test]
    fn the_character_sets_of_the_c_library_are_those_of_the_runtime() {
        assert!(matches!(of_codeset("ANSI_X3.4-1968", false), Native::Ascii));
        assert!(matches!(of_codeset("UTF-8", false), Native::Utf8));
        // a character set that the runtime does not have
        assert!(matches!(of_codeset("ARMSCII-8", false), Native::Utf8));
        let Native::Other(latin1) = of_codeset("ISO-8859-1", false) else {
            panic!("ISO-8859-1 is a character set of the runtime");
        };
        assert_eq!(latin1.decode(b"caf\xE9"), "caf\u{E9}");
        assert_eq!(latin1.encode("caf\u{E9}"), Some(b"caf\xE9".to_vec()));
        assert_eq!(latin1.encode("\u{65E5}"), None);
        assert_eq!(latin1.encode_lossy("caf\u{E9} \u{65E5}"), b"caf\xE9 ?");
        let Native::Other(euc_jp) = of_codeset("EUC-JP", false) else {
            panic!("EUC-JP is a character set of the runtime");
        };
        assert_eq!(euc_jp.encode_lossy("caf\u{E9} \u{65E5}"), b"caf? \xC6\xFC");
        for line in CODESETS.lines() {
            let (codeset, _) = line.split_once(' ').expect("two names");
            assert!(
                matches!(of_codeset(codeset, false), Native::Other(_)),
                "{codeset}"
            );
        }
    }

    fn names_all() -> impl Iterator<Item = &'static str> {
        MACOS_CODESETS
            .lines()
            .map(|line| line.split_once(' ').unwrap().0)
    }

    /// Every case of the record of the runtime on macOS
    /// (`fpp/tests/macos-streams`): what the tools write in the character
    /// set that the runtime names (`stdout.encoding`) is what the runtime
    /// wrote (`written`).
    #[test]
    fn the_bytes_written_on_macos_are_those_of_the_record() {
        let record = include_str!("../tests/macos-streams/record.txt");
        let field = |line: &'static str, name: &str| -> &'static str {
            let value = line.split_once(name).expect(name).1;
            value.split(' ').next().unwrap()
        };
        let (mut cases, mut names) = (0, std::collections::BTreeSet::new());
        for line in record.lines().filter(|line| line.contains(" | env '")) {
            let name = field(line, "stdout.encoding=");
            let written = of_codeset(name, true).encode_lossy("\u{E9}|\u{3042}|\u{FFFD}");
            let written: String = written.iter().map(|byte| format!("{byte:02x}")).collect();
            assert_eq!(written, field(line, " written="), "{line}");
            // a later record has more characters
            if line.contains(" sample=") {
                let sample = "\u{20AC}|\u{44F}|\u{4E2D}|\u{D55C}|\u{131}|\u{3B1}";
                let written = of_codeset(name, true).encode_lossy(sample);
                let written: String = written.iter().map(|byte| format!("{byte:02x}")).collect();
                assert_eq!(written, field(line, " sample="), "{line}");
            }
            names.insert(name);
            cases += 1;
        }
        assert!(cases == 2596 && names.len() == 29, "{cases} {names:?}");
        // every character set of the record is listed, and every listed
        // one is in the record and is one that the tools have
        let listed = MACOS_CODESETS
            .lines()
            .map(|line| line.split_once(' ').unwrap().0);
        assert_eq!(
            listed.collect::<Vec<_>>(),
            names.into_iter().collect::<Vec<_>>()
        );
        assert!(names_all().all(|name| of_macos(name).is_some()));
        // a name that is not listed is a case of its own
        assert!(of_macos("EBCDIC").is_none() && of_macos("ISO-8859-1").is_none());
        assert!(matches!(of_codeset("EBCDIC", true), Native::Utf8));
        // on Linux the runtime has these character sets
        assert!(matches!(of_codeset("GBK", false), Native::Other(_)));
    }
}
