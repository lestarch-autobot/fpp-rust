//! What the server holds follows from the state — the files of the project
//! on disk and the documents that are open — and not from the messages
//! that led to it (`docs/lsp-robustness.md`, "State, not history").
//!
//! The oracle is a server that is started on the files as they are at the
//! end, with the same documents open with the same texts: what the
//! running server reports and answers is what that one does. The named
//! cases are the findings of the review of the area (close-out plan,
//! work packages 6 and 7); the sequences are drawn from a seed.
#![cfg(unix)]

mod support;

use serde_json::{Value, json};
use std::collections::BTreeMap;
use support::{Client, Diagnostic, Workspace};

const TYPES: &str = "fw/Fw/types.fpp";
const COMPONENT: &str = "proj/Comp/C.fpp";
const TOP: &str = "proj/Top/top.fpp";
const INCLUDED: &str = "proj/inc/tlm.fppi";
/// A file that the locations do not name and that is not there at first
const EXTRA: &str = "proj/Comp/extra.fpp";
const FILES: [&str; 5] = [TYPES, COMPONENT, TOP, INCLUDED, EXTRA];

const SCAN: &str = "scanWorkspace: true\n";
const LOCS: &str = "locs: build/locs.fpp\n";
const LOCATIONS: &str = "locate component P.C at \"../proj/Comp/C.fpp\"\n\
                         locate constant Fw.sz at \"../fw/Fw/types.fpp\"\n\
                         locate instance P.c1 at \"../proj/Top/top.fpp\"\n\
                         locate instance P.c2 at \"../proj/Top/top.fpp\"\n\
                         locate port Fw.Sched at \"../fw/Fw/types.fpp\"\n\
                         locate type Fw.Time at \"../fw/Fw/types.fpp\"\n";

/// The texts that a file is given: the first is the one of the project
/// without an error
fn texts(file: &str) -> Vec<String> {
    let types = "module Fw {\n  type Time = U32\n  port Sched(ctx: U32)\n  constant sz = 3\n}\n";
    let component = "module P {\n  passive component C {\n    sync input port run: Fw.Sched\n    \
                     output port out: Fw.Sched\n    include \"../inc/tlm.fppi\"\n  }\n}\n";
    let top = "module P {\n  instance c1: C base id 0x100\n  instance c2: C base id 0x200\n  \
               topology T {\n    instance c1\n    instance c2\n    connections X {\n      \
               c1.out -> c2.run\n    }\n  }\n}\n";
    let included = "array A = [Fw.sz] U32\n";
    let all: Vec<String> = match file {
        TYPES => vec![
            types.to_string(),
            types.replace("  constant sz = 3\n", ""),
            types.replace("ctx: U32", "ctx: U32, more: U8"),
            format!("{types}module Fw2 {{ constant q = Fw.sz }}\n"),
        ],
        COMPONENT => vec![
            component.to_string(),
            component.replace("output port out", "output port outx"),
            "module P {\n  passive component C {\n".to_string(),
            component.replace("Fw.Sched\n    output", "Fw.Nope\n    output"),
            component.replace("    include \"../inc/tlm.fppi\"\n", ""),
        ],
        TOP => vec![
            top.to_string(),
            top.replacen("module P {\n", "module P {\n  constant use = extra\n", 1),
            top.replace("c2.run", "c2."),
            top.replace("0x200", "0x100"),
        ],
        INCLUDED => vec![
            included.to_string(),
            "array A = [Fw.nope] U32\n".to_string(),
            "array A = [Fw.sz] U32\narray A2 = [2] A\n".to_string(),
        ],
        _ => vec![
            "module P {\n  constant extra = Fw.sz + 1\n}\n".to_string(),
            "module P {\n  constant extra = 7\n  constant other = extra\n}\n".to_string(),
            "module P { constant extra = }\n".to_string(),
        ],
    };
    all
}

