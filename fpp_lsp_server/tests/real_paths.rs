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
/// and the server asks each directory for the name it stores
/// (`uri::Paths::real_path`).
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

    // A file by its device and number: `realpath` does not give its
    // path, the system is asked ([`a_path_of_the_volume_file_system`])
    #[cfg(target_os = "macos")]
    {
        use std::os::unix::fs::MetadataExt;
        let tree = two_constants("real_paths_macos_volume", "Real", "a.fpp");
        let is = std::fs::metadata(tree.path("Real/a.fpp")).unwrap();
        let name = format!("file:///.vol/{}/{}", is.dev(), is.ino());
        one_file_by_two_names(&tree.uri("Real"), &name, &tree.uri("Real/b.fpp"));
        ran.push("volume");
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
        // The file is named as its directories store it
        let sched = uri(&tree.path("fprime/Svc/Sched/Sched.fpp"));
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
        (true, _) => 11,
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

/// The targets of the links of the document `uri`
fn link_targets(client: &mut Client, uri: &str) -> Vec<String> {
    let answer = client.request(
        "textDocument/documentLink",
        json!({"textDocument": {"uri": uri}}),
    );
    let links = answer["result"].as_array().cloned().unwrap_or_default();
    (links.into_iter())
        .map(|link| {
            // (the server gives the target when the link is resolved)
            let link = match link.get("target") {
                Some(_) => link,
                None => client.request("documentLink/resolve", link)["result"].clone(),
            };
            link["target"].as_str().unwrap_or_default().to_string()
        })
        .collect()
}

/// A file that is itself a link, with an `include` relative to it: the
/// path is joined to the directory of the link, as `fpp-check` given the
/// link joins it (Unit F review, area 2 F-L: the server joined it to the
/// directory of the target, reported `cannot open file` and linked to a
/// file that does not exist). The layout is `inputs/linked-file` of that
/// review, on which the reference exits with 0. The other direction, a
/// linked directory, is `a_linked_project`.
#[test]
fn a_linked_file_includes_as_fpp_check() {
    const C: &str =
        "module P {\n  passive component C {\n    include \"../inc/tlm.fppi\"\n  }\n}\n";
    let tree = Workspace::new(
        "real_paths_linked_file",
        &[
            (".fpp-lsp", ""),
            ("ws/.fpp-lsp", "scanWorkspace: true\n"),
            ("ws/proj/inc/tlm.fppi", "constant k = 1\n"),
            ("ext/Comp/C.fpp", C),
        ],
    );
    std::fs::create_dir_all(tree.path("ws/proj/Comp")).unwrap();
    symlink("../../../ext/Comp/C.fpp", tree.path("ws/proj/Comp/C.fpp")).unwrap();
    let mut client = Client::start_at(&tree.uri("ws"));
    let c = tree.uri("ws/proj/Comp/C.fpp");
    client.open(&c, C);
    client.sync();
    let reported = client.all_diagnostics();
    assert!(reported.is_empty(), "{reported:?}");
    assert_eq!(
        link_targets(&mut client, &c),
        [tree.uri("ws/proj/inc/tlm.fppi")]
    );
    client.stop();
}

/// The same of a link that the project does not name, which the client
/// opens: the server learns of the link from the client alone, and joins
/// the path to its directory. Opened by its real name the file is another
/// model, as it is to `fpp-check`: the path is joined to the real
/// directory, where the file is not. (The matrix of the review compared a
/// server that had the link with one that was given the real name only.)
#[test]
fn a_linked_file_that_only_the_client_names() {
    const C: &str = "include \"../inc/tlm.fppi\"\n";
    let tree = Workspace::new(
        "real_paths_linked_file_of_the_client",
        &[
            (".fpp-lsp", ""),
            ("ws/.fpp-lsp", "locs: locs.fpp\n"),
            ("ws/locs.fpp", ""),
            ("ws/proj/inc/tlm.fppi", "constant k = 1\n"),
            ("ext/Comp/C.fpp", C),
        ],
    );
    std::fs::create_dir_all(tree.path("ws/proj/Comp")).unwrap();
    symlink("../../../ext/Comp/C.fpp", tree.path("ws/proj/Comp/C.fpp")).unwrap();
    let mut client = Client::start_at(&tree.uri("ws"));
    let c = tree.uri("ws/proj/Comp/C.fpp");
    client.open(&c, C);
    client.sync();
    let reported = client.all_diagnostics();
    assert!(reported.is_empty(), "{reported:?}");
    assert_eq!(
        link_targets(&mut client, &c),
        [tree.uri("ws/proj/inc/tlm.fppi")]
    );
    client.stop();

    let mut client = Client::start_at(&tree.uri("ws"));
    let real = tree.uri("ext/Comp/C.fpp");
    client.open(&real, C);
    client.sync();
    let reported = client.all_diagnostics();
    let expected = format!(
        "cannot open file {}",
        tree.path("ext/inc/tlm.fppi").display()
    );
    assert_eq!(reported.len(), 1, "{reported:?}");
    assert_eq!(reported[0].0, real);
    assert_eq!(reported[0].1[0].4.lines().next(), Some(expected.as_str()));
    client.stop();
}

/// The target of a document link names the file as the client names the
/// folder (Unit F review, area 2 F-D: it was the real path, and following
/// the link opened a second document for the file)
#[test]
fn a_document_link_names_the_file_as_the_client_does() {
    const A: &str = "include \"inc/k.fppi\"\n";
    let tree = Workspace::new(
        "real_paths_document_link",
        &[
            (".fpp-lsp", ""),
            ("real/.fpp-lsp", "scanWorkspace: true\n"),
            ("real/a.fpp", A),
            ("real/inc/k.fppi", "constant k = 1\n"),
        ],
    );
    symlink(tree.path("real"), tree.path("link")).unwrap();
    let mut client = Client::start_at(&tree.uri("link"));
    let a = tree.uri("link/a.fpp");
    client.open(&a, A);
    client.sync();
    assert_eq!(link_targets(&mut client, &a), [tree.uri("link/inc/k.fppi")]);
    client.stop();
}

/// The text of a diagnostic names a file as `fpp-check` does, by the path
/// it is given: below the name that the client gave the folder, not below
/// the real directory (Unit F review, area 2, the cells `include-deleted`
/// of the matrix: with the folder opened through a link the reference
/// prints `cannot open file <link>/inc/gone.fppi`)
#[test]
fn a_message_names_a_file_below_the_folder_of_the_client() {
    const A: &str = "include \"inc/gone.fppi\"\n";
    let tree = Workspace::new(
        "real_paths_message",
        &[
            (".fpp-lsp", ""),
            ("real/.fpp-lsp", "scanWorkspace: true\n"),
            ("real/a.fpp", A),
        ],
    );
    symlink(tree.path("real"), tree.path("link")).unwrap();
    let mut client = Client::start_at(&tree.uri("link"));
    let published = client.all_diagnostics();
    assert_eq!(published.len(), 1, "{published:?}");
    let (file, diagnostics) = &published[0];
    assert_eq!(file, &tree.uri("link/a.fpp"));
    let expected = format!(
        "cannot open file {}",
        tree.path("link/inc/gone.fppi").display()
    );
    assert_eq!(diagnostics.len(), 1, "{diagnostics:?}");
    assert_eq!(diagnostics[0].4.lines().next(), Some(expected.as_str()));
    client.stop();
}

/// Every way to write the URI of a file is the file, and the server names
/// it in answers and diagnostics as the client wrote it, byte for byte
/// (Unit F review, area 2 F-O; macOS run, M6: the answers had the form of
/// the server)
#[test]
fn a_uri_is_answered_as_the_client_wrote_it() {
    let tree = two_constants("real_paths_spelling", "caf\u{e9} d", "a.fpp");
    let root = tree.root_uri();
    let directory = "caf%C3%A9%20d";
    let forms: [(&str, String); 9] = [
        ("upper-case escapes", format!("{root}/{directory}")),
        ("lower-case escapes", format!("{root}/caf%c3%a9%20d")),
        ("raw UTF-8", format!("{root}/caf\u{e9}%20d")),
        ("an escaped letter", format!("{root}/c%61f%C3%A9%20d")),
        (
            "localhost",
            format!("file://localhost{}/{directory}", &root[7..]),
        ),
        ("no authority", format!("file:{}/{directory}", &root[7..])),
        ("two slashes", format!("{root}//{directory}")),
        ("a dot", format!("{root}/./{directory}/.")),
        ("two dots", format!("{root}/{directory}/x/..")),
    ];
    for (form, written) in &forms {
        if written.parse::<lsp_types::Uri>().is_err() {
            // (no URI: `a_uri_with_bytes_of_utf8_is_no_uri`)
            assert_eq!(*form, "raw UTF-8", "{written}");
            continue;
        }
        let (a, b) = (format!("{written}/a.fpp"), format!("{written}/b.fpp"));
        one_file_by_two_names(&format!("{root}/{directory}"), &a, &b);
        // (and with the folder itself written so)
        one_file_by_two_names(written, &a, &b);
    }
}

/// A declared limit: a URI with the bytes of UTF-8 written out (`é` for
/// `%C3%A9`) is no URI. A request that names a document by one is refused
/// (`-32602`), a `didOpen` with one opens nothing, and the file is named
/// with the escapes in what the server sends (macOS run of the Unit F
/// close-out, I: one of seven forms of a URI not answered as written).
#[test]
fn a_uri_with_bytes_of_utf8_is_no_uri() {
    let tree = two_constants("real_paths_raw", "caf\u{e9}", "a.fpp");
    let (raw, escaped) = (tree.uri("caf\u{e9}"), tree.uri("caf%C3%A9"));
    assert!(raw.contains('\u{e9}') && !escaped.contains('\u{e9}'));
    let mut client = Client::start_at(&escaped);
    // (text with an error: the document is not opened, so it is not seen)
    client.open(&format!("{raw}/a.fpp"), "constant a = nosuch\n");
    client.open(&format!("{escaped}/b.fpp"), "constant b = a\n");
    client.sync();
    let reported = client.all_diagnostics();
    assert!(reported.is_empty(), "{reported:?}");
    let a = format!("{escaped}/a.fpp");
    assert_eq!(
        definition(&mut client, &format!("{escaped}/b.fpp"), 0, 13),
        a
    );
    let refused = client.answer(
        "textDocument/definition",
        json!({"textDocument": {"uri": format!("{raw}/b.fpp")},
               "position": {"line": 0, "character": 13}}),
    );
    assert_eq!(refused["error"]["code"], -32602, "{refused}");
    client.stop();
}

/// A declared limit: a file that is not open and is renamed to another
/// spelling of its name (letter case, form of Unicode), where the
/// directory takes the two for one, keeps the old spelling in the answers
/// until the client says so (an event of a watched file): nothing else
/// tells the server, and the old name still opens the file (macOS run of
/// the Unit F close-out, J: three of nine such renames, each without an
/// event).
#[test]
#[cfg_attr(
    not(target_os = "macos"),
    ignore = "a file system that folds names: macOS, or FPP_TEST_TREES in a folding directory of ext4"
)]
fn a_file_renamed_to_another_spelling_without_an_event() {
    let renames = [
        ("case", "Old.fpp", "oLD.fpp"),
        ("form", "n\u{e9}.fpp", "ne\u{301}.fpp"),
    ];
    let mut ran = vec![];
    for (what, old, new) in renames {
        let tree = two_constants(&format!("real_paths_renamed_{what}"), "ws", old);
        if !tree.path("ws").join(new).exists() {
            println!("skipped: the {what} of a name is not folded on this file system");
            continue;
        }
        let mut client = Client::start_at(&tree.uri("ws"));
        let b = tree.uri("ws/b.fpp");
        client.open(&b, "constant b = a\n");
        client.sync();
        let before = definition(&mut client, &b, 0, 13);
        assert_eq!(before, encoded(&tree.path("ws").join(old)), "{what}");
        // (by a third name: ext4 that folds takes the rename for none)
        let between = tree.path("ws").join("between");
        std::fs::rename(tree.path("ws").join(old), &between).unwrap();
        std::fs::rename(&between, tree.path("ws").join(new)).unwrap();
        assert_eq!(
            definition(&mut client, &b, 0, 13),
            before,
            "{what}: no event"
        );
        client.watched(&[(&before, 3), (&encoded(&tree.path("ws").join(new)), 1)]);
        client.sync();
        let after = definition(&mut client, &b, 0, 13);
        assert_eq!(
            after,
            encoded(&tree.path("ws").join(new)),
            "{what}: after the event"
        );
        let reported = client.all_diagnostics();
        assert!(reported.is_empty(), "{what}: {reported:?}");
        client.stop();
        ran.push(what);
    }
    println!("ran: {ran:?}");
    if let Ok(folds) = std::env::var("FPP_TEST_FOLDS") {
        let must: Vec<_> = folds.split(',').filter(|fold| *fold != "none").collect();
        assert_eq!(ran, must, "FPP_TEST_FOLDS");
    }
}

