//! Which calls in the productions of the grammar a parse has run, for the
//! check that the inputs of the syntax differential exercise every
//! production and every commit (`scripts/production-coverage.py`).
//!
//! A [`Site`] is a call in the grammar that accepts a token, commits to a
//! result or ends a part of a sequence. Without the feature
//! `production-coverage` a site is nothing and nothing is recorded: the
//! compiler tools are built that way. With it, the calls are recorded, and
//! one commit can be left out ([`drop_commit`]) to see whether an input
//! tells the difference.

#[cfg(not(feature = "production-coverage"))]
mod site {
    /// A call in the grammar: not recorded
    #[derive(Clone, Copy)]
    pub struct Site;

    impl Site {
        /// The second commit of the call
        #[inline(always)]
        pub fn second(self) -> Site {
            Site
        }
    }

    /// The call that the caller acts for
    #[inline(always)]
    pub fn here() -> Site {
        Site
    }

    /// The call accepted its token, committed to a success, or ended a part
    /// of a sequence with success
    #[inline(always)]
    pub fn succeeded(_: Site) {}

    /// The call committed to a failure. Returns whether the commit is left
    /// out: never.
    #[inline(always)]
    pub fn failed(_: Site) -> bool {
        false
    }
}

#[cfg(feature = "production-coverage")]
mod site {
    use std::collections::BTreeMap;
    use std::panic::Location;
    use std::sync::Mutex;

    /// A call in the grammar: its file and line, and which of its commits
    #[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Debug)]
    pub struct Site {
        /// The source file of the call
        pub file: &'static str,
        /// The line of the call
        pub line: u32,
        /// Whether this is the second commit of the call (the closing token
        /// of `open ~>! p <~! close`)
        pub second: bool,
    }

    impl Site {
        /// The second commit of the call
        pub fn second(self) -> Site {
            Site {
                second: true,
                ..self
            }
        }
    }

    /// What has happened at a call
    #[derive(Clone, Copy, Default)]
    pub struct Seen {
        /// The call accepted its token, committed to a success, or ended a
        /// part of a sequence with success
        pub succeeded: bool,
        /// The call committed to a failure
        pub failed: bool,
    }

    #[derive(Default)]
    struct State {
        seen: BTreeMap<Site, Seen>,
        dropped: Option<Site>,
    }

    static STATE: Mutex<Option<State>> = Mutex::new(None);

    fn with<T>(f: impl FnOnce(&mut State) -> T) -> T {
        let mut state = STATE
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        f(state.get_or_insert_default())
    }

    /// The call that the caller acts for
    #[track_caller]
    pub fn here() -> Site {
        let location = Location::caller();
        Site {
            file: location.file(),
            line: location.line(),
            second: false,
        }
    }

    /// The call accepted its token, committed to a success, or ended a part
    /// of a sequence with success
    pub fn succeeded(site: Site) {
        with(|state| state.seen.entry(site).or_default().succeeded = true)
    }

    /// The call committed to a failure. Returns whether the commit is left
    /// out.
    pub fn failed(site: Site) -> bool {
        with(|state| {
            state.seen.entry(site).or_default().failed = true;
            state.dropped == Some(site)
        })
    }

    /// Leave out the commit at `site` from now on, or none
    pub fn drop_commit(site: Option<Site>) {
        with(|state| state.dropped = site)
    }

    /// The calls recorded since the last call of this function
    pub fn take() -> Vec<(Site, Seen)> {
        with(|state| std::mem::take(&mut state.seen).into_iter().collect())
    }
}

pub use site::*;
