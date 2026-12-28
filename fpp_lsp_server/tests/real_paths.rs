//! A file is one file to the server by whatever path it is reached, and
//! the client is answered with the name it used (finding 2 of the
//! seventeenth external review of unit F; `docs/lsp-robustness.md`, "One
//! file, one URI").
//!
//! The layout is the one of F Prime: a project in the tree of the
//! framework, whose build cache has a `locs.fpp` that names the framework
//! by `../../`. Opened through a link to the project, the server joined
//! those paths to the name of the link, found no framework file and
//! reported `symbol Sched is not defined`.
#![cfg(unix)]
// The test of macOS says which names its file system has
#![allow(clippy::print_stdout)]

mod support;

use serde_json::{Value, json};
use std::os::unix::fs::symlink;
use support::{Client, Workspace};

const SCHED: &str = "module Svc {\n  port Sched\n}\n";
const TOP: &str =
    "module Ref {\n  passive component C {\n    sync input port run: Svc.Sched\n  }\n}\n";
const LOCS: &str = "locate port Svc.Sched at \"../../Svc/Sched/Sched.fpp\"\n\
                    locate component Ref.C at \"../Top/top.fpp\"\n";

/// `fprime/Svc/Sched/Sched.fpp`, `fprime/Project/Top/top.fpp` and the
/// cache `fprime/Project/build` of the project `fprime/Project`
fn framework(name: &str) -> Workspace {
    Workspace::new(
        name,
        &[
            (".fpp-lsp", ""),
            ("fprime/Svc/Sched/Sched.fpp", SCHED),
            ("fprime/Project/Top/top.fpp", TOP),
            ("fprime/Project/build/locs.fpp", LOCS),
            ("fprime/Project/.fpp-lsp", "buildCache: build\n"),
        ],
    )
}

fn uri(path: &std::path::Path) -> String {
    format!("file://{}", path.display())
}

/// Where the name at `line` and `character` of the document is defined
fn definition(client: &mut Client, document: &str, line: u32, character: u32) -> String {
    let answer = client.request(
        "textDocument/definition",
        json!({"textDocument": {"uri": document},
               "position": {"line": line, "character": character}}),
    );
    let first = match &answer["result"] {
        Value::Array(locations) => locations.first().cloned().unwrap_or(Value::Null),
        one => one.clone(),
    };
    let uri = first["uri"].as_str().or(first["targetUri"].as_str());
    uri.unwrap_or_else(|| panic!("no definition: {answer}"))
        .to_string()
}

/// Open `top` (a name of `top.fpp`) in the project the client names
/// `root`: nothing is reported, `Svc.Sched` is defined in the framework
/// file `sched`, and an error of the document is published under `top`
/// and under no other name
fn the_project_is_whole(root: &str, top: &str, sched: &str) {
    let mut client = Client::start_at(root);
    let before = client.all_diagnostics();
    assert!(
        before.is_empty(),
        "{root}, before a document is open: {before:?}"
    );
    client.open(top, TOP);
    client.sync();
    let open = client.all_diagnostics();
    assert!(open.is_empty(), "{root}, {top} open: {open:?}");
    assert_eq!(definition(&mut client, top, 2, 30), sched, "{root}, {top}");
    client.change(top, 2, &TOP.replace("Svc.Sched", "Svc.Nothing"));
    let wrong = client.diagnostics_when(top, |d| !d.is_empty());
    assert_eq!(wrong.len(), 1, "{wrong:?}");
    assert_eq!(
        wrong[0].4.lines().next(),
        Some("symbol Nothing is not defined")
    );
    let names: Vec<String> = client.all_diagnostics().into_iter().map(|d| d.0).collect();
    assert_eq!(names, [top], "the names of the files with a diagnostic");
    client.stop();
}

/// The project opened by its real path, and through a link to it: the
/// framework is found from where the cache is
#[test]
fn a_linked_project() {
    let tree = framework("real_paths_project");
    let project = tree.path("fprime/Project");
    symlink(&project, tree.path("td")).unwrap();
    let link = tree.path("td");
    let sched = uri(&tree.path("fprime/Svc/Sched/Sched.fpp"));
    for root in [&project, &link] {
        for document in [&project, &link] {
            let top = uri(&document.join("Top/top.fpp"));
            the_project_is_whole(&uri(root), &top, &sched);
        }
    }
}

