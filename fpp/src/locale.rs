//! The locale of the process, as the Java runtime of the reference tools
//! sees it: the one answer to "which locale is this" for the character set
//! of arguments, file names and standard streams ([`crate::native_encoding`])
//! and for the language of upper and lower case (`fpp_core::to_upper_case`).
//!
//! On Linux the runtime sets the locale of the environment with the C
//! library, every category at once (`setlocale(LC_ALL, "")`). If one
//! category names a locale that is not installed, none is set: the locale
//! is `C`, with US-ASCII and no language, whatever the names say. Which
//! locales are installed is read from the files of the C library
//! ([`glibc`]), without a call of the library and without a process; only
//! for a name whose character set is spelled in a way that the files do
//! not decide, the utility `/usr/bin/locale` is asked.
//!
//! On macOS the runtime differs (`scripts/differential-locales.py --system`
//! compares the tools there):
//!
//! - the character set of the standard streams follows the settings of
//!   the user as well as the environment: [`Locale::codeset`];
//! - the C library of macOS accepts what the utility `locale` there
//!   accepts, and the utility is asked for the character set;
//! - the language is not that of the environment but the first that the
//!   user prefers in the settings: see [`Locale::case_language`].
//!
//! Provenance: written from what a running JVM does in locales made with
//! `localedef` (`scripts/differential-locales.py`,
//! `scripts/differential-no-locale-utility.py`) and from the measurements
//! named in [`glibc`].

mod archive;
mod glibc;
mod plist;

pub use plist::Preferred;

use fpp_core::CaseLanguage;
use glibc::{Found, Locales};
use std::path::PathBuf;
use std::sync::OnceLock;

/// The character set of the standard streams of the runtime on macOS
/// where the C library names none that decides: see
/// [`Locale::codeset_of_macos`].
const LATIN1: &str = "ISO8859-1";

/// The utility of the C library that prints facts about the locale, by its
/// path: a program of that name elsewhere on `PATH` is not the C library.
const UTILITY: &str = "/usr/bin/locale";

/// The directory of locales of the GNU C library.
const DIRECTORY: &str = "/usr/lib/locale";

/// The aliases of locales of the GNU C library (`turkish` is
/// `tr_TR.ISO-8859-9`).
const ALIASES: &str = "/usr/share/locale/locale.alias";

/// The directories where the GNU C library may have the converters of
/// character sets, with the aliases of their names: Debian and its like,
/// then Fedora and its like.
fn charsets() -> Vec<PathBuf> {
    let of_machine = format!("/usr/lib/{}-linux-gnu/gconv", std::env::consts::ARCH);
    [&of_machine, "/usr/lib64/gconv", "/usr/lib/gconv"]
        .map(PathBuf::from)
        .to_vec()
}

/// The AppArmor profile of the utility, where a system confines it.
const CONFINEMENT: &str = "/etc/apparmor.d/locale";

/// The name that the GNU C library has for US-ASCII, the character set of
/// the locale `C`.
const ASCII: &str = "ANSI_X3.4-1968";

/// Whether `codeset` is a name of US-ASCII in a C library (macOS:
/// `US-ASCII`).
fn is_ascii(codeset: &str) -> bool {
    codeset == ASCII || codeset == "US-ASCII"
}

/// What the utility `locale` says of the locale of the environment.
pub struct Answer {
    /// The name of the character set
    pub charmap: String,
    /// Whether it warned that it cannot set a category
    pub warns: bool,
}

/// What the utility `locale` says in a process with the variables
/// `variables` of [`Locale`], if it can be run.
fn ask_utility(variables: &[(String, String)]) -> Option<Answer> {
    let output = utility(variables).arg("charmap").output().ok()?;
    Some(Answer {
        charmap: String::from_utf8_lossy(&output.stdout).trim().to_string(),
        // "locale: Cannot set LC_CTYPE to default locale: ..."
        warns: String::from_utf8_lossy(&output.stderr).contains("Cannot set LC_"),
    })
}

/// The utility `locale`, to run with the variables `variables` of
/// [`Locale`] and no other that names a locale.
fn utility(variables: &[(String, String)]) -> std::process::Command {
    let inherited = std::env::vars_os().filter(|(name, _)| name.to_str().is_some_and(names_locale));
    let mut command = std::process::Command::new(UTILITY);
    for (name, _) in inherited {
        command.env_remove(name);
    }
    command.envs(variables.iter().cloned());
    command
}

/// The name of the locale of messages that the C library sets in a
/// process with the variables `variables` of [`Locale`], as the utility
/// `locale` prints it (`LC_MESSAGES="tr_TR.UTF-8"`; `C` where it sets
/// none), if it can be run.
fn ask_messages(variables: &[(String, String)]) -> Option<String> {
    let output = utility(variables).output().ok()?;
    messages_of(&String::from_utf8_lossy(&output.stdout))
}

/// The name of the locale of messages in what the utility `locale` prints.
fn messages_of(categories: &str) -> Option<String> {
    category_of(categories, "LC_MESSAGES=")
}

/// The name of the locale of the category that the line starting with
/// `start` is of, in what the utility `locale` prints.
fn category_of(categories: &str, start: &str) -> Option<String> {
    let line = categories.lines().find_map(|l| l.strip_prefix(start))?;
    Some(line.trim().trim_matches('"').to_string())
}

/// The name of the locale of characters that the C library sets in a
/// process with the variables `variables` of [`Locale`], as the utility
/// `locale` prints it (`C` where it sets none), if it can be run.
fn ask_characters(variables: &[(String, String)]) -> Option<String> {
    let output = utility(variables).output().ok()?;
    category_of(&String::from_utf8_lossy(&output.stdout), "LC_CTYPE=")
}

/// The utility of macOS that prints the settings of the user.
const SETTINGS: &str = "/usr/bin/defaults";

/// The file of the settings of the user, below the home directory.
const PREFERENCES: &str = "Library/Preferences/.GlobalPreferences.plist";

/// The largest file of settings that is read (that of a user has a few
/// thousand bytes).
const PREFERENCES_LIMIT: u64 = 1 << 22;

/// The directory of the settings of the user on one host, below the home
/// directory, and how its file of global settings starts and ends (between
/// them is the identifier of the host).
const HOST_PREFERENCES: (&str, &str, &str) = (
    "Library/Preferences/ByHost",
    ".GlobalPreferences.",
    ".plist",
);

/// The directory of the settings that an administrator manages, with a
/// directory for each user (as `USER` names it), and the file of the global
/// settings in it. Measured: the runtime of the reference takes the
/// languages there before any other, and `defaults read` does not show
/// them.
const MANAGED: (&str, &str) = ("/Library/Managed Preferences", ".GlobalPreferences.plist");

