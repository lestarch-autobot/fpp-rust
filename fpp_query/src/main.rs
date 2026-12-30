//! `fpp-query` — list the files an FPP autocoder would generate.

// The standard output is written by `fpp_core::output` alone

use fpp_core::output::{FAILED, USAGE, cannot_write, fail};
use fpp_query::{Failed, Output, cli, diag, emit, model};
use std::process::exit;

/// The tool recurses over its input, so it runs on a large stack.
fn main() {
    fpp_core::stack::exit_when_out_of_memory();
    let bounded = || fpp_core::stack::with_depth_bound(run);
    match fpp_core::stack::with_large_stack(bounded) {
        Ok(Ok(())) => (),
        // Refused before the recursion that would be too deep
        Ok(Err(too_deep)) => fail("fpp-query", FAILED, too_deep),
        Err(panic) => std::panic::resume_unwind(panic),
    }
}

fn run() {
    let args = cli::parse();

    // `--json` and `--fields` report the model rather than selecting from it, so
    // they are the only modes that work without rules.
    let reporting = args.json || args.fields.is_some();
    if args.rules.is_none() && !reporting {
        fail_usage("no rules given: pass `--rules <FILE>`");
    }

    // Reading happens before the compiler context is installed, so an unreadable
    // path fails before any compiler state exists.
    let rules = match &args.rules {
        Some(path) => match model::read_one(path) {
            Ok(input) => Some(input),
            Err(message) => fail("fpp-query", FAILED, message),
        },
        None => None,
    };

    // `--fields` is the one mode that is useful with no input at all: it answers
    // from the kind registry, and says so when it needed a node and had none.
    let needs_input = !(args.fields.is_some() && args.files.is_empty());
    if needs_input && args.files.is_empty() {
        fail_usage("no input files given");
    }
    let inputs = if needs_input {
        match model::read(&args.files) {
            Ok(inputs) => inputs,
            Err(message) => fail("fpp-query", FAILED, message),
        }
    } else {
        Vec::new()
    };

    let mut emitter = diag::StderrEmitter::new();
    let mut ctx = fpp_core::CompilerContext::new(&mut emitter);
    let result = fpp_core::run(&mut ctx, || fpp_query::run(&args, rules, inputs));

    match result {
        Ok(Output::Report(text)) => {
            if emitter.has_errors() {
                exit(1);
            }
            write_text(&text);
        }
        Ok(Output::Json(model)) => {
            if emitter.has_errors() {
                exit(1);
            }
            let written =
                fpp_core::output::to_stdout(|out| fpp_query::fields::write_json(&model, out));
            if let Err(e) = written {
                fail("fpp-query", FAILED, cannot_write("the standard output", &e));
            }
        }
        Ok(Output::Paths(text)) => {
            // The file is written even when the model had errors, and before the
            // exit-code decision, because `file(STRINGS)` on a missing file is a
            // hard CMake failure.
            // A missing file turns one diagnosable error into two.
            if let Some(path) = &args.filenames
                && let Err(message) = emit::write(path, &text)
            {
                fail("fpp-query", FAILED, message);
            }
            if emitter.has_errors() {
                exit(1);
            }
            if args.filenames.is_none() {
                write_text(&text);
            }
        }
        Err(Failed::Diagnosed) => {
            // Leave a well-formed (empty) list behind so CMake
            // reports our diagnostic rather than its own read failure.
            if let Some(path) = &args.filenames {
                let _ = emit::write(path, "");
            }
            exit(1);
        }
        Err(Failed::Usage(message)) => fail("fpp-query", USAGE, message),
    }
}

fn fail_usage(message: &str) -> ! {
    fpp_core::error_line!("fpp-query: {message}");
    fpp_core::error_line!("try `fpp-query --help`");
    exit(USAGE)
}

/// Writes `text` to the standard output: a reader that closed the pipe ends
/// the output quietly, any other failure is an error of the tool
fn write_text(text: &str) {
    if let Err(e) = fpp_core::output::text_to_stdout(text) {
        fail("fpp-query", FAILED, cannot_write("the standard output", &e));
    }
}
