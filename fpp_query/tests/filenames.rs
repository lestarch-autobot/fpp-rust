//! `fpp-filenames`'s test suite.
//!
//! The models in `tests/filenames/*.fpp` and the reference outputs
//! `include*.ref.txt` and `ok*.ref.txt` are copied verbatim from the Scala
//! compiler's `compiler/tools/fpp-filenames/test`, and the cases below mirror
//! that suite's `run` script one for one; `references_are_upstream` holds the
//! copies to the reference.
//!
//! The exception is a model with a template expansion (`template.fpp`). There
//! `fpp-filenames` omits the files of the definitions an expansion contributes,
//! although `fpp-to-cpp` writes them. The presets list what `fpp-to-cpp` writes,
//! so the expected names of those cases are this crate's own, in
//! `expansion*.ref.txt`: names that the reference suite does not use.
//!
//! `duplicate_*.ref.txt` is what the Scala `fpp-filenames` writes to the standard
//! error for `duplicate_*.fpp`, without the directory of the model; most of the
//! models are reference tests of other tools.
//!
//! `FPP_UPDATE_REF=1 cargo test -p fpp_query --test filenames` rewrites the
//! references, but for those of the duplicates.

use pretty_assertions::assert_eq;
use std::path::PathBuf;
use std::process::Command;
use std::{env, fs};

fn bin() -> &'static str {
    env!("CARGO_BIN_EXE_fpp-query")
}

fn dir() -> PathBuf {
    let mut path = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    path.push("tests");
    path.push("filenames");
    path
}

/// The `fpp-filenames` modes, as the presets that reproduce each one. Upstream
/// spells these as flags; here each is a rules file.
#[derive(Clone, Copy)]
enum Mode {
    /// No flags: the autocode files.
    Autocode,
    /// The autocode files again, from the *expanded* model. Shares every reference
    /// with [`Mode::Autocode`], which is the point: hand-encoding the synthesized
    /// `State` enum and expanding the model to contain it must agree exactly, or one
    /// of the two spellings is wrong about what `fpp-to-cpp` writes.
    AutocodeExpanded,
    /// `-t`: the implementation template for a component.
    Template,
    /// `-u`: the unit-test base classes.
    Test,
    /// `-u -a`: ...plus the auto-generated test helpers.
    TestAutoHelpers,
    /// `-u -t`: the unit-test template. Helpers are included here, because
    /// upstream emits them when `-a` is *off*.
    TestTemplate,
    /// `-u -t -a`: the unit-test template without the helpers.
    TestTemplateAutoHelpers,
}

impl Mode {
    fn preset(self) -> PathBuf {
        let name = match self {
            Mode::Autocode => "autocode",
            Mode::AutocodeExpanded => "autocode-expanded",
            Mode::Template => "template",
            Mode::Test => "test",
            Mode::TestAutoHelpers => "test-auto-helpers",
            Mode::TestTemplate => "test-template",
            Mode::TestTemplateAutoHelpers => "test-template-auto-helpers",
        };
        let mut path = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
        path.push("presets");
        path.push(format!("{name}.toml"));
        path
    }
}

/// Run `<input>.fpp` in `mode` and return the bare generated filenames, one per
/// line — upstream's output format.
///
/// Stripping the `-d` directory is this suite's `remove_path_prefix`: upstream
/// writes relative names and resolves them against its output directory, while this
/// tool writes the absolute paths CMake needs.
fn generate(mode: Mode, input: &str) -> String {
    let dir = dir();
    let out = query(mode, input);
    assert!(
        out.status.success(),
        "{input}.fpp failed: {:?}\n{}",
        out.status,
        String::from_utf8_lossy(&out.stderr)
    );
    let prefix = format!("{}/", dir.display());
    String::from_utf8_lossy(&out.stdout)
        .lines()
        .map(|line| {
            line.strip_prefix(&prefix)
                .unwrap_or_else(|| panic!("{line} is not under the output directory"))
        })
        .fold(String::new(), |mut acc, name| {
            acc.push_str(name);
            acc.push('\n');
            acc
        })
}