/// `..` after a link in a URI of the client is the directory above the
/// target of the link, as the system opens the path (macOS run of the
/// Unit F review, M5: it was removed as text, which names another file:
/// `redefinition of symbol a`, no definition). In a specifier it is
/// removed as text, as by `fpp-check`: `dots_after_a_link_in_a_specifier`.
#[test]
fn dots_after_a_link_in_a_uri() {
    let tree = two_constants("real_paths_dots_uri", "far", "a.fpp");
    tree.write("far/deep/.keep", "");
    tree.write("ws/a.fpp", "constant other = 2\n");
    symlink(tree.path("far/deep"), tree.path("ws/jump")).unwrap();
    let jump = tree.uri("ws/jump");
    one_file_by_two_names(
        &tree.uri("far"),
        &format!("{jump}/../a.fpp"),
        &format!("{jump}/../b.fpp"),
    );
    one_file_by_two_names(
        &format!("{jump}/.."),
        &format!("{jump}/../a.fpp"),
        &tree.uri("far/b.fpp"),
    );
}

/// A hard link that only the client names is the file that the scan
/// found (macOS run of the Unit F review, M5: `redefinition of symbol a`,
/// definition and references lost). Two hard links that are both in the
/// project are two files, as to `fpp-check`.
#[test]
fn a_hard_link_from_outside_the_workspace() {
    let tree = two_constants("real_paths_hard_link", "in", "a.fpp");
    std::fs::create_dir_all(tree.path("out")).unwrap();
    for file in ["a.fpp", "b.fpp"] {
        std::fs::hard_link(tree.path("in").join(file), tree.path("out").join(file)).unwrap();
    }
    one_file_by_two_names(
        &tree.uri("in"),
        &tree.uri("out/a.fpp"),
        &tree.uri("out/b.fpp"),
    );
    // Both links in the scanned folder: two files, each defines `a`
    let tree = Workspace::new("real_paths_hard_links", &[("in/a.fpp", "constant a = 1\n")]);
    std::fs::create_dir_all(tree.path("out")).unwrap();
    std::fs::hard_link(tree.path("in/a.fpp"), tree.path("out/a.fpp")).unwrap();
    let mut client = Client::start(&tree);
    let a = tree.uri("in/a.fpp");
    client.open(&a, "constant a = 1\n");
    client.sync();
    let twice = client.all_diagnostics();
    let messages: Vec<_> = (twice.iter())
        .flat_map(|(_, list)| list.iter().filter_map(|d| d.4.lines().next()))
        .collect();
    assert_eq!(messages, ["redefinition of symbol a"], "{twice:?}");
    client.stop();
}

