//! What `.fpp-lsp` names decides the project: a locs file that cannot be
//! read is no project (area 2 of the review of unit F, F-G), and a scan
//! reads every `.fpp` file, also one that an ignore file names (F-K).

mod support;

use serde_json::json;
use support::{Client, Workspace};

const A: &str = "constant a = 1\n";
/// `fpp-check` of this file with `a.fpp`: `symbol nosuch is not defined`;
/// alone, `symbol a is not defined` first.
const B: &str = "constant b = a\nconstant c = nosuch\n";
/// Files of a workspace: (path, text).
type Files = &'static [(&'static str, &'static str)];
const LOCS: &str = "locate constant a at \"a.fpp\"\n";

/// The messages shown that are about a locs file that cannot be read.
fn notices(client: &mut Client) -> Vec<String> {
    let mut all = client.messages_shown();
    all.retain(|message| message.contains("cannot be read"));
    all
}

/// The state of a server whose `.fpp-lsp` names a locs file that cannot be
/// read: nothing is reported in the open document, and one message names
/// the file, however often the workspace is read.
fn no_project(case: &str, client: &mut Client, named: &str) {
    assert_eq!(client.all_diagnostics(), vec![], "{case}");
    let response = client.request("fpp/reloadWorkspace", json!(null));
    assert!(response.get("error").is_none(), "{case}: {response}");
    assert_eq!(client.all_diagnostics(), vec![], "{case}");
    let notices = notices(client);
    assert_eq!(notices.len(), 1, "{case}: {notices:?}");
    assert!(notices[0].contains(named), "{case}: {notices:?}");
}

/// Every way in which `.fpp-lsp` names a locs file that is not there, and
/// then the file appears: the project is read.
#[test]
fn a_locs_file_that_cannot_be_read_is_no_project() {
    let cases: [(&str, &str, &[&str], &str); 4] = [
        ("locs", "locs: cache/locs.fpp\n", &[], "cache/locs.fpp"),
        ("locs_is_a_directory", "locs: cache\n", &["cache"], "/cache"),
        ("build_cache", "buildCache: cache\n", &[], "cache/locs.fpp"),
        (
            "build_cache_without_locs",
            "buildCache: cache\n",
            &["cache"],
            "cache/locs.fpp",
        ),
    ];
    for (case, configuration, directories, named) in cases {
        let name = format!("unreadable_locs_{case}");
        let workspace = Workspace::new(&name, &[(".fpp-lsp", configuration), ("a.fpp", A)]);
        for directory in directories {
            std::fs::create_dir_all(workspace.path(directory)).unwrap();
        }
        let b = workspace.uri("b.fpp");
        let mut client = Client::start(&workspace);
        client.open(&b, B);
        no_project(case, &mut client, named);

        // The file appears (`fprime-util generate`): the editor says so
        if case != "locs_is_a_directory" {
            workspace.write("cache/locs.fpp", "locate constant a at \"../a.fpp\"\n");
            client.watched(&[(&workspace.uri("cache/locs.fpp"), 1)]);
            let after = client.diagnostics_when(&b, |d| !d.is_empty());
            assert_eq!(after.len(), 1, "{case}: {after:?}");
            assert_eq!(after[0].4, "symbol nosuch is not defined", "{case}");

            // And is gone again, and there again: a second message
            workspace.remove("cache/locs.fpp");
            client.watched(&[(&workspace.uri("cache/locs.fpp"), 3)]);
            assert_eq!(client.diagnostics_when(&b, |d| d.is_empty()), [], "{case}");
            assert_eq!(notices(&mut client).len(), 2, "{case}");
        }
        client.stop();
    }
}

/// A locs file without permission to read it is the same state.
#[cfg(unix)]
#[test]
fn a_locs_file_without_permission_is_no_project() {
    use std::os::unix::fs::PermissionsExt;
    let workspace = Workspace::new(
        "unreadable_locs_permission",
        &[
            (".fpp-lsp", "locs: locs.fpp\n"),
            ("locs.fpp", LOCS),
            ("a.fpp", A),
        ],
    );
    let locs = workspace.path("locs.fpp");
    std::fs::set_permissions(&locs, std::fs::Permissions::from_mode(0o000)).unwrap();
    if std::fs::read(&locs).is_ok() {
        // The superuser reads every file: the state cannot be made
        return;
    }
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, B);
    no_project("permission", &mut client, "locs.fpp");

    std::fs::set_permissions(&locs, std::fs::Permissions::from_mode(0o644)).unwrap();
    client.watched(&[(&workspace.uri("locs.fpp"), 2)]);
    let after = client.diagnostics_when(&b, |d| !d.is_empty());
    client.stop();
    assert_eq!(after.len(), 1, "{after:?}");
    assert_eq!(after[0].4, "symbol nosuch is not defined");
}

