//! One file is one document, however the client writes its URI (finding 2
//! of the sixteenth external review of unit F).
//!
//! An editor percent-encodes characters of a path that the server, making a
//! URI of a path it found on disk, leaves as they are (`c%2B%2B` and `c++`).
//! Kept by the URI as received, the two were two files, and every
//! definition of the file a `redefinition of symbol` of itself. The server
//! rewrites every URI of a message of the client to one form where the
//! message is read (`uri::canonical`, `docs/lsp-robustness.md`, "One file,
//! one URI").

mod support;

use serde_json::json;
use support::{Client, Workspace};

const A: &str = "constant a = 1\n";
const B: &str = "constant b = a + 1\n";

/// The URI of `path` with every byte but the unreserved characters and `/`
/// percent-encoded, as `vscode-uri` writes it; hex digits in upper or lower
/// case
fn encoded(path: &std::path::Path, upper: bool) -> String {
    let mut uri = String::from("file://");
    for byte in path.to_str().unwrap().bytes() {
        match byte {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'.' | b'_' | b'~' | b'/' => {
                uri.push(byte as char)
            }
            _ if upper => uri.push_str(&format!("%{byte:02X}")),
            _ => uri.push_str(&format!("%{byte:02x}")),
        }
    }
    uri
}

/// The URI the server writes for `path`: the characters of a path of RFC
/// 3986 as they are, every other byte encoded with upper-case hex
fn canonical(path: &std::path::Path) -> String {
    let mut uri = String::from("file://");
    for byte in path.to_str().unwrap().bytes() {
        match byte {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' => uri.push(byte as char),
            _ if b"-._~!$&'()*+,;=:@/".contains(&byte) => uri.push(byte as char),
            _ => uri.push_str(&format!("%{byte:02X}")),
        }
    }
    uri
}

/// The valid model `a.fpp`, `b.fpp` in the directory `directory` of a
/// workspace that the server scans, opened under the URIs that `uri` makes
/// of the two paths: no diagnostic in any file, and the definition of `a`
/// asked from `b.fpp` is in the one `a.fpp`.
fn one_file(name: &str, directory: &str, uri: impl Fn(&std::path::Path) -> String) {
    let (a, b) = (format!("{directory}/a.fpp"), format!("{directory}/b.fpp"));
    let workspace = Workspace::new(name, &[(&a, A), (&b, B)]);
    let mut client = Client::start(&workspace);
    let (a, b) = (uri(&workspace.path(&a)), uri(&workspace.path(&b)));
    client.open(&a, A);
    client.open(&b, B);
    client.sync();
    client.sync();
    let published = client.all_diagnostics();
    assert!(
        published.is_empty(),
        "{directory:?} opened as {a}: {published:?}"
    );
    let answer = client.request(
        "textDocument/definition",
        json!({"textDocument": {"uri": b}, "position": {"line": 0, "character": 13}}),
    );
    let places = match &answer["result"] {
        serde_json::Value::Array(places) => places.clone(),
        serde_json::Value::Null => Vec::new(),
        place => vec![place.clone()],
    };
    assert_eq!(places.len(), 1, "{directory:?} opened as {b}: {answer}");
    let place = places[0]
        .get("uri")
        .or_else(|| places[0].get("targetUri"))
        .and_then(|uri| uri.as_str())
        .unwrap()
        .to_string();
    // The answer names the file as the server writes every URI
    let canonical = canonical(&workspace.path(&format!("{directory}/a.fpp")));
    assert_eq!(place, canonical, "{directory:?} opened as {b}");
    client.stop();
}

/// The directory names of the review, and others an editor encodes
const DIRECTORIES: &[(&str, &str)] = &[
    ("plus", "c++"),
    ("ampersand", "a&b"),
    ("comma", "a,b"),
    ("equals", "a=b"),
    ("at", "a@b"),
    ("parentheses", "a(b)"),
    ("apostrophe", "a'b"),
    ("exclamation", "a!b"),
    ("dollar", "a$b"),
    ("semicolon", "a;b"),
    ("space", "a b"),
    ("non_ascii", "é λ"),
    ("brackets", "a[b]"),
    ("hash", "x#y"),
    ("percent", "p%q"),
    ("tilde", "a~b"),
    ("colon", "a:b"),
    ("star", "a*b"),
    ("plain", "plain"),
];

