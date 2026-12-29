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

/// The one way a `file://` URI is written in the server: the URI that
/// [`from_file_path`] makes of the path the URI names (see there).
///
/// A client may write one path in several ways: `c%2B%2B` or `c++`,
/// `%c3%a9` or `%C3%A9` or `é`, `a/../b`. Documents, analysis results and
/// diagnostics are kept by URI, so two writings of one path would be two
/// files (and every definition of the file a redefinition). The server
/// therefore rewrites every URI of every message of the client as this
/// function does, in the one place where a message is read
/// ([`canonical_message`], called by `transport::parse`), and makes every URI
/// of its own from a path with [`from_file_path`] or [`join_relative`], which
/// give the same form.
///
/// The rewriting is lexical: the file system is not asked here. Which file
/// a URI names (through a symbolic link, in another letter case or Unicode
/// form) is the next step, [`real`], which asks the file system
/// (`docs/lsp-robustness.md`, "One file, one URI").
///
/// A URI that is not a `file://` URI, or names no local path, is returned as
/// it is written, and so is a name that is no URI at all (a raw space,
/// `%zz`): the request that carries it is refused, as before.
pub fn canonical(uri: &str) -> std::borrow::Cow<'_, str> {
    use std::borrow::Cow;
    if !uri
        .get(..5)
        .is_some_and(|scheme| scheme.eq_ignore_ascii_case("file:"))
    {
        return Cow::Borrowed(uri);
    }
    // A name that is no URI is refused where it is used, not repaired here
    if uri.parse::<lsp_types::Uri>().is_err() {
        return Cow::Borrowed(uri);
    }
    match to_file_path(uri).map(from_file_path) {
        Some(Ok(canonical)) if canonical != uri => Cow::Owned(canonical),
        _ => Cow::Borrowed(uri),
    }
}

/// Whether the member `name` of an object of a message holds a URI: `uri`,
/// and every name that ends in `Uri` (`rootUri`, `scopeUri`, `targetUri`,
/// `oldUri`, `newUri`). The protocol and the requests of this server
/// (`lsp_ext.rs`) name a URI in no other way; a test reads the parameter
/// types for that (`every_uri_member_is_named_so`).
fn names_a_uri(name: &str) -> bool {
    name == "uri" || name.ends_with("Uri")
}

/// Rewrite every URI of a message of the client to its canonical form
/// ([`canonical`]). The text of a document is no member that names a URI and
/// is not looked at.
pub fn canonical_message(message: &mut serde_json::Value) {
    match message {
        serde_json::Value::Object(members) => {
            for (name, value) in members.iter_mut() {
                match value {
                    serde_json::Value::String(uri) if names_a_uri(name) => {
                        if let std::borrow::Cow::Owned(canonical) = canonical(uri) {
                            *uri = canonical;
                        }
                    }
                    _ => canonical_message(value),
                }
            }
        }
        serde_json::Value::Array(items) => items.iter_mut().for_each(canonical_message),
        _ => {}
    }
}

/// The path of the file that `path` names to the system, without a
/// symbolic link and without `.` or `..`: what `realpath` gives, also for a
/// path whose end does not exist (what exists of it is resolved, the rest
/// is kept as written; `..` after a name that does not exist removes it).
///
/// A file has many paths (through a linked directory, `/tmp` and
/// `/private/tmp`, on some systems in another letter case or another
/// Unicode form) and one real path. The server keeps a file under the URI
/// of its real path ([`real`]), so every path it is reached by is one file.
pub fn real_path(path: &Path) -> PathBuf {
    if let Ok(real) = fpp_fs_canonicalize(path) {
        return real;
    }
    let mut real = PathBuf::new();
    // Whether `real` exists so far: after the first name that does not,
    // the system is no longer asked
    let mut exists = true;
    for component in path.components() {
        match component {
            std::path::Component::CurDir => {}
            std::path::Component::ParentDir => {
                real.pop();
            }
            std::path::Component::Normal(name) => {
                real.push(name);
                if exists {
                    match fpp_fs_canonicalize(&real) {
                        Ok(resolved) => real = resolved,
                        Err(_) => exists = false,
                    }
                }
            }
            root => real.push(root),
        }
    }
    real
}