/// A document closed and opened again by another name of the file: every
/// list of diagnostics is for a URI that the client opened (macOS run of
/// the Unit F review, M2: 18 of 150 cases published for the name that the
/// folder gives the file)
#[test]
fn a_document_opened_again_by_another_name() {
    const WRONG: &str = "constant b = nothing\n";
    let tree = two_constants("real_paths_reopen", "real", "a.fpp");
    symlink(tree.path("real"), tree.path("link")).unwrap();
    symlink(tree.path("real"), tree.path("other")).unwrap();
    for (root, first, second) in [
        // The folder is a third name: what is closed is not named by it
        ("link", "other", "real"),
        ("real", "link", "other"),
        ("other", "real", "link"),
        ("real", "link", "real"),
        ("real", "real", "link"),
        ("link", "real", "link"),
        ("link", "link", "real"),
    ] {
        let mut client = Client::start_at(&tree.uri(root));
        let (first, second) = (
            tree.uri(&format!("{first}/b.fpp")),
            tree.uri(&format!("{second}/b.fpp")),
        );
        client.open(&first, WRONG);
        let wrong = client.diagnostics_when(&first, |d| !d.is_empty());
        assert_eq!(wrong.len(), 1, "{root}: {wrong:?}");
        client.notify(
            "textDocument/didClose",
            json!({"textDocument": {"uri": first}}),
        );
        // The file on disk has the error now, and no document is open
        tree.write("real/b.fpp", WRONG);
        client.watched(&[(&first, 2)]);
        client.sync();
        client.open(&second, WRONG);
        let wrong = client.diagnostics_when(&second, |d| !d.is_empty());
        assert_eq!(wrong.len(), 1, "{root}: {wrong:?}");
        let names: Vec<String> = client.all_diagnostics().into_iter().map(|d| d.0).collect();
        assert_eq!(
            names,
            std::slice::from_ref(&second),
            "{root}: the files with a diagnostic"
        );
        let told = client.published_uris();
        assert!(
            told.iter().all(|uri| *uri == first || *uri == second),
            "{root}: lists were published for {told:?}, the client opened {first} and {second}"
        );
        client.stop();
        tree.write("real/b.fpp", "constant b = a\n");
    }
}

