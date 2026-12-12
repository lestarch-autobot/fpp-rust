//! Which locales the GNU C library finds, and with which character set:
//! what `setlocale` does with the name of a locale, without calling it.
//!
//! The Java runtime sets the locale of the environment with the C library
//! and asks it for the character set. Calling the C library needs `unsafe`
//! code, and running its utility `locale` costs a process, so the lookup is
//! done here, as far as it depends on files alone:
//!
//! 1. A name with `/` is no locale. `C` and `POSIX` need no file (the
//!    caller knows them).
//! 2. Without `LOCPATH` the archive is asked first ([`super::archive`]):
//!    for the name, and for the name with its character set in the short
//!    form.
//! 3. A name that `locale.alias` knows (in any case of letters) stands for
//!    the locale that the file gives it; then the archive is asked again.
//! 4. The name is split in language, `_` territory, `.` character set and
//!    `@` modifier. The directory of the locale is looked for under the
//!    name and under each name with fewer of these parts, the modifier
//!    being dropped last, then the territory, then the character set (in
//!    the form given before the short form); for each such name, in each
//!    directory of `LOCPATH` and then in the directory of the system.
//! 5. In the directory a category is the file `LC_X`, or `LC_X/SYS_LC_X`
//!    where `LC_X` is a directory. A file that is not one of the category
//!    (too short, another magic number, a field outside the file) is
//!    passed over as if it were missing.
//! 6. If the name has a character set, the file found must be of that
//!    character set, else the category is not set. The C library compares
//!    the two names, in any case of letters, through the aliases of its
//!    converters: those it has built in for UTF-8 and US-ASCII (`UTF8`),
//!    and those of the files `gconv-modules` and `gconv-modules.d/*.conf`
//!    of its directory of converters (`LATIN5` is `ISO-8859-9`, `UJIS` is
//!    `EUC-JP`). Where these files are not found, or `GCONV_PATH` names
//!    others, a pair of names that differ and are not built in is
//!    [`Found::Unsure`], for the caller to ask the utility.
//!
//! Provenance: measured on the GNU C library 2.35, 2.39 and 2.44 with the
//! utility `locale` in directories made with `localedef` (which files it
//! opens, in which order, and which it accepts); the layout of the files is
//! that of the public header `langinfo.h`.
//! `scripts/differential-locale-lookup.py` compares the lookup with the
//! utility on generated directories, archives and names.

use super::archive;
use std::fs::File;
use std::io::{Read, Seek, SeekFrom};
use std::path::{Path, PathBuf};
use std::sync::OnceLock;

/// A category of a locale.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Category {
    /// The name of its variable and of its file
    pub name: &'static str,
    /// Its number in `locale.h`
    number: u32,
    /// The index of the field of its file that names the character set
    codeset: usize,
}

/// The categories that `setlocale(LC_ALL, "")` sets.
pub const CATEGORIES: [Category; 12] = [
    category("LC_CTYPE", 0, 14),
    category("LC_NUMERIC", 1, 5),
    category("LC_TIME", 2, 110),
    category("LC_COLLATE", 3, 18),
    category("LC_MONETARY", 4, 45),
    category("LC_MESSAGES", 5, 4),
    category("LC_PAPER", 7, 2),
    category("LC_NAME", 8, 6),
    category("LC_ADDRESS", 9, 12),
    category("LC_TELEPHONE", 10, 4),
    category("LC_MEASUREMENT", 11, 1),
    category("LC_IDENTIFICATION", 12, 15),
];

/// The category of characters, whose file names the character set of the
/// locale.
pub const CTYPE: Category = CATEGORIES[0];

const fn category(name: &'static str, number: u32, codeset: usize) -> Category {
    Category {
        name,
        number,
        codeset,
    }
}

impl Category {
    /// The magic number that starts the file of the category.
    fn magic(self) -> u32 {
        match self.number {
            0 => 0x2009_0720,
            3 => 0x2005_1014 ^ 3,
            number => 0x2003_1115 ^ number,
        }
    }
}

/// What the C library does with a category of a locale.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Found {
    /// It does not set it
    No,
    /// It sets it; the file is of the character set `codeset`
    Yes { codeset: String },
    /// The file is there, of the character set `codeset`, and the name asks
    /// for a character set of another name. They `agree` if they have the
    /// same short form, which is likely and not certain to decide.
    Unsure { codeset: String, agree: bool },
}

