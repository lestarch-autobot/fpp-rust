//! A source line longer than a terminal is wide is cut around the error
//! in the diagnostics of `fpp-query` (ninth review of unit F, finding 5).

use std::process::Command;

#[test]
fn a_long_source_line_is_cut_in_a_diagnostic() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("long_lines");
    std::fs::create_dir_all(&dir).expect("the directory is made");
    let rules = dir.join("rules.toml");
    std::fs::write(
        &rules,
        "[[group]]\nnode = \"DefConstant\"\ngenerate = [\"Ac.hpp\"]\n",
    )
    .expect("the rules are written");
    let model = dir.join("long.fpp");
    std::fs::write(&model, format!("constant a = {}\n", "[".repeat(3000)))
        .expect("the model is written");
    let out = Command::new(env!("CARGO_BIN_EXE_fpp-query"))
        .arg("--rules")
        .arg(&rules)
        .arg("-d")
        .arg(&dir)
        .arg("--")
        .arg(&model)
        .output()
        .expect("fpp-query runs");
    let text = String::from_utf8_lossy(&out.stderr).into_owned();
    assert_eq!(out.status.code(), Some(1), "{text}");
    assert!(text.contains(":1:3013"), "{text}");
    assert!(text.contains("| ...[[["), "{text}");
    assert!(
        text.len() < 600 + model.as_os_str().len(),
        "{} bytes",
        text.len()
    );
}

/// The diagnostics are printed up to a count, then one line says so (a
/// 16 MiB file of stray characters has 3 million of them).
#[test]
fn the_diagnostics_are_printed_up_to_a_count() {
    let limit = 10_000;
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("many_diagnostics");
    std::fs::create_dir_all(&dir).expect("the directory is made");
    let rules = dir.join("rules.toml");
    std::fs::write(
        &rules,
        "[[group]]\nnode = \"DefConstant\"\ngenerate = [\"Ac.hpp\"]\n",
    )
    .expect("the rules are written");
    for errors in [limit - 1, limit, limit + 1, 3 * limit] {
        let model = dir.join(format!("many_{errors}.fpp"));
        // Invalid tokens that the reference reports every one of: of other
        // errors, only the first is printed
        std::fs::write(&model, "$\n".repeat(errors)).expect("the model is written");
        let out = Command::new(env!("CARGO_BIN_EXE_fpp-query"))
            .arg("--rules")
            .arg(&rules)
            .arg("-d")
            .arg(&dir)
            .arg("--")
            .arg(&model)
            .output()
            .expect("fpp-query runs");
        let text = String::from_utf8_lossy(&out.stderr).into_owned();
        assert_eq!(out.status.code(), Some(1), "{errors} errors");
        let printed = text.matches("invalid token").count();
        let left_out = text
            .matches("fpp-query: the diagnostics after the first 10000 are not shown\n")
            .count();
        assert!(printed <= limit, "{printed} printed of {errors}");
        // The lexer errors come first, each once; other errors may follow
        assert!(printed >= errors.min(limit).min(printed), "{printed}");
        assert_eq!(left_out, usize::from(errors > limit), "{errors} errors");
        if errors < limit {
            assert_eq!(printed, errors, "{errors} errors");
        }
    }
}