/// On a file system that folds names, another spelling of the name of a
/// file is the file also after the file was replaced by a new one (how
/// editors and git save) and after it is gone (Unit F review, area 2
/// F-N: the file was known by its device and number, so the events of
/// the client in its own spelling were of a second file and the
/// diagnostics were lost), and a file that is renamed to another spelling
/// is named by the new one (macOS run, M4)
#[test]
#[cfg_attr(
    not(target_os = "macos"),
    ignore = "a file system that folds names: macOS, or FPP_TEST_TREES in a folding directory of ext4"
)]
fn another_spelling_of_a_file_that_is_new_or_gone() {
    let nfc = "caf\u{e9}";
    let nfd = "cafe\u{301}";
    let mut ran = 0;
    for (case, directory, file, client_directory, client_file) in [
        ("case", "Real", "A.fpp", "REAL", "a.fpp"),
        ("nfd", nfc, "a.fpp", nfd, "a.fpp"),
        ("nfc", nfd, "a.fpp", nfc, "a.fpp"),
    ] {
        let tree = two_constants(&format!("real_paths_gone_{case}"), directory, file);
        let on_disk = tree.path(directory).join(file);
        let other = tree.path(client_directory).join(client_file);
        if !other.exists() {
            println!("{case}: not a name of the file on this file system");
            continue;
        }
        ran += 1;
        let (a, b) = (
            encoded(&other),
            encoded(&tree.path(directory).join("b.fpp")),
        );
        let undefined = |client: &mut Client, expected: bool, step: &str| {
            let list = client.diagnostics_when(&b, |d| d.is_empty() != expected);
            let messages: Vec<_> = list.iter().filter_map(|d| d.4.lines().next()).collect();
            let expected: &[&str] = match expected {
                true => &["symbol a is not defined"],
                false => &[],
            };
            assert_eq!(messages, expected, "{case}, {step}");
            let all = client.all_diagnostics();
            assert!(
                all.iter().all(|(uri, _)| *uri == b),
                "{case}, {step}: {all:?}"
            );
        };
        let save = |text: &str| {
            let new = on_disk.with_extension("tmp");
            std::fs::write(&new, text).unwrap();
            std::fs::rename(&new, &on_disk).unwrap();
        };
        let mut client = Client::start_at(&encoded(&tree.path(directory)));
        client.open(&b, "constant b = a\n");
        undefined(&mut client, false, "at the start");
        save("constant z = 1\n");
        client.watched(&[(&a, 2)]);
        undefined(&mut client, true, "a new file without the definition");
        save("constant a = 1\n");
        client.watched(&[(&a, 2)]);
        undefined(&mut client, false, "a new file with the definition");
        std::fs::remove_file(&on_disk).unwrap();
        client.watched(&[(&a, 3)]);
        undefined(&mut client, true, "the file is gone");
        // Back under the spelling of the client: that is its name now
        std::fs::write(&other, "constant a = 1\n").unwrap();
        client.watched(&[(&a, 1)]);
        undefined(&mut client, false, "the file is back");
        let stored = std::fs::read_dir(other.parent().unwrap())
            .unwrap()
            .flatten()
            .map(|entry| entry.path())
            .find(|path| {
                path.extension().is_some_and(|fpp| fpp == "fpp") && !path.ends_with("b.fpp")
            })
            .unwrap();
        let stored = encoded(&tree.path(directory).join(stored.file_name().unwrap()));
        assert_eq!(definition(&mut client, &b, 0, 13), stored, "{case}");
        client.stop();
    }
    let all = match (
        cfg!(target_os = "macos"),
        std::env::var_os("FPP_TEST_TREES"),
    ) {
        (false, None) => 0,
        _ => 3,
    };
    assert!(ran >= all, "{ran} of {all} cases ran");
}

