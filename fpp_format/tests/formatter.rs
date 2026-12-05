use fpp_format::FormatOptions;
use fpp_lsp_parser::{TopEntryPoint, parse};
use pretty_assertions::assert_eq;
use std::path::PathBuf;
use std::{env, fs};

fn format_src(
    text: &str,
    entry: TopEntryPoint,
    options: FormatOptions,
) -> Result<String, fpp_format::FormatError> {
    fpp_format::format_text(text, entry, options)
}

/// The AST that fpp_parser builds for `text`, serialized without spans, so
/// two sources compare equal exactly when they mean the same thing.
fn ast_json(text: &str, entry: TopEntryPoint) -> String {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let json = fpp_core::run(&mut ctx, || {
        let src = fpp_core::SourceFile::new("input.fpp", text.to_string());
        match entry {
            TopEntryPoint::Module => {
                serde_json::to_string_pretty(&fpp_parser::parse(src, |p| p.trans_unit(), None))
            }
            TopEntryPoint::Component => serde_json::to_string_pretty(&fpp_parser::parse(
                src,
                |p| p.component_members(),
                None,
            )),
            _ => unimplemented!("no AST comparison for {:?}", entry),
        }
        .unwrap()
    });
    drop(ctx);
    assert!(
        diagnostics.is_empty(),
        "fpp_parser rejects the input:\n{}\n{}",
        String::from_utf8_lossy(&diagnostics),
        text
    );
    json
}

fn run_test(file_name: &str, entry: TopEntryPoint) {
    let mut path = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    path.push("tests");

    let mut input_file = path.clone();
    input_file.push(file_name);
    input_file.set_extension("fpp");

    let mut ref_file = path.clone();
    ref_file.push(file_name);
    ref_file.set_extension("ref.fpp");

    let src = match fs::read_to_string(&input_file) {
        Ok(src) => src,
        Err(err) => {
            eprintln!("Skipping {}: {}", input_file.display(), err);
            return;
        }
    };

    let formatted = match format_src(&src, entry, FormatOptions::default()) {
        Ok(f) => f,
        Err(e) => panic!("{}: formatting failed: {:?}", file_name, e),
    };

    match env::var("FPP_UPDATE_REF") {
        Ok(_) => fs::write(&ref_file, &formatted).expect("failed to write ref.fpp"),
        Err(_) => {
            let expected = fs::read_to_string(&ref_file)
                .unwrap_or_else(|e| panic!("failed to read {}: {}", ref_file.display(), e));
            assert_eq!(
                expected, formatted,
                "{}: output differs from golden",
                file_name
            );
        }
    }

    let parse_result = parse(&formatted, entry);
    if !parse_result.errors().is_empty() {
        panic!(
            "{}: output has parse errors: {:?}\nOutput:\n{}",
            file_name,
            parse_result.errors(),
            formatted
        );
    }

    // Formatting preserves the meaning of the source.
    assert_eq!(
        ast_json(&src, entry),
        ast_json(&formatted, entry),
        "{}: formatting changed the AST",
        file_name
    );

    let formatted2 = format_src(&formatted, entry, FormatOptions::default())
        .expect("second format should succeed");
    if formatted != formatted2 {
        panic!(
            "{}: not idempotent\nFirst:\n{}\nSecond:\n{}",
            file_name, formatted, formatted2
        );
    }

    eprintln!("{}: ok (reparse + idempotent)", file_name);
}

macro_rules! fmt_test {
    ($name:ident, $file:expr) => {
        #[test]
        fn $name() {
            run_test($file, TopEntryPoint::Module);
        }
    };
}

