//! The names of the client are resolved again when they come to name
//! other files, and the scan of a workspace follows a linked directory
//! (findings 1, 2 and 3 of the eighteenth external review of unit F;
//! `docs/lsp-robustness.md`, "One file, one URI").
//!
//! The oracle of the first is a server that is started after the change:
//! what the running server reports and answers is what that one does.
#![cfg(unix)]

mod support;

use serde_json::{Value, json};
use std::os::unix::fs::symlink;
use support::{Client, Diagnostic, Workspace};

const TYPES: &str =
    "module Fw {\n  type Time = U32\n  port Sched(ctx: U32)\n  constant sz = 3\n}\n";
const COMPONENT: &str = "module P {\n  passive component C {\n    sync input port run: Fw.Sched\n    \
                         output port out: Fw.Sched\n  }\n}\n";
const TOP: &str = "module P {\n  instance c1: C base id 0x100\n  instance c2: C base id 0x200\n  \
                   topology T {\n    instance c1\n    instance c2\n    connections X {\n      \
                   c1.out -> c2.run\n    }\n  }\n}\n";

fn uri(path: &std::path::Path) -> String {
    format!("file://{}", path.display())
}

/// Two copies of a project, `c1` and `c2`, of which the second has
/// another port and one error, and the link `c_link` to the first
fn two_copies(name: &str) -> Workspace {
    let other_types = TYPES.replace("port Sched(ctx: U32)", "port Sched(ctx: U32, extra: U8)");
    let other_top = TOP.replace("c1.out -> c2.run", "c1.out -> c2.nope");
    let tree = Workspace::new(
        name,
        &[
            (".fpp-lsp", ""),
            ("c1/.fpp-lsp", "scanWorkspace: true\n"),
            ("c1/fw/Fw/types.fpp", TYPES),
            ("c1/proj/Comp/C.fpp", COMPONENT),
            ("c1/proj/Top/top.fpp", TOP),
            ("c2/.fpp-lsp", "scanWorkspace: true\n"),
            ("c2/fw/Fw/types.fpp", &other_types),
            ("c2/proj/Comp/C.fpp", COMPONENT),
            ("c2/proj/Top/top.fpp", &other_top),
        ],
    );
    symlink(tree.path("c1"), tree.path("c_link")).unwrap();
    tree
}

/// What the server says of the project: every diagnostic, the hover and
/// the definition of `Fw.Sched` in the component, the hover of `c2` in
/// the connection
fn answers(
    client: &mut Client,
    component: &str,
    top: &str,
) -> (Vec<(String, Vec<Diagnostic>)>, Value, Value, Value) {
    let diagnostics = client.all_diagnostics();
    let at = |document: &str, line: u32, character: u32| json!({"textDocument": {"uri": document}, "position": {"line": line, "character": character}});
    let hover = client.request("textDocument/hover", at(component, 2, 30));
    let definition = client.request("textDocument/definition", at(component, 2, 30));
    let instance = client.request("textDocument/hover", at(top, 7, 16));
    (
        diagnostics,
        hover["result"]["contents"].clone(),
        definition["result"].clone(),
        instance["result"]["contents"].clone(),
    )
}

/// The link of the workspace is given the other copy as its target while
/// the server runs (`linked`), or the workspace is the first copy and the
/// other is put in its place, under its path; the client then sends
/// `sends`: the server is as one that is started then
fn the_link_is_retargeted(name: &str, sends: &[&str]) {
    the_project_is_another(name, sends, true);
}