/// On a file system that folds names, a document whose file is not on
/// disk, opened by a name of another letter case, is the file that a
/// location specifier and an `include` name, also to a server that never
/// saw the file (Unit F close-out, fuzz of area 2, seeds 105, 484, 1248,
/// 1549: only a server that had seen the file knew its other spelling,
/// and a new one reported `cannot read the located file`)
#[test]
#[cfg_attr(
    not(target_os = "macos"),
    ignore = "a file system that folds names: macOS, or FPP_TEST_TREES in a folding directory of ext4"
)]
fn a_file_that_was_never_on_disk_by_another_case() {
    const USE: &str = "constant b = a\ninclude \"inc/gone.fppi\"\n";
    let tree = Workspace::new(
        "real_paths_never_on_disk",
        &[
            (".fpp-lsp", ""),
            ("ws/.fpp-lsp", "locs: locs.fpp\n"),
            (
                "ws/locs.fpp",
                "locate constant a at \"Fw/types.fpp\"\nlocate constant b at \"use.fpp\"\n",
            ),
            ("ws/Fw/other.fpp", ""),
            ("ws/use.fpp", USE),
        ],
    );
    if !tree.path("WS").exists() {
        // What the run declares decides (`FPP_TEST_FOLDS`); without it, a
        // directory that was made to fold (`FPP_TEST_TREES`) must. A
        // case-sensitive volume of macOS has nothing to ask here.
        let must = match std::env::var("FPP_TEST_FOLDS") {
            Ok(folds) => folds.split(',').any(|fold| fold == "case"),
            Err(_) => std::env::var_os("FPP_TEST_TREES").is_some(),
        };
        assert!(!must, "the directory of the test does not fold the case");
        println!("skipped: the case of a name is not folded on this file system");
        return;
    }
    let mut client = Client::start_at(&tree.uri("ws"));
    client.open(&tree.uri("ws/use.fpp"), USE);
    client.open(&tree.uri("ws/FW/TYPES.fpp"), "constant a = 1\n");
    client.open(&tree.uri("ws/INC/GONE.fppi"), "constant c = 2\n");
    client.sync();
    let reported = client.all_diagnostics();
    assert!(reported.is_empty(), "{reported:?}");
    client.stop();
}

