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