fn the_project_is_another(name: &str, sends: &[&str], linked: bool) {
    let tree = two_copies(name);
    let link = tree.path(if linked { "c_link" } else { "c1" });
    let root = uri(&link);
    let component = uri(&link.join("proj/Comp/C.fpp"));
    let top = uri(&link.join("proj/Top/top.fpp"));
    let text = |document: &str| std::fs::read_to_string(&document["file://".len()..]).unwrap();
    let opened = |root: &str| {
        let mut client = Client::start_at(root);
        client.sync();
        client.open(&component, &text(&component));
        client.open(&top, &text(&top));
        client
    };

    let mut client = opened(&root);
    let before = answers(&mut client, &component, &top);
    assert!(
        before.0.is_empty(),
        "the first copy has no error: {before:?}"
    );

    if linked {
        std::fs::remove_file(&link).unwrap();
        symlink(tree.path("c2"), &link).unwrap();
    } else {
        std::fs::rename(&link, tree.path("c0")).unwrap();
        std::fs::rename(tree.path("c2"), &link).unwrap();
    }
    for send in sends {
        match *send {
            "events" => {
                let files = ["fw/Fw/types.fpp", "proj/Comp/C.fpp", "proj/Top/top.fpp"]
                    .map(|file| uri(&link.join(file)));
                client.watched(&files.each_ref().map(|file| (file.as_str(), 2)));
            }
            "change" => {
                client.change(&component, 2, &text(&component));
                client.change(&top, 2, &text(&top));
            }
            "reload" => {
                // Any message shows the server that the project is
                // another. What only the reload reads is a file that no
                // document is open for, written after that, with no
                // event: the definition of the port is two lines below
                client.sync();
                let types = link.join("fw/Fw/types.fpp");
                let moved = format!("\n\n{}", std::fs::read_to_string(&types).unwrap());
                std::fs::write(&types, moved).unwrap();
                client.request("fpp/reloadWorkspace", json!({}));
            }
            "reopen" => {
                for document in [&component, &top] {
                    client.notify(
                        "textDocument/didClose",
                        json!({"textDocument": {"uri": document}}),
                    );
                }
                client.open(&component, &text(&component));
                client.open(&top, &text(&top));
            }
            other => panic!("{other}"),
        }
    }
    let after = answers(&mut client, &component, &top);
    client.stop();

    let mut fresh = opened(&root);
    let expected = answers(&mut fresh, &component, &top);
    fresh.stop();
    // The oracle sees the second copy: its error
    let messages: Vec<&str> = (expected.0.iter())
        .flat_map(|(_, diagnostics)| diagnostics.iter().map(|d| d.4.as_str()))
        .collect();
    assert_eq!(messages.len(), 1, "{messages:?}");
    assert!(messages[0].contains("nope"), "{messages:?}");
    assert_eq!(expected.0[0].0, top, "named as the client names the file");
    assert_ne!(before, expected);
    assert_eq!(after, expected, "the client sent {sends:?}");
}

macro_rules! retargeted {
    ($($name:ident: $sends:expr;)*) => {$(
        #[test]
        fn $name() {
            the_link_is_retargeted(concat!("moved_paths_", stringify!($name)), &$sends);
        }
    )*};
}

retargeted! {
    retargeted_then_events_and_changes: ["events", "change"];
    retargeted_then_events: ["events"];
    retargeted_then_changes: ["change"];
    retargeted_then_reopened: ["reopen"];
    retargeted_then_reopened_and_events: ["reopen", "events"];
    retargeted_then_a_request_only: [];
    retargeted_then_reload: ["reload"];
    retargeted_then_reload_and_reopened: ["reload", "reopen"];
    retargeted_then_reload_and_changes: ["reload", "change"];
}

macro_rules! replaced {
    ($($name:ident: $sends:expr;)*) => {$(
        #[test]
        fn $name() {
            the_project_is_another(concat!("moved_paths_", stringify!($name)), &$sends, false);
        }
    )*};
}

// The same with a directory put in the place of the workspace, under its
// path: no name is another real path. The server sees it by the
// directories of the folder and of the open documents, which are others.
replaced! {
    replaced_then_events_and_changes: ["events", "change"];
    replaced_then_events: ["events"];
    replaced_then_changes: ["change"];
    replaced_then_reopened: ["reopen"];
    replaced_then_reopened_and_events: ["reopen", "events"];
    replaced_then_a_request_only: [];
    replaced_then_reload: ["reload"];
    replaced_then_reload_and_reopened: ["reload", "reopen"];
    replaced_then_reload_and_changes: ["reload", "change"];
}