/// The tree of the framework is a link (`/tmp` and `/private/tmp`, a home
/// directory on another volume): each of the two names of the project
#[test]
fn two_names_of_one_tree() {
    let tree = framework("real_paths_two_names");
    symlink(tree.path("fprime"), tree.path("other")).unwrap();
    let (real, other) = (tree.path("fprime/Project"), tree.path("other/Project"));
    // A framework file is outside the folder of the client: the server
    // names it by its real path
    let sched = uri(&tree.path("fprime/Svc/Sched/Sched.fpp"));
    for root in [&real, &other] {
        for document in [&real, &other] {
            let top = uri(&document.join("Top/top.fpp"));
            the_project_is_whole(&uri(root), &top, &sched);
        }
    }
}

/// The framework is a link in the project (`lib/fprime`), and the
/// locations name it through the link
#[test]
fn a_linked_framework() {
    let tree = Workspace::new(
        "real_paths_framework",
        &[
            ("elsewhere/Svc/Sched/Sched.fpp", SCHED),
            ("Project/Top/top.fpp", TOP),
            (
                "Project/build/locs.fpp",
                "locate port Svc.Sched at \"../lib/fprime/Svc/Sched/Sched.fpp\"\n\
                 locate component Ref.C at \"../Top/top.fpp\"\n",
            ),
            ("Project/.fpp-lsp", "buildCache: build\n"),
        ],
    );
    std::fs::create_dir_all(tree.path("Project/lib")).unwrap();
    symlink(tree.path("elsewhere"), tree.path("Project/lib/fprime")).unwrap();
    let root = uri(&tree.path("Project"));
    let top = uri(&tree.path("Project/Top/top.fpp"));
    let real = uri(&tree.path("elsewhere/Svc/Sched/Sched.fpp"));
    the_project_is_whole(&root, &top, &real);
    // The framework file open through the link: one file, and named so
    let through_link = uri(&tree.path("Project/lib/fprime/Svc/Sched/Sched.fpp"));
    for sched in [&through_link, &real] {
        let mut client = Client::start_at(&root);
        client.open(sched, SCHED);
        client.open(&top, TOP);
        client.sync();
        let open = client.all_diagnostics();
        assert!(open.is_empty(), "{sched} open: {open:?}");
        assert_eq!(&definition(&mut client, &top, 2, 30), sched);
        client.stop();
    }
}

/// The build cache is a link to a directory elsewhere, at another depth
/// than the link: its locations are relative to where the cache is
#[test]
fn a_linked_build_cache() {
    let tree = Workspace::new(
        "real_paths_cache",
        &[
            ("fprime/Svc/Sched/Sched.fpp", SCHED),
            ("fprime/Project/Top/top.fpp", TOP),
            (
                "caches/project/locs.fpp",
                "locate port Svc.Sched at \"../../fprime/Svc/Sched/Sched.fpp\"\n\
                 locate component Ref.C at \"../../fprime/Project/Top/top.fpp\"\n",
            ),
            ("fprime/Project/.fpp-lsp", "buildCache: build\n"),
        ],
    );
    symlink(
        tree.path("caches/project"),
        tree.path("fprime/Project/build"),
    )
    .unwrap();
    the_project_is_whole(
        &uri(&tree.path("fprime/Project")),
        &uri(&tree.path("fprime/Project/Top/top.fpp")),
        &uri(&tree.path("fprime/Svc/Sched/Sched.fpp")),
    );
}

/// A scanned workspace that is opened through a link, and a file of it
/// that the client opens by its real path (and the reverse): the file the
/// scan found and the document are one file
#[test]
fn a_document_by_another_name_than_the_scan() {
    let tree = Workspace::new(
        "real_paths_scan",
        &[
            (".fpp-lsp", ""),
            ("real/.fpp-lsp", "scanWorkspace: true\n"),
            ("real/a.fpp", "constant a = 1\n"),
            ("real/b.fpp", "constant b = a\n"),
        ],
    );
    symlink(tree.path("real"), tree.path("link")).unwrap();
    let (real, link) = (tree.path("real"), tree.path("link"));
    for (root, document) in [(&link, &real), (&real, &link), (&link, &link)] {
        let (a, b) = (uri(&document.join("a.fpp")), uri(&document.join("b.fpp")));
        one_file_by_two_names(&uri(root), &a, &b);
    }
}

