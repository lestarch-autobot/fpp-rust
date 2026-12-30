//! What `fpp-format` does with the files it is given: `--check` tells a file
//! that is not formatted and writes nothing, and `--recursive-includes`
//! formats the included files too (review of area 4, finding 5).

use std::path::PathBuf;
use std::process::{Command, Output};

struct Directory(PathBuf);

impl Directory {
    fn new(name: &str) -> Directory {
        let path = PathBuf::from(env!("CARGO_TARGET_TMPDIR"))
            .join(format!("fpp_format_files_{}_{name}", std::process::id()));
        let _ = std::fs::remove_dir_all(&path);
        std::fs::create_dir_all(&path).unwrap();
        Directory(path)
    }

    fn write(&self, name: &str, text: &str) {
        std::fs::write(self.0.join(name), text).unwrap();
    }

    fn read(&self, name: &str) -> String {
        std::fs::read_to_string(self.0.join(name)).unwrap()
    }

    fn format(&self, arguments: &[&str]) -> Output {
        Command::new(env!("CARGO_BIN_EXE_fpp-format"))
            .args(arguments)
            .current_dir(&self.0)
            .output()
            .unwrap()
    }
}

impl Drop for Directory {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

#[test]
fn check_tells_a_file_that_is_not_formatted_and_writes_nothing() {
    let directory = Directory::new("check");
    directory.write("bad.fpp", "constant   a = 1\n");
    directory.write("good.fpp", "constant a = 1\n");

    let output = directory.format(&["--check", "good.fpp"]);
    assert_eq!(output.status.code(), Some(0));
    assert_eq!(
        String::from_utf8_lossy(&output.stderr),
        "good.fpp: already formatted\n"
    );

    let output = directory.format(&["--check", "good.fpp", "bad.fpp"]);
    assert_eq!(output.status.code(), Some(1));
    assert_eq!(
        String::from_utf8_lossy(&output.stderr),
        "good.fpp: already formatted\nbad.fpp: not formatted\n"
    );
    assert_eq!(directory.read("bad.fpp"), "constant   a = 1\n");
}

#[test]
fn included_files_are_formatted_only_when_asked() {
    let directory = Directory::new("includes");
    let root = "module M {\n    include \"part.fppi\"\n}\n";
    directory.write("root.fpp", root);
    directory.write("part.fppi", "constant   a = 1\n");

    let output = directory.format(&["root.fpp"]);
    assert_eq!(output.status.code(), Some(0));
    assert_eq!(directory.read("part.fppi"), "constant   a = 1\n");

    let output = directory.format(&["--check", "--recursive-includes", "root.fpp"]);
    assert_eq!(output.status.code(), Some(1));
    assert_eq!(directory.read("part.fppi"), "constant   a = 1\n");

    let output = directory.format(&["--recursive-includes", "root.fpp"]);
    assert_eq!(output.status.code(), Some(0));
    assert_eq!(directory.read("part.fppi"), "constant a = 1\n");
    assert_eq!(directory.read("root.fpp"), root);
}