fmt_test!(simple_module, "simple-module");
fmt_test!(nested_module, "nested-module");
fmt_test!(comments, "comments");
fmt_test!(multiple_definitions, "multiple-definitions");
fmt_test!(binary_expressions, "binary-expressions");
fmt_test!(annotations, "annotations");
fmt_test!(array_struct, "array-struct");
fmt_test!(component, "component");
fmt_test!(port, "port");
fmt_test!(topology, "topology");
fmt_test!(state_machine, "state-machine");
fmt_test!(template, "template");
fmt_test!(template_expanded, "template-expanded");
fmt_test!(state_machine_defs, "state-machine-defs");
fmt_test!(instances_locate, "instances-locate");
fmt_test!(interface_include, "interface-include");
fmt_test!(expressions, "expressions");
fmt_test!(expr_shift_sizeof, "expr-shift-sizeof");
fmt_test!(type_defs, "type-defs");
fmt_test!(topology_extra, "topology-extra");
fmt_test!(component_extra, "component-extra");
fmt_test!(multiline_string_align, "multiline-string-align");
fmt_test!(constant_align, "constant-align");
fmt_test!(enum_annotation_align, "enum-annotation-align");
fmt_test!(param_annotation, "param-annotation");
fmt_test!(blank_lines, "blank-lines");
fmt_test!(absolute_names, "absolute-names");
fmt_test!(component_dictionary, "component-dictionary");
fmt_test!(float_literals, "float-literals");
fmt_test!(crlf, "crlf");
fmt_test!(implements_list, "implements-list");
fmt_test!(
    multiline_string_trailing_space,
    "multiline-string-trailing-space"
);

#[test]
fn component_inner() {
    run_test("component-inner", TopEntryPoint::Component);
}

/// The longest sum the lossless syntax tree accepts is formatted in no time, and a
/// longer one is a syntax error (finding 4 of the external review of unit F:
/// 20,000 terms overflowed the stack; finding 3 of its re-review: 300,000
/// terms took more than 2 minutes).
#[test]
fn long_sum() {
    let options = FormatOptions::default;
    let text = format!("constant a = {}1\n", "1 + ".repeat(1024));
    let started = std::time::Instant::now();
    let formatted = format_src(&text, TopEntryPoint::Module, options()).unwrap();
    assert_eq!(formatted.matches('+').count(), 1024);
    let reformatted = format_src(&formatted, TopEntryPoint::Module, options()).unwrap();
    assert!(formatted == reformatted, "formatting is not idempotent");

    let text = format!("constant a = {}1\n", "1 + ".repeat(300_000));
    let error = format_src(&text, TopEntryPoint::Module, options()).unwrap_err();
    let message = error.to_string();
    assert!(message.starts_with("stdin:1.4112\n"), "{}", &message[..40]);
    assert!(message.ends_with("^\nerror: expression too long"));
    assert!(started.elapsed() < std::time::Duration::from_secs(20));
}

/// Input nested deeper than the parsers accept is a syntax error.
#[test]
fn deep_nesting_is_a_syntax_error() {
    let text = format!(
        "constant a = {}1{}\n",
        "(".repeat(20_000),
        ")".repeat(20_000)
    );
    let error = fpp_core::stack::with_large_stack(|| {
        format_src(&text, TopEntryPoint::Module, FormatOptions::default())
            .unwrap_err()
            .to_string()
    })
    .unwrap();
    assert!(error.ends_with("^\nerror: nesting too deep"), "{error}");
}

/// A syntax error is reported once, where `fpp-check` reports it and in its
/// format; the errors of the recovery after it are not (review input
/// `format/two_errors.fpp`).
#[test]
fn syntax_error_is_located_like_fpp_check() {
    let text = "module M {\n  constant a = = 1\n  constant b = )\n}\n";
    let error = format_src(text, TopEntryPoint::Module, FormatOptions::default()).unwrap_err();
    assert_eq!(
        error.to_string(),
        "stdin:2.16\n  constant a = = 1\n               ^\nerror: expression expected"
    );
}

/// Columns count UTF-16 code units, as in the compiler tools.
#[test]
fn syntax_error_column_counts_utf16_code_units() {
    let text = "constant t = \"\u{1f680}\" + = 1\n";
    let error = format_src(text, TopEntryPoint::Module, FormatOptions::default()).unwrap_err();
    assert_eq!(
        error.to_string(),
        format!(
            "stdin:1.21\n{}\n{}^\nerror: expression expected",
            text.trim_end(),
            " ".repeat(20)
        )
    );
}

/// An error at the end of the input has no source line to show.
#[test]
fn syntax_error_at_end_of_input() {
    let error = format_src(
        "module M {",
        TopEntryPoint::Module,
        FormatOptions::default(),
    )
    .unwrap_err();
    assert!(
        error
            .to_string()
            .starts_with("stdin: end of input\nerror: "),
        "{error}"
    );
}
