//! `file://` URI conversions.
//!
//! Path <-> `file://` URI conversion is delegated to the `url` crate, whose
//! [`Url::from_file_path`]/[`Url::to_file_path`] correctly handle the platform
//! edge cases a hand-rolled string mangler misses — notably Windows drive
//! letters, UNC paths (`\\server\share`, as seen under WSL/network mounts) and
//! verbatim (`\\?\`) prefixes.
//!
//! A file is kept under the URI of its real path ([`real`]); the client is
//! answered with the URI it knows the file by ([`Names::of_client`]).

use percent_encoding::{AsciiSet, NON_ALPHANUMERIC, percent_encode};
use std::path::{Path, PathBuf};
use url::Url;

/// Characters left unencoded in a URI path. This is the RFC 3986 `pchar` set
/// (`unreserved` + `sub-delims` + `:` + `@`) plus `/` as the segment separator.
/// Everything else — spaces, control characters, non-ASCII bytes — is
/// percent-encoded.
const PATH_SET: &AsciiSet = &NON_ALPHANUMERIC
    // unreserved
    .remove(b'-')
    .remove(b'.')
    .remove(b'_')
    .remove(b'~')
    // sub-delims
    .remove(b'!')
    .remove(b'$')
    .remove(b'&')
    .remove(b'\'')
    .remove(b'(')
    .remove(b')')
    .remove(b'*')
    .remove(b'+')
    .remove(b',')
    .remove(b';')
    .remove(b'=')
    // pchar extras
    .remove(b':')
    .remove(b'@')
    // segment separator
    .remove(b'/');

/// Serialize an absolute filesystem path into a `file://` URI string.
///
/// Returns `Err(())` if the path is not absolute, mirroring
/// [`Url::from_file_path`]'s contract (which this delegates to).
///
/// The path of the URI holds as they are the characters that RFC 3986 allows
/// in a path ([`PATH_SET`]) and every other byte percent-encoded with
/// upper-case digits. That is one writing for each path, and one that
/// `lsp_types::Uri` reads: the `url` crate alone leaves `[`, `]`, `^` and
/// `|` as they are, which is no URI to the protocol types.
pub fn from_file_path(path: impl AsRef<Path>) -> Result<String, ()> {
    let url = Url::from_file_path(path)?;
    let path: Vec<u8> = percent_encoding::percent_decode_str(url.path()).collect();
    Ok(format!(
        "file://{}{}",
        url.host_str().unwrap_or(""),
        percent_encode(&path, PATH_SET)
    ))
}

/// Parse a `file://` URI string into a filesystem path.
///
/// Returns `None` if the string is not a valid `file://` URI or does not map to
/// a local path. Delegates to [`Url::to_file_path`].
pub fn to_file_path(uri: &str) -> Option<PathBuf> {
    Url::parse(uri).ok()?.to_file_path().ok()
}

/// The path on disk of the file that `uri` names: the path of a `file://`
/// URI with its percent-escapes decoded (`a%20b` is the directory `a b`),
/// and the path of any other URI as it is written.
pub fn disk_path(uri: &lsp_types::Uri) -> PathBuf {
    to_file_path(uri.as_str()).unwrap_or_else(|| PathBuf::from(uri.path().as_str()))
}

/// The path that the `file://` URI `uri` of the client names, as it is
/// written: escapes decoded, `.` and `..` kept (the system resolves them,
/// [`Paths::real`]: `..` after a link is the parent of its target).
fn written_path(uri: &str) -> Option<PathBuf> {
    #[cfg(unix)]
    {
        use std::os::unix::ffi::OsStringExt;
        let rest = uri.get(5..)?;
        let path = match rest.strip_prefix("//") {
            Some(after) => {
                let (host, path) = after.split_at(after.find('/')?);
                if !host.is_empty() && !host.eq_ignore_ascii_case("localhost") {
                    return to_file_path(uri);
                }
                path
            }
            None => rest,
        };
        if !path.starts_with('/') || path.contains(['?', '#']) {
            return to_file_path(uri);
        }
        let bytes: Vec<u8> = percent_encoding::percent_decode_str(path).collect();
        (!bytes.contains(&0)).then(|| PathBuf::from(std::ffi::OsString::from_vec(bytes)))
    }
    #[cfg(not(unix))]
    to_file_path(uri)
}

/// Whether the member `name` of an object of a message holds a URI. The
/// test `every_uri_member_of_the_protocol` reads the members of type `Uri`
/// from the protocol types and from `lsp_ext.rs`.
fn names_a_uri(name: &str) -> bool {
    name.ends_with("Uri") || ["uri", "target", "href", "document"].contains(&name)
}

/// The real path of `path`, which exists: `realpath`. A path of macOS that
/// exists and that `realpath` does not resolve (`/.vol/<device>/<number>`:
/// the directory of the device is not one that can be asked) is given back
/// as written, and [`Paths::stored`] asks the system for its path.
fn fpp_fs_canonicalize(path: &Path) -> std::io::Result<PathBuf> {
    #[cfg(target_os = "macos")]
    let real = match std::fs::canonicalize(path) {
        Err(_) if path.is_absolute() && may_be_opened(path) => path.to_path_buf(),
        real => real?,
    };
    #[cfg(not(target_os = "macos"))]
    let real = std::fs::canonicalize(path)?;
    #[cfg(windows)]
    {
        let text = real.to_string_lossy();
        if let Some(rest) = text.strip_prefix(r"\\?\UNC\") {
            return Ok(PathBuf::from(format!(r"\\{rest}")));
        }
        if let Some(rest) = text.strip_prefix(r"\\?\") {
            return Ok(PathBuf::from(rest.to_string()));
        }
    }
    Ok(real)
}

/// Whether the server may open `path` to ask which file it is: a regular
/// file or a directory only. Opening a FIFO waits for a writer, and a
/// device does what its driver does on an open; such a file is asked about
/// by its name alone (`stat`), never opened (macOS run of the Unit F
/// close-out, A: a FIFO in the workspace stopped the server).
#[cfg(any(target_os = "macos", test))]
fn may_be_opened(path: &Path) -> bool {
    std::fs::metadata(path).is_ok_and(|is| is.is_file() || is.is_dir())
}