/// In the folder `root`, which is scanned and holds `constant a = 1` and
/// `constant b = a` in two files, the client opens the first as `a` and
/// the second as `b`, names of its own choice for the two files: nothing
/// is reported (a second file of the same text would be a redefinition),
/// the use in `b` is defined in `a`, and an error of `a` is published
/// under `a` and under no other name; no list, empty or not, is published
/// for a name that the client did not open
fn one_file_by_two_names(root: &str, a: &str, b: &str) {
    let mut client = Client::start_at(root);
    client.open(a, "constant a = 1\n");
    client.sync();
    let open = client.all_diagnostics();
    assert!(open.is_empty(), "{a} open in {root}: {open:?}");
    client.open(b, "constant b = a\n");
    client.sync();
    let open = client.all_diagnostics();
    assert!(open.is_empty(), "{a} and {b} open in {root}: {open:?}");
    assert_eq!(definition(&mut client, b, 0, 13), a, "{root}");
    // Not even an empty list goes to a name that the client did not open
    // (the name that the scan found the file by)
    let told = client.published_uris();
    assert!(
        told.iter().all(|uri| uri == a || uri == b),
        "{root}: lists were published for {told:?}, the client opened {a} and {b}"
    );
    client.notify("textDocument/didClose", json!({"textDocument": {"uri": b}}));
    client.change(a, 2, "constant a = nothing\n");
    let wrong = client.diagnostics_when(a, |d| !d.is_empty());
    assert_eq!(wrong.len(), 1, "{wrong:?}");
    let names: Vec<String> = client.all_diagnostics().into_iter().map(|d| d.0).collect();
    assert_eq!(
        names,
        [a],
        "{root}: the names of the files with a diagnostic"
    );
    let told = client.published_uris();
    assert!(
        told.iter().all(|uri| uri == a || uri == b),
        "{root}: lists were published for {told:?}, the client opened {a} and {b}"
    );
    client.stop();
}

/// The URI of a path, each byte outside ASCII percent-encoded, as an
/// editor sends it
fn encoded(path: &std::path::Path) -> String {
    use std::os::unix::ffi::OsStrExt;
    let mut uri = String::from("file://");
    for byte in path.as_os_str().as_bytes() {
        match byte {
            0x80.. => uri.push_str(&format!("%{byte:02X}")),
            _ => uri.push(*byte as char),
        }
    }
    uri
}

/// `Real/A.fpp` and `Real/b.fpp`, scanned; the file system is asked
/// whether `other` names the directory or file `name`
fn two_constants(name: &str, directory: &str, a: &str) -> Workspace {
    Workspace::new(
        name,
        &[
            (".fpp-lsp", ""),
            (&format!("{directory}/.fpp-lsp"), "scanWorkspace: true\n"),
            (&format!("{directory}/{a}"), "constant a = 1\n"),
            (&format!("{directory}/b.fpp"), "constant b = a\n"),
        ],
    )
}