/// The places that are asked about: a file and the text before the place
const PLACES: [(&str, &str); 6] = [
    (COMPONENT, "sync input port run: Fw.Sch"),
    (COMPONENT, "passive component "),
    (TOP, "c1.out -> c"),
    (TOP, "instance c1: "),
    (INCLUDED, "array A = [Fw.s"),
    (TYPES, "port Sch"),
];

/// A project, a server that runs on it, and what an editor holds of it
struct World {
    tree: Workspace,
    /// The files of the project on disk
    disk: BTreeMap<&'static str, String>,
    /// The documents that are open, with their texts and versions
    open: BTreeMap<&'static str, (String, u64)>,
    client: Client,
    /// What was done, for the message of a failure
    log: Vec<String>,
}

type Seen = (Vec<(String, Vec<Diagnostic>)>, Vec<Value>);

impl World {
    /// The project with the configuration `configuration`, and the
    /// component and the topology open
    fn new(name: &str, configuration: &str) -> World {
        let mut world = World::closed(name, configuration);
        world.open(COMPONENT, None);
        world.open(TOP, None);
        world.settle();
        world
    }

    /// The project with no document open
    fn closed(name: &str, configuration: &str) -> World {
        let tree = Workspace::new(name, &[(".fpp-lsp", configuration)]);
        tree.write("build/locs.fpp", LOCATIONS);
        let mut disk = BTreeMap::new();
        for file in [TYPES, COMPONENT, TOP, INCLUDED] {
            tree.write(file, &texts(file)[0]);
            disk.insert(file, texts(file)[0].clone());
        }
        let mut client = Client::start(&tree);
        client.sync();
        let mut world = World {
            tree,
            disk,
            open: BTreeMap::new(),
            client,
            log: vec![format!("configuration {configuration:?}")],
        };
        world.settle();
        world
    }

    /// A file beside the folder of the project is written, opened and,
    /// after the server analyzed it, closed
    fn open_and_close_outside(&mut self, text: &str) {
        let folder = self.tree.path("");
        let name = folder.file_name().unwrap().to_string_lossy();
        let outside = folder.with_file_name(format!("{name}_outside"));
        std::fs::create_dir_all(&outside).unwrap();
        std::fs::write(outside.join("o.fpp"), text).unwrap();
        let uri = format!("{}_outside/o.fpp", self.tree.root_uri());
        self.client.open(&uri, text);
        self.settle();
        self.client.notify(
            "textDocument/didClose",
            json!({"textDocument": {"uri": uri}}),
        );
        self.log
            .push(format!("outside the folder, opened and closed: {text:?}"));
    }

    fn settle(&mut self) {
        self.client.sync();
        self.log.push("settle".to_string());
    }

    /// The document is opened with `text`, or with the text of its file
    fn open(&mut self, file: &'static str, text: Option<&str>) {
        let text = text.map_or_else(|| self.disk[file].clone(), str::to_string);
        self.client.open(&self.tree.uri(file), &text);
        self.open.insert(file, (text, 1));
        self.log.push(format!("open {file}"));
    }

    fn change(&mut self, file: &'static str, text: &str) {
        let (held, version) = self.open.get_mut(file).unwrap();
        *version += 1;
        *held = text.to_string();
        self.client.change(&self.tree.uri(file), *version, text);
        self.log.push(format!("change {file} {text:?}"));
    }

    fn close(&mut self, file: &'static str) {
        self.client.notify(
            "textDocument/didClose",
            json!({"textDocument": {"uri": self.tree.uri(file)}}),
        );
        self.open.remove(file);
        self.log.push(format!("close {file}"));
    }

    /// The file is written, and the server is told with an event of type
    /// `event`, if any
    fn write(&mut self, file: &'static str, text: &str, event: Option<u8>) {
        self.tree.write(file, text);
        self.disk.insert(file, text.to_string());
        self.event(file, event);
        self.log.push(format!("write {file} {text:?} {event:?}"));
    }

