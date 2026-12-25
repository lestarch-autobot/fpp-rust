//! `fpp-format` when its standard output cannot be written

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::{Required, cannot_be_written};

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp-format");
    let model = b"module M { constant c = 1 }\n";
    cannot_be_written(exe, "fpp-format", &["--stdin"], model, Required::Error);
    cannot_be_written(exe, "fpp-format", &[], model, Required::Error);
    for args in [["--help"], ["--version"]] {
        cannot_be_written(exe, "fpp-format", &args, b"", Required::Quiet);
    }
}
