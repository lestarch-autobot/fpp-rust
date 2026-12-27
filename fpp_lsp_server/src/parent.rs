//! The worker does not outlive the supervisor, however the supervisor ends.
//!
//! - The supervisor returns or stops a worker: it ends the worker itself
//!   (`Drop` of `supervisor::worker::Worker`).
//! - SIGTERM, SIGHUP or SIGINT ends the supervisor: [`end_on_signals`] ends
//!   the worker first.
//! - Anything else ends it (SIGKILL, an abort): the worker notices that its
//!   parent is gone, [`end_with_parent`]. Linux tells it at once; elsewhere
//!   (macOS) the worker looks every [`WATCH`].
//!
//! Without Unix, a worker that is busy ends when it next reads its input.

#[cfg(unix)]
pub(crate) use unix::{end_on_signals, end_with_parent};

/// How often the worker looks whether its parent is still the supervisor
#[cfg(unix)]
const WATCH: std::time::Duration = std::time::Duration::from_millis(200);

#[cfg(not(unix))]
pub(crate) fn end_on_signals() {}

#[cfg(not(unix))]
pub(crate) fn end_with_parent(_supervisor: u32) {}

#[cfg(unix)]
mod unix {
    use super::WATCH;
    use crate::supervisor::running_worker;
    use nix::sys::signal::{SigSet, Signal, kill, raise};
    use nix::unistd::{Pid, getppid};

    /// The signals that end the supervisor and can be waited for
    const ENDING: [Signal; 3] = [Signal::SIGTERM, Signal::SIGHUP, Signal::SIGINT];

    fn ending() -> SigSet {
        ENDING.into_iter().collect()
    }

    /// In the supervisor, before it starts a thread: from now on a signal
    /// that ends the process ends the worker first.
    ///
    /// The signals are blocked in this thread and so in every thread it
    /// starts; one thread waits for them. No signal handler runs, so there
    /// is nothing that must be safe to run in one.
    ///
    /// A signal that the process was started to ignore (`nohup`) ends it all
    /// the same on Linux, with the status 128 plus the signal: the kernel
    /// keeps a blocked signal for the thread that waits for it, and the
    /// disposition cannot be read without `unsafe`. macOS drops an ignored
    /// signal, so there the supervisor and its worker go on.
    pub(crate) fn end_on_signals() {
        let signals = ending();
        if signals.thread_block().is_err() {
            return;
        }
        let wait = move || {
            let Ok(signal) = signals.wait() else {
                return;
            };
            // Also a worker in which the program does not run yet: it is
            // ended until the thread that starts it has it, for a moment
            // at most
            for _ in 0..400 {
                if let Some(worker) = running_worker() {
                    let _ = kill(Pid::from_raw(worker as i32), Signal::SIGKILL);
                }
                if !crate::supervisor::end_starting() {
                    break;
                }
                std::thread::sleep(std::time::Duration::from_millis(5));
            }
            // End as the signal ends a process that does not handle it, so
            // that whoever sent it sees the status it expects
            let _ = signals.thread_unblock();
            let _ = raise(signal);
            std::process::exit(128 + signal as i32);
        };
        let _ = std::thread::Builder::new().spawn(wait);
    }

    /// In the worker: end when the process `supervisor` is no longer the
    /// parent, whatever the worker is doing.
    pub(crate) fn end_with_parent(supervisor: u32) {
        // The signals the supervisor waits for are not blocked here: a
        // worker ends on them
        let _ = ending().thread_unblock();
        // Sent when the thread of the supervisor that started this process
        // ends: that thread writes to this process until the supervisor
        // stops it or ends
        #[cfg(target_os = "linux")]
        let _ = nix::sys::prctl::set_pdeathsig(Signal::SIGKILL);
        let watch = move || {
            // Also the case that the supervisor ended before the line above
            while getppid().as_raw() as u32 == supervisor {
                std::thread::sleep(WATCH);
            }
            // Not `exit`: that waits for the threads that hold the output
            let _ = kill(Pid::this(), Signal::SIGKILL);
            std::process::abort();
        };
        if std::thread::Builder::new().spawn(watch).is_err() {
            // Without the watch the worker could outlive the supervisor
            fpp_core::error_line!("fpp_lsp_server: the worker cannot watch its parent");
            std::process::exit(1);
        }
    }
}