/// The preferred languages of the user of macOS (the setting
/// `AppleLanguages`), as the runtime of the reference has them (measured,
/// `scripts/macos-languages.sh`): those of the user on this host, else
/// those of the user; the home directory is that of `HOME`. They are read
/// from the files of the settings; the utility `defaults`, a process, is
/// asked only where the file of the user is missing, cannot be read or has
/// no such setting, and where the settings of a host have languages.
/// `None` if none has it.
fn ask_languages() -> Option<Preferred> {
    let home = std::env::var_os("HOME").map(std::path::PathBuf::from);
    let user = std::env::var("USER").ok();
    let user = user.filter(|user| !user.is_empty() && !user.contains('/'));
    let managed = user.map(|user| std::path::Path::new(MANAGED.0).join(user).join(MANAGED.1));
    languages_of(home.as_deref(), managed.as_deref(), SETTINGS)
}

/// [`ask_languages`] with the home directory `home`, the file `managed` of
/// the managed settings of the user and the utility `settings`.
fn languages_of(
    home: Option<&std::path::Path>,
    managed: Option<&std::path::Path>,
    settings: &str,
) -> Option<Preferred> {
    if let Some(languages) = managed.and_then(read_languages) {
        return Some(languages);
    }
    let of_host = home.and_then(|home| host_languages(home, settings));
    let of_user = || home.and_then(|home| read_languages(&home.join(PREFERENCES)));
    of_host
        .or_else(of_user)
        .or_else(|| ask_settings(settings, false))
}

/// The preferred languages of the user on this host. The file of a host
/// has the identifier of the host in its name, which only the system
/// knows: where a file of a host has the setting, the utility is asked.
fn host_languages(home: &std::path::Path, settings: &str) -> Option<Preferred> {
    let (directory, start, end) = HOST_PREFERENCES;
    let is_global = |name: &std::ffi::OsStr| {
        let name = name.to_str()?.strip_prefix(start)?.strip_suffix(end)?;
        (!name.is_empty()).then_some(())
    };
    let entries = std::fs::read_dir(home.join(directory)).ok()?;
    let files = entries.filter_map(|entry| {
        let entry = entry.ok()?;
        is_global(&entry.file_name()).map(|()| entry.path())
    });
    // rare: the languages are a setting of the user on every host
    let mut languages = files.filter_map(|file| read_languages(&file));
    languages.next()?;
    ask_settings(settings, true)
}

/// The preferred languages in the file `path` of settings, if it has
/// them as a list. Where the setting is no list the file does not answer:
/// the system is asked what it makes of it.
pub fn read_languages(path: &std::path::Path) -> Option<Preferred> {
    read_setting(path).filter(|languages| *languages != Preferred::NoList)
}

/// The setting of the preferred languages in the file `path` of settings,
/// if it has one. Only a regular file is opened: a named pipe without a
/// writer would hold the tool for ever, and a device has no end.
pub fn read_setting(path: &std::path::Path) -> Option<Preferred> {
    use std::io::Read;
    let mut bytes = Vec::new();
    let is_regular = |data: std::fs::Metadata| data.is_file().then_some(());
    std::fs::metadata(path).ok().and_then(is_regular)?;
    let file = std::fs::File::open(path).ok()?;
    // the file may have been replaced since
    file.metadata().ok().and_then(is_regular)?;
    let read = file
        .take(PREFERENCES_LIMIT + 1)
        .read_to_end(&mut bytes)
        .ok()?;
    if read as u64 > PREFERENCES_LIMIT {
        return None;
    }
    plist::preferred(&bytes)?
}

/// The preferred languages that the utility `settings` prints (those of
/// this host only if `host`), if it can be run and the setting is there.
pub fn ask_settings(settings: &str, host: bool) -> Option<Preferred> {
    let mut command = std::process::Command::new(settings);
    command.args(host.then_some("-currentHost"));
    let output = command.args(["read", "-g", "AppleLanguages"]).output();
    let output = output.ok().filter(|output| output.status.success())?;
    Some(printed_languages(&String::from_utf8(output.stdout).ok()?))
}

/// The preferred languages that `defaults` prints as `languages`: `(`,
/// `"tr-TR",`, `en`, `)` on a line each.
fn printed_languages(languages: &str) -> Preferred {
    let first = languages.trim_start().strip_prefix('(').and_then(|list| {
        let is_mark = |c: char| c.is_whitespace() || "(),\"".contains(c);
        list.split(is_mark).find(|word| !word.is_empty())
    });
    first.map_or(Preferred::None, |name| {
        Preferred::Language(name.to_string())
    })
}

/// The character set that the runtime on macOS takes from the name
/// `language` of `LANG` where the user has an empty list of languages and
/// the C library sets `C`: none unless the name ends in `@euro`; then the
/// character set of the name (`de_DE.UTF-8@euro`), ISO-8859-1 if it has
/// none (`de_DE@euro`). Measured in nine environments, with locales that
/// are not installed (macOS has none with `@euro`).
fn of_euro(language: &str) -> Option<String> {
    let name = language.strip_suffix("@euro")?;
    let codeset = name.split_once('.').map(|(_, codeset)| codeset);
    Some(codeset.unwrap_or(LATIN1).to_string())
}

/// The language code of the preferred languages (`tr` of `tr-TR`); `None`
/// if the list is empty.
fn first_language(languages: &Preferred) -> Option<String> {
    let Preferred::Language(first) = languages else {
        return None;
    };
    let language = first.split(['-', '_']).next()?;
    Some(language.to_ascii_lowercase())
}

/// Whether the variable `name` of the environment names a locale or says
/// where the locales are.
fn names_locale(name: &str) -> bool {
    name == "LANG" || name == "LOCPATH" || name.starts_with("LC_")
}

/// The locale of a process.
pub struct Locale {
    /// The variables of the environment that name locales (`LANG`, `LC_*`)
    /// and `LOCPATH`, those that are not empty: as for the C library, an
    /// empty variable is not set
    variables: Vec<(String, String)>,
    /// Whether the runtime is that of macOS
    macos: bool,
    /// The directory of locales of the system
    directory: PathBuf,
    /// The file of aliases of locales
    aliases: PathBuf,
    /// The directories where the converters of character sets may be
    charsets: Vec<PathBuf>,
    /// The file that is there where the utility `locale` is confined
    confinement: PathBuf,
    /// Asks the utility `locale`
    utility: fn(&[(String, String)]) -> Option<Answer>,
    /// Asks macOS for the preferred languages of the user
    languages: fn() -> Option<Preferred>,
    /// Asks the utility `locale` for the locale of messages
    messages: fn(&[(String, String)]) -> Option<String>,
    /// Asks the utility `locale` for the locale of characters
    characters: fn(&[(String, String)]) -> Option<String>,
    /// The character set of the locale that the C library sets, once asked
    /// for; `None`: it sets none
    set: OnceLock<Option<String>>,
}