    fn remove(&mut self, file: &'static str, event: Option<u8>) {
        self.tree.remove(file);
        self.disk.remove(file);
        self.event(file, event);
        self.log.push(format!("remove {file} {event:?}"));
    }

    fn event(&mut self, file: &str, event: Option<u8>) {
        if let Some(event) = event {
            self.client.watched(&[(&self.tree.uri(file), event)]);
        }
    }

    fn configure(&mut self, configuration: &str) {
        self.tree.write(".fpp-lsp", configuration);
        self.event(".fpp-lsp", Some(2));
        self.log.push(format!("configuration {configuration:?}"));
    }

    fn reload(&mut self) {
        self.client.request("fpp/reloadWorkspace", Value::Null);
        self.log.push("reload".to_string());
    }

    /// Every diagnostic, and the hover and the definition at each place
    /// whose file has the text of the place
    fn seen(&self, client: &mut Client) -> Seen {
        let diagnostics = client.all_diagnostics();
        let mut answers = Vec::new();
        for (file, before) in PLACES {
            let text = (self.open.get(file).map(|(text, _)| text)).or(self.disk.get(file));
            let Some(at) =
                text.and_then(|text| text.find(before).map(|at| &text[..at + before.len()]))
            else {
                continue;
            };
            let line = at.matches('\n').count();
            let character = at.len() - at.rfind('\n').map_or(0, |end| end + 1);
            let place = json!({
                "textDocument": {"uri": self.tree.uri(file)},
                "position": {"line": line, "character": character},
            });
            for method in ["textDocument/hover", "textDocument/definition"] {
                let answer = client.answer(method, place.clone());
                answers.push(json!([
                    file,
                    before,
                    method,
                    answer["result"],
                    answer["error"]["code"]
                ]));
            }
        }
        (diagnostics, answers)
    }

    /// The server says what one says that is started now
    #[track_caller]
    fn is_as_a_fresh_server(&mut self) {
        self.client.sync();
        self.client.sync();
        let mut client = std::mem::replace(&mut self.client, Client::spawn());
        let live = self.seen(&mut client);
        drop(client);

        let mut fresh = Client::start(&self.tree);
        fresh.sync();
        for (file, (text, _)) in &self.open {
            fresh.open(&self.tree.uri(file), text);
        }
        fresh.sync();
        let fresh = self.seen(&mut fresh);
        if live != fresh {
            let differ = |live: &[Value], fresh: &[Value]| -> Vec<String> {
                (live.iter().zip(fresh))
                    .filter(|(live, fresh)| live != fresh)
                    .map(|(live, fresh)| format!("\n  running: {live}\n  fresh:   {fresh}"))
                    .collect()
            };
            panic!(
                "the running server is not as a fresh one after:\n  {}\ndiagnostics\n  running: {:?}\n  fresh:   {:?}\nanswers{}",
                self.log.join("\n  "),
                live.0,
                fresh.0,
                differ(&live.1, &fresh.1).concat(),
            );
        }
    }
}

/// Each case with the workspace scanned and with a locations file
fn both(name: &str, case: impl Fn(&mut World)) {
    for (kind, configuration) in [("scan", SCAN), ("locs", LOCS)] {
        let mut world = World::new(&format!("state_{name}_{kind}"), configuration);
        case(&mut world);
        world.is_as_a_fresh_server();
    }
}

