//! Support for the unit tests of the generators: analyze a model given as
//! text, or run the autocode writer on it and return the files it writes.

use crate::cpp_writer;
use crate::cpp_writer_state::CppWriterState;
use fpp_analysis::semantics::{Symbol, SymbolInterface};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::SourceFile;
use std::collections::BTreeMap;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};

/// The files that `fpp-to-cpp` writes for the model `source`, by name.
///
/// Panics if the model is not valid or a file cannot be written.
pub(crate) fn generate(source: &str) -> BTreeMap<String, String> {
    static COUNT: AtomicUsize = AtomicUsize::new(0);
    let dir = std::env::temp_dir().join(format!(
        "fpp_cpp_writer-test-{}-{}",
        std::process::id(),
        COUNT.fetch_add(1, Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).expect("the directory of the test can be created");

    let diagnostics = Diagnostics::default();
    let mut context =
        fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(diagnostics.clone()));
    let result = fpp_core::run(&mut context, || {
        let source = SourceFile::new("model.fpp", source.to_string());
        let mut tu = fpp_parser::parse(source, |parser| parser.trans_unit(), None);
        let mut analysis = Analysis::new();
        let tul = std::slice::from_mut(&mut tu);
        let flow = CheckSemantics::tu_list(&mut analysis, fpp_fs::FsReader {}, tul);
        assert_eq!(diagnostics.text(), "", "the model is valid");
        assert!(flow.is_continue(), "the model is valid");
        let mut state = CppWriterState::new(&mut analysis);
        state.dir = dir.to_string_lossy().into_owned();
        state.guard_prefix = Some("TEST".to_string());
        cpp_writer::autocode_tu_list(&mut state, tul)
    });
    result.expect("the files can be written");

    let files = std::fs::read_dir(&dir)
        .expect("the directory of the test can be read")
        .map(|entry| {
            let entry = entry.expect("the directory of the test can be read");
            let content = std::fs::read_to_string(entry.path()).expect("the file is text");
            (entry.file_name().to_string_lossy().into_owned(), content)
        })
        .collect();
    std::fs::remove_dir_all(&dir).expect("the directory of the test can be removed");
    files
}

/// The text of the diagnostics reported so far, shared with the emitter.
#[derive(Clone, Default)]
struct Diagnostics(Arc<Mutex<Vec<u8>>>);

impl Diagnostics {
    fn text(&self) -> String {
        String::from_utf8_lossy(&self.0.lock().expect("no test panicked")).into_owned()
    }
}

impl std::io::Write for Diagnostics {
    fn write(&mut self, data: &[u8]) -> std::io::Result<usize> {
        self.0.lock().expect("no test panicked").extend(data);
        Ok(data.len())
    }

    fn flush(&mut self) -> std::io::Result<()> {
        Ok(())
    }
}

/// Assert that `file` has the lines of `expected`, in sequence, ignoring
/// indentation.
pub(crate) fn assert_has_lines(file: &str, expected: &str) {
    let lines: Vec<&str> = file.lines().map(str::trim).collect();
    let expected: Vec<&str> = expected.lines().map(str::trim).collect();
    assert!(
        lines
            .windows(expected.len())
            .any(|window| window == expected),
        "these lines:\n{}\nare not in:\n{file}",
        expected.join("\n")
    );
}

/// Analyzes `src` and hands the analysis to `f`. Panics if the model has an
/// error.
pub(crate) fn with_analysis(src: &str, f: impl FnOnce(&mut Analysis)) {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("test.fpp", src.to_string());
        let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        let _ =
            CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, std::slice::from_mut(&mut ast));
        f(&mut a);
    });
    let output = String::from_utf8(diagnostics).expect("diagnostics are UTF-8");
    assert_eq!(output, "", "the model has no error");
}

/// The symbol with the given unqualified name for which `select` holds.
pub(crate) fn find_symbol(a: &Analysis, name: &str, select: impl Fn(&Symbol) -> bool) -> Symbol {
    a.symbol_map
        .values()
        .find(|symbol| select(symbol) && symbol.name().data == name)
        .unwrap_or_else(|| panic!("the model defines {name}"))
        .clone()
}