/// The name of the character set that the file of `category` in `file`
/// has, if the `size` bytes from `start` are such a file: a magic number,
/// the number of fields, the offset of each field.
pub fn codeset_of<R: Read + Seek>(
    file: &mut R,
    start: u64,
    size: u64,
    category: Category,
) -> Option<String> {
    let mut read = |offset: u64, length: usize| -> Option<Vec<u8>> {
        let end = offset.checked_add(length as u64)?;
        if end > size {
            return None;
        }
        file.seek(SeekFrom::Start(start.checked_add(offset)?))
            .ok()?;
        let mut bytes = vec![0; length];
        file.read_exact(&mut bytes).ok()?;
        Some(bytes)
    };
    let word = |bytes: &[u8], index: usize| {
        let word = bytes.get(4 * index..4 * index + 4)?;
        Some(u32::from_ne_bytes(word.try_into().ok()?))
    };
    // one read for the header and, of most files, the offsets too
    let mut header = read(0, size.min(START) as usize)?;
    let count = word(&header, 1)? as usize;
    if word(&header, 0)? != category.magic() || count <= category.codeset || count > MAX_FIELDS {
        return None;
    }
    let offsets = match header.len() >= 8 + 4 * count {
        true => header.split_off(8),
        false => read(8, 4 * count)?,
    };
    if (0..count).any(|index| word(&offsets, index).is_none_or(|offset| u64::from(offset) > size)) {
        return None;
    }
    let offset = u64::from(word(&offsets, category.codeset)?);
    let length = usize::try_from((size - offset).min(MAX_NAME)).ok()?;
    let name = read(offset, length)?;
    // a name that the end of the file cuts ends there: the C library maps
    // the file, and the bytes after its end are zero
    let end = name
        .iter()
        .position(|byte| *byte == 0)
        .unwrap_or(name.len());
    String::from_utf8(name[..end].to_vec()).ok()
}

/// As many bytes as the header and the offsets of most files have.
const START: u64 = 512;

/// More fields than any category has: a file that claims more is not read.
const MAX_FIELDS: usize = 4096;

/// More bytes than the name of a character set has.
const MAX_NAME: u64 = 64;

/// The locales of a system.
pub struct Locales {
    /// The directories of `LOCPATH`, then that of the system
    directories: Vec<PathBuf>,
    /// The archive, without `LOCPATH`
    archive: Option<archive::Archive<File>>,
    /// The text of `locale.alias`
    aliases: String,
    /// The directories where the converters of character sets may be
    charsets: Vec<PathBuf>,
    /// The lines of the files of aliases of character sets, once asked
    /// for; `None`: no directory has them
    charset_aliases: OnceLock<Option<String>>,
}

impl Locales {
    /// The locales in the directories of `locale_path` (the value of
    /// `LOCPATH`, if it is set and not empty) and in `directory`, that of
    /// the system, with the aliases of the file `aliases` and the
    /// converters of character sets of the first of `charsets` that has
    /// any.
    pub fn new(
        locale_path: Option<&str>,
        directory: &Path,
        aliases: &Path,
        charsets: &[PathBuf],
    ) -> Locales {
        let of_path = locale_path.unwrap_or_default().split(':');
        Locales {
            directories: of_path
                .filter(|directory| !directory.is_empty())
                .map(PathBuf::from)
                .chain([directory.to_path_buf()])
                .collect(),
            archive: match locale_path {
                Some(_) => None,
                None => File::open(directory.join(archive::FILE))
                    .ok()
                    .map(archive::Archive::new),
            },
            aliases: std::fs::read_to_string(aliases).unwrap_or_default(),
            charsets: charsets.to_vec(),
            charset_aliases: OnceLock::new(),
        }
    }

