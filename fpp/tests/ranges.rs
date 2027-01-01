//! The C++ of range types (docs/V4.md). That of the pinned reference does not
//! compile, so this is not a supplemental test: the C++ of `ranges/ranges.fpp`
//! must be that of `ranges/base.fpp`, which has the base types in their place
//! and is the supplemental test `fpp-to-cpp/range_v4_base`.

use std::collections::BTreeMap;
use std::path::Path;
use std::process::Command;

/// The files that `fpp-to-cpp` writes for a model of `ranges`, by name.
fn cpp(model: &str) -> BTreeMap<String, String> {
    let models = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/ranges");
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ranges_{model}"));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("out")).expect("the directory is made");
    for (from, to) in [
        (model, "m.fpp"),
        ("dep.fpp", "dep.fpp"),
        ("fw.fpp", "fw.fpp"),
    ] {
        std::fs::copy(models.join(from), dir.join(to)).expect("the model is copied");
    }
    let dir = std::fs::canonicalize(dir).expect("the directory exists");
    let prefix = dir.to_str().expect("UTF-8");
    let status = Command::new(env!("CARGO_BIN_EXE_fpp-to-cpp"))
        .args(["-i", "dep.fpp,fw.fpp", "-p", prefix, "-d", "out", "m.fpp"])
        .current_dir(&dir)
        .status()
        .expect("fpp-to-cpp runs");
    assert!(status.success());
    std::fs::read_dir(dir.join("out"))
        .expect("the output")
        .map(|entry| {
            let entry = entry.expect("a file");
            let name = entry.file_name().into_string().expect("UTF-8");
            (name, std::fs::read_to_string(entry.path()).expect("UTF-8"))
        })
        .collect()
}

#[test]
fn the_cpp_of_a_range_type_is_that_of_its_base_type() {
    let (ranges, base) = (cpp("ranges.fpp"), cpp("base.fpp"));
    assert_eq!(ranges.len(), 13);
    assert!(ranges.keys().eq(base.keys()));
    for (name, text) in &ranges {
        assert!(*text == base[name], "{name}");
    }
}
