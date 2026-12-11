//! The bounds the supervisor enforces on the worker

use std::time::Duration;

/// Environment variable: the time limit in milliseconds
const TIME_VARIABLE: &str = "FPP_LSP_TIME_LIMIT_MS";
/// Environment variable: the edit limit in milliseconds
const EDIT_VARIABLE: &str = "FPP_LSP_EDIT_LIMIT_MS";
/// Environment variable: the memory limit in MiB
const MEMORY_VARIABLE: &str = "FPP_LSP_MEMORY_LIMIT_MB";

#[derive(Clone, Copy, Debug, PartialEq)]
pub(crate) struct Limits {
    /// The longest the worker may take to answer a message
    pub(crate) time: Duration,
    /// The longest the worker may go on with what it is doing once an edit
    /// or the shutdown request has arrived
    pub(crate) edit: Duration,
    /// The most memory the worker may hold, in bytes
    pub(crate) memory: u64,
}

impl Default for Limits {
    fn default() -> Self {
        Limits {
            time: Duration::from_secs(30),
            edit: Duration::from_secs(5),
            memory: 4 << 30,
        }
    }
}

impl Limits {
    /// The defaults, each replaced by its environment variable if that holds
    /// a positive number. The edit limit is never above the time limit.
    pub(crate) fn from_environment() -> Limits {
        Limits::from(|name| std::env::var(name).ok())
    }

    fn from(variable: impl Fn(&str) -> Option<String>) -> Limits {
        let number = |name| {
            variable(name)
                .and_then(|text| text.trim().parse::<u64>().ok())
                .filter(|number| *number > 0)
        };
        let default = Limits::default();
        let time = number(TIME_VARIABLE).map_or(default.time, Duration::from_millis);
        let edit = number(EDIT_VARIABLE).map_or(default.edit, Duration::from_millis);
        Limits {
            time,
            edit: edit.min(time),
            memory: number(MEMORY_VARIABLE).map_or(default.memory, |mb| mb.saturating_mul(1 << 20)),
        }
    }
}

/// What a worker may reserve of address space beyond the memory it holds:
/// the stack of the analysis (`fpp_core::stack`, 1 GiB that is not touched)
/// and what the allocator and the threads reserve without using it.
#[cfg(target_os = "linux")]
const RESERVED: u64 = 3 << 30;

/// In the worker: holds the process to `memory` bytes.
///
/// - The allocator of the process refuses the allocation that would take it
///   beyond `memory` (`crate::memory`), and the worker ends at once. This
///   holds on every platform, whatever the supervisor last saw.
/// - Linux also limits the address space, which is more than the memory in
///   use by what is reserved; so that limit is `memory` plus [`RESERVED`].
///   It covers what is not an allocation (the stacks). macOS has no such
///   limit (it accepts the call and does not enforce it): there the stack
///   of the analysis is bounded by its size.
pub(crate) fn set_hard_memory_limit(memory: u64) {
    crate::memory::limit(memory);
    #[cfg(target_os = "linux")]
    {
        use nix::sys::resource::{Resource, getrlimit, setrlimit};
        let wanted = memory.saturating_add(RESERVED);
        if let Ok((soft, hard)) = getrlimit(Resource::RLIMIT_AS) {
            // Never above what the process was started with
            let _ = setrlimit(Resource::RLIMIT_AS, wanted.min(soft).min(hard), hard);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_environment_replaces_the_defaults() {
        assert_eq!(Limits::from(|_| None), Limits::default());
        let limits = Limits::from(|name| match name {
            TIME_VARIABLE => Some("1500".to_string()),
            MEMORY_VARIABLE => Some(" 256 ".to_string()),
            _ => None,
        });
        assert_eq!(limits.time, Duration::from_millis(1500));
        assert_eq!(limits.edit, Duration::from_millis(1500));
        assert_eq!(limits.memory, 256 << 20);
        for bad in ["", "0", "-1", "soon"] {
            assert_eq!(Limits::from(|_| Some(bad.to_string())), Limits::default());
        }
    }
}
