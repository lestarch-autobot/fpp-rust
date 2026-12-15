//! The table of `docs/depth-bound.md` that says what
//! `fpp_core::stack::DEPTH_BOUND` counts for each nestable construct
//! (ninth review of unit F, finding 4). The bound counts levels of
//! recursion, and a construct nested `n` deep takes `k * n + c` of them:
//! this test measures `k` and `c` for every construct of
//! `scripts/depth_shapes.py` and for the three ways into the tools, and
//! fails unless the table is what it measured.
//!
//! `FPP_UPDATE_DEPTH_TABLE=1 cargo test -p fpp --test depth_table` writes
//! the table. `scripts/depth-bound.py` runs every tool at the nesting that
//! the table says is the greatest accepted and at one more.

use std::path::{Path, PathBuf};
use std::process::Command;

use fpp::reference_emitter::ReferenceEmitter;
use fpp::tool::{check, parse_files};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::stack::{DEPTH_BOUND, deepest_since_last_asked, with_large_stack};

const START: &str = "<!-- depth-table: written by fpp/tests/depth_table.rs -->";
const END: &str = "<!-- depth-table: end -->";

/// The nestings measured: three, so that a count that is not `k * n + c`
/// is seen
const NESTINGS: [usize; 3] = [30, 60, 120];

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .expect("the crate is in the repository")
        .to_path_buf()
}

/// The models of `scripts/depth_shapes.py` nested `nesting` deep, by name
fn shapes(nesting: usize) -> Vec<(String, PathBuf)> {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("depth_table_{nesting}"));
    let status = Command::new("python3")
        .arg(root().join("scripts/depth_shapes.py"))
        .arg(nesting.to_string())
        .arg(&dir)
        .status()
        .expect("python3 runs");
    assert!(status.success());
    let names = Command::new("python3")
        .current_dir(root().join("scripts"))
        .args([
            "-c",
            "import depth_shapes; print('\\n'.join(depth_shapes.SHAPES))",
        ])
        .output()
        .expect("python3 runs");
    let names = String::from_utf8(names.stdout).expect("names");
    let paths = names.lines();
    paths
        .map(|name| (name.to_string(), dir.join(format!("{name}.fpp"))))
        .collect()
}

/// The levels of recursion of the parser, and of the analysis if `analyse`
fn compiler_levels(path: &Path, analyse: bool) -> usize {
    let files = vec![path.to_string_lossy().into_owned()];
    let levels = with_large_stack(move || {
        deepest_since_last_asked();
        let mut emitter = ReferenceEmitter::new("depth-table");
        let mut context = fpp_core::CompilerContext::new(&mut emitter);
        // What it reports is not the subject
        let quiet = std::panic::take_hook();
        fpp_core::run(&mut context, || {
            let mut analysis = Analysis::new();
            let _ = parse_files(&files, &[]).is_ok_and(|mut tul| {
                analyse
                    && check(CheckSemantics::tu_list(
                        &mut analysis,
                        fpp_fs::FsReader {},
                        &mut tul,
                    ))
                    .is_ok()
            });
        });
        std::panic::set_hook(quiet);
        deepest_since_last_asked()
    });
    levels.expect("the stack is made")
}

/// The levels of recursion of `fpp-format`
fn format_levels(path: &Path) -> usize {
    let text = std::fs::read_to_string(path).expect("the model is read");
    let levels = with_large_stack(move || {
        deepest_since_last_asked();
        let _ = fpp_format::format_text(
            &text,
            fpp_lsp_parser::TopEntryPoint::Module,
            fpp_format::FormatOptions::default(),
        );
        deepest_since_last_asked()
    });
    levels.expect("the stack is made")
}

/// `k` and `c` of `levels = k * nesting + c`
fn line(name: &str, levels: [usize; 3]) -> (usize, i64) {
    let [a, b, c] = levels;
    let k = (b - a) / (NESTINGS[1] - NESTINGS[0]);
    let rest = a as i64 - (k * NESTINGS[0]) as i64;
    for (nesting, levels) in NESTINGS.into_iter().zip([a, b, c]) {
        assert_eq!(
            (k * nesting) as i64 + rest,
            levels as i64,
            "{name}: {levels} levels at a nesting of {nesting} is not {k} * n + {rest}"
        );
    }
    (k, rest)
}

/// The cell of the table: the levels of a nesting of n, and the greatest
/// nesting whose levels are within the bound
fn cell((k, rest): (usize, i64)) -> String {
    let levels = match (k, rest) {
        (0, rest) => return format!("{rest} | no bound"),
        (1, 0) => "n".to_string(),
        (1, rest) => format!("n + {rest}"),
        (k, 0) => format!("{k} n"),
        (k, rest) => format!("{k} n + {rest}"),
    };
    let greatest = (DEPTH_BOUND as i64 - rest) / k as i64;
    format!("{levels} | {greatest}").replace("+ -", "- ")
}

fn table() -> String {
    let models = NESTINGS.map(shapes);
    let mut table = String::from(
        "| Construct | Parser: levels | accepts n up to | Parser and analysis: levels | accepts n up to | `fpp-format`: levels | accepts n up to |\n\
         | --- | --- | --- | --- | --- | --- | --- |\n",
    );
    for (index, (name, _)) in models[0].iter().enumerate() {
        let measure = |levels: &dyn Fn(&Path) -> usize| {
            line(name, [0, 1, 2].map(|at| levels(&models[at][index].1)))
        };
        let parser = measure(&|path| compiler_levels(path, false));
        let analysis = measure(&|path| compiler_levels(path, true));
        let format = measure(&format_levels);
        table += &format!(
            "| `{name}` | {} | {} | {} |\n",
            cell(parser),
            cell(analysis),
            cell(format)
        );
    }
    table
}

#[test]
fn the_table_of_the_depth_bound_is_what_is_measured() {
    let path = root().join("docs/depth-bound.md");
    let document = std::fs::read_to_string(&path).expect("the document is read");
    let start = document.find(START).expect("the table starts") + START.len();
    let end = document.find(END).expect("the table ends");
    let measured = format!("\n{}", table());
    if std::env::var_os("FPP_UPDATE_DEPTH_TABLE").is_some() {
        let updated = format!("{}{measured}{}", &document[..start], &document[end..]);
        std::fs::write(&path, updated).expect("the document is written");
        return;
    }
    assert_eq!(
        &document[start..end],
        measured,
        "docs/depth-bound.md: run with FPP_UPDATE_DEPTH_TABLE=1 and review the change"
    );
}
