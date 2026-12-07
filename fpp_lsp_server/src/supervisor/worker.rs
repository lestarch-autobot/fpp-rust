//! The worker process: the language server proper, started by the supervisor

use super::queue::ToWorker;
use super::wire::FromWorker;
use crossbeam_channel::{Receiver, Sender};
use std::io::{self, BufReader};
use std::process::{Child, Command, Stdio};
use std::sync::atomic::{AtomicU32, Ordering};
use std::time::{Duration, Instant};

/// How the supervisor starts its workers
#[derive(Clone, Debug)]
pub(crate) struct WorkerOptions {
    /// The value of `--log-level`, if the server was given one
    pub(crate) log_level: Option<String>,
    /// The worker runs the semantic analysis
    pub(crate) analysis: bool,
    /// The worker takes the fault requests of the tests (`--fault-injection`)
    pub(crate) fault_injection: bool,
    /// The most memory the worker may hold, in bytes: the worker sets the
    /// limit of the system from it, where there is one
    pub(crate) memory: u64,
}

/// The process identifier of the worker that runs, or zero: for the thread
/// that ends the worker when a signal ends the supervisor.
static RUNNING: AtomicU32 = AtomicU32::new(0);

/// The process identifier of the worker that runs
pub(crate) fn running() -> Option<u32> {
    Some(RUNNING.load(Ordering::SeqCst)).filter(|process| *process != 0)
}

pub(crate) struct Worker {
    child: Child,
    /// To the thread that writes to the worker. The channel holds nothing:
    /// what the worker has not taken waits in the queue of the supervisor,
    /// which knows its weight.
    input: Sender<ToWorker>,
    /// From the thread that reads from the worker; it holds one message, and
    /// the worker waits while the supervisor does not take it. It ends when
    /// the output of the worker does.
    output: Receiver<FromWorker>,
    memory: MemoryProbe,
}

impl Worker {
    pub(crate) fn start(options: &WorkerOptions) -> io::Result<Worker> {
        let mut command = Command::new(std::env::current_exe()?);
        command.arg("--worker");
        // The worker ends when this process does (see `crate::parent`)
        command.arg("--parent").arg(std::process::id().to_string());
        command
            .arg("--memory-limit")
            .arg(options.memory.to_string());
        if let Some(level) = &options.log_level {
            command.arg("--log-level").arg(level);
        }
        if !options.analysis {
            command.arg("--no-analysis");
        }
        if options.fault_injection {
            command.arg("--fault-injection");
        }
        let mut child = command
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::inherit())
            .spawn()?;
        RUNNING.store(child.id(), Ordering::SeqCst);
        let memory = MemoryProbe::new(child.id());
        let (stdin, stdout) = (child.stdin.take(), child.stdout.take());
        let (input, messages) = crossbeam_channel::bounded::<ToWorker>(0);
        let (events, output) = crossbeam_channel::bounded::<FromWorker>(1);
        // From here on the worker is stopped when this function fails
        let worker = Worker {
            child,
            input,
            output,
            memory,
        };
        let (Some(mut stdin), Some(stdout)) = (stdin, stdout) else {
            return Err(io::Error::other("the worker has no pipes"));
        };
        // Both threads end with the worker: its pipes close, and so do the
        // channels when the supervisor drops it
        std::thread::Builder::new().spawn(move || {
            for message in messages {
                if message.write(&mut stdin).is_err() {
                    break;
                }
            }
        })?;
        std::thread::Builder::new().spawn(move || {
            let mut output = BufReader::new(stdout);
            loop {
                let message = match crate::transport::read_from_worker(&mut output) {
                    Ok(Some(Ok(content))) => FromWorker::read(content),
                    Ok(Some(Err(problem))) => FromWorker::Problem(problem),
                    Ok(None) | Err(_) => return,
                };
                let stop = matches!(message, FromWorker::Problem(_));
                if events.send(message).is_err() || stop {
                    return;
                }
            }
        })?;
        Ok(worker)
    }

    pub(crate) fn input(&self) -> &Sender<ToWorker> {
        &self.input
    }

    pub(crate) fn output(&self) -> &Receiver<FromWorker> {
        &self.output
    }

    /// The memory the worker holds, in bytes, if the system tells
    pub(crate) fn memory(&mut self) -> Option<u64> {
        self.memory.read()
    }

    /// Waits up to `grace` for the worker to end by itself, then ends it.
    /// Returns how it ended, for a message.
    pub(crate) fn stop_after(&mut self, grace: Duration) -> String {
        let until = Instant::now() + grace;
        while Instant::now() < until {
            if !matches!(self.child.try_wait(), Ok(None)) {
                break;
            }
            std::thread::sleep(Duration::from_millis(10));
        }
        let _ = self.child.kill();
        let status = self.child.wait();
        let _ = RUNNING.compare_exchange(self.child.id(), 0, Ordering::SeqCst, Ordering::SeqCst);
        status.map_or_else(|error| error.to_string(), |status| status.to_string())
    }
}

