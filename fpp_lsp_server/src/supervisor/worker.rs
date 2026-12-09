//! The worker process: the language server proper, started by the supervisor

use super::queue::ToWorker;
use super::wire::FromWorker;
use crossbeam_channel::{Receiver, Sender};
use std::io::{self, BufReader};
use std::process::{Child, ChildStdin, ChildStdout, Command, Stdio};
use std::sync::atomic::{AtomicU32, AtomicU64, Ordering};
use std::sync::{Arc, Mutex, MutexGuard};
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

/// The process of a worker
enum Process {
    /// The system has not started it yet
    Starting,
    Running(Child),
    /// The supervisor gave it up before it had started, or it cannot start
    GivenUp,
}

pub(crate) struct Worker {
    /// With the thread that starts the process
    process: Arc<Mutex<Process>>,
    /// To the thread that writes to the worker. The channel holds nothing:
    /// what the worker has not taken waits in the queue of the supervisor,
    /// which knows its weight.
    input: Sender<ToWorker>,
    /// From the thread that reads from the worker; it holds one message, and
    /// the worker waits while the supervisor does not take it. It ends when
    /// the output of the worker does.
    output: Receiver<FromWorker>,
    memory: Option<MemoryProbe>,
}

fn locked(process: &Mutex<Process>) -> MutexGuard<'_, Process> {
    // Nothing panics while it holds the lock
    process
        .lock()
        .unwrap_or_else(|poisoned| poisoned.into_inner())
}

impl Worker {
    /// Returns at once. The process is started on a thread of its own: the
    /// system holds the thread that starts a process until the process runs
    /// its program, which a process that is stopped just then (`SIGSTOP`)
    /// does not do. The supervisor goes on meanwhile, and a worker that
    /// does not start in time is one that does not answer in time.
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
        command
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::inherit());
        let (input, messages) = crossbeam_channel::bounded::<ToWorker>(0);
        let (events, output) = crossbeam_channel::bounded::<FromWorker>(1);
        let process = Arc::new(Mutex::new(Process::Starting));
        let started = Arc::clone(&process);
        // The channels end when this thread and the one it starts do: when
        // the process cannot start, when its pipes close, or when the
        // supervisor drops the worker
        std::thread::Builder::new().spawn(move || {
            let pipes = match run(command, &started) {
                Ok(Some(pipes)) => pipes,
                Ok(None) => return,
                Err(error) => {
                    eprintln!("fpp_lsp_server: cannot start the worker: {error}");
                    *locked(&started) = Process::GivenUp;
                    return;
                }
            };
            let (mut stdin, stdout) = pipes;
            let reader = std::thread::Builder::new().spawn(move || read(stdout, &events));
            if let Err(error) = reader {
                // The output of the worker ends here; the supervisor stops it
                eprintln!("fpp_lsp_server: cannot read from the worker: {error}");
                return;
            }
            for message in messages {
                if message.write(&mut stdin).is_err() {
                    break;
                }
            }
        })?;
        Ok(Worker {
            process,
            input,
            output,
            memory: None,
        })
    }

    pub(crate) fn input(&self) -> &Sender<ToWorker> {
        &self.input
    }

    pub(crate) fn output(&self) -> &Receiver<FromWorker> {
        &self.output
    }

    /// The memory the worker holds, in bytes, if the system tells
    pub(crate) fn memory(&mut self) -> Option<u64> {
        if self.memory.is_none()
            && let Process::Running(child) = &*locked(&self.process)
        {
            self.memory = Some(MemoryProbe::new(child.id()));
        }
        self.memory.as_mut()?.read()
    }

    /// Waits up to `grace` for the worker to end by itself, then ends it.
    /// Returns how it ended, for a message.
    pub(crate) fn stop_after(&mut self, grace: Duration) -> String {
        let mut process = locked(&self.process);
        let Process::Running(child) = &mut *process else {
            // The thread that starts it ends it when it has started
            *process = Process::GivenUp;
            return "it did not start".to_string();
        };
        let until = Instant::now() + grace;
        while Instant::now() < until {
            if !matches!(child.try_wait(), Ok(None)) {
                break;
            }
            std::thread::sleep(Duration::from_millis(10));
        }
        let _ = child.kill();
        let status = child.wait();
        let _ = RUNNING.compare_exchange(child.id(), 0, Ordering::SeqCst, Ordering::SeqCst);
        status.map_or_else(|error| error.to_string(), |status| status.to_string())
    }
}

