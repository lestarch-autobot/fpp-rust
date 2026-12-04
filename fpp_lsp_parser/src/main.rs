use std::io::{self, Read, Write};
use std::process::ExitCode;

use fpp_lsp_parser::{TopEntryPoint, parse};

const USAGE: &str = "\
Usage: fpp_lsp_parser [--entry <entrypoint>]

Reads FPP source from stdin and writes the concrete syntax tree to stdout.

Options:
  --entry <entrypoint>   Parsing entrypoint. One of:
                           module (default), component, topology,
                           tlm-packet, tlm-packet-set, state-machine,
                           state
  -h, --help             Print this help message
";

fn run() -> Result<(), String> {
    let mut entry = TopEntryPoint::Module;

    let mut args = std::env::args().skip(1);
    while let Some(arg) = args.next() {
        match arg.as_str() {
            "-h" | "--help" => {
                print!("{USAGE}");
                return Ok(());
            }
            "--entry" => {
                let name = args
                    .next()
                    .ok_or_else(|| "--entry requires an argument".to_string())?;
                entry = TopEntryPoint::from_name(&name)
                    .ok_or_else(|| format!("unknown entrypoint: {name}"))?;
            }
            other => {
                return Err(format!("unexpected argument: {other}"));
            }
        }
    }

    let mut src = String::new();
    io::stdin()
        .read_to_string(&mut src)
        .map_err(|e| format!("failed to read stdin: {e}"))?;

    let out = parse(&src, entry);
    // Written as it is formatted: the dump of a deep tree is far larger than
    // the tree (the indentation grows with the depth).
    let mut stdout = io::BufWriter::new(io::stdout().lock());
    out.write_debug_dump(&mut stdout)
        .and_then(|()| stdout.flush())
        .map_err(|e| format!("failed to write the tree: {e}"))?;

    Ok(())
}

fn main() -> ExitCode {
    // The parser and the dump recurse over the input
    let result = match fpp_core::stack::with_large_stack(run) {
        Ok(result) => result,
        Err(panic) => std::panic::resume_unwind(panic),
    };
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            let _ = writeln!(io::stderr(), "error: {err}");
            let _ = write!(io::stderr(), "{USAGE}");
            ExitCode::FAILURE
        }
    }
}
