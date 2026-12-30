//! The analysis pipeline the `fpp-diagram` binary runs, which is a property of
//! the process rather than of a function, so it is tested by running the binary.
//! Cargo exposes its path as `CARGO_BIN_EXE_<name>`.

#[path = "../../fpp_core/tests/support/growth.rs"]
mod growth;

use std::io::Write;
use std::path::PathBuf;
use std::process::{Command, Output, Stdio};

/// Writes `input` to a child. One that ended without reading it all (an
/// option it refuses, say) closed the pipe: that is its answer, not a
/// failure of the test, which looks at its status and output next.
fn feed(child: &mut std::process::Child, input: &[u8]) {
    let mut stdin = child.stdin.take().expect("standard input is piped");
    match stdin.write_all(input) {
        Err(error) if error.kind() != std::io::ErrorKind::BrokenPipe => {
            panic!("the input is not written: {error}")
        }
        _ => {}
    }
}

/// Run `fpp-diagram` with `args`, feeding `model` on stdin.
fn run(args: &[&str], model: &str) -> Output {
    let mut child = Command::new(env!("CARGO_BIN_EXE_fpp-diagram"))
        .args(args)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    feed(&mut child, model.as_bytes());
    child.wait_with_output().unwrap()
}

/// Everything the process wrote, on either stream.
fn output_text(out: &Output) -> String {
    let mut text = String::from_utf8_lossy(&out.stdout).into_owned();
    text.push_str(&String::from_utf8_lossy(&out.stderr));
    text
}

