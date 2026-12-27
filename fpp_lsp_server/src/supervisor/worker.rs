//! The worker process: the language server proper, started by the supervisor

use super::queue::ToWorker;
use super::wire::FromWorker;
use crossbeam_channel::{Receiver, RecvTimeoutError, Sender};
use std::io::{self, BufRead, BufReader, Read, Write};
use std::process::{Child, ChildStderr, ChildStdin, ChildStdout, Command, Stdio};
use std::sync::atomic::{AtomicI32, AtomicU32, Ordering};
use std::sync::{Arc, Mutex, MutexGuard};
use std::time::{Duration, Instant};

/// How long the supervisor waits for the end of the standard error of a
/// worker that has ended
const ERRORS_WAIT: Duration = Duration::from_millis(200);

/// The most of a line of the standard error of a worker that is passed on
const MAX_ERROR_LINE: u64 = 1 << 16;

/// How long the supervisor waits, when it gives up a worker that has not
/// started, for the thread that starts it; it ends the process that thread
/// has made all the while
const START_WAIT: Duration = Duration::from_secs(2);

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

/// The thread that is starting a worker, by the number the system gives it,
/// or zero. Linux makes the process before the program runs in it, and the
/// thread waits until it does: a process that is stopped just then
/// (`SIGSTOP`) is known to no one else, and it has not yet asked to end
/// with its parent (`crate::parent::end_with_parent`).
static STARTING: AtomicI32 = AtomicI32::new(0);

