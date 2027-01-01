// The standard output is written by `fpp_core::output` alone

mod analysis;
mod config;
mod diagnostics;
mod dispatcher;
mod global_state;
mod handlers;
mod lsp_ext;
mod memory;
mod missing;
mod notification;
mod parent;
mod phases;
mod request;
mod supervisor;
mod transport;
mod uri;
mod util;

mod lsp;
mod progress;
mod vfs;

use tracing::level_filters::LevelFilter;
pub use vfs::*;

use crate::{global_state::GlobalState, util::from_json};
use std::error::Error;

use clap::Parser;
use tracing_subscriber::{Layer, layer::SubscriberExt, util::SubscriberInitExt};

fn setup_stderr_logging(level: tracing_subscriber::filter::LevelFilter) -> anyhow::Result<()> {
    let stderr_layer = tracing_subscriber::fmt::layer().with_writer(std::io::stderr);

    tracing_subscriber::registry()
        .with(
            stderr_layer
                .with_ansi(false)
                .with_target(false)
                .with_file(true)
                .with_line_number(true)
                .with_filter(level),
        )
        .try_init()?;

    Ok(())
}

#[derive(Parser, Debug)]
// The suffix tells editor plugins that this is the fpp-rust build, not the
// upstream fpp-tools server of the same name (see editors/code/src/serverPath.ts).
#[command(version = concat!(env!("CARGO_PKG_VERSION"), " (fpp-rust)"), author)]
struct Args {
    /// Uses stdio as the communication channel (default)
    #[arg(long)]
    stdio: bool,
    /// Use pipes (Windows) or socket files (Linux, Mac) as the communication channel.
    /// The pipe / socket file name is passed as the next arg or with --pipe=
    #[arg(long)]
    pipe: Option<String>,
    /// Uses a socket as the communication channel
    /// The port is passed as next arg or with --port=
    #[arg(long)]
    socket: Option<u16>,
    /// Server logging level
    #[arg(long)]
    log_level: Option<tracing_subscriber::filter::LevelFilter>,
    /// Generate a default `.fpp-lsp` project config in the current directory
    /// (reading `settings.ini` of it or of the nearest directory above) and exit without starting the server.
    #[arg(long)]
    generate_config: bool,
    /// Run the language server proper on standard input and output, without
    /// the supervisor that enforces the time and memory limits. The
    /// supervisor starts its workers this way.
    #[arg(long, hide = true)]
    worker: bool,
    /// (worker) The process identifier of the supervisor: the worker ends
    /// when that is no longer its parent
    #[arg(long, hide = true)]
    parent: Option<u32>,
    /// (worker) The memory limit of the supervisor, in bytes
    #[arg(long, hide = true)]
    memory_limit: Option<u64>,
    /// (worker) Start with the semantic analysis switched off
    #[arg(long, hide = true)]
    no_analysis: bool,
    /// Accept the request `$/fpp/fault`, with which the tests make the
    /// worker hang, grow, panic or exit
    #[arg(long, hide = true)]
    fault_injection: bool,
}

/// The arguments; the help and the version go through the one writer of
/// the developer tools, and a usage error is left to `clap`
fn arguments() -> Args {
    use clap::Parser;
    Args::try_parse().unwrap_or_else(|error| {
        if error.use_stderr() {
            error.exit()
        }
        let text = error.render();
        fpp_core::output::help_and_exit(
            "fpp_lsp_server",
            &text.to_string(),
            &text.ansi().to_string(),
        )
    })
}

fn main() {
    // First, and with the switch of the allocator: a process that starts
    // again for both reasons does so once, and what it says about the
    // switch it says once
    fpp_core::stack::restart_without_backtrace(memory::with_freed_memory_given_back);
    memory::give_freed_memory_back();
    fpp_core::stack::exit_when_out_of_memory();
    // The server refuses input that recurses deeper than the bound of the
    // developer tools: the request or the analysis of it ends with an error
    fpp_core::stack::bound_the_depth_of_this_process();
    // An error ends the server with one line, like the other tools
    if let Err(error) = run(arguments()) {
        fpp_core::error_line!("fpp_lsp_server: {error}");
        std::process::exit(1);
    }
}

