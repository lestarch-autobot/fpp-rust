//! `file://` URI conversions.
//!
//! Path <-> `file://` URI conversion is delegated to the `url` crate, whose
//! [`Url::from_file_path`]/[`Url::to_file_path`] correctly handle the platform
//! edge cases a hand-rolled string mangler misses — notably Windows drive
//! letters, UNC paths (`\\server\share`, as seen under WSL/network mounts) and
//! verbatim (`\\?\`) prefixes. Only the purely lexical [`join_relative`] (which
//! resolves `include`/`locs` specifiers against a base URI without touching the
//! filesystem) is implemented locally on top of `percent-encoding`.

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
/// The rewriting is lexical: the file system is not asked. A path through a
/// symbolic link and the path it links to stay two URIs, as they are two
/// files to `fpp-check`, and a file system that takes two names for one file
/// (letter case, Unicode normalization) is not followed either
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

/// Resolve a `relative` path (as written in an `include`/`locs` specifier)
/// against a base `file://` URI, producing a new `file://` URI **purely
/// lexically** — no filesystem access.
///
/// This is deliberately not a path→`canonicalize`→URI round-trip. Canonicalizing
/// resolves symlinks (and `/var`→`/private/var` style aliases), which moves the
/// result into a *different* URI identity space than the one the editor uses to
/// key documents. Since document URIs are the keys for the VFS, the analysis
/// caches, and the use-def map, any such divergence silently breaks cross-file
/// symbol resolution (e.g. semantic highlighting of symbol uses). Keeping the
/// resolution lexical guarantees the include URI shares the base's space.
///
/// `.` and empty segments are dropped and `..` pops the preceding segment, the
/// same normalization a URL library performs for a relative reference. Segments
/// coming from `relative` are percent-encoded to match the URI space; segments
/// already in the base URI are left as-is (already encoded). Returns `None` if
/// `base_uri` is not a `file://` URI.
pub fn join_relative(base_uri: &str, relative: &str) -> Option<String> {
    let rest = base_uri.strip_prefix("file://")?;

    // Split the base path into its (already percent-encoded) segments and drop
    // the final one — the base file name — so `relative` resolves against the
    // base's *directory*, matching filesystem relative-path semantics.
    let mut segments: Vec<String> = rest.split('/').map(str::to_string).collect();
    segments.pop();

    // An absolute `relative` (rare, but valid) resets to the filesystem root.
    if relative.starts_with('/') {
        segments = vec![String::new()];
    }

    for part in relative.split(['/', '\\']) {
        match part {
            "" | "." => {}
            ".." => {
                // Keep the leading empty segment (the root) so we never escape
                // above `file:///`.
                if segments.len() > 1 {
                    segments.pop();
                }
            }
            seg => segments.push(percent_encode(seg.as_bytes(), PATH_SET).to_string()),
        }
    }

    let joined = format!("file://{}", segments.join("/"));
    Some(canonical(&joined).into_owned())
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
