//! The time limits of the tests, in one place.
//!
//! Every limit is a number of seconds or milliseconds on an idle machine,
//! times the factor `FPP_TEST_TIME_FACTOR` of the environment (a whole
//! number, 1 without the variable). The scripts read the same variable
//! (`scripts/limits.py`), and the `Load` workflow runs the tests once on a
//! machine that is kept busy, with the factor set. See
//! `docs/test-timing.md`.

use std::time::Duration;

/// The factor of the environment. What is no whole number of 1 at least
/// ends the test: a factor that is not read is a limit nobody chose.
pub fn factor() -> u64 {
    match std::env::var("FPP_TEST_TIME_FACTOR") {
        Err(_) => 1,
        Ok(text) => match text.parse::<u64>() {
            Ok(factor) if factor >= 1 => factor,
            _ => panic!("FPP_TEST_TIME_FACTOR is {text:?}: a whole number of 1 at least is needed"),
        },
    }
}

/// A hang guard: it ends a test that would not end, and is no claim of
/// speed.
#[allow(dead_code)]
pub fn guard(idle_seconds: u64) -> Duration {
    Duration::from_secs(idle_seconds * factor())
}

/// A time of the product (a limit of the server, the delay of a planted
/// slowness) for a test that is about the clock of the product, as the
/// value of a variable of the environment. Every time of one test is
/// scaled by the same factor, so what the test compares stays in
/// proportion.
#[allow(dead_code)]
pub fn milliseconds(idle: u64) -> String {
    (idle * factor()).to_string()
}

/// The time and edit limits of a server whose test is not about them: ten
/// times the hang guard of the test, so the test never meets the clock of
/// the product. A server that analyses a large model on a busy machine
/// otherwise ends the analysis after its 30 s and publishes nothing, and
/// one that takes an edit later than its 5 s is started again, without a
/// defect (review of area 6, A1).
pub fn none_of_the_product() -> String {
    (guard(super::TIMEOUT_SECONDS).as_millis() * 10).to_string()
}