/// The path that macOS itself has for the open file `path` (`F_GETPATH`):
/// names as stored, and one path for `/.vol/..`, firmlinks and `/.nofollow`,
/// which `realpath` leaves as written. `None` for what is not a regular
/// file or a directory ([`may_be_opened`]); the open does not wait either,
/// for a file that became another since it was asked.
#[cfg(target_os = "macos")]
fn path_of_the_system(path: &Path) -> Option<PathBuf> {
    use std::os::unix::ffi::{OsStrExt, OsStringExt};
    if !may_be_opened(path) {
        return None;
    }
    let name = std::ffi::CString::new(path.as_os_str().as_bytes()).ok()?;
    let mut buffer = vec![0u8; libc::PATH_MAX as usize];
    // SAFETY: `name` ends with NUL, `buffer` has the PATH_MAX bytes that
    // F_GETPATH writes at most, and the descriptor is closed here.
    let found = unsafe {
        let how = libc::O_EVTONLY | libc::O_CLOEXEC | libc::O_NONBLOCK;
        let file = libc::open(name.as_ptr(), how);
        if file < 0 {
            return None;
        }
        let found = libc::fcntl(file, libc::F_GETPATH, buffer.as_mut_ptr());
        libc::close(file);
        found
    };
    let end = buffer.iter().position(|byte| *byte == 0)?;
    buffer.truncate(end);
    (found != -1 && end > 0).then(|| PathBuf::from(std::ffi::OsString::from_vec(buffer)))
}

/// What a directory takes for one name: names that differ in letter case,
/// and names that differ in the form of Unicode (composed or decomposed).
/// The two are asked apart: a case-sensitive volume of APFS has the second
/// without the first (macOS run of the Unit F close-out, C).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
struct Folds {
    case: bool,
    form: bool,
}

impl Folds {
    fn any(self) -> bool {
        self.case || self.form
    }
}

/// A name as a directory with `folds` compares it, nearly: decomposed (NFD)
/// where it folds the form, in lower case where it folds the case.
fn folded(name: &std::ffi::OsStr, folds: Folds) -> String {
    let name = name.to_string_lossy();
    let name = match folds.form {
        true => {
            let nfd = icu_normalizer::DecomposingNormalizerBorrowed::new_nfd();
            nfd.normalize(&name).into_owned()
        }
        false => name.into_owned(),
    };
    match folds.case {
        true => name.to_lowercase(),
        false => name,
    }
}

/// `name` in the other letter case; `None` if it has no letter. The ASCII
/// letters alone where it has one: every file system that folds the case
/// folds those, and each has its own table for the others.
fn in_other_case(name: &std::ffi::OsStr) -> Option<std::ffi::OsString> {
    let bytes = name.as_encoded_bytes();
    if bytes.iter().any(u8::is_ascii_alphabetic) {
        let other: Vec<u8> = (bytes.iter())
            .map(|byte| match byte.is_ascii_lowercase() {
                true => byte.to_ascii_uppercase(),
                false => byte.to_ascii_lowercase(),
            })
            .collect();
        // SAFETY: only ASCII letters were replaced, by ASCII letters
        return Some(unsafe { std::ffi::OsString::from_encoded_bytes_unchecked(other) });
    }
    let name = name.to_str()?;
    let other: String = (name.chars())
        .flat_map(|letter| match letter.is_lowercase() {
            true => letter.to_uppercase().collect::<Vec<char>>(),
            false => letter.to_lowercase().collect(),
        })
        .collect();
    (other != name).then(|| other.into())
}

/// `name` in the other form of Unicode (decomposed for one that is
/// composed, else composed); `None` if it has one form only.
fn in_other_form(name: &std::ffi::OsStr) -> Option<std::ffi::OsString> {
    let name = name.to_str()?;
    if name.is_ascii() {
        return None;
    }
    let nfd = icu_normalizer::DecomposingNormalizerBorrowed::new_nfd().normalize(name);
    if nfd != name {
        return Some(nfd.into_owned().into());
    }
    let nfc = icu_normalizer::ComposingNormalizerBorrowed::new_nfc().normalize(name);
    (nfc != name).then(|| nfc.into_owned().into())
}

/// Whether the entry `name` of `directory` is the file `file` under the
/// name `other` too: the directory then takes the two for one name
#[cfg(unix)]
fn is_also(directory: &Path, other: &std::ffi::OsStr, file: &std::fs::Metadata) -> bool {
    use std::os::unix::fs::MetadataExt;
    std::fs::symlink_metadata(directory.join(other))
        .is_ok_and(|other| (other.dev(), other.ino()) == (file.dev(), file.ino()))
}

/// Asks the entry `name` of `directory` what [`folds_names`] does not know
/// yet (`None`), if the name can say it: it has a letter, or two forms.
#[cfg(unix)]
fn ask_entry(
    directory: &Path,
    name: &std::ffi::OsStr,
    case: &mut Option<bool>,
    form: &mut Option<bool>,
) {
    use std::os::unix::fs::MetadataExt;
    let other_case = case.is_none().then(|| in_other_case(name)).flatten();
    let other_form = form.is_none().then(|| in_other_form(name)).flatten();
    if other_case.is_none() && other_form.is_none() {
        return;
    }
    let Ok(file) = std::fs::symlink_metadata(directory.join(name)) else {
        return;
    };
    // A hard link may have the other name
    if !file.is_dir() && file.nlink() > 1 {
        return;
    }
    if let Some(other) = other_case {
        *case = Some(is_also(directory, &other, &file));
    }
    if let Some(other) = other_form {
        *form = Some(is_also(directory, &other, &file));
    }
}

/// What `directory`, which exists, folds ([`Folds`]). An entry says each:
/// the name in the other case, or in the other form, is the same file.
/// Without an entry that has a letter, the directory above says it of the
/// name of this one, as far as the volume goes; the form is asked of the
/// names met until the case is known. What no name says is
/// [`folds_untold`].
#[cfg(unix)]
fn folds_names(directory: &Path) -> Folds {
    use std::os::unix::fs::MetadataExt;
    // The entries of one directory that are looked at: the work is bounded
    const ENTRIES_MOST: usize = 64;
    let (mut case, mut form) = (None, None);
    let entries = std::fs::read_dir(directory).into_iter().flatten();
    for entry in entries.flatten().take(ENTRIES_MOST) {
        if case.is_some() && form.is_some() {
            break;
        }
        ask_entry(directory, &entry.file_name(), &mut case, &mut form);
    }
    let mut below = directory;
    while case.is_none() {
        let (Some(above), Some(name)) = (below.parent(), below.file_name()) else {
            break;
        };
        // The directory above the root of a volume is of another volume
        let device = |path: &Path| std::fs::metadata(path).map(|is| is.dev()).ok();
        if device(above) != device(below) {
            break;
        }
        ask_entry(above, name, &mut case, &mut form);
        below = above;
    }
    folds_untold(directory, case, form)
}