    /// Whether the C library takes the names `asked` and `codeset` for one
    /// character set; `None`: its files of aliases are not there to tell.
    fn is_same_codeset(&self, asked: &str, codeset: &str) -> Option<bool> {
        let (asked, codeset) = (&charset_name(asked), &charset_name(codeset));
        if asked == codeset {
            return Some(true);
        }
        if let (Some(one), Some(other)) = (built_in(asked), built_in(codeset)) {
            return Some(one == other);
        }
        let aliases = self.charset_aliases.get_or_init(|| {
            let directory = self.charsets.iter().find(|d| d.join(CHARSETS).is_file())?;
            let mut text = std::fs::read_to_string(directory.join(CHARSETS)).ok()?;
            let more = std::fs::read_dir(directory.join(MORE_CHARSETS)).ok();
            for file in more.into_iter().flatten().flatten() {
                if file.path().extension().is_some_and(|e| e == "conf") {
                    text.push('\n');
                    text.push_str(&std::fs::read_to_string(file.path()).ok()?);
                }
            }
            Some(text)
        });
        let aliases = aliases.as_deref()?;
        let of = |name: &str| match built_in(name) {
            Some(charset) => charset.to_string(),
            None => charset_of(name, aliases),
        };
        Some(of(asked) == of(codeset))
    }

    /// The locale that `name` is an alias of, or `name`.
    pub fn without_alias<'a>(&'a self, name: &'a str) -> &'a str {
        self.aliases
            .lines()
            .filter_map(|line| line.split_once(char::is_whitespace))
            .find(|(alias, _)| alias.eq_ignore_ascii_case(name))
            .map_or(name, |(_, locale)| locale.trim())
    }

    /// What the C library does with `category` of the locale `name`, which
    /// is not `C` nor `POSIX`.
    pub fn find(&self, name: &str, category: Category) -> Found {
        if name.contains('/') {
            return Found::No;
        }
        if let Some(found) = self.in_archive(name, category) {
            return found;
        }
        let name = self.without_alias(name);
        if let Some(found) = self.in_archive(name, category) {
            return found;
        }
        let parts = Parts::of(name);
        let Some(codeset) = parts.files().iter().find_map(|locale| {
            self.directories
                .iter()
                .find_map(|directory| codeset_of_file(&directory.join(locale), category))
        }) else {
            return Found::No;
        };
        match parts.codeset {
            None => Found::Yes { codeset },
            Some(asked) => match self.is_same_codeset(asked, &codeset) {
                Some(true) => Found::Yes { codeset },
                Some(false) => Found::No,
                None => Found::Unsure {
                    agree: short_form(asked) == short_form(&codeset),
                    codeset,
                },
            },
        }
    }

    /// `category` of the locale `name` in the archive, if it is there.
    fn in_archive(&self, name: &str, category: Category) -> Option<Found> {
        let archive = self.archive.as_ref()?;
        let parts = Parts::of(name);
        let short = parts.short.as_ref().map(|_| parts.file(ALL & !CODESET));
        let names = [Some(name.to_string()), short];
        names.into_iter().flatten().find_map(|name| {
            let (start, size) = archive.category(&name, category.number)?;
            let codeset = codeset_of(&mut *archive.file(), start, size, category)?;
            Some(Found::Yes { codeset })
        })
    }
}

/// The name of the character set in the file of `category` of the
/// directory `locale`.
fn codeset_of_file(locale: &Path, category: Category) -> Option<String> {
    let mut path = locale.join(category.name);
    if path.is_dir() {
        path.push(format!("SYS_{}", category.name));
    }
    let mut file = File::open(path).ok()?;
    let size = file.metadata().ok()?.len();
    codeset_of(&mut file, 0, size, category)
}

/// The file of the converters and aliases of character sets, in the
/// directory of the converters, and the directory of further such files.
const CHARSETS: &str = "gconv-modules";
const MORE_CHARSETS: &str = "gconv-modules.d";

/// The name of a character set as the C library compares it: in upper
/// case, without the characters that are not letters, digits or one of
/// `-_.,:` (`utf+8` is `UTF8`, and `UTF_8` is not).
fn charset_name(name: &str) -> String {
    let kept = |c: &char| c.is_ascii_alphanumeric() || "-_.,:".contains(*c);
    let name = name.chars().filter(kept);
    name.map(|c| c.to_ascii_uppercase()).collect()
}