/// What the directory of `tree` takes for one name, asked of the file
/// system with a file that is made and removed: names that differ in
/// letter case, names that differ in the form of Unicode
fn folds(tree: &Workspace) -> (bool, bool) {
    tree.write("Probe-\u{e9}", "");
    let folds = (
        tree.path("pROBE-\u{e9}").exists(),
        tree.path("Probe-e\u{301}").exists(),
    );
    tree.remove("Probe-\u{e9}");
    folds
}

/// A file that was never on disk, opened by two names that differ in
/// letter case, or in the form of Unicode, is one file where the directory
/// takes such names for one, and two files where it does not; each is
/// asked apart (macOS run of the Unit F close-out, C: a case-sensitive
/// volume of APFS folds the form and not the case, the server asked for
/// the case alone, and `é.fpp` composed and decomposed were two files:
/// `redefinition of symbol a`). Runs on every file system and says what
/// it found there; `FPP_TEST_FOLDS` (`case,form`, `form`, `case` or
/// `none`) is what the directory of the trees must fold, where the run is
/// for one kind (`scripts/in-folding-directory.sh`; on macOS
/// `FPP_TEST_TREES` on a case-sensitive volume with `FPP_TEST_FOLDS=form`).
#[test]
fn a_file_that_was_never_on_disk_by_another_case_or_form() {
    // (what differs, the two names, an entry that is on disk)
    let cases = [
        ("case", "New.fpp", "nEW.FPP", "b.fpp"),
        ("case", "New.fpp", "nEW.FPP", "1.2"),
        ("form", "n\u{e9}.fpp", "ne\u{301}.fpp", "b.fpp"),
        ("form", "n\u{e9}.fpp", "ne\u{301}.fpp", "\u{e9}.txt"),
        ("form", "ne\u{301}.fpp", "n\u{e9}.fpp", "1.2"),
    ];
    let mut found = None;
    for (number, (what, first, second, entry)) in cases.into_iter().enumerate() {
        let tree = Workspace::new(
            &format!("real_paths_never_{what}_{number}"),
            &[
                (".fpp-lsp", ""),
                ("ws/.fpp-lsp", "scanWorkspace: true\n"),
                (&format!("ws/sub/{entry}"), "constant b = a\n"),
            ],
        );
        let (case, form) = folds(&tree);
        found = Some((case, form));
        let one = if what == "case" { case } else { form };
        // Below a directory that exists, and below one that does not
        for directory in ["ws/sub", "ws/sub/gone/deeper"] {
            let mut client = Client::start_at(&tree.uri("ws"));
            let name = |file: &str| encoded(&tree.path(directory).join(file));
            client.open(&name(first), "constant a = 1\n");
            client.open(&name(second), "constant a = 1\n");
            client.sync();
            let reported: Vec<String> = (client.all_diagnostics().into_iter())
                .flat_map(|(_, list)| list.into_iter().map(|d| d.4))
                .collect();
            let twice = reported.iter().any(|m| m.contains("redefinition"));
            assert_eq!(
                !twice, one,
                "{what} ({first:?}, {second:?} in {directory} beside {entry:?}): the directory \
                 takes them for one name: {one}; reported {reported:?}"
            );
            client.stop();
        }
    }
    let (case, form) = found.unwrap();
    let found = match (case, form) {
        (true, true) => "case,form",
        (true, false) => "case",
        (false, true) => "form",
        (false, false) => "none",
    };
    println!("the directory of the trees folds: {found}");
    if let Ok(must) = std::env::var("FPP_TEST_FOLDS") {
        assert_eq!(found, must, "FPP_TEST_FOLDS");
    }
}

/// A file named by its device and number (`/.vol/<device>/<number>`) is
/// the file of the workspace (macOS run of the Unit F review, M5:
/// `realpath` leaves such a path as written, and the file was a second
/// one, `redefinition of symbol a`; the server asks `F_GETPATH`)
#[cfg(target_os = "macos")]
#[test]
fn a_path_of_the_volume_file_system() {
    use std::os::unix::fs::MetadataExt;
    let tree = two_constants("real_paths_vol", "real", "a.fpp");
    let name = |file: &str| {
        let is = std::fs::metadata(tree.path("real").join(file)).unwrap();
        format!("file:///.vol/{}/{}", is.dev(), is.ino())
    };
    assert!(std::path::Path::new(&name("a.fpp")[7..]).exists());
    one_file_by_two_names(&tree.uri("real"), &name("a.fpp"), &name("b.fpp"));
    one_file_by_two_names(&tree.uri("real"), &name("a.fpp"), &tree.uri("real/b.fpp"));
}
