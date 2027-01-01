//! Vector types (docs/V4.md). The pinned reference has none, so these are not
//! supplemental tests. `vectors/syntax.*` and `vectors/cpp` are the output of
//! Scala tools of two branches of nasa/fpp (`vectors/regenerate.sh`); the
//! semantics follow the specification of the first branch.

use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Output, Stdio};

fn directory() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/vectors")
}

fn read(name: &str) -> String {
    let path = directory().join(name);
    std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

/// The output of `tool` for a model on its standard input.
fn run(tool: &str, args: &[&str], model: &str) -> Output {
    let mut child = Command::new(tool)
        .args(args)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .expect("the tool starts");
    let mut stdin = child.stdin.take().expect("the standard input is a pipe");
    stdin
        .write_all(model.as_bytes())
        .expect("the model is read");
    drop(stdin);
    child.wait_with_output().expect("the tool ends")
}

fn text(tool: &str, args: &[&str], model: &str) -> String {
    let out = run(tool, args, model);
    assert!(
        out.status.success(),
        "{model}\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    String::from_utf8(out.stdout).expect("UTF-8")
}

/// The errors of `fpp-check`: line, column and message, without notes.
fn errors(model: &str) -> Vec<String> {
    let out = run(env!("CARGO_BIN_EXE_fpp-check"), &[], model);
    let stderr = String::from_utf8(out.stderr).expect("UTF-8");
    let mut location = "";
    let mut errors = vec![];
    for line in stderr.lines() {
        if let Some(l) = line.strip_prefix("stdin:") {
            location = l;
        } else if let Some(message) = line.strip_prefix("error: ") {
            errors.push(format!("{location}: {message}"));
        }
    }
    assert_eq!(
        out.status.code(),
        Some(i32::from(!errors.is_empty())),
        "{stderr}"
    );
    errors
}

const PRELUDE: &str = "type FwSizeStoreType = U16; constant FW_FIXED_LENGTH_STRING_SIZE = 256; ";

#[test]
fn the_syntax_is_that_of_the_scala_parser() {
    let model = read("syntax.fpp");
    let ast = text(env!("CARGO_BIN_EXE_fpp-syntax"), &["-a"], &model);
    assert_eq!(ast, read("syntax.ast.txt"));
    let written = text(env!("CARGO_BIN_EXE_fpp-to-fpp"), &[], &model);
    assert_eq!(written, read("syntax.out.fpp"));
    assert_eq!(
        text(env!("CARGO_BIN_EXE_fpp-to-fpp"), &[], &written),
        written
    );
}

/// The cases of "def vector error" and "expr error" of `Parser.scala`.
#[test]
fn what_the_scala_parser_rejects_is_rejected() {
    for model in [
        "vector v = U32",
        "vector v = [10] U32",
        "vector v = [10: U16] U32",
        "vector v = <> U32",
        "vector v = <: U16> U32",
        "vector v = <10:> U32",
        "vector v = <10 U32",
        "vector v = <10: U16 U32",
        "vector v = <<1>> U32",
        "vector v = <10>",
        "vector v = <10: U16>",
        "vector v = <> U32 size 10",
        "constant a = < 0, 1",
        "constant a = <<0>, <>>",
        "constant a = < <0> >>",
        "constant a = 1 < 2",
        "constant a = 1 > 2",
    ] {
        let out = run(env!("CARGO_BIN_EXE_fpp-syntax"), &[], model);
        assert_eq!(out.status.code(), Some(1), "{model}");
    }
}

/// `vector` is a keyword before `name =` only, and `<` and `>` are an error
/// outside vectors: a model without vectors has the output of the pin.
#[test]
fn a_model_without_vectors_is_as_before() {
    assert_eq!(
        errors("array vector = [3] U8; constant vector2 = 1"),
        [""; 0]
    );
    assert_eq!(errors("constant a = 1 < 2"), ["1.16: invalid token: '<'"]);
    assert_eq!(errors("constant a = 1 > 2"), ["1.16: invalid token: '>'"]);
    // No vector, although the one closes the other
    for (model, first) in [
        ("< 1 >", "1.1: invalid token: '<'"),
        ("constant a = 1\n< 1 >", "2.1: invalid token: '<'"),
        (
            "constant a = %< 1 >",
            "1.14: invalid token: unicode value 37, hex 0x25",
        ),
        ("constant a = < % >", "1.14: invalid token: '<'"),
        // Where no expression can start
        ("array A = <3> U8", "1.11: invalid token: '<'"),
        ("array A = [3] <U8>", "1.15: invalid token: '<'"),
        ("type T = <3> U8", "1.10: invalid token: '<'"),
        ("type T = U8 in <0, 5>", "1.16: invalid token: '<'"),
        ("port P(a: <U8>)", "1.11: invalid token: '<'"),
        ("port P -> <U8>", "1.11: invalid token: '<'"),
        ("struct S { <a>: U8 }", "1.12: invalid token: '<'"),
        ("struct S { a: U8, <b>: U8 }", "1.19: invalid token: '<'"),
        ("module M {\n< 1 >\n}", "2.1: invalid token: '<'"),
        ("constant <a> = 1", "1.10: invalid token: '<'"),
        ("module <M> { }", "1.8: invalid token: '<'"),
        ("port P(<a>: U8)", "1.8: invalid token: '<'"),
        ("port P(a: U8, <b>: U8)", "1.15: invalid token: '<'"),
        ("struct S {\na: U8\n<b>: U8\n}", "3.1: invalid token: '<'"),
        ("type T = U8 <1>", "1.13: invalid token: '<'"),
        ("constant a = sizeof(<U8>)", "1.21: invalid token: '<'"),
        ("constant a = true <1>", "1.19: invalid token: '<'"),
    ] {
        assert_eq!(errors(model)[0], first, "{model}");
    }
}

/// A text that has vectors and no definition of one: `<` starts one wherever
/// the grammar has an expression.
#[test]
fn a_vector_is_read_wherever_an_expression_is() {
    for model in [
        "constant s = {\n  a = true\n  b = < 1, 2 >\n}",
        "constant s = {\n  a = false\n  b = < 1, 2 >\n  c = 1\n}",
        "struct S { b: V } default {\n  a = true\n  b = <1>\n}",
        "enum E {\n  A\n  B = <1>\n}",
        "constant a =\n  <1>",
        "constant a = [\n  true\n  <1>\n]",
        "constant a = [ { x = <1>, y = (<2>) }, -<3>, 1 << <4>, a[<5>] ]",
        "type T = U8 in (<1>, <2>]",
        "array A = [<1>] U8 default <1>",
        "expand T(constant <1>, type U8, constant <2>)",
        "instance i: C base id <1> queue size <2> priority <3> cpu <4> { phase <5> \"x\" }",
        "passive component C {\n  telemetry T: U8 id <1> low { red <2> } high { orange <3> }\n  \
         event E severity fatal format \"\" throttle <4> every <5>\n  \
         param P: U8 default <6> set opcode <7>\n}",
    ] {
        let out = run(env!("CARGO_BIN_EXE_fpp-syntax"), &[], model);
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(out.status.success(), "{model}\n{stderr}");
    }
}

#[test]
fn what_the_specification_allows_is_accepted() {
    for model in [
        "vector V = <3> U8 default < 1, 2 >",
        "vector V = <3> U8 default < >",
        "vector V = <3> F32 default < 1, 2.5 > format \"{.2f}\"",
        "type L = U32; type M = L; vector V = <3: M> U8",
        "vector V = <2> U8; vector W = <2> V default < < 1 >, < > >",
        "vector V = <2> U8; array A = [2] V default [ < 1 >, < 1, 2 > ]",
        "vector V = <2> U8; struct S { v: V } default { v = < 1 > }",
        "struct S { x: U8, y: U8 }; vector V = <2> S default < { x = 1 }, { } >",
        "constant a = [ < 1 >, < 2, 3 > ]; constant b = a[1][1]",
        "constant a = [ < >, < 1 > ]",
        "constant a = [\n  < > # one\n  < 1 >\n]",
        "vector V = <255: U8> U8",
        "constant a = < 1, 2 >[1.5]",
        "vector V = <2> U8 default < 1 >; struct S { v: V } default { v = < 1, 2 > }",
        "vector V = <2147483647: U32> U8",
    ] {
        assert_eq!(errors(&format!("{PRELUDE}{model}")), [""; 0], "{model}");
    }
}

#[test]
fn what_the_specification_forbids_is_an_error() {
    for (model, error) in [
        ("vector V = <0> U8", "2.13: invalid array size 0"),
        ("vector V = <-1> U8", "2.13: invalid array size -1"),
        (
            "vector V = <\"a\"> U8",
            "2.13: cannot convert string to a numeric type",
        ),
        (
            "vector V = <3: I16> U8",
            "2.16: vector length representation type must be an unsigned primitive integer type",
        ),
        (
            "vector V = <3: F32> U8",
            "2.16: vector length representation type must be an unsigned primitive integer type",
        ),
        // Beyond the specification: the length of a full vector has no
        // representation
        (
            "vector V = <256: U8> U8",
            "2.13: maximum size 256 does not fit in the length representation type U8",
        ),
        (
            "vector V = <2> U8 default < 1, 2, 3 >",
            "2.27: cannot convert value < 1, 2, 3 > to type vector V",
        ),
        (
            "vector V = <2> U8 default < 300 >",
            "2.27: cannot convert value < 300 > to type vector V",
        ),
        (
            "vector V = <2> U8 default [1]",
            "2.27: cannot convert [1] Integer to vector V",
        ),
        (
            "vector V = <2> U8 default 1",
            "2.27: cannot convert Integer to vector V",
        ),
        (
            "array A = [2] U8 default < 1, 2 >",
            "2.26: cannot convert <> Integer to array A",
        ),
        (
            "constant a = < 1, \"a\" >",
            "2.16: cannot compute common type of Integer and string",
        ),
        ("constant a = < 1, 2 >[2]", "2.23: invalid integer value 2"),
        (
            "constant a = < 1, 2 >[-1]",
            "2.23: invalid integer value -1",
        ),
        ("constant a = < 1, 2 >[1e400]", "2.23: value is not finite"),
        (
            "constant a = < 1, 2 >[1e308 * 10]",
            "2.29: value is not finite",
        ),
        ("constant a = < >[0]", "2.14: < > has no element type"),
        (
            "constant a = < 1 > + 1",
            "2.20: cannot compute common type of <> Integer and Integer",
        ),
        (
            "vector V = <2> U8 format \"a\"",
            "2.26: invalid format string: missing replacement field",
        ),
        ("vector V = <2> V", "2.1: encountered a use-def cycle:"),
        ("constant a = < a >", "2.1: encountered a use-def cycle:"),
        (
            "type T; dictionary vector V = <2> T",
            "2.9: dictionary type is not displayable",
        ),
    ] {
        assert_eq!(errors(&format!("{PRELUDE}\n{model}")), [error], "{model}");
    }
    assert_eq!(
        errors("vector V = <2> U8"),
        ["1.1: symbol FwSizeStoreType is not defined"]
    );
}

/// The size of a vector is that of its length and of all its elements: an
/// array with this size has only the value of that size as its default.
#[test]
fn the_size_of_a_vector_counts_its_length() {
    let size = |vector: &str, size: usize| {
        let zeros = vec!["0"; size].join(", ");
        errors(&format!(
            "{PRELUDE}vector V = {vector}; array A = [sizeof(V)] U8 default [ {zeros} ]"
        ))
    };
    for (vector, expected) in [
        ("<3> U8", 5),
        ("<3: U32> U8", 7),
        ("<2: U8> F64", 17),
        ("<2: U8> string size 10", 25),
    ] {
        assert_eq!(size(vector, expected), [""; 0], "{vector}");
        assert_eq!(size(vector, expected + 1).len(), 1, "{vector}");
    }
}

#[test]
fn the_cpp_is_that_of_the_scala_code_generator() {
    let out = Path::new(env!("CARGO_TARGET_TMPDIR")).join("vectors_cpp");
    let _ = std::fs::remove_dir_all(&out);
    std::fs::create_dir_all(&out).expect("the directory is made");
    let model = std::fs::canonicalize(directory().join("cpp.fpp")).expect("the model exists");
    let out = std::fs::canonicalize(out).expect("the directory exists");
    std::fs::copy(model, out.join("cpp.fpp")).expect("the model is copied");
    let status = Command::new(env!("CARGO_BIN_EXE_fpp-to-cpp"))
        .args(["-p", out.to_str().expect("UTF-8"), "cpp.fpp"])
        .current_dir(&out)
        .status()
        .expect("fpp-to-cpp runs");
    assert!(status.success());
    let mut files = 0;
    for entry in std::fs::read_dir(directory().join("cpp")).expect("the output of Scala") {
        let name = entry.expect("a file").file_name();
        let written = std::fs::read_to_string(out.join(&name)).expect("the file is written");
        let written: String = written
            .split_inclusive('\n')
            .filter(|line| !line.contains("Generated by"))
            .collect();
        let name = name.to_str().expect("UTF-8");
        assert!(written == read(&format!("cpp/{name}")), "{name}");
        files += 1;
    }
    assert_eq!(files, 20);
}
