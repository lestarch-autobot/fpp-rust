//! The `fpp-to-json` executable: the tool was removed from FPP, and the
//! nasa/fpp package keeps the name to say so. Same message and exit status
//! as its launcher (`fprime_fpp/__main__.py`, which exits with -41).

fn main() {
    fpp_core::error_line!(
        "[ERROR] fpp-to-json is no longer supported. Please migrate to fprime-fpp-python"
    );
    std::process::exit(215)
}