/// [`folds_names`] where no name said one of the two. On macOS the volume
/// says whether it folds the case (`pathconf`), and every file system of
/// macOS folds the form (APFS, also when case-sensitive, and HFS+). On
/// another system a directory with no name that tells does not fold the
/// case, and folds the form where it folds the case (ext4, F2FS and tmpfs
/// fold both or neither).
#[cfg(unix)]
fn folds_untold(directory: &Path, case: Option<bool>, form: Option<bool>) -> Folds {
    #[cfg(target_os = "macos")]
    {
        use std::os::unix::ffi::OsStrExt;
        let case = case.unwrap_or_else(|| {
            let Ok(name) = std::ffi::CString::new(directory.as_os_str().as_bytes()) else {
                return true;
            };
            // SAFETY: `name` ends with NUL
            // 0: the volume is not case-sensitive; -1: it does not say,
            // and the default volume of macOS is not
            unsafe { libc::pathconf(name.as_ptr(), libc::_PC_CASE_SENSITIVE) != 1 }
        });
        Folds {
            case,
            form: form.unwrap_or(true),
        }
    }
    #[cfg(not(target_os = "macos"))]
    {
        let _ = directory;
        let case = case.unwrap_or(false);
        Folds {
            case,
            form: form.unwrap_or(case),
        }
    }
}

#[cfg(not(unix))]
fn folds_names(_: &Path) -> Folds {
    // Windows: `canonicalize` gives the stored name, and a name that is
    // gone is kept as written (documented, docs/lsp-robustness.md)
    Folds::default()
}

/// `.` and `..` of `path` removed as text
fn normalized(path: &Path) -> PathBuf {
    let mut normal = PathBuf::new();
    for component in path.components() {
        match component {
            std::path::Component::CurDir => {}
            std::path::Component::ParentDir => {
                normal.pop();
            }
            other => normal.push(other),
        }
    }
    normal
}

/// The most entries of each table of [`Paths`]: past that a path is
/// resolved without what the table would add
const KNOWN_MOST: usize = 65536;

/// What one server remembers of the paths it resolved (`GlobalState` owns
/// one; up to the Unit F review these were tables of the process). Which
/// file a path names is asked of the file system every time; this holds
/// only what the file system cannot say.
#[derive(Clone, Default)]
pub struct Paths(std::sync::Arc<std::sync::Mutex<Known>>);

#[derive(Default)]
struct Known {
    /// By directory that folds names: the folded name of an entry, to the
    /// name stored. Names an entry that is gone as it was known.
    stored: std::collections::HashMap<PathBuf, std::collections::HashMap<String, PathBuf>>,
    stored_names: usize,
    /// By the real path of a file: the links that name it, each below its
    /// real directory ([`Paths::join_relative`])
    links: std::collections::HashMap<PathBuf, Vec<PathBuf>>,
    /// By device and number of a file with several hard links
    hard: std::collections::HashMap<(u64, u64), HardLinks>,
    /// By the URI of a real path, the URI a specifier named it by first,
    /// where that is another: a message names the file as it is written
    written_as: std::collections::BTreeMap<String, String>,
    /// The folders as [`Names`] has them: a message names a file below
    /// one as the client names the folder ([`Paths::path_in_a_message`])
    folders: Vec<(String, String)>,
}

/// The names of one file with several hard links. Two links found on disk
/// are two files, as to `fpp-check`; a link that only the client names is
/// the file found on disk.
#[derive(Default)]
struct HardLinks {
    /// The paths found on disk (scan, locations, includes)
    disk: Vec<PathBuf>,
    /// The path the client opened, where none was found on disk before, and
    /// the path on disk that is kept under it since
    client: Option<(PathBuf, Option<PathBuf>)>,
}

