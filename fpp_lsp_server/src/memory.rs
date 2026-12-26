//! The memory of this process is counted where it is handed out: the
//! allocator of the process counts every byte, and refuses the allocation
//! that would take the process beyond its limit.
//!
//! - **Worker.** Its limit is the memory limit of the supervisor
//!   ([`limit`]). The allocation that would pass it fails, and a process
//!   whose allocation fails ends at once (the standard library says
//!   "memory allocation of N bytes failed" and aborts). No worker gets past
//!   its limit between two looks of the supervisor, on any platform and
//!   however busy the machine is.
//! - **Supervisor.** It has no limit: no input may end it. It asks
//!   [`allocated`] before it takes something in, so everything it holds is
//!   charged, whatever holds it.
//!
//! The stacks of the threads are not allocations and are bounded by their
//! size.

use cap::Cap;
use std::alloc::System;

#[global_allocator]
static ALLOCATOR: Cap<System> = Cap::new(System, usize::MAX);

/// The bytes this process has allocated and not freed
pub(crate) fn allocated() -> usize {
    ALLOCATOR.allocated()
}

/// The most bytes this process has had allocated at one time
pub(crate) fn most_allocated() -> usize {
    ALLOCATOR.max_allocated()
}

/// From now on an allocation that takes the process beyond `bytes` fails
pub(crate) fn limit(bytes: u64) {
    let bytes = usize::try_from(bytes).unwrap_or(usize::MAX);
    // Refused only if the process holds more already: there is no limit then
    let _ = ALLOCATOR.set_limit(bytes);
}

/// The first words of what the standard library writes when an allocation
/// fails, before it ends the process
pub(crate) const ALLOCATION_FAILED: &str = "memory allocation of ";

/// The setting of the macOS allocator that turns off its cache of freed
/// large blocks
#[cfg(target_os = "macos")]
const LARGE_CACHE: &str = "MallocLargeCache";

/// Makes the system allocator give freed memory back (macOS).
///
/// The macOS allocator keeps freed blocks of megabytes in a cache, written
/// to and so part of the physical footprint: a supervisor that had passed
/// messages of 64 MiB on held 80 MiB by its own count and 1.6 GiB by that
/// of the system. The cache is turned off by a variable that the allocator
/// reads when the process starts, so the process starts itself once more
/// with it (the same process identifier, the same standard streams). A
/// process that cannot is left as it is.
#[cfg(target_os = "macos")]
pub(crate) fn give_freed_memory_back() {
    // The variable is its own guard: the process that was started again
    // has it, so it is started again once and never in a loop; and one
    // whose client set the variable keeps the client's value
    let why = match std::env::var_os(LARGE_CACHE) {
        Some(value) if value == "0" => return,
        Some(value) => format!("{LARGE_CACHE}={} is set", value.to_string_lossy()),
        None => {
            // A process that could not be replaced runs on as it is
            let error = match std::env::current_exe() {
                Ok(program) => start_again(&program),
                Err(error) => error,
            };
            format!("the server could not start itself again ({error})")
        }
    };
    // Once, not for every worker: the supervisor says it
    if !std::env::args_os().any(|argument| argument == "--worker") {
        fpp_core::error_line!("{}", without_the_switch(&why));
    }
}

/// What the server says when it runs with the cache of the allocator
#[cfg(any(target_os = "macos", test))]
fn without_the_switch(why: &str) -> String {
    format!(
        "fpp_lsp_server: running without MallocLargeCache=0: {why}. Memory that the server \
         frees stays resident on macOS and grows with the traffic; its count of what it holds \
         is still bounded (docs/lsp-robustness.md)"
    )
}

/// Replaces this process by `program` with the same arguments and the
/// cache turned off; returns only if that failed, with why
#[cfg(target_os = "macos")]
fn start_again(program: &std::path::Path) -> std::io::Error {
    use std::os::unix::process::CommandExt;
    let mut again = std::process::Command::new(program);
    again
        .args(std::env::args_os().skip(1))
        .env(LARGE_CACHE, "0");
    again.exec()
}

/// Adds the switch to a `command` that starts this program again for
/// another reason, unless the client set the variable: [`give_freed_memory_back`]
/// then finds it and neither starts the program a third time nor says twice
/// that it runs without the switch
#[cfg(target_os = "macos")]
pub(crate) fn with_freed_memory_given_back(command: &mut std::process::Command) {
    if std::env::var_os(LARGE_CACHE).is_none() {
        command.env(LARGE_CACHE, "0");
    }
}

/// Nothing to add to a `command` that starts this program again
#[cfg(not(target_os = "macos"))]
pub(crate) fn with_freed_memory_given_back(_: &mut std::process::Command) {}

/// Makes the system allocator give freed memory back: it does, here
#[cfg(not(target_os = "macos"))]
pub(crate) fn give_freed_memory_back() {}

#[cfg(test)]
mod tests {
    use super::*;

    /// A program that cannot be started again leaves the process running
    #[cfg(target_os = "macos")]
    #[test]
    fn a_failed_restart_returns() {
        let error = start_again(std::path::Path::new("/nonexistent/fpp_lsp_server"));
        assert_eq!(error.kind(), std::io::ErrorKind::NotFound);
    }

    /// One line, which names the variable and why it is not in effect
    #[test]
    fn the_line_without_the_switch() {
        let line = without_the_switch("MallocLargeCache=1 is set");
        assert!(line.starts_with("fpp_lsp_server: running without MallocLargeCache=0: "));
        assert!(line.contains("MallocLargeCache=1 is set"));
        assert!(!line.contains('\n'));
    }

    #[test]
    fn allocations_are_counted() {
        let before = allocated();
        let held = vec![1u8; 8 << 20];
        let with = allocated();
        // Other tests allocate and free meanwhile: by far less than the
        // vector
        assert!(with >= before + (4 << 20), "{before} {with}");
        drop(held);
        assert!(allocated() < with - (4 << 20));
    }
}