/// The run of `<input>.fpp` in `mode`
fn query(mode: Mode, input: &str) -> std::process::Output {
    Command::new(bin())
        .arg("-d")
        .arg(dir())
        .arg("--rules")
        .arg(mode.preset())
        .arg("--")
        .arg(dir().join(format!("{input}.fpp")))
        .output()
        .expect("failed to run fpp-query")
}

/// Compare `<input>.fpp` in `mode` against the reference the case owns.
fn run_test(mode: Mode, input: &str, reference: &str) {
    let output = generate(mode, input);
    let ref_file = dir().join(format!("{reference}.ref.txt"));
    if env::var("FPP_UPDATE_REF").is_ok() {
        fs::write(&ref_file, output).expect("failed to write ref.txt");
        return;
    }
    let expected = fs::read_to_string(&ref_file)
        .unwrap_or_else(|e| panic!("failed to read {}: {e}", ref_file.display()));
    assert_eq!(expected, output);
}

// `include.fpp` is `include "ok.fpp"`, so every mode must produce exactly what
// `ok.fpp` does: a textual splice contributes filenames like anything else.

#[test]
fn include() {
    run_test(Mode::Autocode, "include", "include");
}

#[test]
fn include_template() {
    run_test(Mode::Template, "include", "include_template");
}

#[test]
fn include_test() {
    run_test(Mode::Test, "include", "include_test");
}

#[test]
fn include_test_auto_helpers() {
    run_test(
        Mode::TestAutoHelpers,
        "include",
        "include_test_auto_helpers",
    );
}

#[test]
fn include_test_template() {
    run_test(Mode::TestTemplate, "include", "include_test_template");
}

#[test]
fn include_test_template_auto_helpers() {
    run_test(
        Mode::TestTemplateAutoHelpers,
        "include",
        "include_test_template_auto_helpers",
    );
}

#[test]
fn ok() {
    run_test(Mode::Autocode, "ok", "ok");
}

// The expanded model reaches the same reference. `ok.fpp` covers all three shapes
// that matters for: an external `state machine SM1` (no enum), a module-level
// `state machine SM2` (`SM2_StateEnumAc.*`), and one nested in a component
// (`C_SM_StateEnumAc.*`).

#[test]
fn ok_expanded() {
    run_test(Mode::AutocodeExpanded, "ok", "ok");
}

#[test]
fn include_expanded() {
    run_test(Mode::AutocodeExpanded, "include", "include");
}

#[test]
fn ok_template() {
    run_test(Mode::Template, "ok", "ok_template");
}

#[test]
fn ok_test() {
    run_test(Mode::Test, "ok", "ok_test");
}

#[test]
fn ok_test_auto_helpers() {
    run_test(Mode::TestAutoHelpers, "ok", "ok_test_auto_helpers");
}

#[test]
fn ok_test_template() {
    run_test(Mode::TestTemplate, "ok", "ok_test_template");
}

#[test]
fn ok_test_template_auto_helpers() {
    run_test(
        Mode::TestTemplateAutoHelpers,
        "ok",
        "ok_test_template_auto_helpers",
    );
}

// `template.fpp` uses a module template; `template_hand.fpp` writes the expansion
// out by hand. The two models must yield the same file names, so both are held to
// the same reference: if the names an expansion contributes were dropped, updating
// the reference could not hide it.

#[test]
fn template() {
    run_test(Mode::Autocode, "template", "expansion");
}

#[test]
fn template_hand() {
    run_test(Mode::Autocode, "template_hand", "expansion");
}

#[test]
fn template_expanded() {
    run_test(Mode::AutocodeExpanded, "template", "expansion");
}

#[test]
fn template_template() {
    run_test(Mode::Template, "template", "expansion_template");
}

#[test]
fn template_hand_template() {
    run_test(Mode::Template, "template_hand", "expansion_template");
}

#[test]
fn template_test() {
    run_test(Mode::Test, "template", "expansion_test");
}