/// Ends the process of a worker that the system has made and in which the
/// program does not run yet: the supervisor gives that worker up or ends.
/// Without Linux there is no such process: the system starts the program
/// before anyone can stop it. Returns whether a worker is being started.
pub(crate) fn end_starting() -> bool {
    let thread = STARTING.load(Ordering::SeqCst);
    #[cfg(target_os = "linux")]
    if thread != 0 {
        use nix::sys::signal::{Signal, kill};
        // The children of that thread: it starts one process and no other.
        // They stay children of this process until it has waited for them,
        // so the numbers are not those of other processes.
        let children = std::fs::read_to_string(format!("/proc/self/task/{thread}/children"));
        for child in children.unwrap_or_default().split_whitespace() {
            if let Ok(child) = child.parse::<i32>() {
                let _ = kill(nix::unistd::Pid::from_raw(child), Signal::SIGKILL);
            }
        }
    }
    thread != 0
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
    /// From the thread that passes on what the worker writes to standard
    /// error: whether an allocation of the worker failed. It ends when that
    /// stream does.
    errors: Receiver<bool>,
    /// Ends when the thread that starts the process has started it or has
    /// found that it cannot
    started: Receiver<()>,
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
            .stderr(Stdio::piped());
        let (failed, errors) = crossbeam_channel::bounded::<bool>(1);
        let (input, messages) = crossbeam_channel::bounded::<ToWorker>(0);
        let (events, output) = crossbeam_channel::bounded::<FromWorker>(1);
        let process = Arc::new(Mutex::new(Process::Starting));
        let started = Arc::clone(&process);
        let (starting, has_started) = crossbeam_channel::bounded::<()>(0);
        // The channels end when this thread and the one it starts do: when
        // the process cannot start, when its pipes close, or when the
        // supervisor drops the worker
        std::thread::Builder::new().spawn(move || {
            #[cfg(target_os = "linux")]
            STARTING.store(nix::unistd::gettid().as_raw(), Ordering::SeqCst);
            let pipes = run(command, &started);
            STARTING.store(0, Ordering::SeqCst);
            drop(starting);
            let pipes = match pipes {
                Ok(Some(pipes)) => pipes,
                Ok(None) => return,
                Err(error) => {
                    fpp_core::error_line!("fpp_lsp_server: cannot start the worker: {error}");
                    *locked(&started) = Process::GivenUp;
                    return;
                }
            };
            let (mut stdin, stdout, stderr) = pipes;
            let _ = std::thread::Builder::new().spawn(move || {
                let _ = failed.send(pass_errors(stderr));
            });
            let reader = std::thread::Builder::new().spawn(move || read(stdout, &events));
            if let Err(error) = reader {
                // The output of the worker ends here; the supervisor stops it
                fpp_core::error_line!("fpp_lsp_server: cannot read from the worker: {error}");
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
            errors,
            started: has_started,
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
    /// Returns how it ended, for a message, and whether it ended because
    /// its allocator refused an allocation: it had reached its memory limit.
    pub(crate) fn stop_after(&mut self, grace: Duration) -> (String, bool) {
        let mut process = locked(&self.process);
        let Process::Running(child) = &mut *process else {
            // The thread that starts it ends it when it has started. A
            // process in which the program does not run yet is ended here:
            // if it is stopped, that thread waits for it without end, and
            // it would outlive the supervisor.
            *process = Process::GivenUp;
            drop(process);
            let until = Instant::now() + START_WAIT;
            loop {
                end_starting();
                let wait = Duration::from_millis(5);
                let ended = self.started.recv_timeout(wait) != Err(RecvTimeoutError::Timeout);
                if ended || Instant::now() >= until {
                    break;
                }
            }
            return ("it did not start".to_string(), false);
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
        // The process has ended and so has its standard error; the thread
        // that reads it says what it saw
        let failed = self.errors.recv_timeout(ERRORS_WAIT).unwrap_or(false);
        let status = status.map_or_else(|error| error.to_string(), |status| status.to_string());
        (status, failed)
    }
}

/// Starts the process of a worker and returns its pipes, or nothing if the
/// supervisor has given the worker up meanwhile
fn run(
    mut command: Command,
    process: &Mutex<Process>,
) -> io::Result<Option<(ChildStdin, ChildStdout, ChildStderr)>> {
    let mut child = command.spawn()?;
    let pipes = (child.stdin.take(), child.stdout.take(), child.stderr.take());
    let mut process = locked(process);
    let (Process::Starting, (Some(stdin), Some(stdout), Some(stderr))) = (&*process, pipes) else {
        let _ = child.kill();
        let _ = child.wait();
        return match &*process {
            Process::Starting => Err(io::Error::other("the worker has no pipes")),
            _ => Ok(None),
        };
    };
    RUNNING.store(child.id(), Ordering::SeqCst);
    *process = Process::Running(child);
    Ok(Some((stdin, stdout, stderr)))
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

/// Passes on what the worker writes to standard error, line by line, until
/// that ends. Returns whether an allocation of the worker failed.
fn pass_errors(stderr: ChildStderr) -> bool {
    let mut errors = BufReader::new(stderr);
    let mut failed = false;
    let mut line = Vec::new();
    loop {
        line.clear();
        match (&mut errors)
            .take(MAX_ERROR_LINE)
            .read_until(b'\n', &mut line)
        {
            Ok(0) | Err(_) => return failed,
            Ok(_) => {}
        }
        failed |= line.starts_with(crate::memory::ALLOCATION_FAILED.as_bytes());
        let _ = io::stderr().write_all(&line);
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

/// Reads the resident memory of a process from `/proc`, where there is one
/// (Linux). It counts what the allocator of the worker does not: the stacks.
/// Elsewhere the allocator of the worker is the bound (`crate::memory`).
struct MemoryProbe {
    status: std::path::PathBuf,
}

impl MemoryProbe {
    fn new(process: u32) -> MemoryProbe {
        MemoryProbe {
            status: format!("/proc/{process}/status").into(),
        }
    }

    fn read(&mut self) -> Option<u64> {
        let status = std::fs::read_to_string(&self.status).ok()?;
        resident_of_status(&status)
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
        if cfg!(target_os = "linux") {
            let own = MemoryProbe::new(std::process::id()).read();
            assert!(own.is_some_and(|bytes| bytes > 0), "{own:?}");
        }
    }
}
