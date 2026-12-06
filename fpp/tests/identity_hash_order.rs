//! The two errors whose location the reference chooses by the identity hash
//! of token positions, which changes from run to run (STATUS.md, "the
//! reference is not deterministic"): fpp-rust reports one of the locations
//! the reference can report.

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

/// Assert that `fpp-check` on `model` reports exactly the error `message`
/// (given the name of an instance) at one of the `names` of line `line`:
/// the status, the location, the quoted line, the marker and the message
/// are those the reference prints when it picks that instance.
fn assert_one_of_the_candidates(model: &str, line: usize, names: &[String], message: &str) {
    let directory = concat!(env!("CARGO_MANIFEST_DIR"), "/tests/identity_hash");
    let source = std::fs::read_to_string(format!("{directory}/{model}")).expect("model");
    let text = source
        .lines()
        .nth(line - 1)
        .expect("the line of the pattern");
    let error = check(model);
    let candidates: Vec<String> = names
        .iter()
        .map(|name| {
            // The name as a whole word: `c1` is not found in `c10`
            let column = text
                .match_indices(name.as_str())
                .map(|(at, _)| at)
                .find(|at| !text[at + name.len()..].starts_with(char::is_alphanumeric))
                .expect("the candidate is on the line");
            format!(
                "fpp-check\n{directory}/{model}:{line}.{}\n{text}\n{}^\nerror: instance {name} {message}\n",
                column + 1,
                " ".repeat(column),
            )
        })
        .collect();
    assert!(candidates.contains(&error), "{error}");
}

/// The instances between the braces of the pattern on `line` of `model`
fn pattern_targets(model: &str, line: usize) -> Vec<String> {
    let directory = concat!(env!("CARGO_MANIFEST_DIR"), "/tests/identity_hash");
    let source = std::fs::read_to_string(format!("{directory}/{model}")).expect("model");
    let text = source
        .lines()
        .nth(line - 1)
        .expect("the line of the pattern");
    let (_, targets) = text.split_once('{').expect("the targets");
    targets
        .trim_end_matches([' ', '}'])
        .split(',')
        .map(|name| name.trim().to_string())
        .collect()
}

/// Sixth review of unit S, `adv/pt_time17`: seventeen targets without a time
/// get port. The reference on the JVM names a different one in different
/// directories, its native image seven different ones in eight runs.
#[test]
fn rev6s_time_pattern_with_seventeen_targets() {
    let model = "rev6s_pt_time17.fpp";
    let names = pattern_targets(model, 41);
    assert_eq!(names.len(), 17);
    assert_one_of_the_candidates(model, 41, &names, "has no time get port");
}

/// Sixth review of unit S, `err/cases/pattern_missing_*`: targets that are
/// not members of the topology
#[test]
fn rev6s_pattern_targets_missing_from_the_topology() {
    for (model, count) in [
        ("rev6s_pattern_missing_9.fpp", 9),
        ("rev6s_pattern_missing_17.fpp", 17),
        ("rev6s_pattern_missing_33.fpp", 33),
    ] {
        let directory = concat!(env!("CARGO_MANIFEST_DIR"), "/tests/identity_hash");
        let source = std::fs::read_to_string(format!("{directory}/{model}")).expect("model");
        let line = 1 + source
            .lines()
            .position(|text| text.contains("connections instance"))
            .expect("the pattern");
        let names = pattern_targets(model, line);
        assert_eq!(names.len(), count);
        assert_one_of_the_candidates(model, line, &names, "is not a member of topology T");
    }
}
