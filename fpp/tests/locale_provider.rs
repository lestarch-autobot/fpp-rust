//! Every compiler tool finds the locale of the process in one place: the
//! entry point of the crate, which installs it (`native_encoding::install`,
//! held by a unit test of the crate) before the tool runs. So a binary must
//! do nothing but call that entry point.

use std::path::Path;

/// The binaries that are no compiler tools and read no model:
/// `fprime-fpp-implementation` prints which implementation of the tools
/// this is, and `fpp-to-json` only that it is no longer supported.
const NOT_TOOLS: [&str; 2] = ["fprime-fpp-implementation", "fpp-to-json"];

#[test]
fn every_compiler_binary_starts_at_the_entry_point_that_installs_the_locale() {
    let binaries = Path::new(env!("CARGO_MANIFEST_DIR")).join("src/bin");
    let mut tools = 0;
    for entry in std::fs::read_dir(binaries).unwrap() {
        let path = entry.unwrap().path();
        let name = path.file_stem().unwrap().to_str().unwrap().to_string();
        let source = std::fs::read_to_string(&path).unwrap();
        let code: Vec<&str> = source
            .lines()
            .map(str::trim)
            .filter(|line| !line.is_empty() && !line.starts_with("//"))
            .collect();
        if NOT_TOOLS.contains(&name.as_str()) {
            assert!(!source.contains("to_upper_case"), "{name}");
            continue;
        }
        let entry = match name.as_str() {
            "fpp" => "fpp::fpp_main()".to_string(),
            name => format!("fpp::tool_main(\"{name}\")"),
        };
        assert_eq!(code, ["fn main() {", entry.as_str(), "}"], "{name}");
        tools += 1;
    }
    // the eleven tools and the binary `fpp` that is each of them
    assert_eq!(tools, 12);
}
