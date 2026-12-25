//! `fpp_lsp_parser` when its standard output cannot be written

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::{Required, cannot_be_written};

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp_lsp_parser");
    cannot_be_written(
        exe,
        "fpp_lsp_parser",
        &[],
        b"module M { }\n",
        Required::Error,
    );
    cannot_be_written(exe, "fpp_lsp_parser", &["--help"], b"", Required::Error);
}