/// The character set that the C library has `name` built in for (measured with the utility `locale`, glibc 2.35).
fn built_in(name: &str) -> Option<&'static str> {
    const UTF8: [&str; 4] = ["UTF-8", "UTF8", "ISO-IR-193", "OSF05010001"];
    const ASCII: [&str; 12] = [
        "ANSI_X3.4-1968",
        "ASCII",
        "US-ASCII",
        "ISO-IR-6",
        "ANSI_X3.4-1986",
        "ISO_646.IRV:1991",
        "ISO646-US",
        "US",
        "IBM367",
        "CP367",
        "CSASCII",
        "OSF00010020",
    ];
    let is_in = |names: &[&str]| names.contains(&name);
    match () {
        () if is_in(&UTF8) => Some(UTF8[0]),
        () if is_in(&ASCII) => Some(ASCII[0]),
        () => None,
    }
}

/// The character set that `name` is an alias of in the lines `aliases`
/// (`alias UJIS// EUC-JP//`), or `name`.
fn charset_of(name: &str, aliases: &str) -> String {
    let of = aliases.lines().find_map(|line| {
        let mut words = line.split_ascii_whitespace();
        let alias = words.next()? == "alias" && words.next()?.strip_suffix("//")? == name;
        alias.then(|| words.next()?.strip_suffix("//")).flatten()
    });
    of.map_or(name.to_string(), str::to_ascii_uppercase)
}

/// The short form of the name of a character set, which `localedef` gives
/// the directory of a locale: its letters, in lower case, and digits
/// (`utf8` of `UTF-8`), after `iso` if it has only digits.
fn short_form(codeset: &str) -> String {
    let short: String = codeset
        .chars()
        .filter(char::is_ascii_alphanumeric)
        .map(|c| c.to_ascii_lowercase())
        .collect();
    if short.chars().all(|c| c.is_ascii_digit()) {
        format!("iso{short}")
    } else {
        short
    }
}

/// The parts of the name of a locale. A part may be empty (`tr_TR.`): it
/// is a part, which no file is of. A name that starts with the mark of a
/// part (`_TR.utf8`) is a language as a whole.
struct Parts<'a> {
    language: &'a str,
    territory: Option<&'a str>,
    codeset: Option<&'a str>,
    /// The short form of the character set, if it is another name
    short: Option<String>,
    modifier: Option<&'a str>,
}

const MODIFIER: u8 = 8;
const TERRITORY: u8 = 4;
const CODESET: u8 = 2;
const SHORT: u8 = 1;
const ALL: u8 = MODIFIER | TERRITORY | CODESET | SHORT;

impl<'a> Parts<'a> {
    fn of(name: &'a str) -> Parts<'a> {
        // a name that does not start with a language has no parts
        if name.starts_with(['_', '.', '@']) {
            return Parts {
                language: name,
                territory: None,
                codeset: None,
                short: None,
                modifier: None,
            };
        }
        let (name, modifier) = name
            .split_once('@')
            .map_or((name, None), |(n, m)| (n, Some(m)));
        let (name, codeset) = name
            .split_once('.')
            .map_or((name, None), |(n, c)| (n, Some(c)));
        let (language, territory) = name
            .split_once('_')
            .map_or((name, None), |(l, t)| (l, Some(t)));
        Parts {
            language,
            territory,
            codeset,
            short: codeset
                .map(short_form)
                .filter(|short| Some(short.as_str()) != codeset),
            modifier,
        }
    }

    /// The name of the directory with those of the parts that `parts` has.
    fn file(&self, parts: u8) -> String {
        let mut file = self.language.to_string();
        let mut add = |bit: u8, mark: char, part: Option<&str>| {
            if let Some(part) = part.filter(|_| parts & bit != 0) {
                file.push(mark);
                file.push_str(part);
            }
        };
        add(TERRITORY, '_', self.territory);
        add(CODESET, '.', self.codeset);
        if parts & CODESET == 0 || self.codeset.is_none() {
            add(SHORT, '.', self.short.as_deref());
        }
        add(MODIFIER, '@', self.modifier);
        file
    }

    /// The names of the directories in which the C library looks for the
    /// locale, in its order.
    fn files(&self) -> Vec<String> {
        let has = |bit: u8, part: bool| if part { bit } else { 0 };
        let mask = has(MODIFIER, self.modifier.is_some())
            | has(TERRITORY, self.territory.is_some())
            | has(CODESET, self.codeset.is_some())
            | has(SHORT, self.short.is_some());
        (0..=mask)
            .rev()
            .filter(|parts| parts & !mask == 0 && parts & (CODESET | SHORT) != CODESET | SHORT)
            .map(|parts| self.file(parts))
            .collect()
    }
}

/// Locales made for tests.
#[cfg(test)]
pub mod testing {
    use super::*;

