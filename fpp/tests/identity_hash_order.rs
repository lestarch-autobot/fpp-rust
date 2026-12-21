//! The two errors whose location the reference chooses by the identity hash
//! of token positions, which changes from run to run (HISTORY.md, "the
//! reference is not deterministic"): fpp-rust reports one of the locations
//! the reference can report, in each of the five tools that run that analysis.

use std::process::Command;

/// The standard error of `fpp-check` on a model of `tests/identity_hash`
fn check(model: &str) -> String {
    let output = Command::new(env!("CARGO_BIN_EXE_fpp-check"))
        .current_dir(concat!(env!("CARGO_MANIFEST_DIR"), "/tests/identity_hash"))
        .arg(model)
        .output()
        .expect("fpp-check runs");
    assert_eq!(output.status.code(), Some(1));
    String::from_utf8(output.stderr).expect("the error is UTF-8")
}

/// `PatternResolver.resolveExplicitTargets` iterates over
/// `ConnectionPattern.targets`, a `Set[(ComponentInstance, Location)]`
#[test]
fn pattern_target_without_port_is_one_of_the_targets() {
    let error = check("pattern_targets.fpp");
    // The seven targets `t1` to `t7` of line 28, four columns apart
    let targets: Vec<String> = (1..=7)
        .map(|n| format!("pattern_targets.fpp:28.{}\n", 4 * n + 1))
        .collect();
    assert!(targets.iter().any(|t| error.contains(t)), "{error}");
    assert!(error.contains("pattern_targets.fpp:28.5\n"), "{error}");
    assert!(error.contains("has no time get port"), "{error}");
}

/// `MatchedPortNumbering` iterates over `Topology.unmatchedConnectionSet`,
/// a `Set[Connection]`
#[test]
fn unmatched_connection_is_one_of_the_connections() {
    let error = check("unmatched_connections.fpp");
    // The seven unmatched connections of lines 10 to 16
    let connections: Vec<String> = (10..=16)
        .map(|line| format!("unmatched_connections.fpp:{line}.15\n"))
        .collect();
    assert!(connections.iter().any(|c| error.contains(c)), "{error}");
    assert!(
        error.contains("unmatched connection must go from or to a matched port"),
        "{error}"
    );
}

/// The tools that run the analysis that makes the choice, and the options
/// each needs
const TOOLS: [(&str, &[&str]); 5] = [
    ("fpp-check", &[]),
    ("fpp-locate-uses", &[]),
    ("fpp-to-cpp", &["-d", "identity-hash-output"]),
    ("fpp-to-dict", &["-d", "identity-hash-output"]),
    ("fpp-to-layout", &["-d", "identity-hash-output"]),
];

/// The path of a tool that cargo built for this test
fn binary(tool: &str) -> &'static str {
    match tool {
        "fpp-check" => env!("CARGO_BIN_EXE_fpp-check"),
        "fpp-locate-uses" => env!("CARGO_BIN_EXE_fpp-locate-uses"),
        "fpp-to-cpp" => env!("CARGO_BIN_EXE_fpp-to-cpp"),
        "fpp-to-dict" => env!("CARGO_BIN_EXE_fpp-to-dict"),
        "fpp-to-layout" => env!("CARGO_BIN_EXE_fpp-to-layout"),
        _ => panic!("no such tool: {tool}"),
    }
}

/// A target of a connection pattern: its name, line and column (from 1)
struct Target {
    name: String,
    line: usize,
    column: usize,
}

/// The instances between the braces of the connection pattern of a model,
/// and the instances that are members of its topology
fn pattern_targets(source: &str) -> (Vec<Target>, Vec<String>) {
    let (mut targets, mut members, mut inside) = (vec![], vec![], false);
    for (index, text) in source.lines().enumerate() {
        let mut from = 0;
        if !inside {
            if let Some(name) = text.strip_prefix("  instance ") {
                members.push(name.trim().to_string());
            }
            let Some(at) = text.find("connections instance") else {
                continue;
            };
            inside = true;
            from = at + text[at..].find('{').expect("the brace of the pattern") + 1;
        }
        let end = text[from..].find('}').map_or(text.len(), |at| from + at);
        let mut column = from;
        for part in text[from..end].split(',') {
            let name = part.trim();
            if !name.is_empty() {
                targets.push(Target {
                    name: name.to_string(),
                    line: index + 1,
                    column: column + part.find(name).expect("the name") + 1,
                });
            }
            column += part.len() + 1;
        }
        if end < text.len() {
            break;
        }
    }
    (targets, members)
}