#[test]
fn every_byte_encoded_with_upper_case_hex() {
    for (name, directory) in DIRECTORIES {
        one_file(&format!("uri_upper_{name}"), directory, |path| {
            encoded(path, true)
        });
    }
}

#[test]
fn every_byte_encoded_with_lower_case_hex() {
    for (name, directory) in DIRECTORIES {
        one_file(&format!("uri_lower_{name}"), directory, |path| {
            encoded(path, false)
        });
    }
}

/// The path as it is, where a URI can hold it so: the characters that end
/// the path of a URI (`#`, `?`) or start an escape (`%`) are left out, and
/// so are those that are no characters of a URI
#[test]
fn nothing_encoded() {
    for (name, directory) in DIRECTORIES {
        if directory.contains(['#', '%', ' ', '[', ']']) || !directory.is_ascii() {
            continue;
        }
        one_file(&format!("uri_raw_{name}"), directory, |path| {
            format!("file://{}", path.display())
        });
    }
}

/// `..` and `.` segments, written out or percent-encoded, name the same file
#[test]
fn dot_segments() {
    for (name, dots) in [("plain", "x/../"), ("encoded", "x/%2E%2e/"), ("one", "./")] {
        one_file(&format!("uri_dots_{name}"), "c++", |path| {
            let uri = encoded(path, true);
            let (directory, file) = uri.rsplit_once('/').unwrap();
            format!("{directory}/{dots}{file}")
        });
    }
}

/// A scheme in upper case and an empty or `localhost` authority
#[test]
fn scheme_and_authority() {
    for (name, start) in [("upper", "FILE://"), ("localhost", "file://localhost")] {
        one_file(&format!("uri_scheme_{name}"), "c++", |path| {
            encoded(path, true).replacen("file://", start, 1)
        });
    }
}

/// What is NOT one file (`docs/lsp-robustness.md`, "One file, one URI"):
/// the server does not ask the file system whether two paths are one file.
/// A file opened through a symbolic link to its directory is another file
/// than the one the server found by scanning, as the two paths are two
/// files to `fpp-check` (`fpp-check d/a.fpp link/a.fpp`: `redefinition of
/// symbol a`). The workspace opened through the link, and everything in it
/// named through the link, is one file each.
#[cfg(unix)]
#[test]
fn a_symbolic_link_is_not_followed() {
    let workspace = Workspace::new("uri_symlink", &[("d/a.fpp", A)]);
    std::os::unix::fs::symlink(workspace.path("d"), workspace.path("link")).unwrap();
    // The scan does not follow the link: `d/a.fpp` is the one file it finds
    let mut client = Client::start(&workspace);
    let through_link = workspace.uri("link/a.fpp");
    client.open(&through_link, A);
    let diagnostics = client.diagnostics_when(&through_link, |d| !d.is_empty());
    let messages: Vec<&str> = diagnostics.iter().map(|d| d.4.as_str()).collect();
    assert_eq!(messages, ["redefinition of symbol a"]);
    client.stop();
}

/// A workspace whose root is given through a symbolic link: every file is
/// named through the link by the server and by the client, and is one file
#[cfg(unix)]
#[test]
fn a_workspace_below_a_symbolic_link() {
    let real = Workspace::new(
        "uri_symlink_root_real",
        &[("c++/a.fpp", A), ("c++/b.fpp", B)],
    );
    let holder = Workspace::new("uri_symlink_root", &[(".fpp-lsp", "")]);
    std::os::unix::fs::symlink(real.path(""), holder.path("link")).unwrap();
    let root = format!("{}/link", holder.root_uri());
    let mut client = Client::spawn();
    let result = client.request(
        "initialize",
        json!({
            "processId": null,
            "rootUri": root,
            "workspaceFolders": [{"uri": root, "name": "test"}],
            "capabilities": {},
        }),
    );
    assert!(result.get("result").is_some(), "{result}");
    client.notify("initialized", json!({}));
    client.sync();
    let a = encoded(&holder.path("link/c++/a.fpp"), true);
    let b = encoded(&holder.path("link/c++/b.fpp"), false);
    client.open(&a, A);
    client.open(&b, B);
    client.sync();
    client.sync();
    let published = client.all_diagnostics();
    assert!(published.is_empty(), "{published:?}");
    client.stop();
}
