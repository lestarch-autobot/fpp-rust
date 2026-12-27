//! `fpp-format` when its standard output cannot be written

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::cannot_be_written;

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp-format");
    let model = b"module M { constant c = 1 }\n";
    cannot_be_written(exe, "fpp-format", &["--stdin"], model);
    cannot_be_written(exe, "fpp-format", &[], model);
    for args in [["--help"], ["--version"]] {
        cannot_be_written(exe, "fpp-format", &args, b"");
    }
}

/// What `fpp-format` says on its standard error, where that cannot be
/// written: a text that is not formatted (`--check`), and one it cannot read
#[test]
fn the_error_cannot_be_written() {
    use output::error_cannot_be_written;
    let exe = env!("CARGO_BIN_EXE_fpp-format");
    error_cannot_be_written(exe, "fpp-format", &["--check"], b"constant   a = 1\n");
    error_cannot_be_written(exe, "fpp-format", &[], b"module {\n");
}