impl Paths {
    fn known(&self) -> std::sync::MutexGuard<'_, Known> {
        self.0
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
    }

    /// The path of the file that `path` names to the system, without a
    /// symbolic link and without `.` or `..`, each name as its directory
    /// stores it; also for a path whose end does not exist (what exists is
    /// resolved, the rest is kept as written or as it was known).
    ///
    /// The server keeps a file under the URI of this path, so every path it
    /// is reached by is one file. `path` is one found on disk; a name of
    /// the client goes through [`Paths::real`].
    pub fn real_path(&self, path: &Path) -> PathBuf {
        self.resolve(path, false)
    }

    fn resolve(&self, path: &Path, of_client: bool) -> PathBuf {
        match fpp_fs_canonicalize(path) {
            Ok(real) => {
                let real = self.stored(real);
                self.keep_link(path, &real);
                self.one_of_hard_links(real, of_client)
            }
            Err(_) => self.resolve_gone(path),
        }
    }

    /// [`Paths::resolve`] for a path that does not exist to its end
    fn resolve_gone(&self, path: &Path) -> PathBuf {
        let mut real = PathBuf::new();
        // Whether `real` exists so far: after the first name that does not,
        // the system is no longer asked
        let mut exists = true;
        // Whether the last directory that exists folds names: what is
        // below it then does too (ext4 hands the attribute down, APFS
        // has it for the volume)
        let mut folds = Folds::default();
        for component in path.components() {
            match component {
                std::path::Component::CurDir => {}
                std::path::Component::ParentDir => {
                    real.pop();
                }
                std::path::Component::Normal(name) => {
                    if exists {
                        match fpp_fs_canonicalize(&real.join(name)) {
                            Ok(resolved) => {
                                real = resolved;
                                continue;
                            }
                            Err(_) => {
                                exists = false;
                                real = self.stored(real);
                                folds = folds_names(&real);
                            }
                        }
                    }
                    let name = self.name_known(&real, name, folds);
                    real.push(name);
                }
                root => real.push(root),
            }
        }
        if exists { self.stored(real) } else { real }
    }

    /// The real path `real`, which exists, with each name as its directory
    /// stores it. `realpath` leaves a name as it was written where the
    /// directory takes names that differ in letter case or Unicode form
    /// for one (ext4 with case folding, APFS), so each directory is asked.
    fn stored(&self, real: PathBuf) -> PathBuf {
        #[cfg(target_os = "macos")]
        let (real, of_system) = match path_of_the_system(&real) {
            Some(path) => (path, true),
            None => (real, false),
        };
        #[cfg(not(target_os = "macos"))]
        let of_system = false;
        let mut stored = PathBuf::new();
        for component in real.components() {
            match component {
                std::path::Component::Normal(name) => {
                    let name = self.stored_name(&stored, name, of_system);
                    stored.push(name);
                }
                other => stored.push(other),
            }
        }
        stored
    }

    /// The name that `directory` stores its entry `name` by. `of_system`:
    /// the name is the stored one already and is only remembered.
    #[cfg(unix)]
    fn stored_name(&self, directory: &Path, name: &std::ffi::OsStr, of_system: bool) -> PathBuf {
        use std::os::unix::fs::DirEntryExt;
        use std::os::unix::fs::MetadataExt;
        let written = PathBuf::from(name);
        let (other_case, other_form) = (in_other_case(name), in_other_form(name));
        if other_case.is_none() && other_form.is_none() {
            return written;
        }
        let Ok(file) = std::fs::symlink_metadata(directory.join(name)) else {
            return written;
        };
        // The name in the other letter case, and in the other form: the
        // same file where the directory folds that. A name that cannot
        // differ in one of the two is the same for either answer.
        let folds = Folds {
            case: other_case.is_some_and(|other| is_also(directory, &other, &file)),
            form: other_form.is_some_and(|other| is_also(directory, &other, &file)),
        };
        if !folds.any() {
            return written;
        }
        let stored = match of_system {
            true => written,
            false => {
                let Ok(entries) = std::fs::read_dir(directory) else {
                    return written;
                };
                let mut names: Vec<_> = (entries.flatten())
                    .filter(|entry| entry.ino() == file.ino())
                    .map(|entry| entry.file_name())
                    .collect();
                if names.iter().any(|entry| entry == name) {
                    written
                } else {
                    // Hard links: the one that is this name, folded
                    if names.len() > 1 {
                        names.retain(|entry| folded(entry, folds) == folded(name, folds));
                    }
                    match names.pop() {
                        Some(entry) if names.is_empty() => PathBuf::from(entry),
                        _ => return written,
                    }
                }
            }
        };
        let mut known = self.known();
        if known.stored_names < KNOWN_MOST {
            let names = known.stored.entry(directory.to_path_buf()).or_default();
            if names.insert(folded(name, folds), stored.clone()).is_none() {
                known.stored_names += 1;
            }
        }
        stored
    }

    #[cfg(not(unix))]
    fn stored_name(&self, _: &Path, name: &std::ffi::OsStr, _: bool) -> PathBuf {
        PathBuf::from(name)
    }

    /// The name of the entry `name` of `directory`, which is not there: the
    /// one it was stored by, where the directory folds names and had it.
    /// Where it `folds` and never had it, the name as it is written first
    /// is the one of every other spelling, so a file that is not on disk
    /// is one file whether it was there once or not (a document opened as
    /// `TYPES.fpp` and the `types.fpp` of a location specifier; Unit F
    /// close-out, fuzz of area 2).
    fn name_known(&self, directory: &Path, name: &std::ffi::OsStr, folds: Folds) -> PathBuf {
        let mut known = self.known();
        let key = folded(name, folds);
        let stored = known
            .stored
            .get(directory)
            .and_then(|names| names.get(&key));
        match stored {
            // An entry by the stored name alone: the directory does not fold
            Some(stored) if std::fs::symlink_metadata(directory.join(stored)).is_err() => {
                stored.clone()
            }
            None if folds.any() && known.stored_names < KNOWN_MOST => {
                let names = known.stored.entry(directory.to_path_buf()).or_default();
                names.insert(key, PathBuf::from(name));
                known.stored_names += 1;
                PathBuf::from(name)
            }
            _ => PathBuf::from(name),
        }
    }

    /// Keeps that `path` is a link to the file `real`
    fn keep_link(&self, path: &Path, real: &Path) {
        let is_link = std::fs::symlink_metadata(path).is_ok_and(|file| file.is_symlink());
        let (true, Some(directory), Some(name)) = (is_link, path.parent(), path.file_name()) else {
            return;
        };
        if !real.is_file() {
            return;
        }
        let link = self.real_path(directory).join(name);
        let mut known = self.known();
        if known.links.len() < KNOWN_MOST || known.links.contains_key(real) {
            let links = known.links.entry(real.to_path_buf()).or_default();
            if !links.contains(&link) && links.len() < 16 {
                links.push(link);
            }
        }
    }

    /// The path under which the file of the real path `real` is kept, where
    /// it has several hard links ([`HardLinks`])
    #[cfg(unix)]
    fn one_of_hard_links(&self, real: PathBuf, of_client: bool) -> PathBuf {
        use std::os::unix::fs::MetadataExt;
        let Ok(file) = std::fs::metadata(&real) else {
            return real;
        };
        if file.is_dir() || file.nlink() == 1 {
            return real;
        }
        let key = (file.dev(), file.ino());
        let is_it = |path: &PathBuf| {
            std::fs::metadata(path).is_ok_and(|file| (file.dev(), file.ino()) == key)
        };
        let mut known = self.known();
        if known.hard.len() >= KNOWN_MOST && !known.hard.contains_key(&key) {
            return real;
        }
        let links = known.hard.entry(key).or_default();
        if of_client {
            if links
                .client
                .as_ref()
                .is_some_and(|(client, _)| *client == real)
                || links.disk.contains(&real)
            {
                return real;
            }
            return match links.disk.iter().find(|path| is_it(path)) {
                Some(disk) => disk.clone(),
                None => {
                    links.client = Some((real.clone(), None));
                    real
                }
            };
        }
        if let Some((client, disk)) = &mut links.client
            && *client != real
            && is_it(client)
            && disk
                .as_ref()
                .is_none_or(|disk| *disk == real || !is_it(disk))
        {
            *disk = Some(real);
            return client.clone();
        }
        if !links.disk.contains(&real) {
            links.disk.push(real.clone());
        }
        real
    }

    #[cfg(not(unix))]
    fn one_of_hard_links(&self, real: PathBuf, _: bool) -> PathBuf {
        real
    }

    /// The client closed the document kept under the URI `real`: a hard
    /// link that only it named is no longer the name of the file
    fn closed(&self, real: &str) {
        let Some(path) = to_file_path(real) else {
            return;
        };
        let mut known = self.known();
        known.hard.retain(|_, links| {
            if links
                .client
                .as_ref()
                .is_some_and(|(client, _)| *client == path)
            {
                links.client = None;
            }
            links.client.is_some() || !links.disk.is_empty()
        });
    }

    /// The URI under which the server keeps the file that the URI `uri` of
    /// the client names: the URI of its real path ([`Paths::real_path`],
    /// [`from_file_path`]), one for every way the client writes the path
    /// (`c%2B%2B` or `c++`, `%c3%a9` or `é`, `file://localhost/`, `a/./b`).
    /// What is not a `file://` URI, or no URI, is returned as it is, and
    /// refused where it is used.
    pub fn real<'a>(&self, uri: &'a str) -> std::borrow::Cow<'a, str> {
        use std::borrow::Cow;
        let is_file = (uri.get(..5)).is_some_and(|scheme| scheme.eq_ignore_ascii_case("file:"));
        if !is_file || uri.parse::<lsp_types::Uri>().is_err() {
            return Cow::Borrowed(uri);
        }
        match written_path(uri).map(|path| from_file_path(self.resolve(&path, true))) {
            Some(Ok(real)) if real != uri => Cow::Owned(real),
            _ => Cow::Borrowed(uri),
        }
    }
}