/// The names that the file system of macOS gives a file besides the one
/// it was made with (the macOS run of the seventeenth review: 32 of 38
/// such names gave a false `redefinition of symbol`): a file and a
/// directory in the other case, a name in the other normalization of
/// Unicode, `/tmp` for `/private/tmp` and the directory of temporary
/// files below `/var` for `/private/var`. The server asks the file system
/// (`canonicalize`) and folds nothing itself, so each case first asks the
/// file system whether the second name is one of the file, and says so
/// when it is not (a volume of macOS can be made case-sensitive). On
/// Linux the same names are one file in a directory of ext4 that folds
/// (`chattr +F`); `realpath` there gives a name back as it was written,
/// and the server takes the file for the one it knows by the device and
/// number of the file (`first_path_of_the_file`).
#[test]
#[cfg_attr(
    not(target_os = "macos"),
    ignore = "a file system that folds names: macOS, or FPP_TEST_TREES in a folding directory of ext4"
)]
fn the_other_names_of_a_file() {
    let mut ran = Vec::new();
    // (the case, the directory and the first file on disk, as the client
    // names them)
    let nfc = "caf\u{e9}";
    let nfd = "cafe\u{301}";
    let names = [
        ("file-case", "Real", "A.fpp", "Real", "a.fpp"),
        ("directory-case", "Real", "a.fpp", "real", "a.fpp"),
        ("both-cases", "Real", "A.fpp", "REAL", "A.FPP"),
        (
            "file-nfd",
            "Real",
            "caf\u{e9}.fpp",
            "Real",
            "cafe\u{301}.fpp",
        ),
        (
            "file-nfc",
            "Real",
            "cafe\u{301}.fpp",
            "Real",
            "caf\u{e9}.fpp",
        ),
        ("directory-nfd", nfc, "a.fpp", nfd, "a.fpp"),
        ("directory-nfc", nfd, "a.fpp", nfc, "a.fpp"),
    ];
    for (case, directory, file, client_directory, client_file) in names {
        let tree = two_constants(&format!("real_paths_macos_{case}"), directory, file);
        let other = tree.path(client_directory).join(client_file);
        if !other.exists() {
            println!("{case}: not a name of the file on this file system");
            continue;
        }
        // The folder by the name on disk and by the other, the first
        // file by the other name, the second by either
        for root in [directory, client_directory] {
            for second in [directory, client_directory] {
                one_file_by_two_names(
                    &encoded(&tree.path(root)),
                    &encoded(&other),
                    &encoded(&tree.path(second).join("b.fpp")),
                );
            }
        }
        ran.push(case);
    }

    // `/tmp` is a link to `/private/tmp`, and `/var` one to `/private/var`
    for (case, short) in [("tmp", "/tmp"), ("var", "/var/tmp")] {
        let short = std::path::Path::new(short);
        let long = short.canonicalize().unwrap();
        if long == short {
            println!("{case}: {} is its own real path", short.display());
            continue;
        }
        let name = format!("fpp-real-paths-{case}-{}", std::process::id());
        let (short, long) = (short.join(&name), long.join(&name));
        let _ = std::fs::remove_dir_all(&long);
        std::fs::create_dir_all(&long).unwrap();
        std::fs::write(long.join(".fpp-lsp"), "scanWorkspace: true\n").unwrap();
        std::fs::write(long.join("a.fpp"), "constant a = 1\n").unwrap();
        std::fs::write(long.join("b.fpp"), "constant b = a\n").unwrap();
        for root in [&short, &long] {
            for first in [&short, &long] {
                for second in [&short, &long] {
                    one_file_by_two_names(
                        &uri(root),
                        &uri(&first.join("a.fpp")),
                        &uri(&second.join("b.fpp")),
                    );
                }
            }
        }
        std::fs::remove_dir_all(&long).unwrap();
        ran.push(case);
    }

    // The locations of the build cache name the framework in the other
    // case: the file is read, and named by its real path
    let tree = framework("real_paths_macos_locs");
    if tree.path("fprime/svc/sched/sched.fpp").exists() {
        tree.write(
            "fprime/Project/build/locs.fpp",
            &LOCS.replace("Svc/Sched/Sched.fpp", "svc/sched/sched.fpp"),
        );
        // macOS gives the name on disk for the real path; a folding
        // directory of Linux gives the name as written, and the file is
        // then the one of the path it was first reached by
        let sched = match cfg!(target_os = "macos") {
            true => "fprime/Svc/Sched/Sched.fpp",
            false => "fprime/svc/sched/sched.fpp",
        };
        let sched = uri(&tree.path(sched));
        let project = tree.path("fprime/Project");
        the_project_is_whole(&uri(&project), &uri(&project.join("Top/top.fpp")), &sched);
        the_project_is_whole(
            &uri(&tree.path("fprime/project")),
            &uri(&tree.path("fprime/project/top/TOP.fpp")),
            &sched,
        );
        ran.push("locs");
    } else {
        println!("locs: the other case is not a name of the file on this file system");
    }
    println!("ran: {ran:?}");
    // macOS has the default file system, which folds (a volume made
    // case-sensitive fails here, and says which cases did not run), and the
    // directory named by `FPP_TEST_TREES` folds names (CI on Linux, a
    // directory of ext4 with `chattr +F`): every case there is one that
    // must run
    let all = match (
        cfg!(target_os = "macos"),
        std::env::var_os("FPP_TEST_TREES"),
    ) {
        (true, _) => 10,
        (false, Some(_)) => 8,
        (false, None) => 0,
    };
    assert!(
        ran.len() >= all,
        "{} of {all} cases ran: {ran:?}",
        ran.len()
    );
}

