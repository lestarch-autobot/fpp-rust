//! `fpp-query` when its standard output cannot be written

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::cannot_be_written;

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp-query");
    let directory = std::env::temp_dir().join(format!("fpp-query-output-{}", std::process::id()));
    std::fs::create_dir_all(&directory).unwrap();
    let model = directory.join("m.fpp");
    std::fs::write(&model, "module M {\n  passive component C {\n  }\n}\n").unwrap();
    let model = model.to_str().unwrap();
    let rules = concat!(env!("CARGO_MANIFEST_DIR"), "/presets/autocode.toml");
    let runs: [&[&str]; 4] = [
        // The kinds, the model, the fields of a kind, the paths
        &["--fields"],
        &["--json", model],
        &["--fields", "DefTopology"],
        &["--rules", rules, model],
    ];
    for args in runs {
        cannot_be_written(exe, "fpp-query", args, b"");
    }
    for args in [["--help"], ["--version"]] {
        cannot_be_written(exe, "fpp-query", &args, b"");
    }
    std::fs::remove_dir_all(&directory).unwrap();
}

/// What `fpp-query` says on its standard error, where that cannot be written
#[test]
fn the_error_cannot_be_written() {
    use output::error_cannot_be_written;
    let exe = env!("CARGO_BIN_EXE_fpp-query");
    error_cannot_be_written(exe, "fpp-query", &["--no-such-option"], b"");
}