/// The names of the client, of one workspace (the server proper owns one,
/// `GlobalState::names`; up to the eighteenth review, finding 1, they were
/// tables of the process, never emptied and never resolved again): for an
/// open document the URI the client opened it by, and for a folder of the
/// workspace the URI the client named it by.
///
/// A name of the client can come to name another file while the server
/// runs (a link that is given another target): [`Names::real_message`]
/// says when a message shows that, and [`Names::resolve_again`] then
/// resolves every name again.
#[derive(Default)]
pub struct Names {
    /// URI of the real path of an open document, to the URI of the client
    documents: std::collections::HashMap<String, String>,
    /// The same, from the URI of the client
    opened_as: std::collections::HashMap<String, String>,
    /// The URI the client named a folder by and the URI of its real path;
    /// neither ends with `/`
    folders: Vec<(String, String)>,
    /// The names that a document had for the client before it was opened
    /// by another, or closed: what was published under one is taken back
    /// ([`Names::take_renamed`])
    renamed: Vec<String>,
    /// The directories of the folders and of the open documents, by the
    /// URIs of their real paths, each with what the file system had there
    /// ([`directory`]): another one under the same path (a directory put
    /// in the place of this one) is other files under the names of these
    directories: std::collections::HashMap<String, Option<(u64, u64)>>,
    /// URI of the real path of a document that the client closed, to the
    /// URI it had opened it by: the file keeps that name for the client
    was_open: std::collections::HashMap<String, String>,
    paths: Paths,
}

/// What tells the directory of the real path of `uri` from another that is
/// put in its place: its device and file number. `None` where there is no
/// directory, and on a system without these numbers, where a directory in
/// the place of another is seen at the next reload or event of a watched
/// file only.
fn directory(uri: &str) -> Option<(u64, u64)> {
    #[cfg(unix)]
    {
        use std::os::unix::fs::MetadataExt;
        let uri = std::str::FromStr::from_str(uri).ok()?;
        let is = std::fs::metadata(disk_path(&uri)).ok()?;
        Some((is.dev(), is.ino()))
    }
    #[cfg(not(unix))]
    {
        let _ = uri;
        None
    }
}

/// The URI of the directory of the file of `uri`
fn directory_of(uri: &str) -> &str {
    uri.rfind('/').map_or(uri, |end| &uri[..end])
}

impl Names {
    /// The names of a workspace with the folders that the client named
    /// `folders`
    pub fn new<'a>(paths: Paths, folders: impl IntoIterator<Item = &'a str>) -> Names {
        let folders = folders
            .into_iter()
            .map(|client| {
                let client = client.trim_end_matches('/');
                (client.to_string(), real_folder(&paths, client))
            })
            .collect();
        let mut names = Names {
            folders,
            paths,
            ..Names::default()
        };
        names.paths.known().folders = names.folders.clone();
        names.directories_again();
        names
    }

    /// What the file system has now at the directories of the folders and
    /// of the open documents
    fn directories_again(&mut self) {
        let folders = self.folders.iter().map(|(_, real)| real.as_str());
        let documents = self.documents.keys().map(|real| directory_of(real));
        self.directories = (folders.chain(documents))
            .map(|uri| (uri.to_string(), directory(uri)))
            .collect();
    }

    /// True if a directory of a folder or of an open document is not the
    /// one that was there
    fn replaced(&self) -> bool {
        (self.directories.iter()).any(|(uri, was)| directory(uri) != *was)
    }

    /// The URIs of the real paths of the folders, in the order of the
    /// client
    pub fn real_folders(&self) -> impl Iterator<Item = &str> {
        self.folders.iter().map(|(_, real)| real.as_str())
    }

    /// The URI by which the client knows the file that the server keeps
    /// under `uri`: the one it opened the document by; else, for a file
    /// below a folder of the workspace, the URI below the name the client
    /// gave the folder; else `uri`.
    pub fn of_client<'a>(&self, uri: &'a str) -> std::borrow::Cow<'a, str> {
        use std::borrow::Cow;
        if let Some(document) = self.documents.get(uri).or_else(|| self.was_open.get(uri)) {
            return Cow::Owned(document.clone());
        }
        below_a_folder(&self.folders, uri)
    }

    /// Rewrite every URI of a message of the client to the URI of the real
    /// path ([`real`]), and keep the name of the client of a document that
    /// `textDocument/didOpen` opens, for the answers
    /// ([`Names::of_client`]). This is where a URI of the client enters
    /// the server proper (`GlobalState::main_loop`); the supervisor before
    /// it keeps the spelling of the client.
    ///
    /// True if the message shows that a name of the client is another
    /// file than it was: the URI of an open document, or a folder, has
    /// another real path now, or the directory of one is another under
    /// the same path. The caller then resolves every name again
    /// ([`Names::resolve_again`]).
    pub fn real_message(&mut self, message: &mut lsp_server::Message) -> bool {
        let (method, params) = match message {
            lsp_server::Message::Request(request) => (request.method.as_str(), &mut request.params),
            lsp_server::Message::Notification(notification) => {
                (notification.method.as_str(), &mut notification.params)
            }
            lsp_server::Message::Response(response) => {
                if let Some(result) = &mut response.result {
                    each_uri(result, &mut |uri| self.paths.real(uri).into_owned());
                }
                return false;
            }
        };
        let opens = method == "textDocument/didOpen";
        let mut moved = (self.folders.iter())
            .any(|(client, real)| real_folder(&self.paths, client) != *real)
            || self.replaced();
        each_uri(params, &mut |uri| {
            let real = self.paths.real(uri).into_owned();
            moved |= (self.opened_as.get(uri)).is_some_and(|before| *before != real);
            if opens {
                let before = self.of_client(&real).into_owned();
                if before != uri {
                    self.opened_as.remove(&before);
                    self.renamed.push(before);
                }
                // Also by its real path: that is then its name, not the one
                // below a folder that the client named otherwise
                self.documents.insert(real.clone(), uri.to_string());
                self.was_open.remove(&real);
                // The file that the name was before stays in `documents`
                // until the names are resolved again, which `moved` asks for
                self.opened_as.insert(uri.to_string(), real.clone());
                let of = directory_of(&real);
                if !self.directories.contains_key(of) {
                    self.directories.insert(of.to_string(), directory(of));
                }
            }
            real
        });
        moved
    }

    /// The client closed the document that the server keeps under `real`:
    /// it is no longer one of the open documents.
    pub fn closed(&mut self, real: &str) {
        let Some(client) = self.documents.remove(real) else {
            return;
        };
        if self.opened_as.get(&client).is_some_and(|of| of == real) {
            self.opened_as.remove(&client);
        }
        self.paths.closed(real);
        // The file keeps the name: nothing goes out under one that the
        // client did not open (macOS run of the Unit F review, M2)
        if self.was_open.len() < KNOWN_MOST {
            self.was_open.insert(real.to_string(), client);
        } else if self.of_client(real) != client {
            self.renamed.push(client);
        }
    }

    /// Resolve every name of the client again. The result is, for each
    /// open document whose name is another file now, the URI it was kept
    /// under and the URI of the real path now; with `Some`, also when it
    /// is empty, a name (of a document or of a folder) is another file
    /// than it was.
    pub fn resolve_again(&mut self) -> Option<Vec<(String, String)>> {
        let mut any = self.replaced();
        for (client, known) in &mut self.folders {
            let now = real_folder(&self.paths, client);
            if now != *known {
                *known = now;
                any = true;
            }
        }
        self.paths.known().folders = self.folders.clone();
        let mut moved = vec![];
        for (known, client) in &self.documents {
            // A document that was opened again since is kept under the
            // real path of that time, with its text
            if self.opened_as.get(client).is_some_and(|of| of != known) {
                moved.push((known.clone(), None));
                continue;
            }
            let now = self.paths.real(client).into_owned();
            if now != *known {
                moved.push((known.clone(), Some(now)));
            }
        }
        let mut documents = vec![];
        for (known, now) in moved {
            let client = self.documents.remove(&known);
            let now = match (now, client) {
                (Some(now), Some(client)) => {
                    self.opened_as.insert(client.clone(), now.clone());
                    self.documents.insert(now.clone(), client);
                    now
                }
                (now, _) => now.unwrap_or_default(),
            };
            documents.push((known, now));
        }
        let paths = &self.paths;
        (self.was_open).retain(|known, client| paths.real(client) == *known);
        self.directories_again();
        (any || !documents.is_empty()).then_some(documents)
    }

    /// The names by which the client knew documents that it has since
    /// opened by another name (a file of the scan below a linked folder,
    /// opened by its real path; a file opened by a second name) or closed.
    /// What the server published under such a name stays in the editor
    /// until it is taken back: the caller publishes nothing for each
    /// ([`nothing_published_under`]) and the diagnostics again, which then
    /// go under the name of now.
    pub fn take_renamed(&mut self) -> Vec<String> {
        std::mem::take(&mut self.renamed)
    }

    /// Rewrite every URI of a message of the server to the one the client
    /// knows the file by ([`Names::of_client`]): the one place where a
    /// message of the server proper is sent (`GlobalState::send`). The
    /// keys of the changes of a workspace edit are URIs too.
    pub fn client_message(&self, message: &mut lsp_server::Message) {
        let value = match message {
            lsp_server::Message::Request(request) => &mut request.params,
            lsp_server::Message::Notification(notification) => {
                if let Some(members) = notification.params.as_object_mut()
                    && members.remove(AS_IT_IS).is_some()
                {
                    return;
                }
                &mut notification.params
            }
            lsp_server::Message::Response(response) => match &mut response.result {
                Some(result) => result,
                None => return,
            },
        };
        each_uri(value, &mut |uri| self.of_client(uri).into_owned());
    }
}

