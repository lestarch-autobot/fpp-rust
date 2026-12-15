//! The compiler tools print a source line whole, however long, as the
//! reference does: only the developer tools cut it (ninth review of unit
//! F, finding 5; `fpp_errors::snippet`).

use std::process::Command;

#[test]
fn a_compiler_tool_prints_a_long_source_line_whole() {
    let dir = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("long_lines");
    std::fs::create_dir_all(&dir).expect("the directory is made");
    let model = dir.join("long.fpp");
    let line = format!("constant a = {}", "[".repeat(3000));
    std::fs::write(&model, format!("{line}\n")).expect("the model is written");
    let out = Command::new(env!("CARGO_BIN_EXE_fpp-check"))
        .arg(&model)
        .output()
        .expect("fpp-check runs");
    let text = String::from_utf8_lossy(&out.stderr).into_owned();
    assert_eq!(out.status.code(), Some(1));
    let expected = format!(
        "fpp-check\n{}:1.3013\n{line}\n{}^\nerror: ] expected\n",
        model.display(),
        " ".repeat(3012)
    );
    assert_eq!(text, expected);
}