/// A specifier is resolved as the reference resolves it: `..` is removed
/// as text, also after a link (`fpp-check` reads `x.fpp` beside the
/// locations for `lnk/../x.fpp`, not the one beside the target of `lnk`;
/// the fixture was run through the reference, which finds `P` so and not
/// with the two files exchanged), and an `include` in the same way
#[test]
fn dots_after_a_link_in_a_specifier() {
    let tree = Workspace::new(
        "real_paths_dots",
        &[
            ("other/x.fpp", "port Q\n"),
            ("other/x.fppi", "constant b = 1\n"),
            ("other/dir/unused.fpp", ""),
            ("proj/x.fpp", "port P\n"),
            ("proj/x.fppi", "constant a = 1\n"),
            (
                "proj/locs.fpp",
                "locate port P at \"lnk/../x.fpp\"\nlocate component C at \"c.fpp\"\n",
            ),
            (
                "proj/c.fpp",
                "passive component C {\n  sync input port s: P\n}\ninclude \"lnk/../x.fppi\"\nconstant c = a\n",
            ),
            ("proj/.fpp-lsp", "locs: locs.fpp\n"),
        ],
    );
    symlink(tree.path("other/dir"), tree.path("proj/lnk")).unwrap();
    let mut client = Client::start_at(&uri(&tree.path("proj")));
    let c = uri(&tree.path("proj/c.fpp"));
    client.open(
        &c,
        &std::fs::read_to_string(tree.path("proj/c.fpp")).unwrap(),
    );
    client.sync();
    let open = client.all_diagnostics();
    assert!(open.is_empty(), "{open:?}");
    assert_eq!(
        definition(&mut client, &c, 1, 21),
        uri(&tree.path("proj/x.fpp"))
    );
    assert_eq!(
        definition(&mut client, &c, 4, 13),
        uri(&tree.path("proj/x.fppi"))
    );
    client.stop();
}

/// A location that names a file that does not exist is reported at the
/// specifier (`fpp-check` accepts it while nothing uses the symbol; the
/// editor would answer without the symbols of the file and not say why)
#[test]
fn a_located_file_that_does_not_exist() {
    let tree = Workspace::new(
        "real_paths_missing",
        &[
            ("Top/top.fpp", "constant a = 1\n"),
            (
                "build/locs.fpp",
                "locate constant a at \"../Top/top.fpp\"\n\
                 locate port Svc.Sched at \"../../Svc/Sched/Sched.fpp\"\n",
            ),
            (".fpp-lsp", "buildCache: build\n"),
        ],
    );
    let mut client = Client::start(&tree);
    let published = client.all_diagnostics();
    assert_eq!(published.len(), 1, "{published:?}");
    let (file, diagnostics) = &published[0];
    assert_eq!(file, &tree.uri("build/locs.fpp"));
    assert_eq!(diagnostics.len(), 1, "{diagnostics:?}");
    let missing = tree.path("").parent().unwrap().join("Svc/Sched/Sched.fpp");
    let expected = format!("cannot read the located file {}", missing.display());
    assert_eq!(diagnostics[0].0, 1);
    assert_eq!(diagnostics[0].4.lines().next(), Some(expected.as_str()));
    client.stop();
}

