//! The FPP command-line tools.
//!
//! Each tool of the reference implementation (`fpp-check`, `fpp-to-cpp`, ...)
//! is a module in [`tools`] and a binary of this crate; the `fpp` binary
//! dispatches to them by sub-command. The command lines, usage text and error
//! output match the reference tools byte for byte. See `ARCHITECTURE.md` at
//! the root of the repository.

pub mod reference_emitter;
pub mod scopt;
pub mod tool;
pub mod tools;
pub mod version;

/// The entry point of a tool binary: run the tool named `name` on the
/// arguments of the process and exit with its status.
pub fn main(name: &str) -> ! {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let status = if name == tools::multi::NAME {
        tools::multi::main(&args)
    } else {
        let tool = tools::find(name).unwrap_or_else(|| panic!("unknown tool {name}"));
        tool.main(&args)
    };
    std::process::exit(status)
}