/// The text of an open document belongs to the client. A document with a
/// change that is not saved keeps its text when its name becomes another
/// file (the documents of the tests above have the text of their file,
/// and have the text of the other file then)
#[test]
fn a_change_that_is_not_saved_is_kept() {
    let cases = [&["reload"][..], &["events"], &["link"], &[]];
    for (sends, linked) in cases
        .iter()
        .flat_map(|sends| [(sends, true), (sends, false)])
    {
        let tree = two_copies("moved_paths_not_saved");
        let link = tree.path(if linked { "c_link" } else { "c1" });
        let top = uri(&link.join("proj/Top/top.fpp"));
        let mut client = Client::start_at(&uri(&link));
        client.sync();
        client.open(&top, TOP);
        client.change(
            &top,
            2,
            &TOP.replace("c1.out -> c2.run", "c1.out -> c2.unsaved"),
        );
        let before = client.diagnostics_when(&top, |d| !d.is_empty());
        assert!(before[0].4.contains("unsaved"), "{before:?}");

        if linked {
            std::fs::remove_file(&link).unwrap();
            symlink(tree.path("c2"), &link).unwrap();
        } else {
            std::fs::rename(&link, tree.path("c0")).unwrap();
            std::fs::rename(tree.path("c2"), &link).unwrap();
        }
        for send in sends.iter() {
            match *send {
                "events" => client.watched(&[(top.as_str(), 2)]),
                "link" => client.watched(&[(uri(&link).as_str(), 2)]),
                _ => drop(client.request("fpp/reloadWorkspace", json!({}))),
            }
        }
        // a request makes the server see the other file under the name
        client.request(
            "textDocument/hover",
            json!({"textDocument": {"uri": top}, "position": {"line": 0, "character": 0}}),
        );
        let after = client.all_diagnostics();
        client.stop();
        let messages: Vec<&str> = (after.iter())
            .flat_map(|(_, diagnostics)| diagnostics.iter().map(|d| d.4.as_str()))
            .collect();
        assert!(
            messages.iter().any(|message| message.contains("unsaved"))
                && !messages.iter().any(|message| message.contains("nope")),
            "the client sent {sends:?}, link {linked}: {after:?}"
        );
    }
}

/// A document with nothing unsaved has the text of the file that its name
/// is now, and the text of the client is still the one that the next
/// change of the client is applied to: the client changes three
/// characters of the text that it has, not of the text of the file
#[test]
fn a_change_is_of_the_text_of_the_client() {
    for linked in [true, false] {
        let tree = two_copies("moved_paths_change_of_the_client");
        let link = tree.path(if linked { "c_link" } else { "c1" });
        let top = uri(&link.join("proj/Top/top.fpp"));
        let mut client = Client::start_at(&uri(&link));
        client.sync();
        client.open(&top, TOP);
        client.sync();
        if linked {
            std::fs::remove_file(&link).unwrap();
            symlink(tree.path("c2"), &link).unwrap();
        } else {
            std::fs::rename(&link, tree.path("c0")).unwrap();
            std::fs::rename(tree.path("c2"), &link).unwrap();
        }
        // a request makes the server see the other file under the name
        client.request(
            "textDocument/hover",
            json!({"textDocument": {"uri": top}, "position": {"line": 0, "character": 0}}),
        );
        let of_the_file = client.all_diagnostics();
        assert!(
            matches!(&of_the_file[..], [(_, list)] if list[0].4.contains("nope")),
            "{of_the_file:?}"
        );
        // `run` of `c1.out -> c2.run`, where the file has `nope`
        client.notify(
            "textDocument/didChange",
            json!({
                "textDocument": {"uri": top, "version": 2},
                "contentChanges": [{
                    "range": {"start": {"line": 7, "character": 19}, "end": {"line": 7, "character": 22}},
                    "text": "zzz",
                }],
            }),
        );
        let after = client.diagnostics_when(&top, |d| d.iter().any(|d| d.4.contains("zzz")));
        assert!(
            after[0].4.starts_with("zzz is not"),
            "link {linked}: {after:?}"
        );
    }
}

/// A document that is closed is forgotten: opened again, when its name
/// is another file, nothing is defined twice (the entry of the first
/// file stayed, and the two were two files with one name)
#[test]
fn a_closed_document_is_forgotten() {
    let tree = two_copies("moved_paths_closed");
    let link = tree.path("c_link");
    let component = uri(&link.join("proj/Comp/C.fpp"));
    let mut client = Client::start_at(&uri(&link));
    client.open(&component, COMPONENT);
    client.sync();
    client.notify(
        "textDocument/didClose",
        json!({"textDocument": {"uri": component}}),
    );
    client.sync();
    std::fs::remove_file(&link).unwrap();
    symlink(tree.path("c2"), &link).unwrap();
    client.open(&component, COMPONENT);
    let all = client.all_diagnostics();
    let messages: Vec<&str> = (all.iter())
        .flat_map(|(_, diagnostics)| diagnostics.iter().map(|d| d.4.as_str()))
        .collect();
    assert_eq!(messages.len(), 1, "{all:?}");
    assert!(messages[0].contains("nope"), "{all:?}");
    client.stop();
}