/// What a parse reported goes with the parse: a text with a syntax error
/// that is replaced before it was analyzed leaves nothing (finding M of
/// area 2)
#[test]
fn a_superseded_parse_leaves_no_diagnostic() {
    both("superseded", |world| {
        let good = texts(COMPONENT)[0].clone();
        world.change(COMPONENT, &texts(COMPONENT)[2]);
        world.change(COMPONENT, &good);
        world.close(COMPONENT);
    });
    // The first text of the document is not analyzed yet either
    for (kind, configuration) in [("scan", SCAN), ("locs", LOCS)] {
        let mut world = World::closed(&format!("state_superseded_closed_{kind}"), configuration);
        world.open(COMPONENT, None);
        world.change(COMPONENT, &texts(COMPONENT)[2]);
        world.close(COMPONENT);
        world.is_as_a_fresh_server();
        let mut world = World::closed(&format!("state_superseded_opened_{kind}"), configuration);
        world.open(COMPONENT, Some(&texts(COMPONENT)[2]));
        world.close(COMPONENT);
        world.is_as_a_fresh_server();
    }
    both("superseded_then_another", |world| {
        world.change(COMPONENT, &texts(COMPONENT)[2]);
        world.close(COMPONENT);
        world.settle();
        world.change(TOP, &format!("{}\n", texts(TOP)[0]));
    });
    both("superseded_three", |world| {
        for text in [2, 3, 2, 0] {
            world.change(COMPONENT, &texts(COMPONENT)[text]);
        }
    });
}

/// A file that is included and open is read with the text of the editor
/// in whatever order the documents were opened and changed (finding E)
#[test]
fn an_open_included_file_is_the_same_in_any_order() {
    both("included_then_component", |world| {
        world.open(INCLUDED, None);
        world.settle();
        world.change(INCLUDED, &texts(INCLUDED)[1]);
        world.change(COMPONENT, &texts(COMPONENT)[3]);
    });
    both("included_then_no_include", |world| {
        world.open(INCLUDED, None);
        world.settle();
        world.change(COMPONENT, &texts(COMPONENT)[2]);
    });
    both("included_then_opened_with_no_include", |world| {
        world.close(COMPONENT);
        world.open(INCLUDED, None);
        world.settle();
        world.open(COMPONENT, Some(&texts(COMPONENT)[4]));
    });
    both("no_include_then_included", |world| {
        world.change(COMPONENT, &texts(COMPONENT)[2]);
        world.settle();
        world.open(INCLUDED, None);
    });
    both("component_then_included", |world| {
        world.change(COMPONENT, &texts(COMPONENT)[4]);
        world.settle();
        world.open(INCLUDED, Some(&texts(INCLUDED)[1]));
        world.settle();
        world.change(COMPONENT, &texts(COMPONENT)[0]);
    });
    both("included_closed", |world| {
        world.open(INCLUDED, Some(&texts(INCLUDED)[1]));
        world.settle();
        world.close(INCLUDED);
    });
    // The file is not there when the component is read, and is a document
    // of the editor afterwards
    both("included_only_in_the_editor", |world| {
        world.remove(INCLUDED, Some(3));
        world.settle();
        world.open(INCLUDED, Some(&texts(INCLUDED)[2]));
    });
}

/// A document that is open and not on disk stays in the analysis when
/// the project is read again (finding I)
#[test]
fn a_document_that_is_not_on_disk_outlives_a_reload() {
    both("unsaved_reload", |world| {
        world.open(EXTRA, Some(&texts(EXTRA)[2]));
        world.settle();
        world.reload();
    });
    both("unsaved_event", |world| {
        world.open(EXTRA, Some(&texts(EXTRA)[0]));
        world.change(TOP, &texts(TOP)[1]);
        world.settle();
        world.write(TYPES, &texts(TYPES)[2], Some(1));
        world.configure(SCAN);
    });
}

/// A document whose file is deleted keeps the text of the editor
/// (finding B)
#[test]
fn a_document_whose_file_is_deleted_keeps_its_text() {
    both("deleted_open", |world| {
        world.change(COMPONENT, &texts(COMPONENT)[1]);
        world.settle();
        world.remove(COMPONENT, Some(3));
    });
    both("deleted_open_reload", |world| {
        world.change(COMPONENT, &texts(COMPONENT)[1]);
        world.remove(COMPONENT, None);
        world.reload();
    });
}