/// The URI of the file `uri` below the name that the client gave the
/// folder it is in (the innermost of `folders`, each the name of the
/// client and the URI of the real path); else `uri`.
fn below_a_folder<'a>(folders: &[(String, String)], uri: &'a str) -> std::borrow::Cow<'a, str> {
    use std::borrow::Cow;
    let folder = (folders.iter())
        .filter(|(client, real)| {
            client != real
                && (uri.strip_prefix(real.as_str()))
                    .is_some_and(|rest| rest.is_empty() || rest.starts_with('/'))
        })
        .max_by_key(|(_, real)| real.len());
    match folder {
        Some((client, real)) => Cow::Owned(format!("{client}{}", &uri[real.len()..])),
        None => Cow::Borrowed(uri),
    }
}

/// The URI of the real path of the folder that the client names `client`,
/// without `/` at the end
fn real_folder(paths: &Paths, client: &str) -> String {
    paths.real(client).trim_end_matches('/').to_string()
}

/// A notification that takes back what was published under `uri`, a name
/// that the client knew a document by before ([`Names::take_renamed`]). It is
/// written with that URI and not with the name of the client for it, which
/// `uri` can have (the URI of the real path): the member [`AS_IT_IS`]
/// says so to [`Names::client_message`], which removes it.
pub fn nothing_published_under(uri: &str) -> lsp_server::Notification {
    lsp_server::Notification::new(
        "textDocument/publishDiagnostics".to_string(),
        serde_json::json!({"uri": uri, "diagnostics": [], AS_IT_IS: true}),
    )
}

/// The member of a notification whose URI is written as it is
const AS_IT_IS: &str = "fppUriAsItIs";

/// The members that are objects with URIs for keys (`WorkspaceEdit`, the
/// reports of related documents)
const KEYED_BY_URI: [&str; 2] = ["changes", "relatedDocuments"];

/// Replace every URI of `value`: each string member that names a URI
/// ([`names_a_uri`]) and each key of a member of [`KEYED_BY_URI`].
fn each_uri(value: &mut serde_json::Value, replace: &mut impl FnMut(&str) -> String) {
    match value {
        serde_json::Value::Object(members) => {
            for (name, value) in members.iter_mut() {
                match value {
                    serde_json::Value::String(uri) if names_a_uri(name) => {
                        let replaced = replace(uri);
                        if replaced != *uri {
                            *uri = replaced;
                        }
                    }
                    serde_json::Value::Object(changes) if KEYED_BY_URI.contains(&name.as_str()) => {
                        let old = std::mem::take(changes);
                        for (uri, mut edits) in old {
                            each_uri(&mut edits, replace);
                            changes.insert(replace(&uri), edits);
                        }
                    }
                    _ => each_uri(value, replace),
                }
            }
        }
        serde_json::Value::Array(items) => {
            items.iter_mut().for_each(|item| each_uri(item, replace));
        }
        _ => {}
    }
}

