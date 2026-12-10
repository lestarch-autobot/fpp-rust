//! One executable for every tool (feature `multicall`, used by the wheel).
//!
//! The wheel of the nasa/fpp tools holds one executable and a launcher per
//! tool. A wheel cannot hold links, so with this feature every `fpp-<tool>`
//! binary is a launcher of a few hundred kilobytes that replaces itself with
//! the `fpp` executable next to it, passing its own name as the name of the
//! process; `fpp` then runs the tool of that name. Without the feature every
//! binary holds the tools, and none depends on a file next to it.

use std::ffi::OsString;
use std::os::unix::process::CommandExt;
use std::path::Path;
use std::process::Command;

use crate::tools;

/// Replace this process with the `fpp` executable in the directory of this
/// one, started under the name `name` with the arguments of this process.
pub fn run_fpp_as(name: &str) -> ! {
    let fpp = match std::env::current_exe() {
        Ok(launcher) => launcher.with_file_name(tools::multi::NAME),
        Err(error) => fail(name, &format!("cannot locate the executable: {error}")),
    };
    let mut command = Command::new(&fpp);
    command.arg0(name).args(std::env::args_os().skip(1));
    // The runtime of this process has opened the null device in place of a
    // closed standard input, so `fpp` cannot see that it was closed
    if crate::tool::stdin_was_closed() {
        command.env(crate::tool::LAUNCHER_STDIN_CLOSED, "1");
    }
    let error = command.exec();
    fail(
        name,
        &format!(
            "cannot run {}: {error}; reinstall fprime-fpp",
            fpp.display()
        ),
    )
}

fn fail(name: &str, message: &str) -> ! {
    eprintln!("{name}\nerror: {message}");
    std::process::exit(1)
}

/// The tool whose name this process was started under, if it is one.
pub fn tool_of_this_process() -> Option<&'static str> {
    let started_as: OsString = std::env::args_os().next()?;
    let name = Path::new(&started_as).file_name()?.to_str()?;
    tools::find(name).map(|tool| tool.name)
}