impl Locale {
    /// The locale of this process.
    pub fn of_process() -> &'static Locale {
        static LOCALE: OnceLock<Locale> = OnceLock::new();
        LOCALE.get_or_init(|| {
            let variables = std::env::vars_os().filter_map(|(name, value)| {
                Some((
                    name.into_string().ok()?,
                    value.to_string_lossy().into_owned(),
                ))
            });
            Locale::new(
                variables.filter(|(name, _)| names_locale(name)).collect(),
                cfg!(target_os = "macos"),
            )
        })
    }

    /// The locale of a process with `variables` in its environment, on
    /// macOS or on Linux.
    pub fn new(variables: Vec<(String, String)>, macos: bool) -> Locale {
        // with `GCONV_PATH` the C library has other converters
        let charsets = match variables.iter().any(|(name, _)| name == "GCONV_PATH") {
            true => Vec::new(),
            false => charsets(),
        };
        Locale {
            variables: variables
                .into_iter()
                .filter(|(_, value)| !value.is_empty())
                .collect(),
            macos,
            directory: PathBuf::from(DIRECTORY),
            aliases: PathBuf::from(ALIASES),
            charsets,
            confinement: PathBuf::from(CONFINEMENT),
            utility: ask_utility,
            languages: ask_languages,
            messages: ask_messages,
            characters: ask_characters,
            set: OnceLock::new(),
        }
    }

    /// The locale of a process on Linux with `variables` in its
    /// environment, as on a system where the utility `locale` cannot be
    /// run: the files alone decide.
    pub fn of_files(variables: Vec<(String, String)>) -> Locale {
        Locale {
            utility: |_| None,
            ..Locale::new(variables, false)
        }
    }

    fn variable(&self, name: &str) -> Option<&str> {
        let variable = self.variables.iter().find(|(n, _)| n == name);
        variable.map(|(_, value)| value.as_str())
    }

    /// The name of the locale of `category` (`LC_CTYPE`): the first that
    /// is set of `LC_ALL`, the variable of the category and `LANG`.
    fn name_of(&self, category: &str) -> Option<&str> {
        ["LC_ALL", category, "LANG"]
            .into_iter()
            .find_map(|name| self.variable(name))
    }

    /// The name of the character set in which the runtime writes to the
    /// standard streams, as the C library names it (`nl_langinfo(CODESET)`),
    /// or `None` for US-ASCII. On macOS: [`Locale::codeset_of_macos`].
    pub fn codeset(&self) -> Option<String> {
        if self.macos {
            return self.codeset_of_macos();
        }
        match self.name_of("LC_CTYPE") {
            None | Some("C" | "POSIX") => None,
            Some(_) => self.set().clone().filter(|codeset| !is_ascii(codeset)),
        }
    }

    /// [`Locale::codeset`] of the runtime on macOS, as measured
    /// (`fpp/tests/macos-streams`). It is a function of three things: what
    /// the utility `locale charmap` prints in the environment, which
    /// variables name the locale of characters (the first that is set of
    /// `LC_ALL`, `LC_CTYPE`, `LANG`), and the setting `AppleLanguages` of
    /// the user. The region `AppleLocale` changes nothing; a setting that
    /// is a text and no list is no setting.
    ///
    /// | `locale charmap` | Locale of characters | No setting, or a language | An empty list |
    /// | --- | --- | --- | --- |
    /// | a name, not US-ASCII | one that the C library sets | that name | the same |
    /// | an empty line | one that it sets, as `en_US` | ISO-8859-1 | the same |
    /// | US-ASCII | no variable names one | UTF-8 | ISO-8859-1 |
    /// | US-ASCII | `C`, or one that is not installed | US-ASCII | ISO-8859-1; with `LANG` US-ASCII, or what `LANG` names with `@euro` |
    /// | US-ASCII | `POSIX`, or one of US-ASCII that it sets | US-ASCII | US-ASCII |
    ///
    /// The utility prints US-ASCII for a locale that is not installed, as
    /// for `C`: in the last column the name of the locale of characters
    /// that it prints (`LC_CTYPE="C"`) tells the last two rows apart.
    fn codeset_of_macos(&self) -> Option<String> {
        let name = self.name_of("LC_CTYPE");
        let charmap = match name {
            None | Some("C" | "POSIX") => None,
            Some(_) => self.set().clone(),
        };
        match charmap {
            Some(charmap) if charmap.is_empty() => return Some(LATIN1.to_string()),
            Some(charmap) if !is_ascii(&charmap) => return Some(charmap),
            Some(_) | None => {}
        }
        // US-ASCII for the C library
        if !self.without_languages() {
            // the runtime takes the locale from the settings of the user
            // where no variable names one, and with it UTF-8
            return name.is_none().then(|| "UTF-8".to_string());
        }
        let is_c = match name {
            None | Some("C") => true,
            Some("POSIX") => false,
            Some(_) => (self.characters)(&self.variables).is_none_or(|name| name == "C"),
        };
        if !is_c {
            return None;
        }
        match self.variable("LANG") {
            None => Some(LATIN1.to_string()),
            Some(language) => of_euro(language).filter(|codeset| !is_ascii(codeset)),
        }
    }

    /// Whether the user of macOS has the setting of the preferred
    /// languages and no language in it (an empty list). Not the same as no
    /// setting at all.
    fn without_languages(&self) -> bool {
        self.macos && (self.languages)() == Some(Preferred::None)
    }

    /// The rules of upper and lower case of the default locale of the
    /// runtime (`user.language`): on Linux the language of the locale of
    /// messages, if the C library sets the locale of the environment.
    ///
    /// On macOS the runtime takes the language from the settings of the
    /// user: it is the first of the preferred languages (`AppleLanguages`),
    /// whatever the region (`AppleLocale`) and the environment are
    /// (measured with the reference on macOS, `scripts/macos-languages.sh`).
    /// The setting is read from the file of the settings of the user (the
    /// utility `defaults` of the system, a process, is asked only where
    /// the file does not answer), and only when a tool first converts a
    /// text that these languages convert otherwise; where neither answers,
    /// the rules are those of the root locale. Where that setting is an empty list,
    /// see [`Locale::language_of_environment`].
    pub fn case_language(&self) -> CaseLanguage {
        if self.macos {
            let language = self.language();
            return language.map_or(CaseLanguage::Root, |l| CaseLanguage::of_code(&l));
        }
        let Some(name) = self.name_of("LC_MESSAGES") else {
            return CaseLanguage::Root;
        };
        let aliases = std::fs::read_to_string(&self.aliases).unwrap_or_default();
        match CaseLanguage::of_code(&language_of(without_alias(name, &aliases))) {
            CaseLanguage::Root => CaseLanguage::Root,
            language if self.set().is_some() => language,
            _ => CaseLanguage::Root,
        }
    }

    /// The language of the default locale of the runtime on macOS, if the
    /// settings or the environment give one: see [`Locale::case_language`].
    fn language(&self) -> Option<String> {
        let languages = (self.languages)()?;
        first_language(&languages).or_else(|| self.language_of_environment())
    }

    /// The language that the runtime on macOS takes from the environment
    /// where the user has no preferred language (measured, as above, in
    /// the 109 environments of `fpp/tests/macos-streams`): none unless
    /// `LANG` is set or the C library sets a locale of characters other
    /// than `C` (`LC_MESSAGES=de_DE LC_CTYPE=C` has none); else that of
    /// the locale of messages that the C library sets; where it sets none
    /// or `C`, that of the name in `LANG`, even of a locale that is not
    /// installed.
    fn language_of_environment(&self) -> Option<String> {
        if self.variable("LANG").is_none() {
            self.name_of("LC_CTYPE")?;
            let characters = (self.characters)(&self.variables)?;
            if characters == "C" {
                return None;
            }
        }
        let messages = (self.messages)(&self.variables)?;
        let language = match messages.as_str() {
            "" | "C" | "POSIX" => self.variable("LANG").map(language_of),
            name => Some(language_of(name)),
        };
        // `C.UTF-8` is a locale of no language, as `C`
        language.filter(|language| !matches!(language.as_str(), "c" | "posix"))
    }

    /// The character set of the locale that the C library sets for the
    /// environment (US-ASCII where the category of characters is `C`), or
    /// `None` if it sets none, because a category names a locale that is
    /// not installed.
    fn set(&self) -> &Option<String> {
        self.set.get_or_init(|| {
            if self.macos {
                let answer = (self.utility)(&self.variables).filter(|answer| !answer.warns);
                return answer.map(|answer| answer.charmap);
            }
            self.set_by_glibc()
        })
    }

    /// [`Locale::set`] for the GNU C library.
    fn set_by_glibc(&self) -> Option<String> {
        let locale_path = self.variable("LOCPATH");
        let locales = OnceLock::new();
        let mut codeset = ASCII.to_string();
        // whether the files decide, and whether they are likely to agree
        let (mut sure, mut agree) = (true, true);
        for category in glibc::CATEGORIES {
            let name = match self.name_of(category.name) {
                None | Some("C" | "POSIX") => continue,
                Some(name) => name,
            };
            let locales = locales.get_or_init(|| {
                Locales::new(locale_path, &self.directory, &self.aliases, &self.charsets)
            });
            let found = match locales.find(name, category) {
                Found::No => return None,
                Found::Yes { codeset } => codeset,
                Found::Unsure { codeset, agree: a } => {
                    sure = false;
                    agree &= a;
                    codeset
                }
            };
            if category == glibc::CTYPE {
                codeset = found;
            }
        }
        if sure {
            return Some(codeset);
        }
        // The files do not decide: the utility does, unless it may not see
        // what the runtime sees. Ubuntu 26.04 confines it with an AppArmor
        // profile that lets it read no directory of `LOCPATH` outside the
        // system: where it warns there, as where it cannot be run, the
        // short forms of the names decide.
        match (self.utility)(&self.variables) {
            Some(Answer { warns: false, .. }) => Some(codeset),
            Some(_) if locale_path.is_none() || !self.confinement.exists() => None,
            Some(_) | None => agree.then_some(codeset),
        }
    }
}