const USES: &str = "passive component C {\n  sync input port run: Fw.Sched\n}\n";
const DEFINES: &str = "module Fw {\n  port Sched(ctx: U32)\n}\n";

/// A directory of the workspace that is a link (`lib/fprime` of a project
/// of F Prime, to a checkout elsewhere) is scanned: `fpp-check C.fpp
/// fw/types.fpp` in the folder finds the port, and so does the server
#[test]
fn the_scan_follows_a_linked_directory() {
    let tree = Workspace::new(
        "moved_paths_linked_directory",
        &[
            (".fpp-lsp", ""),
            ("ws/.fpp-lsp", "scanWorkspace: true\n"),
            ("ws/C.fpp", USES),
            ("ext/fprime/Fw/types.fpp", DEFINES),
        ],
    );
    std::fs::create_dir_all(tree.path("ws/lib")).unwrap();
    symlink(tree.path("ext/fprime"), tree.path("ws/lib/fprime")).unwrap();
    let mut client = Client::start_at(&uri(&tree.path("ws")));
    let all = client.all_diagnostics();
    assert!(all.is_empty(), "{all:?}");
    let component = uri(&tree.path("ws/C.fpp"));
    client.open(&component, USES);
    let answer = client.request(
        "textDocument/definition",
        json!({"textDocument": {"uri": component}, "position": {"line": 1, "character": 28}}),
    );
    assert!(
        answer["result"].to_string().contains("types.fpp"),
        "{answer}"
    );
    client.stop();
}

/// Directories that are below themselves through links, and a file that
/// the scan reaches by three paths: the scan ends, and the file is read
/// once (a file read twice defines everything twice)
#[test]
fn the_scan_ends_on_a_directory_below_itself() {
    let tree = Workspace::new(
        "moved_paths_loop",
        &[
            (".fpp-lsp", ""),
            ("ws/.fpp-lsp", "scanWorkspace: true\n"),
            ("ws/C.fpp", USES),
            ("ws/fw/types.fpp", DEFINES),
        ],
    );
    // Below itself, to the folder from below, and a second name of `fw`
    symlink(tree.path("ws/fw"), tree.path("ws/fw/again")).unwrap();
    symlink(tree.path("ws"), tree.path("ws/fw/up")).unwrap();
    symlink(tree.path("ws/fw"), tree.path("ws/second")).unwrap();
    symlink("nowhere", tree.path("ws/dangling")).unwrap();
    let mut client = Client::start_at(&uri(&tree.path("ws")));
    let all = client.all_diagnostics();
    assert!(all.is_empty(), "{all:?}");
    let component = uri(&tree.path("ws/C.fpp"));
    client.open(&component, &USES.replace("Fw.Sched", "Fw.Nothing"));
    let wrong = client.diagnostics_when(&component, |d| !d.is_empty());
    assert_eq!(wrong.len(), 1, "{wrong:?}");
    let all = client.all_diagnostics();
    assert_eq!(all.len(), 1, "{all:?}");
    client.stop();
}

/// A client that says `Changed` of a file that was deleted: the file is
/// gone, as for `Deleted` (the text of before stayed, and what it defined)
#[test]
fn a_changed_file_that_cannot_be_read_is_deleted() {
    let tree = Workspace::new(
        "moved_paths_changed_is_deleted",
        &[("C.fpp", USES), ("types.fpp", DEFINES)],
    );
    let mut client = Client::start(&tree);
    let all = client.all_diagnostics();
    assert!(all.is_empty(), "{all:?}");
    tree.remove("types.fpp");
    client.watched(&[(&tree.uri("types.fpp"), 2)]);
    let wrong = client.diagnostics_when(&tree.uri("C.fpp"), |d| !d.is_empty());
    assert_eq!(wrong.len(), 1, "{wrong:?}");
    assert_eq!(wrong[0].4.lines().next(), Some("symbol Fw is not defined"));
    client.stop();
}