/// Starts the process of a worker and returns its pipes, or nothing if the
/// supervisor has given the worker up meanwhile
fn run(
    mut command: Command,
    process: &Mutex<Process>,
) -> io::Result<Option<(ChildStdin, ChildStdout)>> {
    let mut child = command.spawn()?;
    let pipes = (child.stdin.take(), child.stdout.take());
    let mut process = locked(process);
    let (Process::Starting, (Some(stdin), Some(stdout))) = (&*process, pipes) else {
        let _ = child.kill();
        let _ = child.wait();
        return match &*process {
            Process::Starting => Err(io::Error::other("the worker has no pipes")),
            _ => Ok(None),
        };
    };
    RUNNING.store(child.id(), Ordering::SeqCst);
    *process = Process::Running(child);
    Ok(Some((stdin, stdout)))
}

/// Passes on what the worker writes, until its output ends or is no message
fn read(stdout: ChildStdout, events: &Sender<FromWorker>) {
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

/// Reads the memory a process holds, on a system that tells:
///
/// - Linux: the resident memory, from `/proc`.
/// - macOS: the physical footprint, from the system (`proc_pid_rusage`). It
///   counts the memory the system has compressed, which the resident memory
///   leaves out: a worker whose memory compresses well would never reach a
///   limit on its resident memory.
/// - Where neither answers: the resident memory from `ps`, which is asked
///   less often and on a thread of its own (the supervisor does not wait for
///   another program). The supervisor says so once on standard error.
struct MemoryProbe {
    process: u32,
    status: std::path::PathBuf,
    /// Without `/proc`: the last answer of `ps` in bytes, or zero
    polled: Option<Arc<AtomicU64>>,
}

/// How long an answer of `ps` is used
const PS_INTERVAL: Duration = Duration::from_millis(100);

impl MemoryProbe {
    fn new(process: u32) -> MemoryProbe {
        MemoryProbe {
            process,
            status: format!("/proc/{process}/status").into(),
            polled: None,
        }
    }

    fn read(&mut self) -> Option<u64> {
        if let Ok(status) = std::fs::read_to_string(&self.status) {
            return resident_of_status(&status);
        }
        if self.polled.is_none()
            && let Some(footprint) = footprint(self.process)
        {
            return Some(footprint);
        }
        let polled = match &self.polled {
            Some(polled) => polled,
            None => {
                eprintln!(
                    "fpp_lsp_server: the system does not tell the memory of the worker; \
                     its resident memory is read with `ps` instead"
                );
                let polled = Arc::new(AtomicU64::new(0));
                let (process, answer) = (self.process, Arc::downgrade(&polled));
                // Ends with this probe, or with the process
                std::thread::Builder::new()
                    .spawn(move || {
                        while let Some(answer) = answer.upgrade()
                            && let Some(memory) = resident_of_ps(process)
                        {
                            answer.store(memory, Ordering::SeqCst);
                            drop(answer);
                            std::thread::sleep(PS_INTERVAL);
                        }
                    })
                    .ok()?;
                self.polled.insert(polled)
            }
        };
        Some(polled.load(Ordering::SeqCst)).filter(|memory| *memory != 0)
    }
}

/// The physical footprint of a process in bytes, where the system has one
#[cfg(target_os = "macos")]
fn footprint(process: u32) -> Option<u64> {
    use libproc::pid_rusage::{RUsageInfoV2, pidrusage};
    if std::env::var_os("FPP_HUNT_NO_FOOTPRINT").is_some() {
        return None;
    }
    let usage = pidrusage::<RUsageInfoV2>(i32::try_from(process).ok()?).ok()?;
    Some(usage.ri_phys_footprint).filter(|footprint| *footprint != 0)
}

#[cfg(not(target_os = "macos"))]
fn footprint(_process: u32) -> Option<u64> {
    None
}

fn resident_of_ps(process: u32) -> Option<u64> {
    let output = Command::new("ps")
        .args(["-o", "rss=", "-p", &process.to_string()])
        .stderr(Stdio::null())
        .output()
        .ok()?;
    kilobytes(&String::from_utf8_lossy(&output.stdout))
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
        let mut probe = MemoryProbe::new(std::process::id());
        let own = (0..100).find_map(|_| {
            // Without `/proc` the first answer of `ps` takes a moment
            std::thread::sleep(std::time::Duration::from_millis(10));
            probe.read()
        });
        assert!(own.is_some_and(|bytes| bytes > 0), "{own:?}");
        assert!(super::resident_of_ps(std::process::id()).is_some_and(|bytes| bytes > 0));
        // macOS tells the footprint: `ps` is not what the probe reads there
        #[cfg(target_os = "macos")]
        assert!(super::footprint(std::process::id()).is_some_and(|bytes| bytes > 0));
    }
}
