//! Faults planted in the supervisor, for the tests of its tests: the state
//! tests, the soak and the lifecycle fuzz must each fail on every one
//! (seventh review of unit F, finding 7). Only under `--fault-injection`,
//! and only if `FPP_LSP_FAULT_PLANT` names one.

use std::sync::{Mutex, PoisonError};
use std::time::Duration;

/// What [`Plant::Leak`] holds
static KEPT: Mutex<Vec<Vec<u8>>> = Mutex::new(Vec::new());

/// What goes wrong when the worker answers a request of the client
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Plant {
    /// The supervisor keeps 2 KiB more with every answer, and half a
    /// gigabyte with the second
    Leak,
    /// The second answer is written twice
    Duplicate,
    /// The second answer is not written
    Drop,
    /// The supervisor panics over the second answer
    Panic,
    /// With the second answer a process is started that nothing ends
    Orphan,
    /// The supervisor stops over the second answer
    Hang,
}

impl Plant {
    /// The fault the environment names, under `--fault-injection`
    pub(crate) fn from_environment(fault_injection: bool) -> Option<Plant> {
        let name = std::env::var("FPP_LSP_FAULT_PLANT").ok()?;
        let plant = match name.as_str() {
            "leak" => Plant::Leak,
            "duplicate" => Plant::Duplicate,
            "drop" => Plant::Drop,
            "panic" => Plant::Panic,
            "orphan" => Plant::Orphan,
            "hang" => Plant::Hang,
            _ => return None,
        };
        fault_injection.then_some(plant)
    }

    /// How often the answer number `answer` (from one) is written to the
    /// client, after the fault has done what else it does
    pub(crate) fn copies(self, answer: u64) -> usize {
        let second = answer == 2;
        match self {
            Plant::Leak => {
                let bytes = if second { 512 << 20 } else { 2048 };
                // Kept where the program can still reach it: an optimized
                // build removes an allocation that is written and forgotten,
                // and the planted leak then holds nothing
                let mut kept = KEPT.lock().unwrap_or_else(PoisonError::into_inner);
                kept.push(std::hint::black_box(vec![1u8; bytes]));
            }
            Plant::Duplicate if second => return 2,
            Plant::Drop if second => return 0,
            Plant::Panic if second => panic!("fault injection: a planted panic"),
            Plant::Orphan if second => {
                let mut orphan = std::process::Command::new("sleep");
                orphan.arg("600").stdin(std::process::Stdio::null());
                orphan.stdout(std::process::Stdio::null());
                let _ = orphan.spawn();
            }
            Plant::Hang if second => loop {
                std::thread::sleep(Duration::from_secs(3600));
            },
            _ => {}
        }
        1
    }
}