fn run(arg: Args) -> Result<(), Box<dyn Error + Sync + Send>> {
    // `--generate-config` is a one-shot command: write a default `.fpp-lsp` into
    // the current directory and exit without starting the language server.
    if arg.generate_config {
        let cwd = std::env::current_dir()?;
        match config::generate_config(&cwd) {
            Ok(path) => {
                fpp_core::output::text_to_stdout(&format!("Wrote {}\n", path.display()))?;
                return Ok(());
            }
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => {
                fpp_core::error_line!("{e}");
                std::process::exit(1);
            }
            Err(e) => return Err(e.into()),
        }
    }

    setup_stderr_logging(arg.log_level.unwrap_or(LevelFilter::OFF))?;

    // Before any thread starts: both act on the threads started after them
    if !arg.worker {
        parent::end_on_signals();
    } else if let Some(supervisor) = arg.parent {
        parent::end_with_parent(supervisor);
    }
    if let (true, Some(memory)) = (arg.worker, arg.memory_limit) {
        supervisor::set_hard_memory_limit(memory);
    }

    // For the tests of the supervisor: a worker that cannot start
    if arg.worker
        && arg.fault_injection
        && std::env::var_os("FPP_LSP_FAULT_NO_WORKER")
            .is_some_and(|file| std::path::Path::new(&file).exists())
    {
        return Err("fault injection: the worker does not start".into());
    }

    let clean = if arg.worker {
        let (sender, receiver, io_threads) = open(&arg)?;
        let connection = lsp_server::Connection { sender, receiver };
        let clean = serve(connection, !arg.no_analysis, arg.fault_injection)?;
        io_threads.join()?;
        clean
    } else {
        let limits = supervisor::Limits::from_environment();
        let options = supervisor::WorkerOptions {
            log_level: arg.log_level.map(|level| level.to_string()),
            analysis: true,
            fault_injection: arg.fault_injection,
            memory: limits.memory,
        };
        let (sender, receiver, io_threads) = open(&arg)?;
        let clean = supervisor::Supervisor::new(limits, options).run(sender, receiver)?;
        // The answers are with the thread that writes them. A client that
        // does not read them does not keep the server
        io_threads.join_within(limits.edit);
        clean
    };
    tracing::info!("shutting down server");
    if !clean {
        // LSP 3.17, "Exit Notification": the exit code is 1 unless the client
        // asked for the shutdown first.
        fpp_core::error_line!("fpp_lsp_server: the connection ended without a shutdown request");
        std::process::exit(1);
    }

    Ok(())
}

/// The language server proper: answers `initialize` and serves the client.
/// Returns false if the connection ended without a `shutdown` request.
fn serve(
    connection: lsp_server::Connection,
    analysis: bool,
    fault_injection: bool,
) -> Result<bool, Box<dyn Error + Sync + Send>> {
    let (initialize_id, initialize_params) = match connection.initialize_start() {
        Ok(it) => it,
        Err(e) => {
            if e.channel_is_disconnected() {
                // The writer thread ends when the connection is gone
                return Err("the connection ended during the initialization".into());
            }
            return Err(e.into());
        }
    };

    tracing::info!("InitializeParams: {}", initialize_params);
    #[allow(deprecated)]
    let lsp_types::InitializeParams {
        capabilities,
        workspace_folders,
        root_uri,
        ..
    } = from_json::<lsp_types::InitializeParams>("InitializeParams", &initialize_params)?;
    // A client that names its folder the older way (`rootUri`)
    let workspace_folders = workspace_folders.or_else(|| {
        let uri = root_uri?;
        let name = uri.path().to_string();
        Some(vec![lsp_types::WorkspaceFolder { uri, name }])
    });

    let client_capabilities = lsp::capabilities::ClientCapabilities::new(capabilities);
    let server_capabilities = lsp::capabilities::server_capabilities(&client_capabilities);

    let initialize_result = lsp_types::InitializeResult {
        capabilities: server_capabilities,
        server_info: Some(lsp_types::ServerInfo {
            name: String::from("fpp"),
            version: Some("1.0.0".to_string()),
        }),
    };

    let initialize_result = serde_json::to_value(initialize_result)?;

    if let Err(e) = connection.initialize_finish(initialize_id, initialize_result) {
        if e.channel_is_disconnected() {
            return Err("the connection ended during the initialization".into());
        }
        return Err(e.into());
    }

    tracing::info!("server is starting up");
    // The parser and the analysis recurse over the model, like the
    // command-line tools, which run on the same stack.
    let clean = fpp_core::stack::with_large_stack(move || {
        GlobalState::run(
            workspace_folders,
            connection,
            client_capabilities,
            analysis,
            fault_injection,
        )
    })
    .unwrap_or_else(|panic| std::panic::resume_unwind(panic));
    Ok(clean)
}

#[cfg(test)]
mod edit_tests;
#[cfg(test)]
mod navigation_sweep_tests;
#[cfg(test)]
mod phases_tests;
#[cfg(test)]
mod planted_error_tests;
#[cfg(test)]
mod protocol_detail_tests;
#[cfg(test)]
mod typing_tests;
#[cfg(test)]
mod unexpanded_template_tests;
#[cfg(test)]
mod unrelated_error_tests;
mod workspace_tests;

/// The connection to the client that the arguments ask for
fn open<M: transport::Outgoing, I: transport::Incoming>(
    arg: &Args,
) -> std::io::Result<transport::Channels<M, I>> {
    if let Some(socket) = arg.socket {
        transport::connect(("localhost", socket))
    } else if let Some(pipe) = &arg.pipe {
        transport::connect(pipe.as_str())
    } else {
        transport::stdio()
    }
}
