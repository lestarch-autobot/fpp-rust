//! Time of `fpp-check` on modules nested in one another (eighth review of
//! the developer tools, findings 1 and 2: what does not finish at the depth
//! bound).
//!
//! Every pass of the analysis keeps the names of the enclosing scopes,
//! innermost first. Entering a scope at the front of a vector moved all of
//! them, so the time was the square of the depth in every pass: 18 s for
//! 20,000 modules. Modules nested four times as deep may take at most 10
//! times as long (16 times if the time were quadratic). The reference has
//! no result in 120 s for 14 modules.
#![cfg(target_os = "linux")]

use std::path::Path;
use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

/// `n` modules, each in the one before, and a use of the constant in the
/// innermost. All have one name, or each its own.
fn modules(distinct: bool, n: usize) -> String {
    let name = |k: usize| match distinct {
        true => format!("M{k}"),
        false => "M".to_string(),
    };
    let open: String = (0..n).map(|k| format!("module {} {{", name(k))).collect();
    let path: String = (0..n).map(|k| format!("{}.", name(k))).collect();
    format!(
        "{open} constant c = 1 {}\nconstant d = {path}c\n",
        "}".repeat(n)
    )
}

/// The time `fpp-check` takes on the model, the best of three runs
fn time(dir: &Path, what: &str, model: &str) -> Duration {
    let limit = Duration::from_secs(60);
    std::fs::write(dir.join("model.fpp"), model).expect("the model is written");
    let mut best = Duration::MAX;
    for _ in 0..3 {
        let start = Instant::now();
        let mut child = Command::new(env!("CARGO_BIN_EXE_fpp-check"))
            .current_dir(dir)
            .arg("model.fpp")
            .stdout(Stdio::null())
            .stderr(Stdio::inherit())
            .spawn()
            .expect("the tool starts");
        let status = loop {
            if let Some(status) = child.try_wait().expect("the tool is waited for") {
                break status;
            }
            if start.elapsed() > limit {
                let _ = child.kill();
                let _ = child.wait();
                panic!("{what}: no result within {limit:?}");
            }
            std::thread::sleep(Duration::from_millis(2));
        };
        assert!(status.success(), "{what}: {status}");
        best = best.min(start.elapsed());
    }
    best
}

#[test]
fn the_time_grows_with_the_depth_and_no_faster() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("nested_modules_growth");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("the directory is created");
    for distinct in [false, true] {
        let (n, factor) = (5_000, 4);
        let small = time(&dir, "5,000 modules", &modules(distinct, n));
        let large = time(&dir, "20,000 modules", &modules(distinct, n * factor));
        // A run shorter than the start of a process says nothing
        let ratio = large.as_secs_f64() / small.as_secs_f64().max(0.02);
        eprintln!(
            "distinct {distinct}: {small:?} at {n}, {large:?} at {}: x{ratio:.1}",
            n * factor
        );
        assert!(
            ratio <= 10.0,
            "distinct {distinct}: {small:?} at {n}, {large:?} at {}: x{ratio:.1} > x10",
            n * factor
        );
    }
}