    /// A file of `category` that names the character set `codeset`.
    pub fn file_of(category: Category, codeset: &str) -> Vec<u8> {
        let fields = category.codeset as u32 + 1;
        let words = [category.magic(), fields].into_iter();
        let offsets = std::iter::repeat_n(8 + 4 * fields, fields as usize);
        let mut file: Vec<u8> = words.chain(offsets).flat_map(u32::to_ne_bytes).collect();
        file.extend(codeset.as_bytes());
        file.push(0);
        file
    }

    /// A new directory of locales for the test `test`.
    pub fn directory(test: &str) -> PathBuf {
        let name = format!("fpp-locale-{test}-{}", std::process::id());
        let directory = std::env::temp_dir().join(name);
        // what an earlier run left
        let _ = std::fs::remove_dir_all(&directory);
        std::fs::create_dir_all(&directory).unwrap();
        directory
    }

    /// Make the locale `name` of `codeset` in `directory`, complete, as
    /// `localedef` does.
    pub fn install(directory: &Path, name: &str, codeset: &str) {
        let locale = directory.join(name);
        std::fs::create_dir_all(locale.join("LC_MESSAGES")).unwrap();
        for category in CATEGORIES {
            let file = match category.name {
                "LC_MESSAGES" => locale.join("LC_MESSAGES/SYS_LC_MESSAGES"),
                name => locale.join(name),
            };
            std::fs::write(file, file_of(category, codeset)).unwrap();
        }
    }

    /// Make the archive of `directory` with `locales`: the name and the
    /// character set of each.
    pub fn install_archive(directory: &Path, locales: &[(&str, &str)]) {
        let files = |codeset: &str| -> Vec<(u32, Vec<u8>)> {
            let file = |category: Category| (category.number, file_of(category, codeset));
            CATEGORIES.into_iter().map(file).collect()
        };
        let locales: Vec<_> = locales
            .iter()
            .map(|(name, codeset)| (*name, files(codeset)))
            .collect();
        let archive = archive::archive_of(&locales);
        std::fs::write(directory.join(archive::FILE), archive).unwrap();
    }
}

#[cfg(test)]
mod tests {
    use super::testing::*;
    use super::*;
    use std::io::Cursor;

    fn yes(codeset: &str) -> Found {
        Found::Yes {
            codeset: codeset.to_string(),
        }
    }

    fn locales(directories: &[&Path], system: &Path) -> Locales {
        let path: Vec<&str> = directories.iter().map(|d| d.to_str().unwrap()).collect();
        let path = path.join(":");
        let path = (!directories.is_empty()).then_some(path.as_str());
        Locales::new(
            path,
            system,
            &system.join("locale.alias"),
            &[system.join("gconv")],
        )
    }

    #[test]
    fn the_character_set_is_read_from_the_file_of_a_category() {
        let read = |file: &[u8], category| {
            codeset_of(&mut Cursor::new(file), 0, file.len() as u64, category)
        };
        for category in CATEGORIES {
            let file = file_of(category, "EUC-JP");
            assert_eq!(read(&file, category).as_deref(), Some("EUC-JP"));
            // the end of the file ends the name
            let cut = &file[..file.len() - 3];
            assert_eq!(read(cut, category).as_deref(), Some("EUC-"));
            // a field outside the file, another magic number, no file
            assert_eq!(read(&file[..file.len() - 8], category), None);
            assert_eq!(read(&file[4..], category), None);
            assert_eq!(read(&file[..7], category), None);
            assert_eq!(read(b"", category), None);
            // the file of another category
            let other = CATEGORIES.into_iter().find(|other| *other != category);
            assert_eq!(read(&file, other.unwrap()), None);
            // fewer fields than the one of the character set
            let mut short = file.clone();
            short[4..8].copy_from_slice(&1_u32.to_ne_bytes());
            assert_eq!(read(&short, category), None);
            let mut huge = file;
            huge[4..8].copy_from_slice(&u32::MAX.to_ne_bytes());
            assert_eq!(read(&huge, category), None);
        }
        // inside another file
        let mut file = vec![0; 16];
        file.extend(file_of(CTYPE, "UTF-8"));
        let size = file.len() as u64 - 16;
        let found = codeset_of(&mut Cursor::new(&file), 16, size, CTYPE);
        assert_eq!(found.as_deref(), Some("UTF-8"));
    }