/// The layout itself: the tree of nasa/fprime after `fprime-util generate`
/// in `TestDeploymentsProject` (`FPP_REAL_PATHS_FPRIME`: the checkout),
/// whose `locs.fpp` names the framework by `../../`. The project is opened
/// by its real path, through a link to the directory that holds the
/// checkout, and through a link to the project alone (the framework is
/// then not below the link); the topology of Ref and a framework file are
/// opened by each of their names. Nothing is reported, and a name of the
/// framework that the topology uses is defined.
/// `.github/workflows/fprime.yml` runs it.
#[test]
#[ignore = "needs a generated build cache of nasa/fprime: FPP_REAL_PATHS_FPRIME"]
fn the_layout_of_f_prime() {
    let fprime = std::env::var_os("FPP_REAL_PATHS_FPRIME").expect("FPP_REAL_PATHS_FPRIME");
    let fprime = std::fs::canonicalize(fprime).unwrap();
    let project = fprime.join("TestDeploymentsProject");
    let cache = "build-fprime-automatic-native";
    let locs = std::fs::read_to_string(project.join(cache).join("locs.fpp")).unwrap();
    assert!(
        locs.contains("at \"../../Svc/"),
        "the framework is named by `../../`"
    );
    std::fs::write(project.join(".fpp-lsp"), format!("buildCache: {cache}\n")).unwrap();
    let links = Workspace::new("real_paths_f_prime", &[]);
    symlink(fprime.parent().unwrap(), links.path("link")).unwrap();
    symlink(&project, links.path("td")).unwrap();
    let below =
        (links.path("link").join(fprime.file_name().unwrap())).join("TestDeploymentsProject");
    let alone = links.path("td");
    let topology = std::fs::read_to_string(project.join("Ref/Top/topology.fpp")).unwrap();
    let health = std::fs::read_to_string(fprime.join("Svc/Health/Health.fpp")).unwrap();
    let used = "instance CdhCore.Subtopology";
    let line = topology
        .lines()
        .position(|line| line.contains(used))
        .expect(used);
    let character = topology.lines().nth(line).unwrap().find("CdhCore").unwrap();
    let mut runs = 0;
    for root in [&project, &below, &alone] {
        // (the framework has no name below the link to the project alone)
        for document in [&project, &below] {
            let mut client = Client::start_at(&uri(root));
            let before = client.all_diagnostics();
            assert!(before.is_empty(), "{root:?}: {before:?}");
            let top = uri(&document.join("Ref/Top/topology.fpp"));
            client.open(&top, &topology);
            client.open(&uri(&document.join("../Svc/Health/Health.fpp")), &health);
            client.open(
                &uri(&document.parent().unwrap().join("Svc/Health/Health.fpp")),
                &health,
            );
            client.sync();
            let open = client.all_diagnostics();
            assert!(open.is_empty(), "{root:?}, {document:?}: {open:?}");
            let defined = definition(&mut client, &top, line as u32, character as u32 + 1);
            assert!(
                defined.ends_with("/Svc/Subtopologies/CdhCore/CdhCore.fpp"),
                "{root:?}, {document:?}: {defined}"
            );
            client.stop();
            runs += 1;
        }
    }
    assert_eq!(runs, 6);
}

/// The edit of a code action names its file as the client named it: the
/// keys of `changes` of a workspace edit are URIs too. The project is
/// open through a link or by its real path, and the document by the other
/// name or the same. The error that the scan found is published under the
/// name the document is opened by and under no other (the text opened is
/// the text of the file, so nothing is analyzed again), and the edit that
/// the action carries is for that name.
#[test]
fn the_edit_of_an_action_names_the_file_as_the_client_did() {
    let model = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("tests/models/edits/same-name/before");
    let files: Vec<(String, String)> = (std::fs::read_dir(&model).unwrap())
        .map(|entry| entry.unwrap())
        .map(|entry| {
            let name = format!("real/{}", entry.file_name().to_string_lossy());
            (name, std::fs::read_to_string(entry.path()).unwrap())
        })
        .collect();
    let files: Vec<(&str, &str)> = files.iter().map(|(n, t)| (&n[..], &t[..])).collect();
    let tree = Workspace::new("real_paths_action", &files);
    tree.write("real/.fpp-lsp", "scanWorkspace: true\n");
    symlink(tree.path("real"), tree.path("link")).unwrap();
    for (root, document) in [("link", "link"), ("link", "real"), ("real", "link")] {
        let mut client = Client::start_at(&tree.uri(root));
        let name = tree.uri(&format!("{document}/topology.fpp"));
        let text = std::fs::read_to_string(tree.path("real/topology.fpp")).unwrap();
        client.open(&name, &text);
        client.sync();
        let reported = client.all_diagnostics();
        let [(file, reported)] = &reported[..] else {
            panic!("{root}, {document}: {reported:?}")
        };
        assert_eq!(file, &name, "{root}, {document}");
        let (line, character) = (reported[0].0, reported[0].1);
        let at = json!({"line": line, "character": character});
        let answer = client.request(
            "textDocument/codeAction",
            json!({"textDocument": {"uri": name}, "range": {"start": at, "end": at},
                   "context": {"diagnostics": []}}),
        );
        let actions = answer["result"]
            .as_array()
            .unwrap_or_else(|| panic!("{answer}"));
        assert!(
            !actions.is_empty(),
            "{root}, {document}: no action: {answer}"
        );
        let mut keys = vec![];
        for action in actions {
            let resolved = match action["edit"].is_null() {
                true => client.request("codeAction/resolve", action.clone())["result"].clone(),
                false => action.clone(),
            };
            let changes = resolved["edit"]["changes"].as_object();
            keys.extend(
                changes
                    .unwrap_or_else(|| panic!("{resolved}"))
                    .keys()
                    .cloned(),
            );
        }
        assert_eq!(keys, std::slice::from_ref(&name), "{root}, {document}");
        client.stop();
    }
}