/// The name of the locale that `name` is an alias of in the text `aliases`
/// (`tr_TR.ISO-8859-9` of `turkish`), or `name`: the runtime reads the
/// language from the name that the C library reports for the locale.
fn without_alias<'a>(name: &'a str, aliases: &'a str) -> &'a str {
    aliases
        .lines()
        .filter_map(|line| line.split_once(char::is_whitespace))
        .find(|(alias, _)| *alias == name)
        .map_or(name, |(_, locale)| locale.trim())
}

/// The language of the locale `name` (`tr` of `tr_TR.UTF-8` and of `TR`),
/// as the runtime reads it from the name.
fn language_of(name: &str) -> String {
    let end = name.find(['_', '.', '@']).unwrap_or(name.len());
    name[..end].to_ascii_lowercase()
}

#[cfg(test)]
mod tests {
    use super::*;
    use glibc::testing::{directory, install, install_archive};
    use std::path::Path;

    /// The utility is missing.
    fn missing(_: &[(String, String)]) -> Option<Answer> {
        None
    }

    /// The utility sets the locale.
    fn sets(_: &[(String, String)]) -> Option<Answer> {
        Some(Answer {
            charmap: "ISO8859-1".to_string(),
            warns: false,
        })
    }

    /// The utility cannot set the locale.
    fn warns(_: &[(String, String)]) -> Option<Answer> {
        Some(Answer {
            charmap: "ANSI_X3.4-1968".to_string(),
            warns: true,
        })
    }

    /// The utility is not asked.
    fn unasked(_: &[(String, String)]) -> Option<Answer> {
        panic!("the files decide")
    }

    /// The variables of an environment
    type Variables<'a> = &'a [(&'a str, &'a str)];

    type Utility = fn(&[(String, String)]) -> Option<Answer>;

    /// The locale of a process on Linux with `variables` and the locales of
    /// `system`.
    fn locale(system: &Path, variables: &[(&str, &str)], utility: Utility) -> Locale {
        let variables = variables
            .iter()
            .map(|(n, v)| (n.to_string(), v.to_string()));
        Locale {
            directory: system.to_path_buf(),
            aliases: system.join("locale.alias"),
            charsets: vec![system.join("gconv")],
            confinement: system.join("confined"),
            utility,
            ..Locale::new(variables.collect(), false)
        }
    }

