//! `fpp-query` runs no analysis, whatever its rules: it selects nodes of
//! the syntax tree. So it resolves no topology import, and the bound of
//! the developer tools on the length of a chain of imports
//! (`fpp_core::stack::IMPORT_CHAIN_BOUND`) does not apply to it (ninth
//! review of unit F, findings 2 and 3). The rules here are the ones that
//! read the most of a topology: the preset of the autocoder, which selects
//! deployment topologies, and a group that selects the topologies with an
//! import.

use std::process::Command;

fn chain(links: usize) -> String {
    let mut text = String::new();
    for i in 0..links {
        text.push_str(&format!("topology T{i} {{ import T{} }}\n", i + 1));
    }
    text.push_str(&format!("topology T{links} {{}}\n"));
    text
}

#[test]
fn a_chain_of_imports_beyond_the_bound_of_the_analysis_is_queried() {
    let links = fpp_core::stack::IMPORT_CHAIN_BOUND + 1;
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("import_chain");
    std::fs::create_dir_all(&dir).expect("the directory is made");
    let model = dir.join("chain.fpp");
    std::fs::write(&model, chain(links)).expect("the model is written");
    let rules = dir.join("rules.toml");
    std::fs::write(
        &rules,
        "[[group]]\nnode = \"DefTopology\"\nwhere = 'len($.members) == 1'\ngenerate = [\"TopologyAc.hpp\"]\n",
    )
    .expect("the rules are written");
    let preset = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("presets/autocode.toml");
    for (rules, files) in [(&rules, links), (&preset, 0)] {
        let started = std::time::Instant::now();
        let out = Command::new(env!("CARGO_BIN_EXE_fpp-query"))
            .arg("--rules")
            .arg(rules)
            .arg("-d")
            .arg(&dir)
            .arg("--")
            .arg(&model)
            .output()
            .expect("fpp-query runs");
        let errors = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(0), "{errors}");
        assert!(!errors.contains("not processed"), "{errors}");
        let lines = String::from_utf8_lossy(&out.stdout).lines().count();
        assert_eq!(lines, files, "{}", rules.display());
        eprintln!(
            "{}: {lines} files in {:?}",
            rules.display(),
            started.elapsed()
        );
    }
}