/// A project whose locs file is deleted is no project any more: what was
/// reported of it is taken back, not replaced by the errors of its files
/// analyzed without the others.
#[test]
fn a_deleted_locs_file_takes_the_project_back() {
    let workspace = Workspace::new(
        "unreadable_locs_deleted",
        &[
            (".fpp-lsp", "locs: locs.fpp\n"),
            ("locs.fpp", LOCS),
            ("a.fpp", A),
        ],
    );
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, B);
    let before = client.diagnostics(&b);
    assert_eq!(before.len(), 1, "{before:?}");
    assert_eq!(before[0].4, "symbol nosuch is not defined");
    assert_eq!(notices(&mut client), Vec::<String>::new());

    workspace.remove("locs.fpp");
    client.watched(&[(&workspace.uri("locs.fpp"), 3)]);
    assert_eq!(client.diagnostics_when(&b, |d| d.is_empty()), []);
    no_project("deleted", &mut client, "locs.fpp");
    client.stop();
}

/// `scanWorkspace: true` is every `.fpp` file below the folder, as
/// `fpp-check` of all of them: a directory that an ignore file names (a
/// fetched framework) is read.
#[test]
fn a_scan_reads_the_files_that_an_ignore_file_names() {
    let cases: [(&str, Files, &str); 5] = [
        (
            "gitignore",
            &[(".git/HEAD", ""), (".gitignore", "fw/\n")],
            "",
        ),
        ("gitignore_without_git", &[(".gitignore", "fw/\n")], ""),
        ("ignore", &[(".ignore", "fw/\n")], ""),
        (
            "git_info_exclude",
            &[(".git/HEAD", ""), (".git/info/exclude", "fw/\n")],
            "",
        ),
        (
            "parent_gitignore",
            &[(".git/HEAD", ""), (".gitignore", "fw/\n")],
            "/project",
        ),
    ];
    for (case, ignore_files, folder) in cases {
        let name = format!("scan_ignored_{case}");
        let at = folder.trim_start_matches('/');
        let at = if at.is_empty() {
            String::new()
        } else {
            format!("{at}/")
        };
        // `Workspace::new` adds a configuration at its root when none is given
        let mut files = vec![
            (".fpp-lsp".to_string(), "scanWorkspace: true\n"),
            (format!("{at}.fpp-lsp"), "scanWorkspace: true\n"),
            (format!("{at}fw/a.fpp"), A),
        ];
        files.extend(
            ignore_files
                .iter()
                .map(|(name, text)| (name.to_string(), *text)),
        );
        let files: Vec<(&str, &str)> = files.iter().map(|(n, t)| (n.as_str(), *t)).collect();
        let workspace = Workspace::new(&name, &files);
        let b = format!("{}{folder}/b.fpp", workspace.root_uri());
        let mut client = Client::start_at(&format!("{}{folder}", workspace.root_uri()));
        client.open(&b, B);
        let found = client.diagnostics(&b);
        client.stop();
        assert_eq!(found.len(), 1, "{case}: {found:?}");
        assert_eq!(found[0].4, "symbol nosuch is not defined", "{case}");
    }
}

/// A file or directory whose name starts with a dot is not of the project.
#[test]
fn a_scan_leaves_out_a_hidden_directory() {
    let workspace = Workspace::new("scan_hidden_directory", &[(".fw/a.fpp", A)]);
    let b = workspace.uri("b.fpp");
    let mut client = Client::start(&workspace);
    client.open(&b, B);
    let found = client.diagnostics(&b);
    client.stop();
    assert_eq!(found.len(), 1, "{found:?}");
    assert_eq!(found[0].4, "symbol a is not defined");
}