    #[test]
    fn the_streams_of_macos_have_utf8_where_no_locale_is_named() {
        let of = |variables: &[(&str, &str)], macos, utility| {
            let variables = variables
                .iter()
                .map(|(n, v)| (n.to_string(), v.to_string()));
            let locale = Locale {
                utility,
                languages: || None,
                directory: PathBuf::from("/nonexistent"),
                ..Locale::new(variables.collect(), macos)
            };
            (locale.codeset(), locale.case_language())
        };
        let root = CaseLanguage::Root;
        assert_eq!(of(&[], true, unasked), (Some("UTF-8".to_string()), root));
        assert_eq!(of(&[], false, unasked), (None, root));
        // an empty variable is not set
        assert_eq!(of(&[("LC_ALL", "")], false, unasked), (None, root));
        for macos in [true, false] {
            assert_eq!(of(&[("LC_ALL", "C")], macos, unasked), (None, root));
            assert_eq!(of(&[("LANG", "POSIX")], macos, unasked), (None, root));
        }
        // the C library of macOS is asked through the utility
        let latin1 = [("LC_ALL", "en_US.ISO8859-1")];
        assert_eq!(of(&latin1, true, sets).0.as_deref(), Some("ISO8859-1"));
        assert_eq!(of(&latin1, true, warns).0, None);
        assert_eq!(of(&latin1, true, missing).0, None);
        // the language of macOS is not that of the environment
        assert_eq!(of(&[("LC_ALL", "tr_TR.UTF-8")], true, sets).1, root);
    }

    /// Every case of the record of `scripts/macos-streams.sh` on macOS
    /// (`fpp/tests/macos-streams`): the settings, the environment and the
    /// answers of the utility `locale` are those of the line; the
    /// character set must be `stdout.encoding` of the runtime, and the
    /// language that of its default locale.
    #[test]
    fn the_streams_of_macos_are_those_of_the_record() {
        use std::cell::RefCell;
        thread_local! {
            static LANGUAGES: RefCell<Option<Preferred>> = const { RefCell::new(None) };
            static CHARMAP: RefCell<String> = const { RefCell::new(String::new()) };
            static CHARACTERS: RefCell<String> = const { RefCell::new(String::new()) };
            static MESSAGES: RefCell<String> = const { RefCell::new(String::new()) };
        }
        let record = include_str!("../tests/macos-streams/record.txt");
        let field = |line: &'static str, name: &str| -> &'static str {
            let start = line
                .find(name)
                .unwrap_or_else(|| panic!("{name} in {line}"));
            let value = &line[start + name.len()..];
            value.split(' ').next().unwrap()
        };
        let characters = |line| field(line, "locale: LC_CTYPE=").trim_matches('"');
        // The environments in which, with an empty list of languages, the
        // character set of the tools is declared not to be that of the
        // runtime (README.md, "Deliberate differences"), with what the
        // tools take: the runtime has ISO8859-1 in the first and US-ASCII
        // in the others. In the last the bytes of the record are the same
        // (`?` for its characters, which KOI8-R does not have either).
        const DECLARED: [(&str, Option<&str>); 4] = [
            ("LANG=de_DE@euro LC_CTYPE=POSIX", None),
            ("LANG=xx_YY.UTF-8@euro", Some("UTF-8")),
            ("LANG=de_DE.utf8@euro", Some("utf8")),
            ("LANG=de_DE.KOI8-R@euro", Some("KOI8-R")),
        ];
        let (mut cases, mut states, mut without, mut texts) = (0, 0, 0, 0);
        let mut declared = 0;
        for line in record.lines() {
            let Some((_, case)) = line.split_once(" | env '") else {
                // the settings of the cases that follow
                let Some((_, read)) = line.split_once(": defaults read -g AppleLanguages: ") else {
                    continue;
                };
                let (languages, rest) = read.split_once(", AppleLocale: ").unwrap();
                let in_file = rest.split_once(", in the file: ").map(|(_, value)| value);
                let languages = match (languages, in_file) {
                    ("(absent)", None | Some("(absent)")) => None,
                    // a text in the file and no list: the tools ask the
                    // utility `defaults` then, which has no setting
                    ("(absent)", Some(text)) => {
                        let file = format!(
                            "<plist><dict><key>AppleLanguages</key><string>{text}</string></dict></plist>"
                        );
                        assert_eq!(
                            plist::preferred(file.as_bytes()),
                            Some(Some(Preferred::NoList))
                        );
                        texts += 1;
                        None
                    }
                    (list, _) => Some(printed_languages(list)),
                };
                without += usize::from(languages == Some(Preferred::None));
                LANGUAGES.set(languages);
                states += 1;
                continue;
            };
            let (environment, _) = case.split_once("' | ").unwrap();
            let variables = environment.split(' ').filter_map(|variable| {
                let (name, value) = variable.split_once('=')?;
                Some((name.to_string(), value.to_string()))
            });
            let variables: Vec<(String, String)> = variables.collect();
            CHARMAP.set(field(line, " charmap=").to_string());
            CHARACTERS.set(characters(line).to_string());
            // the name that the utility prints for the locale of messages
            let (_, printed) = line.split_once(" | locale: ").unwrap();
            let messages = field(printed, " LC_MESSAGES=").trim_matches('"');
            MESSAGES.set(messages.to_string());
            let locale = Locale {
                // the utility of macOS does not warn
                utility: |_| {
                    Some(Answer {
                        charmap: CHARMAP.with_borrow(String::clone),
                        warns: false,
                    })
                },
                characters: |_| Some(CHARACTERS.with_borrow(String::clone)),
                messages: |_| Some(MESSAGES.with_borrow(String::clone)),
                languages: || LANGUAGES.with_borrow(Option::clone),
                directory: PathBuf::from("/nonexistent"),
                ..Locale::new(variables, true)
            };
            let expected = match field(line, "stdout.encoding=") {
                "US-ASCII" => None,
                name => Some(name.to_string()),
            };
            // the declared difference: an empty list of languages and one
            // of four values of `LANG` with an `@`; the tools take what
            // DECLARED says there, which is not what the runtime has
            let empty = LANGUAGES.with_borrow(|languages| *languages == Some(Preferred::None));
            let of_tools = DECLARED
                .iter()
                .find(|(declared, _)| empty && *declared == environment);
            match of_tools {
                Some((_, of_tools)) => {
                    assert_eq!(locale.codeset().as_deref(), *of_tools, "{line}");
                    assert_ne!(locale.codeset(), expected, "declared, and equal: {line}");
                    declared += 1;
                }
                None => assert_eq!(locale.codeset(), expected, "{line}"),
            }
            // the language of the default locale: `en` and `en_001` are
            // what the runtime has where the tools have no language
            let language = language_of(field(line, " default="));
            // with the language `ja-JP` in the locales `kk_KZ.PT154` and
            // `zh_HK.Big5HKSCS` the runtime has `jz_JP`: a language that
            // it has no rules of case and no messages for, as for `ja`
            let language = if language == "jz" {
                assert!(line.contains("AppleLanguages=ja-JP |"), "{line}");
                "ja".to_string()
            } else {
                language
            };
            let expected = Some(language).filter(|language| language != "en");
            let found = locale.language().filter(|language| language != "en");
            assert_eq!(found, expected, "{line}");
            // what the tools take for granted on macOS
            assert_eq!(
                field(line, "stderr.encoding="),
                field(line, "stdout.encoding=")
            );
            assert_eq!(field(line, "sun.jnu.encoding="), "UTF-8", "{line}");
            let arguments = "argument=006e.006f.006e.0065.00e9.002e.0066.0070.0070. \
                             argument=0063.0061.0066.fffd.002e.0066.0070.0070. ";
            assert!(line.contains(arguments), "arguments are UTF-8: {line}");
            cases += 1;
        }
        assert_eq!(
            (cases, states, without, texts, declared),
            (2596, 22, 3, 3, 3 * DECLARED.len())
        );
    }