/// `std::fs::canonicalize`, without the verbatim prefix (`\\?\`) that it
/// puts before a path on Windows and that no URI is made of
fn fpp_fs_canonicalize(path: &Path) -> std::io::Result<PathBuf> {
    let real = std::fs::canonicalize(path)?;
    #[cfg(unix)]
    let real = first_path_of_the_file(real);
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

/// The path that the file of the real path `real` was first reached by.
///
/// `realpath` leaves a name as it was written where the file system takes
/// names that differ in letter case or in Unicode form for one (a
/// directory of ext4 with case folding on Linux; measured: the name comes
/// back as it went in), so two real paths can be one file. The file system
/// says which file a path is by its device and its number there, and the
/// server folds nothing itself. A file with more than one link is left
/// alone: two links are two files to `fpp-check`, which reports what the
/// second defines again.
#[cfg(unix)]
fn first_path_of_the_file(real: PathBuf) -> PathBuf {
    use std::os::unix::fs::MetadataExt;
    type Files = std::collections::HashMap<(u64, u64), PathBuf>;
    static FIRST: std::sync::Mutex<Option<Files>> = std::sync::Mutex::new(None);
    let Ok(file) = std::fs::metadata(&real) else {
        return real;
    };
    if !file.is_dir() && file.nlink() != 1 {
        return real;
    }
    let key = (file.dev(), file.ino());
    let mut first = FIRST
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    let first = first.get_or_insert_with(Files::new);
    match first.get(&key) {
        Some(known) if *known == real => real,
        // The file of the first path may be another by now
        Some(known)
            if std::fs::metadata(known).is_ok_and(|known| (known.dev(), known.ino()) == key) =>
        {
            known.clone()
        }
        _ => {
            first.insert(key, real.clone());
            real
        }
    }
}

/// The URI under which the server keeps the file that `uri` names: the
/// URI of its real path ([`real_path`], [`from_file_path`]). A URI that is
/// not a `file://` URI is returned as it is.
pub fn real(uri: &str) -> std::borrow::Cow<'_, str> {
    use std::borrow::Cow;
    let uri = canonical(uri);
    // What is not a URI stays what it is, and is refused where it is used
    let path = match uri.starts_with("file:") && uri.parse::<lsp_types::Uri>().is_ok() {
        true => to_file_path(&uri),
        false => None,
    };
    match path.map(|path| from_file_path(real_path(&path))) {
        Some(Ok(real)) if real != *uri => Cow::Owned(real),
        _ => uri,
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
    pub fn new<'a>(folders: impl IntoIterator<Item = &'a str>) -> Names {
        let folders = folders
            .into_iter()
            .map(|client| {
                let client = canonical(client);
                let client = client.trim_end_matches('/');
                (client.to_string(), real_folder(client))
            })
            .collect();
        let mut names = Names {
            folders,
            ..Names::default()
        };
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
        if let Some(document) = self.documents.get(uri) {
            return Cow::Owned(document.clone());
        }
        let folder = (self.folders.iter())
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
                    each_uri(result, &mut |uri| real(uri).into_owned());
                }
                return false;
            }
        };
        let opens = method == "textDocument/didOpen";
        let mut moved = (self.folders.iter()).any(|(client, real)| real_folder(client) != *real)
            || self.replaced();
        each_uri(params, &mut |uri| {
            let real = real(uri).into_owned();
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
    /// its name is forgotten. What was published under it is taken back
    /// ([`Names::take_renamed`]) where the file has another name without
    /// it (a file below a folder that the client named otherwise).
    pub fn closed(&mut self, real: &str) {
        let Some(client) = self.documents.remove(real) else {
            return;
        };
        if self.opened_as.get(&client).is_some_and(|of| of == real) {
            self.opened_as.remove(&client);
        }
        if self.of_client(real) != client {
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
            let now = real_folder(client);
            if now != *known {
                *known = now;
                any = true;
            }
        }
        let mut moved = vec![];
        for (known, client) in &self.documents {
            // A document that was opened again since is kept under the
            // real path of that time, with its text
            if self.opened_as.get(client).is_some_and(|of| of != known) {
                moved.push((known.clone(), None));
                continue;
            }
            let now = real(client).into_owned();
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

/// The URI of the real path of the folder that the client names `client`,
/// without `/` at the end
fn real_folder(client: &str) -> String {
    real(client).trim_end_matches('/').to_string()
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

/// Replace every URI of `value`: each string member that names a URI
/// ([`names_a_uri`]) and each key of a member `changes` (of a
/// `WorkspaceEdit`).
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
                    serde_json::Value::Object(changes) if name == "changes" => {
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

/// The URI of the file that the specifier `relative` of an `include`, of a
/// location or of `.fpp-lsp` names in the file `base_uri`.
///
/// It is resolved as `fpp-check` resolves it when it is run in the
/// directory of the file: the specifier is joined to the real directory
/// (`base_uri` is a URI of the server and so of a real path), `.` and `..`
/// are then removed as text (the reference does that with
/// `java.nio.file.Path.normalize`: for `lnk/../x.fpp` it reads `x.fpp`
/// beside the specifier, also where `lnk` is a link to another
/// directory), and the result is the file the system finds there
/// ([`real_path`]).
///
/// The build cache of F Prime names the framework by `../../` from the
/// cache. Up to the seventeenth review (finding 2) the path was joined to
/// the URI the client gave, so for a project opened through a link the
/// framework was looked for beside the link, its files were not found and
/// their symbols were `not defined`. `None` if `base_uri` is not a
/// `file://` URI.
pub fn join_relative(base_uri: &str, relative: &str) -> Option<String> {
    let base = to_file_path(base_uri)?;
    let mut path = PathBuf::new();
    for component in base.parent()?.join(relative).components() {
        match component {
            std::path::Component::CurDir => {}
            std::path::Component::ParentDir => {
                path.pop();
            }
            other => path.push(other),
        }
    }
    let real = from_file_path(real_path(&path)).ok()?;
    if let Ok(written) = from_file_path(&path)
        && written != real
    {
        let mut written_as = WRITTEN_AS
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        if written_as.len() < WRITTEN_AS_MOST {
            written_as.entry(real.clone()).or_insert(written);
        }
    }
    Some(real)
}

/// By the URI of a real path, the URI of the path that a specifier named
/// it by first, where that is another: a message names the file as it is
/// written (`cannot open file .../z.fpp` for a link `z.fpp` to a file that
/// is not read, as the reference says it, and not the name of the target)
static WRITTEN_AS: std::sync::Mutex<std::collections::BTreeMap<String, String>> =
    std::sync::Mutex::new(std::collections::BTreeMap::new());

/// The most names that are kept in [`WRITTEN_AS`]: past that a message
/// names the real path
const WRITTEN_AS_MOST: usize = 4096;

/// The path that a message names the file `uri` by
pub fn path_in_a_message(uri: &str) -> Option<PathBuf> {
    let written_as = WRITTEN_AS
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner());
    to_file_path(written_as.get(uri).map_or(uri, String::as_str))
}

#[cfg(all(test, not(windows)))]
mod tests {
    use super::*;

    /// The requests of this server name a URI as [`names_a_uri`] expects
    /// (the protocol's own members are `uri` and `...Uri` by its
    /// specification)
    #[test]
    fn every_uri_member_is_named_so() {
        let mut members = 0;
        for line in include_str!("lsp_ext.rs").lines() {
            let Some((name, kind)) = line
                .trim()
                .strip_prefix("pub ")
                .and_then(|l| l.split_once(": "))
            else {
                continue;
            };
            if kind.contains("Uri") {
                members += 1;
                assert!(names_a_uri(name) || name.ends_with("_uri"), "{line}");
            }
        }
        assert!(members > 0);
    }

    #[test]
    fn canonical_is_one_form() {
        for written in [
            "file:///p/c%2B%2B/a.fpp",
            "file:///p/c%2b%2b/a.fpp",
            "file:///p/c++/a.fpp",
            "FILE:///p/x/../c++/a.fpp",
            "file://localhost/p/c++/./a.fpp",
        ] {
            assert_eq!(canonical(written), "file:///p/c++/a.fpp", "{written}");
        }
        assert_eq!(
            canonical("file:///p/a%5bb%5D/%c3%a9"),
            "file:///p/a%5Bb%5D/%C3%A9"
        );
        assert_eq!(canonical("untitled:Untitled-1"), "untitled:Untitled-1");
        let mut message = serde_json::json!({
            "params": {
                "textDocument": {"uri": "file:///c%2B%2B/a.fpp", "text": "file:///c%2B%2B"},
                "rootUri": "file:///c%2B%2B",
                "items": [{"scopeUri": "file:///c%2B%2B"}],
            }
        });
        canonical_message(&mut message);
        assert_eq!(
            message,
            serde_json::json!({
                "params": {
                    "textDocument": {"uri": "file:///c++/a.fpp", "text": "file:///c%2B%2B"},
                    "rootUri": "file:///c++",
                    "items": [{"scopeUri": "file:///c++"}],
                }
            })
        );
    }

    #[test]
    fn join_relative_same_dir() {
        assert_eq!(
            join_relative("file:///a/b/Top.fpp", "Defs.fppi").unwrap(),
            "file:///a/b/Defs.fppi"
        );
    }

    #[test]
    fn join_relative_parent_and_subdir() {
        assert_eq!(
            join_relative("file:///a/b/Top.fpp", "../c/Defs.fppi").unwrap(),
            "file:///a/c/Defs.fppi"
        );
    }

    #[test]
    fn join_relative_encodes_new_segments() {
        assert_eq!(
            join_relative("file:///a/b/Top.fpp", "sub dir/D.fppi").unwrap(),
            "file:///a/b/sub%20dir/D.fppi"
        );
    }

    #[test]
    fn join_relative_preserves_base_encoding() {
        // A space already encoded in the base URI is not double-encoded.
        assert_eq!(
            join_relative("file:///a/my%20proj/Top.fpp", "D.fppi").unwrap(),
            "file:///a/my%20proj/D.fppi"
        );
    }

    #[test]
    fn join_relative_does_not_escape_root() {
        assert_eq!(
            join_relative("file:///Top.fpp", "../../x.fppi").unwrap(),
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