impl Paths {
    /// The URI of the file that the specifier `relative` of an `include`,
    /// of a location or of `.fpp-lsp` names in the file `base_uri`.
    ///
    /// It is resolved as `fpp-check` resolves it: joined to the directory
    /// of the file, `.` and `..` then removed as text (the reference does
    /// that with `java.nio.file.Path.normalize`), and the result is the
    /// file the system finds there ([`Paths::real_path`]). The directory
    /// of a file that is reached by a link to the file itself is the one
    /// of the link first, as for `fpp-check` given the link (Unit F
    /// review, area 2 F-L), then the real directory. Through a linked
    /// directory it is the real directory (seventeenth review, finding 2:
    /// the build cache of F Prime names the framework by `../../`).
    /// `None` if `base_uri` is not a `file://` URI.
    pub fn join_relative(&self, base_uri: &str, relative: &str) -> Option<String> {
        let base = to_file_path(base_uri)?;
        let links = self.known().links.get(&base).cloned().unwrap_or_default();
        let mut paths: Vec<PathBuf> = (links.iter())
            .filter(|link| self.real_path(link) == base)
            .filter_map(|link| Some(normalized(&link.parent()?.join(relative))))
            .collect();
        paths.push(normalized(&base.parent()?.join(relative)));
        let path = (paths.iter().find(|path| path.exists())).unwrap_or(&paths[0]);
        let real = from_file_path(self.real_path(path)).ok()?;
        if let Ok(written) = from_file_path(path)
            && written != real
        {
            let mut known = self.known();
            if known.written_as.len() < WRITTEN_AS_MOST {
                known.written_as.entry(real.clone()).or_insert(written);
            }
        }
        Some(real)
    }

    /// The path that a message names the file `uri` by: as `fpp-check`
    /// does, the path it is given and not the real one. That is the path
    /// as a specifier wrote it, below the name that the client gave the
    /// folder (Unit F review, area 2: `cannot open file` named the real
    /// directory of a workspace opened through a link or in another case).
    pub fn path_in_a_message(&self, uri: &str) -> Option<PathBuf> {
        let known = self.known();
        let written = known.written_as.get(uri).map_or(uri, String::as_str);
        to_file_path(&below_a_folder(&known.folders, written))
    }
}

/// The most names that are kept as written ([`Known::written_as`]): past
/// that a message names the real path
const WRITTEN_AS_MOST: usize = 4096;

#[cfg(all(test, not(windows)))]
mod tests {
    use super::*;

    /// The member of a message that the field `name` of a type is
    fn member(name: &str) -> String {
        let mut member = String::new();
        let mut upper = false;
        for letter in name.chars() {
            match letter {
                '_' => upper = true,
                _ if upper => {
                    member.extend(letter.to_uppercase());
                    upper = false;
                }
                _ => member.push(letter),
            }
        }
        member
    }

