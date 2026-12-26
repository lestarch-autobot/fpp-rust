//! `fpp-diagram` when its standard output cannot be written

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::cannot_be_written;

const MODEL: &[u8] = b"module M {\n  state machine S {\n    initial enter A\n    state A\n  }\n  passive component C {\n  }\n}\n";

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp-diagram");
    let runs: [&[&str]; 4] = [
        &["--no-locs", "--name", "M.S", "--format", "mermaid"],
        &["--no-locs", "--name", "M.S", "--format", "sprotty"],
        &["--no-locs", "--name", "M.C", "--kind", "component"],
        &["--no-locs", "--name", "M.S", "--mode", "flattened"],
    ];
    for args in runs {
        cannot_be_written(exe, "fpp-diagram", args, MODEL);
    }
    for args in [["--help"], ["--version"]] {
        cannot_be_written(exe, "fpp-diagram", &args, b"");
    }
}

/// What `fpp-diagram` says on its standard error, where that cannot be
/// written: a definition that is not there, a model with an error, a
/// format that the kind does not have
#[test]
fn the_error_cannot_be_written() {
    use output::error_cannot_be_written;
    let exe = env!("CARGO_BIN_EXE_fpp-diagram");
    let runs: [(&[&str], &[u8]); 3] = [
        (
            &["--no-locs", "--kind", "topology", "--name", "M.Nosuch"],
            MODEL,
        ),
        (&["--no-locs", "--name", "M.S"], b"constant a = b\n"),
        (
            &[
                "--no-locs",
                "--name",
                "M.C",
                "--kind",
                "component",
                "--format",
                "mermaid",
            ],
            MODEL,
        ),
    ];
    for (args, input) in runs {
        error_cannot_be_written(exe, "fpp-diagram", args, input);
    }
}
