//! A large stack for the code that recurses over the model.
//!
//! The parser, the analysis and the tree walks of the tools recurse over the
//! input, and a long expression (`1 + 1 + ... + 1`) is a deep tree. The
//! command-line tools, the language server and the Python bindings all run
//! that code through [`with_large_stack`], so that they accept the same input.

use std::sync::Mutex;

/// Stack sizes to try, preferred first. The pages are only committed when they
/// are used, but the address space must be available: a process with a limit
/// on it gets the largest stack that fits.
const STACK_BYTES: [usize; 3] = [1 << 30, 1 << 28, 1 << 26];

/// Run `work` on a thread with a large stack and return its result, or the
/// payload of its panic. Where no such thread can be created, `work` runs on
/// the stack of the caller.
pub fn with_large_stack<T: Send>(work: impl FnOnce() -> T + Send) -> std::thread::Result<T> {
    // `spawn_scoped` consumes its closure even when it fails, so the threads
    // share the work and the one that starts takes it
    let work = Mutex::new(Some(work));
    let take = || work.lock().ok().and_then(|mut work| work.take());
    std::thread::scope(|scope| {
        for stack_bytes in STACK_BYTES {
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
    use super::with_large_stack;

    fn depth(n: u64) -> u64 {
        // The buffer keeps the frame from being optimized away
        let frame = std::hint::black_box([n; 64]);
        if n == 0 { 0 } else { 1 + depth(frame[0] - 1) }
    }

    #[test]
    fn deep_recursion_fits() {
        assert_eq!(with_large_stack(|| depth(200_000)).unwrap(), 200_000);
    }

    #[test]
    fn borrows_and_panics() {
        let text = String::from("borrowed");
        assert_eq!(with_large_stack(|| text.len()).unwrap(), 8);
        assert!(with_large_stack(|| panic!("reported")).is_err());
    }
}
