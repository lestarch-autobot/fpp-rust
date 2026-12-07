//! The worker process: the language server proper, started by the supervisor

use crossbeam_channel::Sender;
use lsp_server::Message;
use std::io::{self, BufReader};
use std::process::{Child, Command, Stdio};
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
}

/// A message of the worker of `generation`, or the end of its output
pub(crate) struct WorkerEvent {
    pub(crate) generation: u64,
    pub(crate) message: Option<Message>,
}

pub(crate) struct Worker {
    child: Child,
    /// To the thread that writes to the worker. Writing blocks while the
    /// worker does not read, and the supervisor never waits for the worker.
    input: Sender<Message>,
    memory: MemoryProbe,
}

impl Worker {
    pub(crate) fn start(
        options: &WorkerOptions,
        generation: u64,
        events: Sender<WorkerEvent>,
    ) -> io::Result<Worker> {
        let mut command = Command::new(std::env::current_exe()?);
        command.arg("--worker");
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
        let (mut stdin, stdout) = match (child.stdin.take(), child.stdout.take()) {
            (Some(stdin), Some(stdout)) => (stdin, stdout),
            _ => return Err(io::Error::other("the worker has no pipes")),
        };
        let (input, messages) = crossbeam_channel::unbounded::<Message>();
        std::thread::spawn(move || {
            for message in messages {
                if message.write(&mut stdin).is_err() {
                    break;
                }
            }
        });
        std::thread::spawn(move || {
            let mut output = BufReader::new(stdout);
            while let Ok(Some(message)) = Message::read(&mut output) {
                let message = Some(message);
                if events
                    .send(WorkerEvent {
                        generation,
                        message,
                    })
                    .is_err()
                {
                    return;
                }
            }
            let message = None;
            let _ = events.send(WorkerEvent {
                generation,
                message,
            });
        });
        let memory = MemoryProbe::new(child.id());
        Ok(Worker {
            child,
            input,
            memory,
        })
    }

    pub(crate) fn send(&self, message: Message) {
        // The writer has ended with the worker; the supervisor notices
        let _ = self.input.send(message);
    }

    /// The memory the worker holds, in bytes, if the system tells
    pub(crate) fn memory(&mut self) -> Option<u64> {
        self.memory.read()
    }

    /// Waits up to `grace` for the worker to end by itself, then ends it
    pub(crate) fn stop_after(&mut self, grace: Duration) {
        let until = Instant::now() + grace;
        while Instant::now() < until {
            if !matches!(self.child.try_wait(), Ok(None)) {
                return;
            }
            std::thread::sleep(Duration::from_millis(10));
        }
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

impl Drop for Worker {
    fn drop(&mut self) {
        // No worker outlives the supervisor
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
const PS_INTERVAL: Duration = Duration::from_millis(500);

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