impl Drop for Worker {
    fn drop(&mut self) {
        // Runs when the supervisor stops a worker or returns. When the
        // supervisor is ended from outside, nothing runs here: the thread
        // of `crate::parent::end_on_signals` ends the worker on a signal
        // that can be caught, and the worker ends itself when it finds
        // its parent gone (`crate::parent::end_with_parent`)
        self.stop_after(Duration::ZERO);
    }
}

/// Reads the resident memory of a process: from `/proc` where there is one
/// (Linux), from `ps` elsewhere (macOS), where it is asked less often.
struct MemoryProbe {
    process: u32,
    status: std::path::PathBuf,
    /// Without `/proc`: the last answer of `ps` and when it was given
    last: Option<(Instant, Option<u64>)>,
}

/// How long an answer of `ps` is used
const PS_INTERVAL: Duration = Duration::from_millis(100);

impl MemoryProbe {
    fn new(process: u32) -> MemoryProbe {
        MemoryProbe {
            process,
            status: format!("/proc/{process}/status").into(),
            last: None,
        }
    }

    fn read(&mut self) -> Option<u64> {
        if let Ok(status) = std::fs::read_to_string(&self.status) {
            return resident_of_status(&status);
        }
        if let Some((at, memory)) = self.last
            && at.elapsed() < PS_INTERVAL
        {
            return memory;
        }
        let memory = Command::new("ps")
            .args(["-o", "rss=", "-p", &self.process.to_string()])
            .stderr(Stdio::null())
            .output()
            .ok()
            .and_then(|output| kilobytes(&String::from_utf8_lossy(&output.stdout)));
        self.last = Some((Instant::now(), memory));
        memory
    }
}

/// The `VmRSS` line of `/proc/<pid>/status`, in bytes
fn resident_of_status(status: &str) -> Option<u64> {
    let line = status
        .lines()
        .find_map(|line| line.strip_prefix("VmRSS:"))?;
    kilobytes(line.trim_end_matches("kB"))
}

fn kilobytes(text: &str) -> Option<u64> {
    text.trim().parse::<u64>().ok().map(|kb| kb * 1024)
}

#[cfg(test)]
mod tests {
    use super::{MemoryProbe, kilobytes, resident_of_status};

    #[test]
    fn resident_memory_is_read() {
        let status = "Name:\tfpp\nVmPeak:\t  9000 kB\nVmRSS:\t    2048 kB\nThreads:\t3\n";
        assert_eq!(resident_of_status(status), Some(2048 * 1024));
        assert_eq!(resident_of_status("Name:\tfpp\n"), None);
        assert_eq!(kilobytes(" 512\n"), Some(512 * 1024));
        assert_eq!(kilobytes(""), None);
        // This process holds some memory, on every platform of the tools
        let own = MemoryProbe::new(std::process::id()).read();
        assert!(own.is_some_and(|bytes| bytes > 0), "{own:?}");
    }
}
