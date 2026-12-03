//! `fpp`: the multi-tool, which runs `fpp-<command>` as `fpp <command>`.

use crate::scopt::{Parsed, Parser};

/// The name of the multi-tool executable.
pub const NAME: &str = "fpp";

/// The sub-commands, in the order of the usage text.
pub const COMMANDS: [&str; 11] = [
    "check",
    "depend",
    "filenames",
    "from-xml",
    "locate-defs",
    "locate-uses",
    "syntax",
    "to-cpp",
    "to-dict",
    "to-fpp",
    "to-layout",
];

const COMMAND_NOTE: &str = "FPP Commands:

check       performs semantic checking of FPP models
depend      computes dependencies for FPP source files
filenames   writes out the names of C++ files generated from FPP source files
from-xml    parses older F Prime XML files and converts them to FPP files
locate-defs parses FPP source files and reports the locations of symbol definitions
locate-uses parses FPP source files and reports the locations of symbols used in the files
syntax      parses FPP source files into an abstract syntax tree (AST) and optionally writes out the AST
to-cpp      parses FPP models, performs semantic checking on them, and writes out C++ files
to-dict     writes JSON dictionaries corresponding to F Prime topologies
to-fpp      parses FPP source files optionally expands source and writes out FPP source files
to-layout   writes layout text files for connection graphs within F Prime topologies
";

fn spec() -> Parser {
    Parser::new(NAME, crate::version::version())
        .note(COMMAND_NOTE)
        .help('h', "help", "print this message and exit")
        .version('v', "version", "print version and exit")
        .validated_argument("COMMAND", |command| {
            if COMMANDS.contains(&command) {
                Ok(())
            } else {
                Err(format!("invalid fpp command '{command}'"))
            }
        })
        .note("\nRun 'fpp COMMAND --help' for more information on a command.\n")
}

/// Run the multi-tool on the command-line arguments `args` and return the
/// exit status.
///
/// As in the reference tool, only the first argument belongs to `fpp` itself;
/// the remaining arguments go to the sub-command.
pub fn main(args: &[String]) -> i32 {
    let (own, rest) = args.split_at(args.len().min(1));
    match spec().parse(own) {
        Parsed::Exit(status) => status,
        Parsed::Matches(matches) => {
            let command = &matches.arguments()[0];
            match super::find(&format!("fpp-{command}")) {
                Some(tool) => tool.main(rest),
                None => {
                    let error = format!("{NAME}\nerror: no tool for command {command}\n");
                    crate::output::write_stderr(&error);
                    1
                }
            }
        }
    }
}