#[test]
fn template_hand_test() {
    run_test(Mode::Test, "template_hand", "expansion_test");
}

/// What an error about a duplicate says: the file, and the line and column of
/// the definition refused and of the one that generates the file already
#[derive(Debug, PartialEq)]
struct Duplicate {
    file: String,
    at: Vec<(usize, usize)>,
}

/// The [`Duplicate`] of the text `error`, where a location is `<model><mark>`,
/// the line, `separator` and the column
fn duplicate(error: &str, model: &str, mark: char, separator: char) -> Duplicate {
    let file = (error.lines())
        .find_map(|line| line.split_once("duplicate C++ file "))
        .unwrap_or_else(|| panic!("no duplicate in {error}"));
    let at = error
        .lines()
        .filter_map(|line| line.split_once(&format!("{model}{mark}")))
        .map(|(_, place)| {
            let (line, column) = place.split_once(separator).expect("a line and a column");
            (
                line.parse().expect("a line"),
                column.parse().expect("a column"),
            )
        })
        .take(2)
        .collect();
    Duplicate {
        file: file.1.to_string(),
        at,
    }
}

/// A model that `fpp-filenames` refuses because two definitions generate one
/// file is refused, for the same file at the same places, and nothing is listed.
#[test]
fn a_duplicate_file_is_refused_as_by_fpp_filenames() {
    let shadowed = "duplicate_shadowed_ok";
    for (mode, input, reference) in [
        (Mode::Autocode, "duplicate_array", ""),
        (Mode::AutocodeExpanded, "duplicate_array", ""),
        (Mode::Autocode, "duplicate_port", ""),
        (Mode::Autocode, "duplicate_default_ok", ""),
        (Mode::AutocodeExpanded, "duplicate_default_ok", ""),
        (Mode::Autocode, "duplicate_dictionary", ""),
        (Mode::Autocode, shadowed, ""),
        (Mode::Template, shadowed, "_template"),
        (Mode::Test, shadowed, "_test"),
        (Mode::TestAutoHelpers, shadowed, "_test_auto_helpers"),
        (Mode::TestTemplate, shadowed, "_test_template"),
        (
            Mode::TestTemplateAutoHelpers,
            shadowed,
            "_test_template_auto_helpers",
        ),
    ] {
        let model = format!("{input}.fpp");
        let expected = fs::read_to_string(dir().join(format!("{input}{reference}.ref.txt")))
            .expect("the reference is readable");
        let expected = duplicate(&expected, &model, ':', '.');
        assert_eq!(expected.at.len(), 2, "{input}{reference}");

        let out = query(mode, input);
        assert_eq!(out.status.code(), Some(1), "{input}{reference}");
        assert!(out.stdout.is_empty(), "{input}{reference}");
        let error = String::from_utf8_lossy(&out.stderr);
        assert_eq!(duplicate(&error, &model, ':', ':'), expected, "{error}");
    }
}

/// Every expected output that has the name of a reference file is that file,
/// unchanged. Skipped when the reference submodule is not checked out.
#[test]
fn references_are_upstream() {
    let mut upstream = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    upstream.push("../reference/fpp/compiler/tools/fpp-filenames/test");
    if !upstream.is_dir() {
        return;
    }
    let mut compared = 0;
    for entry in fs::read_dir(dir()).expect("the test directory is readable") {
        let path = entry.expect("the test directory is readable").path();
        let name = path.file_name().expect("an entry has a name");
        if path.extension().is_some_and(|e| e == "txt") {
            let name_text = name.to_string_lossy();
            if name_text.starts_with("duplicate") {
                continue;
            }
            let expansion = name_text.starts_with("expansion");
            let reference = fs::read(upstream.join(name));
            assert_eq!(expansion, reference.is_err(), "{}", path.display());
            if let Ok(reference) = reference {
                assert_eq!(
                    reference,
                    fs::read(&path).expect("readable"),
                    "{}",
                    path.display()
                );
                compared += 1;
            }
        }
    }
    assert_eq!(compared, 12);
}