/// An event of a watched file that names a directory is an event for the
/// files below it: a file that no document is open for is read again,
/// where it was written in place and where a directory was put in the
/// place of the one it is in (below the folder: neither the folder nor a
/// document of the client is another file)
#[test]
fn an_event_for_a_directory_is_for_the_files_below() {
    let mut failed = vec![];
    let cases = [(false, "proj/Top"), (false, ""), (true, "proj"), (true, "")];
    for ((replaced, named), kind) in cases
        .iter()
        .flat_map(|case| [1, 2, 3].map(|kind| (*case, kind)))
    {
        let tree = two_copies("moved_paths_directory_event");
        let folder = tree.path("c1");
        let mut client = Client::start_at(&uri(&folder));
        assert_eq!(client.all_diagnostics(), vec![], "{replaced} {named}");
        eprintln!("replaced {replaced}, event {kind} for {named:?}");
        if replaced {
            std::fs::rename(folder.join("proj"), tree.path("c0")).unwrap();
            std::fs::rename(tree.path("c2/proj"), folder.join("proj")).unwrap();
        } else {
            let other = TOP.replace("c1.out -> c2.run", "c1.out -> c2.nope");
            tree.write("c1/proj/Top/top.fpp", &other);
        }
        client.watched(&[(uri(&folder.join(named)).trim_end_matches('/'), kind)]);
        let after = client.all_diagnostics();
        client.stop();

        let mut fresh = Client::start_at(&uri(&folder));
        let expected = fresh.all_diagnostics();
        fresh.stop();
        assert!(
            matches!(&expected[..], [(_, list)] if list[0].4.contains("nope")),
            "{expected:?}"
        );
        if after != expected {
            failed.push(format!("replaced {replaced}, event {kind} for {named:?}"));
        }
    }
    assert!(failed.is_empty(), "{failed:#?}");
}

/// Anything else in the place of the parameters is not this request: it is
/// refused as invalid parameters (`-32602`) and nothing is read again
/// (macOS qualification, M7).
#[test]
fn a_reload_with_parameters_is_refused() {
    let tree = two_copies("moved_paths_reload_refused");
    let folder = tree.path("c1");
    let mut client = Client::start_at(&uri(&folder));
    assert_eq!(client.all_diagnostics(), vec![]);
    let other = TOP.replace("c1.out -> c2.run", "c1.out -> c2.nope");
    tree.write("c1/proj/Top/top.fpp", &other);
    for params in [
        json!({"x": 1}),
        json!([1]),
        json!([]),
        json!("s"),
        json!(7),
        json!(true),
    ] {
        let response = client.answer("fpp/reloadWorkspace", params.clone());
        assert_eq!(response["error"]["code"], -32602, "{params}: {response}");
        assert_eq!(client.all_diagnostics(), vec![], "{params}");
    }
    // The server is as it was: the request as it is defined is answered
    let response = client.request("fpp/reloadWorkspace", json!(null));
    assert!(response.get("error").is_none(), "{response}");
    let after = client.all_diagnostics();
    client.stop();
    assert!(
        matches!(&after[..], [(_, list)] if list[0].4.contains("nope")),
        "{after:?}"
    );
}

/// `fpp/reloadWorkspace` has no parameters, which a client may write as
/// `null`, as `{}` or not at all: each reads the workspace again
#[test]
fn a_reload_is_asked_without_parameters() {
    for params in [Some(json!(null)), Some(json!({})), None] {
        let tree = two_copies("moved_paths_reload_parameters");
        let folder = tree.path("c1");
        let mut client = Client::start_at(&uri(&folder));
        assert_eq!(client.all_diagnostics(), vec![]);
        let other = TOP.replace("c1.out -> c2.run", "c1.out -> c2.nope");
        tree.write("c1/proj/Top/top.fpp", &other);
        let response = match &params {
            Some(params) => client.request("fpp/reloadWorkspace", params.clone()),
            None => client.request_without_parameters("fpp/reloadWorkspace"),
        };
        assert!(response.get("error").is_none(), "{params:?}: {response}");
        let after = client.all_diagnostics();
        client.stop();
        assert!(
            matches!(&after[..], [(_, list)] if list[0].4.contains("nope")),
            "{params:?}: {after:?}"
        );
    }
}
