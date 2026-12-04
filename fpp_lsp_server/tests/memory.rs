//! The memory of the server is bounded under edits (finding 2 of the external
//! review of unit F; the reviewer's `leak.py`, `leak2.py` and `leak3.py`).
#![cfg(target_os = "linux")]

mod support;

use support::{Client, Workspace};

/// A model that is large enough for a leak per analysis to show.
fn model() -> String {
    let mut text = String::new();
    for i in 0..200 {
        text.push_str(&format!(
            "module M{i} {{\n  constant c = {i}\n  enum E {{ A, B, C }}\n  \
             struct S {{ x: U32, y: [3] F64, e: E }}\n  array A = [4] S\n  \
             port P(a: A, ref s: S)\n  passive component C {{\n    sync input port p: P\n    \
             event Ev(a: U32) severity activity high format \"{{}}\"\n    \
             telemetry T: A\n    event port eventOut\n    text event port textEventOut\n    \
             time get port timeGetOut\n    telemetry port tlmOut\n  }}\n}}\n"
        ));
    }
    text
}

/// Edit `rounds` times, letting the analysis run after each edit, and return
/// the resident set size in kB.
fn edit(
    client: &mut Client,
    uri: &str,
    version: &mut u64,
    rounds: u64,
    text: impl Fn(u64) -> String,
) -> u64 {
    for i in 0..rounds {
        *version += 1;
        client.change(uri, *version, &text(i));
        client.diagnostics(uri);
    }
    client.rss_kb().expect("resident set size")
}

fn assert_bounded(name: &str, text: impl Fn(u64) -> String + Copy) {
    let model = model();
    let workspace = Workspace::new(name, &[("big.fpp", &model), ("a.fpp", "constant a = 1\n")]);
    let uri = workspace.uri("a.fpp");
    let mut client = Client::start(&workspace);
    client.open(&uri, "constant a = 1\n");
    let mut version = 1;
    // The allocator and the caches settle during the first edits
    let warm = edit(&mut client, &uri, &mut version, 20, text);
    let end = edit(&mut client, &uri, &mut version, 100, text);
    // 100 analyses of this model leaked more than 100 MB before the fix
    assert!(
        end < warm + 16 * 1024,
        "resident set grew from {warm} kB to {end} kB in 100 edits"
    );
    client.stop();
}

/// The same two texts in turn (`leak3.py`).
#[test]
fn alternating_edits() {
    assert_bounded("memory_alternating", |i| {
        if i % 2 == 0 {
            "constant a = 1\n".to_string()
        } else {
            "constant a = 1\nconstant zz = nosuch\n".to_string()
        }
    });
}

/// A different invalid declaration on every edit (`leak2.py`).
#[test]
fn distinct_invalid_edits() {
    assert_bounded("memory_distinct", |i| {
        format!("constant a = 1\nconstant b{i} = nosuch{i} +\nstruct S{i} {{ x: Missing{i} }}\n")
    });
}