    #[test]
    fn the_directories_of_a_name_are_those_of_fewer_parts() {
        let files = |name| Parts::of(name).files();
        assert_eq!(files("tr"), ["tr"]);
        assert_eq!(files("tr_TR"), ["tr_TR", "tr"]);
        assert_eq!(
            files("tr_TR.utf8"),
            ["tr_TR.utf8", "tr_TR", "tr.utf8", "tr"]
        );
        assert_eq!(
            files("tr_TR.UTF-8"),
            [
                "tr_TR.UTF-8",
                "tr_TR.utf8",
                "tr_TR",
                "tr.UTF-8",
                "tr.utf8",
                "tr"
            ]
        );
        assert_eq!(
            files("tr_TR.UTF-8@x"),
            [
                "tr_TR.UTF-8@x",
                "tr_TR.utf8@x",
                "tr_TR@x",
                "tr.UTF-8@x",
                "tr.utf8@x",
                "tr@x",
                "tr_TR.UTF-8",
                "tr_TR.utf8",
                "tr_TR",
                "tr.UTF-8",
                "tr.utf8",
                "tr"
            ]
        );
        assert_eq!(files("en.8859-1"), ["en.8859-1", "en.iso88591", "en"]);
        // empty parts are parts; no language, no parts
        assert_eq!(
            files("tr_TR."),
            ["tr_TR.", "tr_TR.iso", "tr_TR", "tr.", "tr.iso", "tr"]
        );
        assert_eq!(files("tr@"), ["tr@", "tr"]);
        assert_eq!(files("_TR.utf8"), ["_TR.utf8"]);
        assert_eq!(files(".utf8"), [".utf8"]);
        assert_eq!(files("@x"), ["@x"]);
    }

