//! `fpp_lsp_parser` when its standard output cannot be written

#[path = "../../fpp_core/tests/support/output.rs"]
mod output;
use output::cannot_be_written;

#[test]
fn the_output_cannot_be_written() {
    let exe = env!("CARGO_BIN_EXE_fpp_lsp_parser");
    cannot_be_written(exe, "fpp_lsp_parser", &[], b"module M { }\n");
    cannot_be_written(exe, "fpp_lsp_parser", &["--help"], b"");
    cannot_be_written(exe, "fpp_lsp_parser", &["--version"], b"");
}

/// What `fpp_lsp_parser` says on its standard error, where that cannot be
/// written
#[test]
fn the_error_cannot_be_written() {
    use output::error_cannot_be_written;
    let exe = env!("CARGO_BIN_EXE_fpp_lsp_parser");
    error_cannot_be_written(exe, "fpp_lsp_parser", &["--no-such-option"], b"");
}
