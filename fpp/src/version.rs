//! The version the tools report.

/// The version of the reference FPP tools that this implementation tracks:
/// `git describe --tags --always` at the pinned nasa/fpp commit.
const REFERENCE_VERSION: &str = "v4.0.0a3-107-g6bad79fb9";

/// The pinned nasa/fpp commit: the one whose tools these reproduce
/// (`FPP_REFERENCE_COMMIT` of `scripts/reference.sh`).
pub const REFERENCE_COMMIT: &str = "6bad79fb99ee5ffa432bcd2df2404a53e35cda5c";

/// The version string printed in usage text and by `fpp --version`.
///
/// Release builds set the `FPP_VERSION` environment variable at compile time;
/// other builds report the version of the reference tools, so that their
/// output is byte-identical to the reference in differential tests.
pub fn version() -> &'static str {
    option_env!("FPP_VERSION").unwrap_or(REFERENCE_VERSION)
}