    /// Every field of type `Uri` of the protocol types and of the requests
    /// of this server is a member that [`each_uri`] rewrites (Unit F
    /// review, area 2 F-D: `DocumentLink.target` was not). The fields are
    /// read from the source of `lsp-types`, not from a list here.
    /// macOS run of the Unit F close-out, A: the server asked macOS for
    /// the path of a FIFO by opening it, and waited for a writer. What is
    /// not a regular file or a directory is not opened, and its real path
    /// is found by its name. (The open itself is of macOS; there the test
    /// `a_fifo_does_not_block_the_server` has the server.)
    #[test]
    fn a_fifo_is_not_opened() {
        use std::os::unix::ffi::OsStrExt;
        let directory = std::env::temp_dir().join(format!("fpp-uri-fifo-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&directory);
        std::fs::create_dir_all(&directory).unwrap();
        let directory = directory.canonicalize().unwrap();
        let (file, fifo) = (directory.join("a.fpp"), directory.join("z.fpp"));
        std::fs::write(&file, "").unwrap();
        let name = std::ffi::CString::new(fifo.as_os_str().as_bytes()).unwrap();
        // SAFETY: `name` ends with NUL
        assert_eq!(unsafe { libc::mkfifo(name.as_ptr(), 0o600) }, 0);
        std::os::unix::fs::symlink(&fifo, directory.join("link.fpp")).unwrap();
        assert!(may_be_opened(&file) && may_be_opened(&directory));
        assert!(!may_be_opened(&fifo), "a FIFO");
        assert!(!may_be_opened(&directory.join("link.fpp")), "a link to it");
        assert!(!may_be_opened(Path::new("/dev/null")), "a device");
        assert!(!may_be_opened(&directory.join("none")));
        let paths = Paths::default();
        assert_eq!(paths.real_path(&fifo), fifo);
        assert_eq!(paths.real_path(&directory.join("link.fpp")), fifo);
        std::fs::remove_dir_all(&directory).unwrap();
    }

    /// macOS run of the Unit F close-out, C: the case and the form of
    /// Unicode are folded apart. A case-sensitive volume of APFS takes
    /// `é` composed and decomposed for one name, and `A` and `a` for two.
    #[test]
    fn the_case_and_the_form_are_folded_apart() {
        let name = |text: &str| std::ffi::OsString::from(text);
        let (nfc, nfd, upper) = (name("\u{e9}.fpp"), name("e\u{301}.fpp"), name("\u{c9}.FPP"));
        let case = Folds {
            case: true,
            form: false,
        };
        let form = Folds {
            case: false,
            form: true,
        };
        let both = Folds {
            case: true,
            form: true,
        };
        let none = Folds::default();
        assert_eq!(folded(&nfc, form), folded(&nfd, form));
        assert_ne!(folded(&nfc, form), folded(&upper, form));
        assert_ne!(folded(&name("A"), form), folded(&name("a"), form));
        assert_eq!(folded(&nfc, case), folded(&upper, case));
        assert_ne!(folded(&nfc, case), folded(&nfd, case));
        assert_eq!(folded(&nfd, both), folded(&upper, both));
        assert_ne!(folded(&nfc, none), folded(&nfd, none));
        assert_ne!(folded(&nfc, none), folded(&upper, none));
        assert!(!none.any() && case.any() && form.any());
        // The names that can say what a directory folds
        assert_eq!(in_other_case(&name("a.Fpp")), Some(name("A.fPP")));
        assert_eq!(in_other_case(&name("\u{e9}")), Some(name("\u{c9}")));
        assert_eq!(in_other_case(&name("1.2")), None);
        assert_eq!(in_other_form(&nfc), Some(nfd.clone()));
        assert_eq!(in_other_form(&nfd), Some(nfc));
        assert_eq!(in_other_form(&name("a.fpp")), None);
        assert_eq!(in_other_form(&name("\u{65e5}")), None);
        // What no name says: not the answer for the other one
        let untold = folds_untold(Path::new("/"), Some(false), Some(true));
        assert_eq!(untold, form);
        let untold = folds_untold(Path::new("/"), Some(true), Some(false));
        assert_eq!(untold, case);
    }

    #[test]
    fn every_uri_member_of_the_protocol() {
        let lock = include_str!("../../Cargo.lock");
        let version = (lock.split("name = \"lsp-types\"\nversion = \"").nth(1))
            .and_then(|rest| rest.split('"').next())
            .unwrap();
        let home = std::env::var_os("CARGO_HOME").map_or_else(
            || PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cargo"),
            PathBuf::from,
        );
        let source = (std::fs::read_dir(home.join("registry/src"))
            .unwrap()
            .flatten())
        .map(|registry| registry.path().join(format!("lsp-types-{version}/src")))
        .find(|source| source.is_dir())
        .expect("the source of lsp-types in the registry of cargo");
        let mut sources = vec![include_str!("lsp_ext.rs").to_string()];
        for file in std::fs::read_dir(&source).unwrap() {
            let file = file.unwrap().path();
            // The index format of LSIF is no message of the protocol
            if file.extension().is_some_and(|rs| rs == "rs") && !file.ends_with("lsif.rs") {
                sources.push(std::fs::read_to_string(file).unwrap());
            }
        }
        let is_uri = |kind: &str| {
            kind.split(|letter: char| !letter.is_alphanumeric())
                .any(|word| word == "Uri")
        };
        let mut members = std::collections::BTreeSet::new();
        for line in sources.iter().flat_map(|source| source.lines()) {
            let Some((name, kind)) = line
                .trim()
                .strip_prefix("pub ")
                .and_then(|l| l.split_once(": "))
            else {
                continue;
            };
            let kind = kind.split("//").next().unwrap();
            if name.starts_with("fn ") || !is_uri(kind) {
                continue;
            }
            let member = member(name);
            match kind.contains("HashMap<Uri") {
                true => assert!(KEYED_BY_URI.contains(&member.as_str()), "{line}"),
                false => assert!(names_a_uri(&member), "{line}"),
            }
            members.insert(member);
        }
        for member in ["uri", "target", "targetUri", "rootUri", "changes"] {
            assert!(members.contains(member), "{member} not read: {members:?}");
        }
    }

    /// One real URI for every way the client writes a path, and the text
    /// of a document is not looked at
    #[test]
    fn real_is_one_form() {
        let paths = Paths::default();
        for written in [
            "file:///p/c%2B%2B/a.fpp",
            "file:///p/c%2b%2b/a.fpp",
            "file:///p/c++/a.fpp",
            "FILE:///p/x/../c++/a.fpp",
            "file://localhost/p/c++/./a.fpp",
            "file:/p//c++/a.fpp",
        ] {
            assert_eq!(paths.real(written), "file:///p/c++/a.fpp", "{written}");
        }
        assert_eq!(
            paths.real("file:///p/a%5bb%5D/%c3%a9"),
            "file:///p/a%5Bb%5D/%C3%A9"
        );
        assert_eq!(paths.real("untitled:Untitled-1"), "untitled:Untitled-1");
        let mut names = Names::new(paths, []);
        let mut message = lsp_server::Message::Notification(lsp_server::Notification::new(
            "textDocument/didOpen".to_string(),
            serde_json::json!({
                "textDocument": {"uri": "file:///c%2B%2B/a.fpp", "text": "file:///c%2B%2B"},
                "items": [{"scopeUri": "file:///c%2B%2B", "target": "file:///c%2B%2B"}],
            }),
        ));
        names.real_message(&mut message);
        let lsp_server::Message::Notification(mut notification) = message else {
            unreachable!()
        };
        assert_eq!(
            notification.params,
            serde_json::json!({
                "textDocument": {"uri": "file:///c++/a.fpp", "text": "file:///c%2B%2B"},
                "items": [{"scopeUri": "file:///c++", "target": "file:///c++"}],
            })
        );
        // Back in the spelling of the client, `target` too
        notification.params = serde_json::json!({"target": "file:///c++/a.fpp"});
        let mut message = lsp_server::Message::Notification(notification);
        names.client_message(&mut message);
        let lsp_server::Message::Notification(notification) = message else {
            unreachable!()
        };
        assert_eq!(
            notification.params,
            serde_json::json!({"target": "file:///c%2B%2B/a.fpp"})
        );
    }

    #[test]
    fn join_relative_same_dir() {
        assert_eq!(
            Paths::default()
                .join_relative("file:///a/b/Top.fpp", "Defs.fppi")
                .unwrap(),
            "file:///a/b/Defs.fppi"
        );
    }

    #[test]
    fn join_relative_parent_and_subdir() {
        assert_eq!(
            Paths::default()
                .join_relative("file:///a/b/Top.fpp", "../c/Defs.fppi")
                .unwrap(),
            "file:///a/c/Defs.fppi"
        );
    }

    #[test]
    fn join_relative_encodes_new_segments() {
        assert_eq!(
            Paths::default()
                .join_relative("file:///a/b/Top.fpp", "sub dir/D.fppi")
                .unwrap(),
            "file:///a/b/sub%20dir/D.fppi"
        );
    }

    #[test]
    fn join_relative_preserves_base_encoding() {
        // A space already encoded in the base URI is not double-encoded.
        assert_eq!(
            Paths::default()
                .join_relative("file:///a/my%20proj/Top.fpp", "D.fppi")
                .unwrap(),
            "file:///a/my%20proj/D.fppi"
        );
    }

    #[test]
    fn join_relative_does_not_escape_root() {
        assert_eq!(
            Paths::default()
                .join_relative("file:///Top.fpp", "../../x.fppi")
                .unwrap(),
            "file:///x.fppi"
        );
    }

    #[test]
    fn roundtrips_plain_path() {
        let uri = from_file_path("/proj/custom/locs.fpp").unwrap();
        assert_eq!(uri, "file:///proj/custom/locs.fpp");
        assert_eq!(
            to_file_path(&uri).unwrap(),
            PathBuf::from("/proj/custom/locs.fpp")
        );
    }

    #[test]
    fn encodes_and_decodes_spaces() {
        let uri = from_file_path("/proj/a b/c.fpp").unwrap();
        assert_eq!(uri, "file:///proj/a%20b/c.fpp");
        assert_eq!(
            to_file_path(&uri).unwrap(),
            PathBuf::from("/proj/a b/c.fpp")
        );
    }

    #[test]
    fn relative_path_is_rejected() {
        assert!(from_file_path("relative/path.fpp").is_err());
    }

    #[test]
    fn non_file_uri_is_none() {
        assert!(to_file_path("http://example.com/x").is_none());
    }
}
