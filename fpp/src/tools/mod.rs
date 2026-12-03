//! The command-line tools, one module per tool.
//!
//! Each module defines `TOOL`: the name, the command-line specification
//! (mirroring the scopt specification of the reference tool, in the same
//! order) and the `run` function.

pub mod check;
pub mod depend;
pub mod filenames;
pub mod from_xml;
pub mod locate_defs;
pub mod locate_uses;
pub mod multi;
pub mod syntax;
pub mod to_cpp;
pub mod to_dict;
pub mod to_fpp;
pub mod to_layout;

use crate::tool::Tool;

/// Every tool, in the order of the reference `tools.txt`.
pub const TOOLS: [Tool; 11] = [
    check::TOOL,
    depend::TOOL,
    filenames::TOOL,
    from_xml::TOOL,
    locate_defs::TOOL,
    locate_uses::TOOL,
    syntax::TOOL,
    to_cpp::TOOL,
    to_dict::TOOL,
    to_fpp::TOOL,
    to_layout::TOOL,
];

/// Find a tool by the name of its executable, e.g. `fpp-check`.
pub fn find(name: &str) -> Option<Tool> {
    TOOLS.into_iter().find(|tool| tool.name == name)
}

/// The help text of the `--help` option of every tool.
const HELP: &str = "print this message and exit";
/// The value name of options that take a comma-separated list of files.
const FILE_LIST: &str = "<file1>,<file2>...";

#[cfg(test)]
mod tests {
    use super::*;

    /// Every tool has a binary, and the multi-tool lists it.
    #[test]
    fn tools_are_registered() {
        for tool in TOOLS {
            let command = tool.name.strip_prefix("fpp-").expect("tool name");
            assert!(multi::COMMANDS.contains(&command), "{command}");
            let binary = format!("src/bin/{}.rs", tool.name);
            assert!(
                std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
                    .join(&binary)
                    .exists(),
                "{binary}"
            );
        }
        assert_eq!(multi::COMMANDS.len(), TOOLS.len());
    }
}