/// A document that the project does not name leaves the analysis when
/// it is closed (finding C)
#[test]
fn a_closed_document_outside_the_project_is_forgotten() {
    both("closed_outside", |world| {
        world.open(EXTRA, Some(&texts(EXTRA)[2]));
        world.settle();
        world.close(EXTRA);
    });
    // A file beside the folder: one with an error, and one that defines
    // what the project defines
    both("closed_beside", |world| {
        world.open_and_close_outside("module O { constant o = nope }\n");
    });
    both("closed_beside_twice", |world| {
        world.open_and_close_outside("module Fw { constant sz = 9 }\n");
    });
    both("closed_outside_used", |world| {
        world.open(EXTRA, Some(&texts(EXTRA)[0]));
        world.change(TOP, &texts(TOP)[1]);
        world.settle();
        world.close(EXTRA);
    });
}

/// The type of an event for a file is not what decides: the file as it
/// is on disk does (finding A; work package 7)
#[test]
fn the_type_of_a_file_event_is_not_trusted() {
    for kind in [1, 2, 3, 7] {
        both(&format!("changed_as_{kind}"), |world| {
            world.write(TYPES, &texts(TYPES)[1], Some(kind));
        });
        both(&format!("deleted_as_{kind}"), |world| {
            world.remove(TYPES, Some(kind));
        });
        both(&format!("created_as_{kind}"), |world| {
            world.write(EXTRA, &texts(EXTRA)[0], Some(kind));
            world.settle();
            world.change(TOP, &texts(TOP)[1]);
        });
        both(&format!("created_again_as_{kind}"), |world| {
            world.remove(TYPES, Some(3));
            world.settle();
            world.write(TYPES, &texts(TYPES)[1], Some(kind));
        });
        both(&format!("included_deleted_as_{kind}"), |world| {
            world.remove(INCLUDED, Some(kind));
        });
        both(&format!("included_created_as_{kind}"), |world| {
            world.remove(INCLUDED, Some(3));
            world.settle();
            world.write(INCLUDED, &texts(INCLUDED)[2], Some(kind));
        });
    }
}

/// The locations file is read at each change of it, not at the first
/// only: the project is what the file says now (a change of branch
/// writes it more than once)
#[test]
fn each_change_of_the_locations_file_is_read() {
    for (times, back) in [(2, false), (3, false), (2, true)] {
        let name = format!("state_locations_{times}_times_{back}");
        let mut world = World::new(&name, LOCS);
        for time in 0..times {
            let locations =
                format!("{LOCATIONS}locate constant Zed.z{time} at \"nothere{time}.fpp\"\n");
            world.write("build/locs.fpp", &locations, Some(2));
            world.settle();
        }
        if back {
            // The first text again: no location is left of the others
            world.write("build/locs.fpp", LOCATIONS, Some(2));
        }
        world.is_as_a_fresh_server();
    }
}

/// A document that is closed and opened again is told its diagnostics
/// again, though nothing changed: an editor that keeps them by buffer
/// dropped them (finding 1 of area 5; row M3 of the macOS report)
#[test]
fn a_reopened_document_is_told_its_diagnostics_again() {
    for (kind, configuration) in [("scan", SCAN), ("locs", LOCS)] {
        // An error of the analysis, and one of the syntax
        for wrong in [1, 2] {
            let tree = Workspace::new(
                &format!("state_reopened_{kind}_{wrong}"),
                &[(".fpp-lsp", configuration)],
            );
            tree.write("build/locs.fpp", LOCATIONS);
            for file in [TYPES, COMPONENT, INCLUDED] {
                tree.write(file, &texts(file)[0]);
            }
            let wrong = &texts(TOP)[wrong];
            tree.write(TOP, wrong);
            let uri = tree.uri(TOP);
            let mut client = Client::start(&tree);
            client.open(&uri, wrong);
            let before = client.diagnostics(&uri);
            assert_eq!(before.len(), 1, "{kind} {wrong:?} {before:?}");
            for _ in 0..2 {
                client.close_and_forget(&uri);
                client.open(&uri, wrong);
                assert_eq!(client.diagnostics(&uri), before, "{kind}");
            }
        }
    }
}

