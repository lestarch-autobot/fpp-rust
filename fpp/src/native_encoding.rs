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
//! generated. On macOS the runtime differs in two things
//! (`scripts/differential-locales.py --system` compares the tools there in
//! the locales `C`, none, `en_US.UTF-8` and `en_US.ISO8859-1`):
//!
//! - arguments and file names are UTF-8 in every locale, so no file name is
//!   refused; only the standard streams have the character set of the
//!   locale;
//! - where no variable names a locale, the standard streams are UTF-8.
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

use crate::locale_archive;
use fpp_xml_fpp_writer::xml::native_charset::NativeCharset;
use std::ffi::{OsStr, OsString};
use std::path::PathBuf;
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
        let variable = |name| std::env::var_os(name).filter(|value| !value.is_empty());
        // the first that is set names the locale of characters
        let locale = ["LC_ALL", "LC_CTYPE", "LANG"]
            .into_iter()
            .find_map(variable);
        of_locale(locale.as_deref(), cfg!(target_os = "macos"), character_map)
    })
}

/// The character set of the standard streams in the locale named `locale`
/// (`None`: no variable names one), on macOS or not. `character_map` asks
/// the C library for the character set of a locale that is not `C`.
fn of_locale(
    locale: Option<&OsStr>,
    macos: bool,
    character_map: impl FnOnce(&OsStr) -> String,
) -> Native {
    match locale {
        // the runtime on macOS takes the locale from the settings of the
        // user then, and with it UTF-8
        None if macos => Native::Utf8,
        None => Native::Ascii,
        Some(name) if name == "C" || name == "POSIX" => Native::Ascii,
        // the C library knows whether the locale is installed and which
        // character set it has
        Some(name) => of_codeset(&character_map(name)),
    }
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

/// The utility of the C library that prints facts about the locale, by its
/// path: a program of that name elsewhere on `PATH` is not the C library.
const LOCALE_UTILITY: &str = "/usr/bin/locale";

/// The name of the character set of the locale, whose category of
/// characters is named `locale`: `nl_langinfo(CODESET)` after
/// `setlocale(LC_ALL, "")`, which is what the Java runtime asks. The
/// runtime sets all categories at once, so if one of them names a locale
/// that is not installed, none is set and the character set is US-ASCII.
///
/// The utility `locale` of the C library answers for it and warns about
/// the categories that it cannot set. It does not always see what the
/// runtime sees: Ubuntu 26.04 confines `/usr/bin/locale` with an AppArmor
/// profile (`/etc/apparmor.d/locale`) that lets it read the locales of the
/// system and no directory of `LOCPATH` elsewhere, so it says "No such
/// file or directory" of a locale that the runtime, which is not confined,
/// finds. So when it warns and `LOCPATH` is set, and when it cannot be
/// run, the locales are looked for as the C library looks for them.
fn character_map(locale: &OsStr) -> String {
    // as for the C library, an empty `LOCPATH` is none
    let path = std::env::var_os("LOCPATH").filter(|path| !path.is_empty());
    character_map_of(ask_utility(), path.is_some(), || {
        Installed::of_system(path.as_deref()).codeset(locale, |name| std::env::var_os(name))
    })
}

/// What the utility `locale` says of the locale of the environment, if it
/// can be run.
fn ask_utility() -> Option<Answer> {
    let output = std::process::Command::new(LOCALE_UTILITY)
        .arg("charmap")
        .output()
        .ok()?;
    Some(Answer {
        charmap: String::from_utf8_lossy(&output.stdout).trim().to_string(),
        // "locale: Cannot set LC_CTYPE to default locale: ..."
        warns: String::from_utf8_lossy(&output.stderr).contains("Cannot set LC_"),
    })
}

/// What the utility `locale` said.
struct Answer {
    /// The name of the character set
    charmap: String,
    /// Whether it warned that it cannot set a category
    warns: bool,
}

/// The name of the character set of the locale, from the answer of the
/// utility (`None`: it cannot be run) and, where that does not decide,
/// from the locales that are installed (`installed`: `None` if one of the
/// categories names a locale that is not). A locale that the C library
/// does not find is not set, whatever its name says: the character set is
/// then US-ASCII, as it is for the runtime.
fn character_map_of(
    answer: Option<Answer>,
    has_locale_path: bool,
    installed: impl FnOnce() -> Option<String>,
) -> String {
    match answer {
        Some(Answer {
            charmap,
            warns: false,
        }) => charmap,
        Some(_) if !has_locale_path => "US-ASCII".to_string(),
        Some(_) | None => installed().unwrap_or_else(|| "US-ASCII".to_string()),
    }
}

/// The archive of locales of the C library.
const LOCALE_ARCHIVE: &str = "/usr/lib/locale/locale-archive";

/// The directory of locales of the C library.
const LOCALE_DIRECTORY: &str = "/usr/lib/locale";

/// Where the C library finds the locales: with `LOCPATH`, in its
/// directories and then in the directory of the system, and not in the
/// archive; without, in the archive and then in the directory of the
/// system.
///
/// Not followed: the aliases of `locale.alias` of the C library, and a
/// locale whose name the C library completes otherwise than by the short
/// form of the character set ([`directory_names`]). Such a locale is not
/// found, and the character set is US-ASCII.
struct Installed {
    directories: Vec<PathBuf>,
    archive: Option<Vec<u8>>,
}

impl Installed {
    /// The locales of the system, with the value of `LOCPATH`.
    fn of_system(locale_path: Option<&OsStr>) -> Installed {
        Installed {
            directories: locale_directories(locale_path.unwrap_or_default()),
            archive: match locale_path {
                Some(_) => None,
                None => std::fs::read(LOCALE_ARCHIVE).ok(),
            },
        }
    }

    /// The file `LC_CTYPE` of the locale `name` in the archive.
    fn ctype_in_archive(&self, name: &OsStr) -> Option<&[u8]> {
        let names = directory_names(name);
        let names: Vec<&[u8]> = names.iter().map(|name| name.as_encoded_bytes()).collect();
        locale_archive::ctype(self.archive.as_deref()?, &names)
    }

    /// Whether the C library finds `category` of the locale `name`.
    fn has(&self, name: &OsStr, category: &str) -> bool {
        self.ctype_in_archive(name).is_some()
            || category_file(&self.directories, name, category).is_some()
    }

    /// The character set of the locale if every category of it is `C` or
    /// is installed; `locale` names the category of characters, and
    /// `variable` gives the value of an environment variable.
    fn codeset(
        &self,
        locale: &OsStr,
        variable: impl Fn(&str) -> Option<OsString>,
    ) -> Option<String> {
        let variable = |name: &str| variable(name).filter(|value| !value.is_empty());
        let is_c = |name: &OsStr| name == "C" || name == "POSIX";
        // the runtime sets every category: one that is missing fails
        let complete = CATEGORIES.iter().all(|category| {
            let name = variable("LC_ALL")
                .or_else(|| variable(category))
                .or_else(|| variable("LANG"));
            name.is_none_or(|name| is_c(&name) || self.has(&name, category))
        });
        if !complete {
            return None;
        }
        match self.ctype_in_archive(locale) {
            Some(ctype) => codeset_of_ctype(ctype),
            None => {
                let file = category_file(&self.directories, locale, "LC_CTYPE")?;
                codeset_of_ctype(&std::fs::read(file).ok()?)
            }
        }
    }
}

/// Where the C library looks for the directory of a locale: the
/// directories of `LOCPATH`, then its own.
fn locale_directories(path: &OsStr) -> Vec<PathBuf> {
    std::env::split_paths(path)
        .filter(|directory| !directory.as_os_str().is_empty())
        .chain([PathBuf::from(LOCALE_DIRECTORY)])
        .collect()
}

/// The names under which the C library looks for the directory of the
/// locale `name`: as it is, and with the character set in the short form
/// (`en_US.ISO-8859-1`: `en_US.iso88591`).
fn directory_names(name: &OsStr) -> Vec<OsString> {
    let mut names = vec![name.to_os_string()];
    if let Some((language, codeset)) = name.to_str().and_then(|name| name.split_once('.')) {
        let (codeset, modifier) = codeset
            .split_once('@')
            .map_or((codeset, None), |(c, m)| (c, Some(m)));
        let mut short: String = codeset
            .chars()
            .filter(char::is_ascii_alphanumeric)
            .map(|c| c.to_ascii_lowercase())
            .collect();
        if short.chars().all(|c| c.is_ascii_digit()) {
            short.insert_str(0, "iso");
        }
        let modifier = modifier.map(|m| format!("@{m}")).unwrap_or_default();
        names.push(format!("{language}.{short}{modifier}").into());
    }
    names
}

/// The file (for `LC_MESSAGES`, the directory) of `category` of the locale
/// `name`, if a directory of locales holds it.
fn category_file(directories: &[PathBuf], name: &OsStr, category: &str) -> Option<PathBuf> {
    let names = directory_names(name);
    directories
        .iter()
        .flat_map(|directory| {
            names
                .iter()
                .map(move |name| directory.join(name).join(category))
        })
        .find(|file| file.exists())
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
    // the C library of macOS writes ISO8859-1 for ISO-8859-1
    let codeset = match codeset.strip_prefix("ISO8859-") {
        Some(part) => format!("ISO-8859-{part}"),
        None => codeset.to_string(),
    };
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
    encode_lossy_in(streams(), text)
}

/// The bytes of the file name `name` for the operating system, `?` for a
/// character that the Java runtime cannot encode (`java.io.File`).
fn encode_file_name_lossy(name: &str) -> Vec<u8> {
    encode_lossy_in(paths(), name)
}

fn encode_lossy_in(native: &Native, text: &str) -> Vec<u8> {
    if text.is_ascii() {
        return text.into();
    }
    match native {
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

/// The aliases of locales of the GNU C library (`turkish` is
/// `tr_TR.ISO-8859-9`).
const LOCALE_ALIASES: &str = "/usr/share/locale/locale.alias";

/// The name of the locale that `name` is an alias of in the file `aliases`
/// (`tr_TR.ISO-8859-9` of `turkish`), or `name`.
fn without_alias<'a>(name: &'a str, aliases: &'a str) -> &'a str {
    aliases
        .lines()
        .filter_map(|line| line.split_once(char::is_whitespace))
        .find(|(alias, _)| *alias == name)
        .map_or(name, |(_, locale)| locale.trim())
}

/// The language of the locale `name` (`tr` of `tr_TR.UTF-8` and of `TR`),
/// as the Java runtime reads it from the name that the C library gives the
/// locale.
fn language_of_locale(name: &str) -> String {
    let end = name.find(['_', '.', '@']).unwrap_or(name.len());
    name[..end].to_ascii_lowercase()
}

/// Whether the C library can set the locale of the environment. The Java
/// runtime sets every category at once (`setlocale(LC_ALL, "")`) and is in
/// the locale `C` if one of them fails, a category that no conversion looks
/// at (`LC_TIME`) included. The utility `locale` says so; where it does not
/// decide (see [`character_map`]), the directories of locales do.
fn locale_is_installed(aliases: &str) -> bool {
    let _ = aliases;
    let in_directories = || {
        let variable = |name| std::env::var_os(name).filter(|value| !value.is_empty());
        let path = variable("LOCPATH");
        ["LC_ALL", "LC_CTYPE", "LANG"]
            .into_iter()
            .find_map(variable)
            .is_some_and(|name| {
                Installed::of_system(path.as_deref())
                    .codeset(&name, |name| std::env::var_os(name))
                    .is_some()
            })
    };
    match ask_utility() {
        Some(Answer { warns: false, .. }) => true,
        Some(_) if std::env::var_os("LOCPATH").is_none() => false,
        _ => in_directories(),
    }
}

/// The rules of upper and lower case of the default locale of the Java
/// runtime (`user.language`): on Linux the language of the locale of
/// messages, if the C library can set the locale of the environment.
///
/// On macOS the runtime takes the language from the settings of the user
/// and not from the environment; they are not read, and the rules are
/// those of the root locale, which is what the runtime has wherever the
/// language of the user is not Turkish, Azerbaijani or Lithuanian
/// (`scripts/differential-locales.py --system` compares the tools there
/// with `LC_ALL` and `LANG` naming a Turkish and a Lithuanian locale).
fn case_language() -> fpp_core::CaseLanguage {
    use fpp_core::CaseLanguage;
    if !cfg!(unix) || cfg!(target_os = "macos") {
        return CaseLanguage::Root;
    }
    let variable = |name| std::env::var_os(name).filter(|value| !value.is_empty());
    // the first that is set names the locale of messages
    let Some(name) = ["LC_ALL", "LC_MESSAGES", "LANG"]
        .into_iter()
        .find_map(variable)
    else {
        return CaseLanguage::Root;
    };
    let aliases = std::fs::read_to_string(LOCALE_ALIASES).unwrap_or_default();
    let language = language_of_locale(without_alias(&name.to_string_lossy(), &aliases));
    match CaseLanguage::of_code(&language) {
        CaseLanguage::Root => CaseLanguage::Root,
        language if locale_is_installed(&aliases) => language,
        _ => CaseLanguage::Root,
    }
}

/// Make the parts of the tools that open files encode and decode their
/// names as the Java runtime does in the locale, and those that convert
/// case convert as it does in the language of the locale.
pub fn install() {
    fpp_core::set_case_language(case_language);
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
    fn the_streams_of_macos_have_utf8_where_no_locale_is_named() {
        let asked = |_: &OsStr| -> String { panic!("the C library is not asked") };
        assert!(matches!(of_locale(None, true, asked), Native::Utf8));
        assert!(matches!(of_locale(None, false, asked), Native::Ascii));
        for macos in [true, false] {
            let c = Some(OsStr::new("C"));
            assert!(matches!(of_locale(c, macos, asked), Native::Ascii));
            let latin1 = Some(OsStr::new("en_US.ISO8859-1"));
            let native = of_locale(latin1, macos, |_| "ISO8859-1".to_string());
            let Native::Other(charset) = native else {
                panic!("ISO8859-1 is ISO-8859-1")
            };
            assert_eq!(charset.encode_lossy("caf\u{E9} \u{65E5}"), b"caf\xE9 ?");
        }
    }

    #[test]
    fn without_the_utility_the_installed_locales_decide() {
        let latin1 = || Some("ISO-8859-1".to_string());
        // the utility is missing: the locale is installed, or it is not
        assert_eq!(character_map_of(None, false, latin1), "ISO-8859-1");
        assert_eq!(character_map_of(None, false, || None), "US-ASCII");
        assert_eq!(character_map_of(None, true, || None), "US-ASCII");
        assert!(matches!(
            of_codeset(&character_map_of(None, false, || None)),
            Native::Ascii
        ));
        // the utility answers
        let answer = |warns| {
            Some(Answer {
                charmap: "EUC-JP".to_string(),
                warns,
            })
        };
        assert_eq!(character_map_of(answer(false), true, latin1), "EUC-JP");
        // it cannot set a category: none is set, unless it only could not
        // read the directories of `LOCPATH`
        assert_eq!(character_map_of(answer(true), false, latin1), "US-ASCII");
        assert_eq!(character_map_of(answer(true), true, latin1), "ISO-8859-1");
        assert_eq!(character_map_of(answer(true), true, || None), "US-ASCII");
    }

    /// A file `LC_CTYPE` that names the character set `codeset`.
    fn ctype_file(codeset: &str) -> Vec<u8> {
        let mut file = Vec::new();
        for word in [0x2009_0720_u32, 15].into_iter().chain([68; 15]) {
            file.extend(word.to_ne_bytes());
        }
        file.extend(codeset.as_bytes());
        file.push(0);
        file
    }

    /// A directory of locales with the locale `name`, complete.
    fn locale_directory(test: &str, name: &str, codeset: &str) -> PathBuf {
        let directory =
            std::env::temp_dir().join(format!("fpp-locale-{test}-{}", std::process::id()));
        let locale = directory.join(name);
        std::fs::create_dir_all(locale.join("LC_MESSAGES")).unwrap();
        for category in CATEGORIES.iter().filter(|name| **name != "LC_MESSAGES") {
            std::fs::write(locale.join(category), b"").unwrap();
        }
        std::fs::write(locale.join("LC_CTYPE"), ctype_file(codeset)).unwrap();
        directory
    }

    fn codeset_with(installed: &Installed, variables: &[(&str, &str)]) -> Option<String> {
        let variable = |name: &str| {
            let value = variables.iter().find(|(n, _)| *n == name);
            value
                .map(|(_, value)| OsString::from(value))
                .filter(|value| !value.is_empty())
        };
        let locale = ["LC_ALL", "LC_CTYPE", "LANG"]
            .into_iter()
            .find_map(variable)?;
        installed.codeset(&locale, variable)
    }

    #[test]
    fn a_locale_with_a_missing_category_is_not_in_the_directories() {
        let directory = locale_directory("missing", "en_US.iso88591", "ISO-8859-1");
        let installed = Installed {
            directories: vec![directory.clone()],
            archive: None,
        };
        let name = OsStr::new("en_US.ISO-8859-1");
        assert!(CATEGORIES.iter().all(|c| installed.has(name, c)));

        // the character set is that of LC_CTYPE, if every category is there
        let codeset = |variables: &[(&str, &str)]| codeset_with(&installed, variables);
        let all = [("LC_ALL", "en_US.ISO-8859-1")];
        assert_eq!(codeset(&all).as_deref(), Some("ISO-8859-1"));
        // a category in the C locale needs no file; an empty variable is unset
        let mixed = [
            ("LC_ALL", ""),
            ("LANG", "en_US.ISO-8859-1"),
            ("LC_TIME", "C"),
        ];
        assert_eq!(codeset(&mixed).as_deref(), Some("ISO-8859-1"));
        // a category of a locale that is nowhere fails the whole locale
        let other = [("LC_CTYPE", "en_US.ISO-8859-1"), ("LC_TIME", "xx_YY")];
        assert_eq!(codeset(&other), None);
        assert_eq!(
            locale_directories(OsStr::new("/a::/b")),
            ["/a", "/b", "/usr/lib/locale"].map(PathBuf::from)
        );

        std::fs::remove_file(directory.join("en_US.iso88591/LC_TIME")).unwrap();
        assert!(!installed.has(name, "LC_TIME"));
        assert_eq!(codeset(&all), None);
        assert!(!installed.has(OsStr::new("xx_YY"), "LC_CTYPE"));
        std::fs::remove_dir_all(directory).unwrap();
    }

    /// The locales, the environment and the character set, if one is set
    type Row<'a> = (&'a Installed, &'a [(&'a str, &'a str)], Option<&'a str>);

    /// The table of the seventh review: the runtime of the reference on a
    /// system that has `en_US.utf8` in the archive only and `C.utf8` in the
    /// directory of locales, with `/usr/bin/locale` not runnable.
    #[test]
    fn a_locale_that_is_not_installed_is_ascii_whatever_its_name() {
        let directory = locale_directory("table", "C.utf8", "UTF-8");
        let utf8 = ctype_file("UTF-8");
        let archive = locale_archive::archive_of(&[("en_US.utf8", &utf8)]);
        // `LOCPATH` unset: the archive, then the directory
        let unset = Installed {
            directories: vec![directory.clone()],
            archive: Some(archive),
        };
        // `LOCPATH` set: its directories and that of the system, no archive
        let set = Installed {
            directories: vec![PathBuf::from("/nonexistent"), directory.clone()],
            archive: None,
        };
        let utf8 = Some("UTF-8");
        let table: &[Row] = &[
            (&unset, &[("LC_ALL", "en_US.UTF-8")], utf8),
            (&unset, &[("LC_ALL", "en_US.utf8")], utf8),
            (&unset, &[("LC_ALL", "C.UTF-8")], utf8),
            (&unset, &[("LANG", "C.utf8")], utf8),
            (&set, &[("LC_ALL", "C.UTF-8")], utf8),
            // the archive is hidden by `LOCPATH`
            (&set, &[("LC_ALL", "en_US.UTF-8")], None),
            // not installed, named UTF-8
            (&unset, &[("LC_ALL", "de_DE.UTF-8")], None),
            (&unset, &[("LANG", "xx_YY.utf8")], None),
            (&unset, &[("LANG", "en_GB.UTF-8")], None),
            // one category that is not installed
            (
                &unset,
                &[("LANG", "en_US.UTF-8"), ("LC_MESSAGES", "xx_YY")],
                None,
            ),
            (
                &unset,
                &[("LANG", "C.UTF-8"), ("LC_TIME", "nope.UTF-8")],
                None,
            ),
            // ... unless LC_ALL names an installed one for all of them
            (
                &unset,
                &[("LC_ALL", "en_US.UTF-8"), ("LC_NUMERIC", "bogus")],
                utf8,
            ),
            // categories of two installed locales, archive and directory
            (
                &unset,
                &[("LANG", "C.UTF-8"), ("LC_TIME", "en_US.UTF-8")],
                utf8,
            ),
        ];
        for (installed, variables, expected) in table {
            let codeset = codeset_with(installed, variables);
            assert_eq!(codeset.as_deref(), *expected, "{variables:?}");
            let map = character_map_of(None, installed.archive.is_none(), || codeset);
            assert_eq!(map, expected.unwrap_or("US-ASCII"), "{variables:?}");
        }
        std::fs::remove_dir_all(directory).unwrap();
    }

    #[test]
    fn the_locales_of_the_system_are_the_archive_or_the_locale_path() {
        let unset = Installed::of_system(None);
        assert_eq!(unset.directories, [PathBuf::from("/usr/lib/locale")]);
        let set = Installed::of_system(Some(OsStr::new("/a")));
        assert_eq!(
            set.directories,
            ["/a", "/usr/lib/locale"].map(PathBuf::from)
        );
        assert!(set.archive.is_none());
        assert_eq!(codeset_with(&set, &[("LC_ALL", "xx_YY.UTF-8")]), None);
    }

    #[test]
    fn the_language_of_a_locale_is_the_start_of_its_name() {
        let aliases = "# comment\nturkish         tr_TR.ISO-8859-9\n";
        assert_eq!(
            language_of_locale(without_alias("tr_TR.UTF-8", aliases)),
            "tr"
        );
        assert_eq!(language_of_locale(without_alias("TR_tr", aliases)), "tr");
        assert_eq!(language_of_locale(without_alias("az", aliases)), "az");
        assert_eq!(language_of_locale(without_alias("lt@x", aliases)), "lt");
        assert_eq!(language_of_locale(without_alias("turkish", aliases)), "tr");
        assert_eq!(language_of_locale(without_alias("tr-TR", aliases)), "tr-tr");
        assert_eq!(language_of_locale(without_alias("_tr", aliases)), "");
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