    #[test]
    fn the_language_of_macos_is_the_first_that_the_user_prefers() {
        let of = |languages: fn() -> Option<Preferred>, variables: &[(&str, &str)], macos| {
            let variables = variables
                .iter()
                .map(|(n, v)| (n.to_string(), v.to_string()));
            let locale = Locale {
                utility: unasked,
                languages,
                ..Locale::new(variables.collect(), macos)
            };
            locale.case_language()
        };
        let (root, turkic) = (CaseLanguage::Root, CaseLanguage::Turkic);
        let english = [("LC_ALL", "en_US.UTF-8")];
        let turkish: fn() -> _ = || Some(printed_languages("(\n    \"tr-TR\",\n    en\n)\n"));
        assert_eq!(of(turkish, &[], true), turkic);
        assert_eq!(of(turkish, &english, true), turkic);
        assert_eq!(of(turkish, &[("LC_ALL", "C")], true), turkic);
        let second: fn() -> _ = || Some(printed_languages("(\n    en,\n    \"tr-TR\"\n)\n"));
        assert_eq!(of(second, &[("LC_ALL", "tr_TR.UTF-8")], true), root);
        // the settings cannot be asked for, or have no languages
        assert_eq!(of(|| None, &[], true), root);
        let turkish_locale = [("LC_ALL", "tr_TR.UTF-8")];
        assert_eq!(of(|| None, &turkish_locale, true), root);
        // an empty list, or no list: the environment, as measured
        for languages in [
            || Some(printed_languages("(\n)\n")),
            || Some(printed_languages("tr-TR\n")),
        ] {
            type Messages = fn(&[(String, String)]) -> Option<String>;
            let of = |variables: &[(&str, &str)], messages: Messages| {
                let variables = variables
                    .iter()
                    .map(|(n, v)| (n.to_string(), v.to_string()));
                let locale = Locale {
                    utility: unasked,
                    languages,
                    messages,
                    ..Locale::new(variables.collect(), true)
                };
                locale.case_language()
            };
            let turkish: Messages = |_| Some("tr_TR.UTF-8".to_string());
            let english: Messages = |_| Some("en_US.UTF-8".to_string());
            let c: Messages = |_| Some("C".to_string());
            let turkish_name = "tr_TR.UTF-8";
            // no variable names the locale of characters
            assert_eq!(of(&[], |_| panic!("not asked")), root);
            assert_eq!(of(&[("LC_MESSAGES", turkish_name)], |_| panic!()), root);
            assert_eq!(of(&[("LC_COLLATE", turkish_name)], |_| panic!()), root);
            // the locale of messages that the C library sets
            assert_eq!(of(&turkish_locale, turkish), turkic);
            assert_eq!(of(&[("LC_ALL", "TR_TR")], |_| Some("TR_TR".into())), turkic);
            assert_eq!(of(&[("LANG", turkish_name)], english), root);
            assert_eq!(
                of(&[("LC_MESSAGES", turkish_name), ("LANG", "C")], turkish),
                turkic
            );
            assert_eq!(of(&[("LC_CTYPE", turkish_name)], c), root);
            // it sets none: the name in `LANG`
            assert_eq!(of(&[("LC_ALL", "tr_XX.UTF-8")], c), root);
            assert_eq!(of(&[("LANG", "az_AZ")], c), turkic);
            assert_eq!(of(&[("LANG", turkish_name), ("LC_ALL", "C")], c), turkic);
            assert_eq!(of(&[("LANG", "C")], c), root);
            // the utility cannot be run
            assert_eq!(of(&turkish_locale, |_| None), root);
        }
        let printed = "LANG=\nLC_COLLATE=\"C\"\nLC_MESSAGES=\"tr_TR.UTF-8\"\nLC_ALL=\n";
        assert_eq!(messages_of(printed).as_deref(), Some("tr_TR.UTF-8"));
        assert_eq!(messages_of("LC_MESSAGES=C\n").as_deref(), Some("C"));
        assert_eq!(messages_of("LANG=\n"), None);
        // Linux does not ask
        assert_eq!(of(|| panic!("not macOS"), &english, false), root);

        let first = |languages| first_language(&printed_languages(languages));
        assert_eq!(first("(\n    tr\n)\n").as_deref(), Some("tr"));
        assert_eq!(first("(\n    \"az-Latn-AZ\"\n)").as_deref(), Some("az"));
        assert_eq!(first("(\n    \"TR_tr\",\n    lt\n)").as_deref(), Some("tr"));
        assert_eq!(first("(\n    \"lt-LT\"\n)").as_deref(), Some("lt"));
        assert_eq!(first("(\n)"), None);
        assert_eq!(first("tr-TR\n"), None);
        assert_eq!(first(""), None);
    }

