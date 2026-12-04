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