/// The folder of the project is a link, a document is open under the
/// real path of its file, and the link is given another target: the
/// document is then one beside the project, with the text of the editor,
/// and the project is the files of the new target (row M1 of the macOS
/// report)
#[test]
fn a_document_that_a_moved_link_leaves_outside_is_as_at_a_fresh_server() {
    use std::os::unix::fs::symlink;
    let text = "constant b = a + nope\n";
    for sends in ["a request only", "event", "event for the link", "reload"] {
        let tree = Workspace::new(
            &format!("state_left_outside_{}", sends.replace(' ', "_")),
            &[(".fpp-lsp", "")],
        );
        for copy in ["c1", "c2"] {
            tree.write(&format!("{copy}/.fpp-lsp"), SCAN);
            tree.write(&format!("{copy}/a.fpp"), "constant a = 1\n");
            tree.write(&format!("{copy}/b.fpp"), text);
        }
        let link = tree.path("link");
        let document = tree.uri("c1/b.fpp");
        symlink(tree.path("c1"), &link).unwrap();
        let mut client = Client::start_at(&tree.uri("link"));
        client.sync();
        client.open(&document, text);
        let before = client.all_diagnostics();
        assert_eq!(before.len(), 1, "{before:?}");
        assert_eq!(before[0].1[0].4, "symbol nope is not defined");

        std::fs::remove_file(&link).unwrap();
        symlink(tree.path("c2"), &link).unwrap();
        match sends {
            "event" => client.watched(&[(&document, 2)]),
            "event for the link" => client.watched(&[(&tree.uri("link"), 2)]),
            "reload" => {
                client.request("fpp/reloadWorkspace", Value::Null);
            }
            _ => {}
        }
        client.sync();
        let running = client.all_diagnostics();
        drop(client);

        let mut fresh = Client::start_at(&tree.uri("link"));
        fresh.sync();
        fresh.open(&document, text);
        fresh.sync();
        let fresh = fresh.all_diagnostics();
        assert!(
            fresh
                .iter()
                .any(|(_, all)| all[0].4 == "redefinition of symbol b"),
            "{fresh:?}"
        );
        assert_eq!(running, fresh, "after {sends}");
    }
}

/// The folder of the project is a link and a document with nothing
/// unsaved is open in it. Its file is deleted, and the link is given a
/// target that has no such file: the document stays open with the text
/// of the client, as at a server that is started then (seed 870 of the
/// sequences of area 2)
#[test]
fn a_document_with_no_file_under_a_moved_link_stays_open() {
    use std::os::unix::fs::symlink;
    let text = "constant b = 1\n";
    for sends in ["a request only", "event", "event for the link", "reload"] {
        let tree = Workspace::new(
            &format!("state_no_file_{}", sends.replace(' ', "_")),
            &[(".fpp-lsp", "")],
        );
        for copy in ["c1", "c2"] {
            tree.write(&format!("{copy}/.fpp-lsp"), SCAN);
            tree.write(&format!("{copy}/a.fpp"), "constant a = b + nope\n");
        }
        tree.write("c1/d/b.fpp", text);
        std::fs::create_dir_all(tree.path("c2/d")).unwrap();
        let link = tree.path("link");
        let document = tree.uri("link/d/b.fpp");
        symlink(tree.path("c1"), &link).unwrap();
        let mut client = Client::start_at(&tree.uri("link"));
        client.sync();
        client.open(&document, text);
        // The server has read that the text is the text of the file
        client.sync();
        std::fs::remove_file(tree.path("c1/d/b.fpp")).unwrap();
        client.watched(&[(&document, 3)]);
        client.sync();

        std::fs::remove_file(&link).unwrap();
        symlink(tree.path("c2"), &link).unwrap();
        match sends {
            "event" => client.watched(&[(&document, 2)]),
            "event for the link" => client.watched(&[(&tree.uri("link"), 2)]),
            "reload" => {
                client.request("fpp/reloadWorkspace", Value::Null);
            }
            _ => {}
        }
        client.sync();
        let running = client.all_diagnostics();
        drop(client);

        let mut fresh = Client::start_at(&tree.uri("link"));
        fresh.sync();
        fresh.open(&document, text);
        fresh.sync();
        let fresh = fresh.all_diagnostics();
        // `b` is of the document only
        assert_eq!(fresh.len(), 1, "{fresh:?}");
        assert_eq!(fresh[0].1[0].4, "symbol nope is not defined");
        assert_eq!(running, fresh, "after {sends}");
    }
}