/// Assert that every tool, run in `directory` (below `tests/identity_hash`,
/// empty or starting with a slash) on `files` (the last holds the
/// pattern), reports exactly the error `message` (given the name of an
/// instance) at one of the targets of the pattern that `in_error` selects,
/// of which there are `count`: the status, the tool name, the location, the
/// quoted line, the marker and the message are those the reference prints
/// when it picks that instance, and no other output is accepted.
fn assert_one_of_the_candidates(
    directory: &str,
    files: &[&str],
    in_error: impl Fn(&Target, &[String]) -> bool,
    count: usize,
    message: &str,
) {
    let directory = format!(
        "{}/tests/identity_hash{directory}",
        env!("CARGO_MANIFEST_DIR")
    );
    let model = files.last().expect("a file");
    let source = std::fs::read_to_string(format!("{directory}/{model}")).expect("model");
    let (targets, members) = pattern_targets(&source);
    let targets: Vec<_> = targets.iter().filter(|t| in_error(t, &members)).collect();
    assert_eq!(targets.len(), count, "{directory}/{model}");
    for (tool, options) in TOOLS {
        let output = Command::new(binary(tool))
            .current_dir(&directory)
            .args(options)
            .args(files)
            .output()
            .expect("the tool runs");
        assert_eq!(output.status.code(), Some(1), "{tool} {directory}");
        assert!(output.stdout.is_empty(), "{tool} {directory}");
        let error = String::from_utf8(output.stderr).expect("the error is UTF-8");
        let candidates: Vec<String> = targets
            .iter()
            .map(|Target { name, line, column }| {
                let text = source.lines().nth(line - 1).expect("the line");
                format!(
                    "{tool}\n{directory}/{model}:{line}.{column}\n{text}\n{}^\nerror: instance {name} {message}\n",
                    " ".repeat(column - 1),
                )
            })
            .collect();
        assert!(candidates.contains(&error), "{tool} {directory}: {error}");
    }
}

/// Sixth review of unit S, `adv/pt_time17`: seventeen targets without a time
/// get port. The reference on the JVM names a different one in different
/// directories, its native image seven different ones in eight runs.
#[test]
fn rev6s_time_pattern_with_seventeen_targets() {
    let message = "has no time get port";
    assert_one_of_the_candidates("", &["rev6s_pt_time17.fpp"], |_, _| true, 17, message);
}

/// Sixth review of unit S, `err/cases/pattern_missing_*`: the reference
/// names one of the targets that are not members of the topology, never a
/// member (seventh review, finding 3: `t1` or `t8` of nine, four of
/// seventeen, two of thirty-three)
#[test]
fn rev6s_pattern_targets_missing_from_the_topology() {
    for (model, count) in [
        ("rev6s_pattern_missing_9.fpp", 2),
        ("rev6s_pattern_missing_17.fpp", 4),
        ("rev6s_pattern_missing_33.fpp", 2),
    ] {
        assert_one_of_the_candidates(
            "",
            &[model],
            |target, members| !members.contains(&target.name),
            count,
            "is not a member of topology T",
        );
    }
}

/// Seventh review of unit S, `adv/directed/pattern_missing_port_*`: a command
/// pattern whose targets all lack the port, in five orders of names. With
/// four targets the tools agree byte for byte (supplemental tests
/// `rev7s_port_*_4`).
#[test]
fn rev7s_command_pattern_targets_without_the_port() {
    for kind in ["seq", "rev", "mixed", "collide", "unicode_free"] {
        for count in [5, 9, 17, 33] {
            assert_one_of_the_candidates(
                &format!("/rev7s_port_{kind}_{count}"),
                &["prelude.fpp", "f0.fpp"],
                |_, _| true,
                count,
                "has no command reg port",
            );
        }
    }
}