/// A unique temp dir per test without pulling in a tempfile dependency.
fn temp_dir(tag: &str) -> PathBuf {
    let dir =
        std::env::temp_dir().join(format!("fpp-diagram-cli-test-{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

/// An F´ project whose topology uses a component defined in another file, which
/// only the locs file of its native build cache locates.
fn project(tag: &str) -> PathBuf {
    let dir = temp_dir(tag);
    std::fs::create_dir_all(dir.join("Comp")).unwrap();
    std::fs::create_dir_all(dir.join("Top")).unwrap();
    std::fs::create_dir_all(dir.join("build-fprime-automatic-native")).unwrap();
    std::fs::write(dir.join("settings.ini"), "[fprime]\nproject_root: .\n").unwrap();
    std::fs::write(
        dir.join("Comp/C.fpp"),
        "passive component C { }\ninstance c: C base id 0x100\n",
    )
    .unwrap();
    std::fs::write(dir.join("Top/T.fpp"), "topology T { instance c }\n").unwrap();
    std::fs::write(
        dir.join("build-fprime-automatic-native/locs.fpp"),
        "locate component C at \"../Comp/C.fpp\"\n\
         locate instance c at \"../Comp/C.fpp\"\n\
         locate interface T at \"../Top/T.fpp\"\n",
    )
    .unwrap();
    dir
}

const TOPOLOGY: &[&str] = &["--name", "T", "--kind", "topology", "--format", "sprotty"];

#[test]
fn the_locs_file_of_the_enclosing_project_is_detected() {
    let dir = project("detect");
    let file = dir.join("Top/T.fpp");
    let out = run(&[TOPOLOGY, &[file.to_str().unwrap()]].concat(), "");
    let text = output_text(&out);
    assert_eq!(out.status.code(), Some(0), "{text}");
    assert!(text.contains("\"text\":\"C\""), "{text}");
    std::fs::remove_dir_all(&dir).unwrap();
}

#[test]
fn an_explicit_locs_file_is_used() {
    let dir = project("explicit");
    std::fs::remove_file(dir.join("settings.ini")).unwrap();
    let locs = dir.join("build-fprime-automatic-native/locs.fpp");
    let file = dir.join("Top/T.fpp");
    let out = run(
        &[
            TOPOLOGY,
            &["--locs", locs.to_str().unwrap(), file.to_str().unwrap()],
        ]
        .concat(),
        "",
    );
    let text = output_text(&out);
    assert_eq!(out.status.code(), Some(0), "{text}");
    std::fs::remove_dir_all(&dir).unwrap();
}

#[test]
fn no_locs_analyzes_the_input_alone() {
    let dir = project("no-locs");
    let file = dir.join("Top/T.fpp");
    let out = run(
        &[TOPOLOGY, &["--no-locs", file.to_str().unwrap()]].concat(),
        "",
    );
    let text = output_text(&out);
    assert_eq!(out.status.code(), Some(1), "{text}");
    assert!(text.contains("is not defined"), "{text}");
    std::fs::remove_dir_all(&dir).unwrap();
}

/// Template resolution failed, so the model is not expanded and nothing in it can
/// be checked: the semantic check must not run and report the names the missing
/// expansion would have defined.
#[test]
fn a_failed_template_resolution_stops_the_analysis() {
    let out = run(
        &["--name", "Z", "--kind", "topology"],
        "module template T(constant p: U32, constant q: U32) { constant c = p + q }\n\
         module M { expand T(constant 1) }\n\
         array Z = [M.c] U32\n",
    );
    let text = output_text(&out);
    assert_eq!(out.status.code(), Some(1), "{text}");
    assert!(
        text.contains("expected 2 template arguments, got 1"),
        "{text}"
    );
    assert!(
        !text.contains("is not defined"),
        "the semantic check ran anyway: {text}"
    );
}

/// A literal that the lexer rejects is an error of the input, not a crash
/// (blocker of the third review).
#[test]
fn a_malformed_literal_is_reported() {
    for literal in ["0x", "0X", "0xg"] {
        let model = format!("module M {{\n constant a = {literal}\n}}\n");
        let out = run(&["--name", "T", "--kind", "topology"], &model);
        let text = output_text(&out);
        assert_eq!(out.status.code(), Some(1), "{literal}: {text}");
        assert!(text.contains("invalid literal number"), "{literal}: {text}");
    }
}

/// A model with an error has no diagram, whatever the kind and wherever the
/// error is: the errors go to stderr and the exit status is 1 (fifth review
/// of unit F, finding 9).
#[test]
fn a_model_with_an_error_has_no_diagram() {
    let state_machines = "state machine Good { initial enter S\n state S }\n\
                          state machine Bad { state S }\n";
    // The topology of the review: one output port connected twice
    let topology = "port P\n\
                    passive component Empty { }\n\
                    passive component A { output port o: P }\n\
                    passive component B { sync input port i: [2] P }\n\
                    instance a: A base id 0x100\n\
                    instance b: B base id 0x200\n\
                    topology T { instance a\n instance b\n\
                    connections C { a.o -> b.i[0]\n a.o -> b.i[1] } }\n";
    let cases: [(&[&str], &str, &str); 4] = [
        (
            &["--name", "Good"],
            state_machines,
            "must have initial transition",
        ),
        (
            &["--name", "Bad"],
            state_machines,
            "must have initial transition",
        ),
        (&["--name", "T", "--kind", "topology"], topology, ""),
        (&["--name", "Empty", "--kind", "component"], topology, ""),
    ];
    for (args, model, error) in cases {
        let out = run(args, model);
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{args:?}: {stderr}");
        assert!(out.stdout.is_empty(), "{args:?}: {}", output_text(&out));
        assert!(stderr.contains(error), "{args:?}: {stderr}");
        assert!(
            stderr.contains("fpp-diagram: the model has errors: no diagram is written"),
            "{args:?}: {stderr}"
        );
    }
    // Without the error each of them has its diagram
    let out = run(
        &["--name", "Good"],
        "state machine Good { initial enter S\n state S }\n",
    );
    assert_eq!(out.status.code(), Some(0), "{}", output_text(&out));
    assert!(String::from_utf8_lossy(&out.stdout).contains("[*] --> n_S"));
}

/// Mermaid is the default for a state machine only, and is refused for the
/// other kinds instead of being replaced.
#[test]
fn the_format_follows_the_kind() {
    let model = "topology T { }\n";
    let out = run(&["--name", "T", "--kind", "topology"], model);
    assert_eq!(out.status.code(), Some(0), "{}", output_text(&out));
    assert!(out.stdout.starts_with(b"{"), "{}", output_text(&out));

    let out = run(
        &["--name", "T", "--kind", "topology", "--format", "mermaid"],
        model,
    );
    assert_eq!(out.status.code(), Some(2));
    assert!(out.stdout.is_empty());
    assert!(output_text(&out).contains("state machines only"));
}

/// The annotations of the connections of a direct connection graph
/// (nasa/fpp 3dc4831) are no part of a diagram: the topology and the group
/// are those of the same connections without annotations.
#[test]
fn the_annotations_of_connections_are_not_in_the_diagram() {
    let head = "port P\n\
        passive component C {\n  output port p: [4] P\n  sync input port q: [4] P\n}\n\
        instance a: C base id 0x100\ninstance b: C base id 0x200\n\
        topology T {\n  instance a\n  instance b\n  connections C {\n";
    let with = "      @ Pre\n    a.p -> b.q @< Post\n  @ Pre 1\n        @ Pre 2\n    \
        a.p[1]->b.q[1] @< Post 1\n        @< Post 2\n    b.p -> a.q, @ Pre after a comma\n    \
        b.p -> a.q # A comment\n    @ Pre of the last connection\n    b.p -> b.q\n    \
        @< Post of the last connection\n";
    let without = "    a.p -> b.q\n    a.p[1]->b.q[1]\n    b.p -> a.q\n    b.p -> a.q\n    \
        b.p -> b.q\n";
    for (kind, name) in [("topology", "T"), ("connection-group", "T.C")] {
        let diagram = |connections: &str| {
            let model = format!("{head}{connections}  }}\n}}\n");
            let out = run(&["--name", name, "--kind", kind], &model);
            assert_eq!(out.status.code(), Some(0), "{}", output_text(&out));
            String::from_utf8(out.stdout).expect("the diagram is text")
        };
        let diagram_with = diagram(with);
        assert_eq!(diagram_with, diagram(without), "{kind}");
        assert!(diagram_with.contains("C#connection#4"), "{kind}");
        assert!(!diagram_with.contains("Pre") && !diagram_with.contains("Post"));
    }
}

/// A source line longer than a terminal is wide is cut around the error
/// (ninth review of unit F, finding 5): the diagnostic of a line of 3,000
/// brackets is a few hundred bytes and names the column of the file.
#[test]
fn a_long_source_line_is_cut_in_a_diagnostic() {
    let model = format!("constant a = {}\n", "[".repeat(3000));
    let out = run(&["--name", "S"], &model);
    let text = String::from_utf8_lossy(&out.stderr).into_owned();
    assert_eq!(out.status.code(), Some(1), "{text}");
    assert!(text.contains(":1:3013"), "{text}");
    assert!(text.contains("| ...[[["), "{text}");
    assert!(text.len() < 600, "{} bytes", text.len());
}

/// A chain of topology imports one link longer than the bound of the
/// developer tools is refused before any topology is resolved: the
/// resolution of the 6,000 links below the bound takes 10 s (the square of
/// the length), the refusal a tenth of a second (ninth review of unit F,
/// findings 2 and 3). No bound in seconds (sixteenth review, finding 6):
/// the refusal takes less than 40 times the time of as many topologies
/// that import nothing, and the resolution 100 times or more.
#[test]
fn an_import_chain_beyond_its_bound_is_refused_before_it_is_resolved() {
    let links = fpp_core::stack::IMPORT_CHAIN_BOUND + 1;
    let mut lines: Vec<String> = (0..links)
        .map(|i| format!("topology T{i} {{ import T{} }}\n", i + 1))
        .collect();
    lines.push(format!("topology T{links} {{}}\n"));
    let unlinked: String = (0..=links)
        .map(|i| format!("topology T{i} {{}}\n"))
        .collect();
    let unlinked = growth::least_time(|| {
        let out = run(&["--name", "T0", "--no-locs"], &unlinked);
        // Analyzed to its end: what is asked for is not a state machine
        assert!(
            output_text(&out).contains("named `T0`"),
            "{}",
            output_text(&out)
        );
    })
    .max(growth::MEASURABLE);
    for backward in [false, true] {
        if backward {
            lines.reverse();
        }
        let started = std::time::Instant::now();
        let out = run(&["--name", "T0", "--no-locs"], &lines.concat());
        let took = started.elapsed();
        let text = output_text(&out);
        assert_eq!(out.status.code(), Some(1), "{text}");
        assert!(
            text.contains("chain of topology imports longer than 6000 links: not processed"),
            "{text}"
        );
        assert!(
            took < unlinked * 40,
            "refused after {took:?}; {unlinked:?} for topologies that import nothing"
        );
    }
}

/// A diagram draws `PORT_INDEX_CAP` ports and no more: one more is an
/// ordinary error, before any port is made (`docs/MODEL-SIZES.md`)
#[test]
fn a_diagram_draws_the_cap_of_ports_and_not_one_more() {
    let cap = fpp_diagram::lower::PORT_INDEX_CAP;
    let component =
        |size: i128| format!("port P\npassive component C {{\n  output port o: [{size}] P\n}}\n");
    // The ports of a topology are those of its instances together
    let topology = |size: i128| {
        format!(
            "{}instance a: C base id 0x100\ninstance b: C base id 0x200\n\
             topology T {{\n  instance a\n  instance b\n}}\n",
            component(size)
        )
    };
    let cases = [
        ("component", "C", component(cap - 1), true),
        ("component", "C", component(cap), true),
        ("component", "C", component(cap + 1), false),
        ("topology", "T", topology(cap / 2), true),
        ("topology", "T", topology(cap / 2 + 1), false),
    ];
    for (kind, name, model, drawn) in cases {
        let out = run(&["--kind", kind, "--name", name], &model);
        let errors = String::from_utf8_lossy(&out.stderr).into_owned();
        if drawn {
            assert_eq!(out.status.code(), Some(0), "{kind}: {errors}");
            assert_eq!(errors, "");
            assert!(out.stdout.len() > 1 << 20, "{kind}: a diagram is written");
        } else {
            assert_eq!(out.status.code(), Some(1), "{kind}");
            assert!(out.stdout.is_empty());
            assert!(
                errors.ends_with(&format!(
                    "ports with every port array counted by its size: a diagram draws at most {cap}\n"
                )),
                "{kind}: {errors}"
            );
        }
    }
}

/// Of the errors of a model one is written, as by `fpp-check` (sixteenth
/// review, list (b)): here a syntax error and, after it, an undefined symbol
#[test]
fn of_the_errors_of_a_model_the_first_is_written() {
    let out = run(
        &["--no-locs", "--name", "S"],
        "constant = 1\nconstant a = b\nconstant c = d\n",
    );
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert_eq!(out.status.code(), Some(1), "{stderr}");
    assert_eq!(stderr.matches(" --> ").count(), 1, "{stderr}");
}

/// An option that does not apply to the kind of diagram is refused, not ignored.
#[test]
fn an_option_that_does_not_apply_is_refused() {
    let model =
        "passive component C { }\nstate machine S { initial enter A\n state A }\ntopology T { }\n";
    let option = |kind: &str, name: &str, option: &[&str]| {
        let mut args = vec!["--kind", kind, "--name", name];
        args.extend(option);
        run(&args, model)
    };
    let mode = &["--mode", "uml"][..];
    let hide = &["--hide-unused-ports"][..];
    for (kind, name, given, accepted) in [
        ("state-machine", "S", mode, true),
        ("component", "C", mode, false),
        ("topology", "T", mode, false),
        ("topology", "T", hide, true),
        ("component", "C", hide, false),
        ("state-machine", "S", hide, false),
    ] {
        let out = option(kind, name, given);
        let text = output_text(&out);
        let status = if accepted { 0 } else { 2 };
        assert_eq!(out.status.code(), Some(status), "{kind} {given:?}: {text}");
        assert_eq!(out.stdout.is_empty(), !accepted, "{kind} {given:?}");
        assert!(accepted || text.contains(given[0]), "{kind}: {text}");
    }
}

/// An input that cannot be read is no usage error: status 1, and the tool, the
/// file and the reason in one line.
#[test]
fn an_input_that_cannot_be_read_exits_one() {
    let dir = temp_dir("unreadable");
    let invalid = dir.join("invalid.fpp");
    std::fs::write(&invalid, b"constant a = \"\xff\"\n").unwrap();
    for file in [dir.join("absent.fpp"), invalid, dir.clone()] {
        let file = file.to_str().unwrap();
        let out = run(&["--name", "S", file], "");
        let text = output_text(&out);
        assert_eq!(out.status.code(), Some(1), "{text}");
        let start = format!("fpp-diagram: cannot read {file}: ");
        assert!(text.starts_with(&start), "{text}");
        assert_eq!(text.lines().count(), 1, "{text}");
    }
}

/// `--hide-unused-ports` leaves out the ports that no connection names, and
/// only those (review of area 4, finding 5).
#[test]
fn hide_unused_ports_leaves_out_the_ports_without_a_connection() {
    let model = "port P\n\
                 passive component C {\n\
                 sync input port used: P\n\
                 sync input port spare: P\n\
                 output port out: P\n\
                 output port idle: P\n\
                 }\n\
                 instance a: C base id 0x100\n\
                 instance b: C base id 0x200\n\
                 topology T {\n\
                 instance a\n\
                 instance b\n\
                 connections X { a.out -> b.used }\n\
                 }\n";
    let texts = |flags: &[&str]| -> Vec<String> {
        let out = run(&[TOPOLOGY, flags].concat(), model);
        assert_eq!(out.status.code(), Some(0), "{}", output_text(&out));
        let text = String::from_utf8_lossy(&out.stdout).into_owned();
        ["out", "used", "idle", "spare"]
            .into_iter()
            .filter(|port| text.contains(&format!("\"text\":\"{port}\"")))
            .map(str::to_string)
            .collect()
    };
    assert_eq!(texts(&[]), ["out", "used", "idle", "spare"]);
    assert_eq!(texts(&["--hide-unused-ports"]), ["out", "used"]);
}