    /// The file of the settings answers; the utility where it does not.
    #[test]
    fn the_settings_are_read_from_the_file_then_asked_of_the_utility() {
        use std::os::unix::fs::PermissionsExt;
        let directory = std::env::temp_dir().join(format!("fpp-settings-{}", std::process::id()));
        std::fs::create_dir_all(&directory).unwrap();
        let file = directory.join("settings.plist");
        let list = |items: &str| {
            format!("<plist><dict><key>AppleLanguages</key><array>{items}</array></dict></plist>")
        };
        std::fs::write(&file, list("<string>tr-TR</string>")).unwrap();
        let turkish = Some(Preferred::Language("tr-TR".to_string()));
        assert_eq!(read_languages(&file), turkish);
        std::fs::write(&file, list("")).unwrap();
        assert_eq!(read_languages(&file), Some(Preferred::None));
        // a text and no list: the file does not answer, the utility is asked
        let text = "<plist><dict><key>AppleLanguages</key><string>en</string></dict></plist>";
        std::fs::write(&file, text).unwrap();
        assert_eq!(read_languages(&file), None);
        std::fs::write(&file, "<plist><dict></dict></plist>").unwrap();
        assert_eq!(read_languages(&file), None);
        std::fs::write(&file, "bplist00").unwrap();
        assert_eq!(read_languages(&file), None);
        assert_eq!(read_languages(&directory.join("none")), None);
        assert_eq!(read_languages(&directory), None);
        let large = std::fs::File::create(&file).unwrap();
        large.set_len(PREFERENCES_LIMIT + 1).unwrap();
        assert_eq!(read_languages(&file), None);
        // a named pipe that nobody writes to, a device: not opened
        let pipe = directory.join("pipe.plist");
        let made = std::process::Command::new("mkfifo").arg(&pipe).status();
        assert!(made.unwrap().success());
        assert_eq!(read_languages(&pipe), None);
        assert_eq!(read_languages(Path::new("/dev/zero")), None);

        let utility = directory.join("defaults");
        let script = "#!/bin/sh\ncase \"$*\" in\n\
                      'read -g AppleLanguages') printf '(\\n    \"tr-TR\",\\n    en\\n)\\n';;\n\
                      '-currentHost read -g AppleLanguages') printf '(\\n    az\\n)\\n';;\n\
                      *) exit 2;;\nesac\n";
        // a script can be run once no process has it open for writing; a
        // test on another thread that starts a process meanwhile takes a
        // copy of the open file ("Text file busy")
        let executable = |path: &Path, script: &str| {
            std::fs::write(path, script).unwrap();
            std::fs::set_permissions(path, std::fs::Permissions::from_mode(0o755)).unwrap();
            for _ in 0..500 {
                match std::process::Command::new(path).output() {
                    Err(error) if error.kind() == std::io::ErrorKind::ExecutableFileBusy => {
                        std::thread::sleep(std::time::Duration::from_millis(10));
                    }
                    started => return drop(started.unwrap()),
                }
            }
            panic!("{} stays busy", path.display());
        };
        executable(&utility, script);
        let fails = directory.join("fails");
        executable(&fails, "#!/bin/sh\nexit 1\n");
        let (utility, fails) = (utility.to_str().unwrap(), fails.to_str().unwrap());
        let azerbaijani = Some(Preferred::Language("az".to_string()));
        assert_eq!(ask_settings(utility, false), turkish);
        assert_eq!(ask_settings(utility, true), azerbaijani);
        assert_eq!(ask_settings(fails, false), None);
        assert_eq!(
            ask_settings(directory.join("none").to_str().unwrap(), false),
            None
        );

        // a home directory: the settings of this host, then of the user
        let home = directory.join("home");
        let managed = directory.join("managed.plist");
        let of = |settings| languages_of(Some(&home), Some(&managed), settings);
        let lithuanian = Some(Preferred::Language("lt".to_string()));
        assert_eq!(of(utility), turkish);
        assert_eq!(of(fails), None);
        assert_eq!(languages_of(None, None, utility), turkish);
        let user = home.join(PREFERENCES);
        let hosts = home.join(HOST_PREFERENCES.0);
        std::fs::create_dir_all(&hosts).unwrap();
        std::fs::write(&user, list("<string>lt</string>")).unwrap();
        assert_eq!(of(fails), lithuanian);
        // files of this host that are not the global settings
        std::fs::write(
            hosts.join(".GlobalPreferences.plist"),
            list("<string>x</string>"),
        )
        .unwrap();
        std::fs::write(
            hosts.join("com.apple.x.A.plist"),
            list("<string>x</string>"),
        )
        .unwrap();
        assert_eq!(of(fails), lithuanian);
        let host = |name: &str| hosts.join(format!(".GlobalPreferences.{name}.plist"));
        std::fs::write(host("A"), "<plist><dict></dict></plist>").unwrap();
        assert_eq!(of(fails), lithuanian);
        // the file of a host has languages: the utility says if it is this one
        std::fs::write(host("B"), list("<string>tr-TR</string>")).unwrap();
        assert_eq!(of(utility), azerbaijani);
        assert_eq!(of(fails), lithuanian);
        std::fs::write(host("B"), list("")).unwrap();
        assert_eq!(of(utility), azerbaijani);
        // managed settings come before those of this host and of the user
        std::fs::write(&managed, "<plist><dict></dict></plist>").unwrap();
        assert_eq!(of(utility), azerbaijani);
        std::fs::write(&managed, list("<string>en</string>")).unwrap();
        assert_eq!(of(utility), Some(Preferred::Language("en".to_string())));
        std::fs::remove_dir_all(&directory).unwrap();
        // this system: the file of the user if it is macOS, else nothing
        if !cfg!(target_os = "macos") {
            assert_eq!(ask_languages(), None);
        }
    }

    /// The table of the seventh review: the runtime of the reference on a
    /// system that has `en_US.utf8` in the archive only and `C.utf8` in the
    /// directory of locales, with `/usr/bin/locale` not runnable. The
    /// utility is not asked anyway.
    #[test]
    fn a_locale_that_is_not_installed_is_ascii_whatever_its_name() {
        let system = directory("table");
        install(&system, "C.utf8", "UTF-8");
        install_archive(&system, &[("en_US.utf8", "UTF-8")]);
        let hidden = system.to_str().unwrap();
        let utf8 = Some("UTF-8");
        let table: &[(Variables, Option<&str>)] = &[
            (&[("LC_ALL", "en_US.UTF-8")], utf8),
            (&[("LC_ALL", "en_US.utf8")], utf8),
            (&[("LC_ALL", "C.UTF-8")], utf8),
            (&[("LANG", "C.utf8")], utf8),
            (&[("LC_ALL", "C.UTF-8"), ("LOCPATH", "/nonexistent")], utf8),
            // the archive is hidden by `LOCPATH`
            (&[("LC_ALL", "en_US.UTF-8"), ("LOCPATH", hidden)], None),
            // ... not by an empty one
            (&[("LC_ALL", "en_US.UTF-8"), ("LOCPATH", "")], utf8),
            // not installed, named UTF-8
            (&[("LC_ALL", "de_DE.UTF-8")], None),
            (&[("LANG", "xx_YY.utf8")], None),
            (&[("LANG", "en_GB.UTF-8")], None),
            // one category that is not installed
            (&[("LANG", "en_US.UTF-8"), ("LC_MESSAGES", "xx_YY")], None),
            (&[("LANG", "C.UTF-8"), ("LC_TIME", "nope.UTF-8")], None),
            (&[("LC_CTYPE", "en_US.UTF-8"), ("LC_TIME", "xx_YY")], None),
            // ... unless LC_ALL names an installed one for all of them
            (&[("LC_ALL", "en_US.UTF-8"), ("LC_NUMERIC", "bogus")], utf8),
            // categories of two installed locales, archive and directory
            (&[("LANG", "C.UTF-8"), ("LC_TIME", "en_US.UTF-8")], utf8),
            // a category in the C locale needs no file
            (&[("LANG", "en_US.UTF-8"), ("LC_TIME", "C")], utf8),
            (&[("LANG", "en_US.UTF-8"), ("LC_CTYPE", "POSIX")], None),
            (&[("LC_TIME", "en_US.UTF-8")], None),
            // a name with `/`
            (&[("LC_ALL", "C.utf8/")], None),
            (&[("LC_ALL", "./C.utf8"), ("LOCPATH", hidden)], None),
            (&[("LANG", "C.UTF-8"), ("LC_PAPER", "/")], None),
        ];
        for (variables, expected) in table {
            for utility in [unasked, missing] {
                let locale = locale(&system, variables, utility);
                assert_eq!(locale.codeset().as_deref(), *expected, "{variables:?}");
            }
        }
        // a category that is missing fails the locale
        std::fs::remove_file(system.join("C.utf8/LC_TIME")).unwrap();
        assert_eq!(
            locale(&system, &[("LC_ALL", "C.UTF-8")], unasked).codeset(),
            None
        );
        std::fs::remove_dir_all(system).unwrap();
    }

