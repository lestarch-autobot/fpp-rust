// A test of how the time of a computation grows, with no bound in seconds
// (sixteenth review, finding 6: a bound in seconds fails on a loaded
// machine, and holds on a fast one whatever the computation does).
// Included by path in the tests that had such a bound.

use std::time::{Duration, Instant};

/// The least time of three runs
pub fn least_time(mut run: impl FnMut()) -> Duration {
    (0..3)
        .map(|_| {
            let started = Instant::now();
            run();
            started.elapsed()
        })
        .min()
        .unwrap_or_default()
}

/// What a time that is compared is at least: below it a run is too short
/// to measure, and the comparison is with this time (which only widens it)
pub const MEASURABLE: Duration = Duration::from_millis(5);

/// `run(10 * size)` takes less than 40 times `run(size)`, each the least
/// of three runs. Work that is linear, or linear times a logarithm, gives a
/// factor near 10, and work that is quadratic one of 100: the margin is a
/// factor of 2.5 or more on either side.
#[allow(dead_code, clippy::print_stdout)]
pub fn grows_linearly(what: &str, size: usize, run: impl Fn(usize)) {
    let small = least_time(|| run(size)).max(MEASURABLE);
    let large = least_time(|| run(10 * size));
    println!("{what}: {small:?} at {size}, {large:?} at {}", 10 * size);
    assert!(
        large < small * 40,
        "{what}: {large:?} at {}, {:.0} times the {small:?} at {size}",
        10 * size,
        large.as_secs_f64() / small.as_secs_f64()
    );
}