/// The names of the framework's types after a rename on disk: one after
/// the old name in the order of the paths, one before it
const RENAMED: [&str; 2] = ["fw/Fw/types_r2.fpp", "fw/Fw/a_types.fpp"];

/// A file is renamed on disk (in a terminal, with `git mv`) while its
/// document stays open under the old name: both names then define the
/// same symbols, and the one in the later file, in the order of the
/// paths, is the redefinition, whether that is the new name or the old. The order of the files of the analysis
/// follows from the disk and the open documents only, not from the order
/// in which the server learned of them: the document is opened before or
/// after the rename, and the two events come in either order, in one
/// message or in two (finding 7 of the first close-out review; seed 1744
/// of the sequences of area 2)
#[test]
fn files_are_in_the_order_of_their_paths_whatever_came_first() {
    let text = texts(TYPES)[0].clone();
    type Message<'a> = &'a [(&'a str, u8)];
    let arrivals: [(&str, &[Message]); 5] = [
        ("deleted_created", &[&[(TYPES, 3)], &[("", 1)]]),
        ("created_deleted", &[&[("", 1)], &[(TYPES, 3)]]),
        ("deleted_created_at_once", &[&[(TYPES, 3), ("", 1)]]),
        ("created_deleted_at_once", &[&[("", 1), (TYPES, 3)]]),
        ("reload", &[]),
    ];
    for (kind, configuration) in [("scan", SCAN), ("locs", LOCS)] {
        for (renamed, later) in [(RENAMED[0], RENAMED[0]), (RENAMED[1], TYPES)] {
            for opened in ["before", "after"] {
                for (arrival, messages) in arrivals {
                    let arrivals: Vec<Vec<(&str, u8)>> = (messages.iter())
                        .map(|message| {
                            (message.iter())
                                .map(|(file, event)| {
                                    (if *file == TYPES { TYPES } else { renamed }, *event)
                                })
                                .collect()
                        })
                        .collect();
                    let messages = &arrivals;
                    let later = later.rsplit('/').next().unwrap();
                    let name = format!("state_order_{kind}_{opened}_{arrival}_{later}");
                    let mut world = World::new(&name, configuration);
                    if opened == "before" {
                        world.open(TYPES, None);
                        world.settle();
                    }
                    world.remove(TYPES, None);
                    world.write(renamed, &text, None);
                    if kind == "locs" {
                        // As the build writes it for the files of now
                        let locations = LOCATIONS.replace(TYPES, renamed);
                        world.write("build/locs.fpp", &locations, Some(2));
                    }
                    for message in messages {
                        let changes: Vec<(String, u8)> = (message.iter())
                            .map(|(file, event)| (world.tree.uri(file), *event))
                            .collect();
                        let changes: Vec<(&str, u8)> =
                            (changes.iter().map(|(uri, event)| (uri.as_str(), *event))).collect();
                        world.client.watched(&changes);
                        world.settle();
                    }
                    if messages.is_empty() {
                        world.reload();
                    }
                    if opened == "after" {
                        world.open(TYPES, Some(&text));
                    }
                    world.settle();
                    // The later file has the redefinitions
                    world.client.sync();
                    let all = world.client.all_diagnostics();
                    let blamed: Vec<&str> = (all.iter())
                        .filter(|(_, of)| of.iter().any(|d| d.4.starts_with("redefinition of")))
                        .map(|(uri, _)| uri.rsplit('/').next().unwrap())
                        .collect();
                    assert_eq!(blamed, [later], "{name}: {all:?}");
                    world.is_as_a_fresh_server();
                }
            }
        }
    }
}

/// A sequence of numbers that follows from the seed
struct Draw(u64);

impl Draw {
    fn below(&mut self, limit: usize) -> usize {
        self.0 = (self.0)
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        ((self.0 >> 33) as usize) % limit
    }

    fn of<T: Clone>(&mut self, all: &[T]) -> T {
        all[self.below(all.len())].clone()
    }
}

/// One step of a sequence: what an editor and a file system do, with
/// events of any type
fn step(world: &mut World, draw: &mut Draw) {
    let file = draw.of(&FILES);
    let text = draw.of(&texts(file));
    let event = draw.of(&[1, 2, 3, 7]);
    match draw.below(17) {
        0..=4 => {
            if world.open.contains_key(file) {
                world.change(file, &text);
            }
        }
        5 | 6 => {
            if !world.open.contains_key(file) {
                let text = (!world.disk.contains_key(file)).then_some(text);
                world.open(file, text.as_deref());
            }
        }
        7 | 8 => {
            if world.open.contains_key(file) {
                world.close(file);
            }
        }
        // The document is saved
        9 | 10 => {
            if let Some((text, _)) = world.open.get(file).cloned() {
                world.write(file, &text, Some(event));
            }
        }
        // The file is written by another program. An editor reads the
        // file again for a document that has nothing unsaved.
        11 | 12 => {
            let clean =
                (world.open.get(file)).is_some_and(|(text, _)| world.disk.get(file) == Some(text));
            world.write(file, &text, Some(event));
            if clean {
                world.change(file, &text);
            }
        }
        13 => {
            if world.disk.contains_key(file) && file != TOP {
                world.remove(file, Some(event));
            }
        }
        14 => world.reload(),
        15 => world.configure(draw.of(&[SCAN, LOCS])),
        _ => world.settle(),
    }
}

fn sequences(seeds: std::ops::Range<u64>) {
    for seed in seeds {
        let mut draw = Draw(seed.wrapping_mul(0x9E37_79B9_7F4A_7C15) | 1);
        let configuration = draw.of(&[SCAN, SCAN, LOCS]);
        let mut world = World::new(&format!("state_sequence_{seed}"), configuration);
        world.log.push(format!("seed {seed}"));
        for _ in 0..1 + draw.below(14) {
            step(&mut world, &mut draw);
            if draw.below(10) < 3 {
                world.settle();
            }
        }
        world.is_as_a_fresh_server();
    }
}

#[test]
fn sequences_0() {
    sequences(0..15);
}

#[test]
fn sequences_1() {
    sequences(15..30);
}

#[test]
fn sequences_2() {
    sequences(30..45);
}

#[test]
fn sequences_3() {
    sequences(45..60);
}

/// What the parse of a unit kept of its syntax error goes with the unit:
/// a document with a text that ends early, whose file is gone, leaves no
/// name unreported when it is closed (seed 28 of the sequences of area 2)
#[test]
fn a_closed_document_with_a_syntax_error_leaves_nothing() {
    both("closed_with_a_syntax_error", |world| {
        world.change(COMPONENT, "module P {\n  passive component C {\n");
        world.remove(COMPONENT, Some(3));
        world.settle();
        world.close(COMPONENT);
    });
}