    #[test]
    fn a_locale_is_found_as_the_c_library_finds_it() {
        let system = directory("find-system");
        let first = directory("find-first");
        let second = directory("find-second");
        install(&first, "tr_TR.utf8", "UTF-8");
        install(&second, "tr_TR.utf8", "ISO-8859-9");
        install(&second, "tr", "ISO-8859-9");
        install(&second, "_JP.utf8", "EUC-JP");
        install(&system, "lt_LT", "UTF-8");
        install_archive(
            &system,
            &[("ja_JP.eucjp", "EUC-JP"), ("de_DE", "ISO-8859-1")],
        );
        let aliases = "# aliases\nturkish\ttr_TR.ISO-8859-9\njapanese  ja_JP.eucJP\n";
        std::fs::write(system.join("locale.alias"), aliases).unwrap();

        let with_path = locales(&[&first, &second], &system);
        let find = |name| with_path.find(name, CTYPE);
        // the first directory that has it, by the short form
        assert_eq!(find("tr_TR.UTF-8"), yes("UTF-8"));
        assert_eq!(find("tr_TR.utf8"), yes("UTF-8"));
        assert_eq!(find("tr_TR.UTF8"), yes("UTF-8"));
        // the names of fewer parts, the directory of the system last
        assert_eq!(find("tr_TR"), yes("ISO-8859-9"));
        assert_eq!(find("tr_XX@x"), yes("ISO-8859-9"));
        assert_eq!(find("lt_LT@x"), yes("UTF-8"));
        assert_eq!(find("xx_XX"), Found::No);
        // an alias, in any case of letters; the file is of its character set
        assert_eq!(find("turkish"), yes("ISO-8859-9"));
        assert_eq!(find("TURKISH"), yes("ISO-8859-9"));
        // a character set of another name than that of the file
        let unsure = |codeset: &str, agree| Found::Unsure {
            codeset: codeset.to_string(),
            agree,
        };
        assert_eq!(find("tr_TR.UTF_8"), unsure("UTF-8", true));
        assert_eq!(find("tr_XX.latin5"), unsure("ISO-8859-9", false));
        assert_eq!(find("tr_TR."), unsure("ISO-8859-9", false));
        // names that the C library has built in need no file
        assert_eq!(charset_name("utf+8 "), "UTF8");
        assert_eq!(charset_name("iso_8859-9:1989"), "ISO_8859-9:1989");
        install(&first, "lt_LT.isoir193", "UTF-8");
        assert_eq!(find("lt_LT.ISO-IR-193"), yes("UTF-8"));
        install(&first, "lt_LT.cp367", "UTF-8");
        assert_eq!(find("lt_LT.CP367"), Found::No);
        {
            // with the aliases of the converters, the files decide
            let converters = system.join("gconv");
            std::fs::create_dir_all(converters.join(MORE_CHARSETS)).unwrap();
            let aliases = "# aliases\nmodule A// B// C 1\nalias\tISO8859-9//\tISO-8859-9//\n";
            std::fs::write(converters.join(CHARSETS), aliases).unwrap();
            let more = "alias LATIN5// ISO-8859-9//\nalias UJIS// EUC-JP//\n";
            std::fs::write(converters.join(MORE_CHARSETS).join("more.conf"), more).unwrap();
            std::fs::write(
                converters.join(MORE_CHARSETS).join("not.read"),
                "alias X// UTF-8//",
            )
            .unwrap();
            let with_converters = locales(&[&first, &second], &system);
            let find = |name| with_converters.find(name, CTYPE);
            assert_eq!(find("tr_XX.latin5"), yes("ISO-8859-9"));
            assert_eq!(find("tr_XX.iso8859-9"), yes("ISO-8859-9"));
            assert_eq!(find("tr_XX.ujis"), Found::No);
            assert_eq!(find("tr_TR.UTF_8"), Found::No);
            assert_eq!(find("tr_TR.X"), Found::No);
            assert_eq!(find("tr_TR."), Found::No);
            std::fs::remove_dir_all(converters).unwrap();
        }
        // no language: the name as it is
        assert_eq!(find("_JP.utf8"), yes("EUC-JP"));
        assert_eq!(find("_JP.UTF-8"), Found::No);
        // a name with `/` is none, though the path is a locale
        for name in ["/", "tr_TR.utf8/", "./tr", "tr/../tr", "a/b"] {
            assert_eq!(find(name), Found::No, "{name}");
        }
        let absolute = second.join("tr");
        assert_eq!(find(absolute.to_str().unwrap()), Found::No);
        // `LOCPATH` hides the archive
        assert_eq!(find("ja_JP.eucJP"), Found::No);
        assert_eq!(find("japanese"), Found::No);

        // without `LOCPATH`: the archive, by the name or its short form,
        // then the directory
        let without_path = locales(&[], &system);
        for category in CATEGORIES {
            let find = |name| without_path.find(name, category);
            assert_eq!(find("ja_JP.eucjp"), yes("EUC-JP"), "{category:?}");
            assert_eq!(find("ja_JP.eucJP"), yes("EUC-JP"));
            assert_eq!(find("ja_JP.EUC-JP"), yes("EUC-JP"));
            assert_eq!(find("japanese"), yes("EUC-JP"));
            assert_eq!(find("de_DE"), yes("ISO-8859-1"));
            assert_eq!(find("lt_LT.UTF-8"), yes("UTF-8"));
            // the archive has no names of fewer parts
            assert_eq!(find("ja_JP"), Found::No);
            assert_eq!(find("de_DE@euro"), Found::No);
            assert_eq!(find("tr_TR.UTF-8"), Found::No);
        }

        // a category that is missing, or no file of the category
        std::fs::remove_file(first.join("tr_TR.utf8/LC_TIME")).unwrap();
        std::fs::write(first.join("tr_TR.utf8/LC_PAPER"), b"").unwrap();
        let category = |name| CATEGORIES.into_iter().find(|c| c.name == name).unwrap();
        // ... is that of the next directory
        assert_eq!(
            with_path.find("tr_TR.UTF-8", category("LC_TIME")),
            unsure("ISO-8859-9", false)
        );
        assert_eq!(
            with_path.find("tr_TR.UTF-8", category("LC_PAPER")),
            unsure("ISO-8859-9", false)
        );
        assert_eq!(
            with_path.find("tr_TR.UTF-8", category("LC_NAME")),
            yes("UTF-8")
        );
        for directory in [system, first, second] {
            std::fs::remove_dir_all(directory).unwrap();
        }
    }
}
