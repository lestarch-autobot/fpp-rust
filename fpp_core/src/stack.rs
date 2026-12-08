//! A large stack for the code that recurses over the model.
//!
//! The parser, the analysis and the tree walks of the tools recurse over the
//! input, and a long expression (`1 + 1 + ... + 1`) is a deep tree. The
//! command-line tools, the language server and the Python bindings all run
//! that code through [`with_large_stack`], so that they accept the same input.

use std::sync::Mutex;

/// The stack of the thread that [`with_large_stack`] starts, where address
/// space is not limited. The pages are only committed when they are used, so
/// the size costs address space and no memory. The recursions over nested
/// input take more with [`grow`]; this much is for the code that does not,
/// such as dropping a deep tree or walking a long chain of operators.
const STACK_BYTES: usize = 1 << 30;

/// The smallest stack of that thread
const MIN_STACK_BYTES: usize = 1 << 21;

/// The part of a limited address space that the stack of that thread takes:
/// the rest is for the heap and for the stack that [`grow`] adds
const STACK_PART_OF_ADDRESS_SPACE: usize = 16;

/// The stack sizes to try, preferred first
fn stack_sizes() -> Vec<usize> {
    let preferred = match address_space_limit() {
        Some(limit) => (limit / STACK_PART_OF_ADDRESS_SPACE).clamp(MIN_STACK_BYTES, STACK_BYTES),
        None => STACK_BYTES,
    };
    let mut sizes = vec![preferred];
    while let Some(&last) = sizes.last()
        && last > MIN_STACK_BYTES
    {
        sizes.push((last / 4).max(MIN_STACK_BYTES));
    }
    sizes
}

/// The limit on the address space of this process in bytes (`ulimit -v`), if
/// there is one and the system tells (Linux does, in `/proc/self/limits`)
fn address_space_limit() -> Option<usize> {
    let limits = std::fs::read_to_string("/proc/self/limits").ok()?;
    let line = limits
        .lines()
        .find(|line| line.starts_with("Max address space"))?;
    line.split_whitespace().nth(3)?.parse().ok()
}

/// The stack that must be free before a production or a visit that contains
/// itself goes one level deeper
const RED_ZONE_BYTES: usize = 1 << 20;

/// The stack added when less than [`RED_ZONE_BYTES`] is free
const SEGMENT_BYTES: usize = 16 << 20;

/// Run `work`, which is one level of a recursion over the input, on more
/// stack if little is left. The code that recurses over nested input (the
/// productions of the parser, the walks over the syntax tree) calls this once
/// per level, so that the depth it accepts is limited by memory, as the depth
/// that the reference accepts is limited by the stack of its JVM.
pub fn grow<T>(work: impl FnOnce() -> T) -> T {
    stacker::maybe_grow(RED_ZONE_BYTES, SEGMENT_BYTES, work)
}

/// Run `work` on a thread with a large stack and return its result, or the
/// payload of its panic. Where no such thread can be created, `work` runs on
/// the stack of the caller.
pub fn with_large_stack<T: Send>(work: impl FnOnce() -> T + Send) -> std::thread::Result<T> {
    // `spawn_scoped` consumes its closure even when it fails, so the threads
    // share the work and the one that starts takes it
    let work = Mutex::new(Some(work));
    let take = || work.lock().ok().and_then(|mut work| work.take());
    std::thread::scope(|scope| {
        for stack_bytes in stack_sizes() {
            let spawned = std::thread::Builder::new()
                .stack_size(stack_bytes)
                .spawn_scoped(scope, || take().map(|work| work()));
            if let Ok(thread) = spawned {
                return thread
                    .join()
                    .map(|result| result.expect("the work runs once"));
            }
        }
        let work = take().expect("the work runs once");
        std::panic::catch_unwind(std::panic::AssertUnwindSafe(work))
    })
}

#[cfg(test)]
mod tests {
    use super::{grow, with_large_stack};

    fn depth(n: u64) -> u64 {
        // The buffer keeps the frame from being optimized away
        let frame = std::hint::black_box([n; 64]);
        if n == 0 {
            0
        } else {
            1 + grow(|| depth(frame[0] - 1))
        }
    }

    /// A recursion that grows the stack takes more than the thread has
    #[test]
    fn deep_recursion_fits() {
        assert_eq!(with_large_stack(|| depth(400_000)).unwrap(), 400_000);
        assert_eq!(depth(400_000), 400_000);
    }

    #[test]
    fn stack_sizes_decrease_to_the_smallest() {
        let sizes = super::stack_sizes();
        assert!(sizes.windows(2).all(|pair| pair[0] > pair[1]), "{sizes:?}");
        assert_eq!(sizes.last(), Some(&super::MIN_STACK_BYTES));
    }

    #[test]
    fn borrows_and_panics() {
        let text = String::from("borrowed");
        assert_eq!(with_large_stack(|| text.len()).unwrap(), 8);
        assert!(with_large_stack(|| panic!("reported")).is_err());
    }
}
