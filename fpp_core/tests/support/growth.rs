// A test of how the time of a computation grows, with no bound in seconds
// (sixteenth review, finding 6: a bound in seconds fails on a loaded
// machine, and holds on a fast one whatever the computation does).
// Included by path in the tests that had such a bound.

//
// What is measured is the processor time of the calling thread and of the
// child processes that ended meanwhile, not the wall clock (eighteenth
// review, finding 6: a ratio of two wall-clock times failed once at load
// 25, when one of the two runs waited for a processor). Where there is no
// such clock (not Unix) it is the wall clock.

use std::time::Duration;

/// The processor time used so far by this thread and by the child
/// processes of this process that have ended
#[cfg(unix)]
fn used() -> Duration {
    let mut thread = libc::timespec {
        tv_sec: 0,
        tv_nsec: 0,
    };
    // SAFETY: the clock exists on every Unix and `thread` is a valid place
    // for its answer
    let status = unsafe { libc::clock_gettime(libc::CLOCK_THREAD_CPUTIME_ID, &mut thread) };
    assert_eq!(status, 0);
    // SAFETY: an all-zero `rusage` is a valid value, filled in by the call
    let mut children: libc::rusage = unsafe { std::mem::zeroed() };
    // SAFETY: `children` is a valid place for the answer
    let status = unsafe { libc::getrusage(libc::RUSAGE_CHILDREN, &mut children) };
    assert_eq!(status, 0);
    let of = |time: libc::timeval| {
        Duration::from_secs(time.tv_sec as u64) + Duration::from_micros(time.tv_usec as u64)
    };
    Duration::new(thread.tv_sec as u64, thread.tv_nsec as u32)
        + of(children.ru_utime)
        + of(children.ru_stime)
}

#[cfg(not(unix))]
fn used() -> Duration {
    static START: std::sync::OnceLock<std::time::Instant> = std::sync::OnceLock::new();
    START.get_or_init(std::time::Instant::now).elapsed()
}

/// The least processor time of three runs
pub fn least_time(mut run: impl FnMut()) -> Duration {
    (0..3)
        .map(|_| {
            let started = used();
            run();
            used().saturating_sub(started)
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
