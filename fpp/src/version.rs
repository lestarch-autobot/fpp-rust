//! The version the tools report.

/// The version of the reference FPP tools that this implementation tracks:
/// `git describe --tags --always` at the pinned nasa/fpp commit.
const REFERENCE_VERSION: &str = "v4.0.0a2-9-g55fe3cc69";

/// The version string printed in usage text and by `fpp --version`.
///
/// Release builds set the `FPP_VERSION` environment variable at compile time;
/// other builds report the version of the reference tools, so that their
/// output is byte-identical to the reference in differential tests.
pub fn version() -> &'static str {
    option_env!("FPP_VERSION").unwrap_or(REFERENCE_VERSION)
}