    #[test]
    fn the_language_is_that_of_an_installed_locale_of_messages() {
        let system = directory("language");
        install(&system, "lt_LT.utf8", "UTF-8");
        install_archive(&system, &[("tr_TR.utf8", "UTF-8"), ("az_AZ", "UTF-8")]);
        std::fs::write(system.join("locale.alias"), "turkish tr_TR.utf8\n").unwrap();
        let hidden = system.to_str().unwrap();
        let (root, turkic) = (CaseLanguage::Root, CaseLanguage::Turkic);
        let table: &[(Variables, CaseLanguage)] = &[
            // a locale of the archive only, of the directory only
            (&[("LC_ALL", "tr_TR.UTF-8")], turkic),
            (&[("LANG", "az_AZ")], turkic),
            (&[("LC_MESSAGES", "tr_TR.utf8")], turkic),
            (&[("LANG", "lt_LT.UTF-8")], CaseLanguage::Root),
            (&[("LANG", "turkish")], turkic),
            // the locale of messages, not that of characters
            (&[("LC_CTYPE", "tr_TR.UTF-8")], root),
            (&[("LANG", "tr_TR.UTF-8"), ("LC_MESSAGES", "C")], root),
            (
                &[("LANG", "tr_TR.UTF-8"), ("LC_MESSAGES", "lt_LT.UTF-8")],
                CaseLanguage::Root,
            ),
            // not installed: hidden by `LOCPATH`, nowhere, one category
            (&[("LC_ALL", "tr_TR.UTF-8"), ("LOCPATH", hidden)], root),
            (&[("LC_ALL", "tr_CY.UTF-8")], root),
            (&[("LANG", "az_AZ.UTF-8")], root),
            (&[("LANG", "tr_TR.UTF-8"), ("LC_TIME", "xx_YY")], root),
            (&[("LC_ALL", "tr_TR.UTF-8/")], root),
            (&[], root),
        ];
        for (variables, expected) in table {
            let locale = locale(&system, variables, unasked);
            assert_eq!(locale.case_language(), *expected, "{variables:?}");
        }
        std::fs::remove_dir_all(system).unwrap();
    }

    #[test]
    fn the_utility_decides_a_character_set_of_another_name() {
        let system = directory("utility-system");
        let path = directory("utility-path");
        install(&path, "tr_TR.iso88599", "ISO-8859-9");
        install(&path, "tr_TR.utf8", "UTF-8");
        install(&path, "tr_TR", "ISO-8859-9");
        let path_name = path.to_str().unwrap();
        // LATIN5 is ISO-8859-9 for the C library, UTF_8 is not UTF-8
        let latin5 = [("LC_ALL", "tr_TR.ISO_8859-9"), ("LOCPATH", path_name)];
        let other = [("LC_ALL", "tr_TR.UTF_8"), ("LOCPATH", path_name)];
        let alias = [("LC_ALL", "tr_TR.latin5"), ("LOCPATH", path_name)];
        let set = |variables: &[(&str, &str)], utility| {
            let locale = locale(&system, variables, utility);
            (locale.codeset(), locale.case_language())
        };
        let turkic = CaseLanguage::Turkic;
        let found = (Some("ISO-8859-9".to_string()), turkic);
        assert_eq!(set(&latin5, sets), found);
        assert_eq!(set(&latin5, warns), (None, CaseLanguage::Root));
        assert_eq!(set(&other, warns), (None, CaseLanguage::Root));
        // it cannot be run: the short forms decide
        assert_eq!(set(&latin5, missing), found);
        assert_eq!(set(&other, missing), (Some("UTF-8".to_string()), turkic));
        assert_eq!(set(&alias, missing), (None, CaseLanguage::Root));
        // it is confined and may not read `LOCPATH`: the same
        std::fs::write(system.join("confined"), b"").unwrap();
        assert_eq!(set(&latin5, warns), found);
        assert_eq!(set(&alias, warns), (None, CaseLanguage::Root));
        assert_eq!(set(&alias, sets).0.as_deref(), Some("ISO-8859-9"));
        for directory in [system, path] {
            std::fs::remove_dir_all(directory).unwrap();
        }
    }

    #[test]
    fn the_language_of_a_locale_is_the_start_of_its_name() {
        let aliases = "# comment\nturkish         tr_TR.ISO-8859-9\n";
        let language = |name| language_of(without_alias(name, aliases));
        assert_eq!(language("tr_TR.UTF-8"), "tr");
        assert_eq!(language("TR_tr"), "tr");
        assert_eq!(language("az"), "az");
        assert_eq!(language("lt@x"), "lt");
        assert_eq!(language("turkish"), "tr");
        assert_eq!(language("tr-TR"), "tr-tr");
        assert_eq!(language("_tr"), "");
    }

    #[test]
    fn the_utility_is_asked_by_its_path_with_the_variables() {
        let variables = [("LC_ALL".to_string(), "C".to_string())];
        match ask_utility(&variables) {
            Some(answer) => assert!(!answer.warns && !answer.charmap.is_empty()),
            None => assert!(!Path::new(UTILITY).exists()),
        }
        match ask_messages(&variables) {
            Some(messages) => assert_eq!(messages, "C"),
            None => assert!(!Path::new(UTILITY).exists()),
        }
        assert!(names_locale("LANG") && names_locale("LC_TIME") && names_locale("LOCPATH"));
        assert!(!names_locale("LANGUAGE") && !names_locale("PATH"));
    }
}
