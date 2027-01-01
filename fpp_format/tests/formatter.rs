// A test reports what it measured; the lints are for what a tool links.
#![allow(clippy::print_stdout, clippy::print_stderr)]

#[path = "../../fpp_core/tests/support/growth.rs"]
mod growth;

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
/// two sources compare equal exactly when they mean the same thing; or what
/// the parser reports when it rejects `text`.
fn try_ast_json(text: &str, entry: TopEntryPoint) -> Result<String, Vec<u8>> {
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
    diagnostics.is_empty().then_some(json).ok_or(diagnostics)
}

/// The AST of `text`, which `fpp_parser` accepts
fn ast_json(text: &str, entry: TopEntryPoint) -> String {
    try_ast_json(text, entry).unwrap_or_else(|diagnostics| {
        panic!(
            "fpp_parser rejects the input:\n{}\n{}",
            String::from_utf8_lossy(&diagnostics),
            text
        )
    })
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
fmt_test!(connection_annotations, "connection-annotations");
fmt_test!(array_struct, "array-struct");
fmt_test!(component, "component");
fmt_test!(port, "port");
fmt_test!(topology, "topology");
fmt_test!(state_machine, "state-machine");
fmt_test!(template, "template");
fmt_test!(template_expanded, "template-expanded");
fmt_test!(vector_range, "vector-range");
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

/// A long sum is formatted in time linear in its length (finding 4 of the
/// external review of unit F: 20,000 terms overflowed the stack; finding 3 of
/// its re-review: 300,000 terms took more than 2 minutes; finding 5 of the
/// fourth review: more than 1024 terms were an error of the formatter only).
/// The formatter recurses over the tree, so the tools run it on a large stack.
/// Sixteenth review, finding 6: no bound in seconds; ten times the terms
/// take less than 40 times the time.
#[test]
fn long_sum() {
    let format = |terms: usize| {
        let options = FormatOptions::default;
        fpp_core::stack::with_large_stack(move || {
            let text = format!("constant a = {}1\n", "1 + ".repeat(terms));
            let formatted = format_src(&text, TopEntryPoint::Module, options()).unwrap();
            assert_eq!(formatted.matches('+').count(), terms);
            let reformatted = format_src(&formatted, TopEntryPoint::Module, options()).unwrap();
            assert!(formatted == reformatted, "formatting is not idempotent");
        })
        .unwrap();
    };
    for terms in [1024, 1100] {
        format(terms);
    }
    growth::grows_linearly("the terms of a sum", 30_000, format);
}

/// Nesting has no limit: 20,000 nested parentheses are formatted as they are.
#[test]
fn deep_nesting_is_formatted() {
    let text = format!(
        "constant a = {}1{}\n",
        "(".repeat(20_000),
        ")".repeat(20_000)
    );
    let formatted = fpp_core::stack::with_large_stack(|| {
        format_src(&text, TopEntryPoint::Module, FormatOptions::default()).unwrap()
    })
    .unwrap();
    assert_eq!(formatted, text);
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

/// The annotations and the connections of `text`, in their order. An
/// annotation before a connection is of that connection and one after it of
/// the connection before, so the order says which is whose.
fn annotated_connections(text: &str) -> Vec<String> {
    use fpp_lsp_parser::SyntaxKind::{CONNECTION, POST_ANNOTATION, PRE_ANNOTATION};
    let tree = parse(text, TopEntryPoint::Module);
    assert!(tree.errors().is_empty(), "{:?}\n{text}", tree.errors());
    let mut found = vec![];
    for element in tree.syntax_node().descendants_with_tokens() {
        match element.kind() {
            PRE_ANNOTATION | POST_ANNOTATION => {
                let token = element.as_token().expect("an annotation is a token");
                found.push(token.text().trim_end().to_string());
            }
            CONNECTION => {
                let node = element.as_node().expect("a connection is a node");
                found.push(node.text().to_string().split_whitespace().collect());
            }
            _ => {}
        }
    }
    found
}

/// Connections of a direct graph with annotations in every place the syntax
/// has for them (nasa/fpp 3dc4831), generated from a seed: the formatter
/// keeps every annotation with its connection, and formats its output to
/// itself.
#[test]
fn generated_connection_annotations_are_kept() {
    let mut state = 0x2545_f491_4f6c_dd1d_u64;
    let mut next = |bound: usize| {
        state ^= state << 13;
        state ^= state >> 7;
        state ^= state << 17;
        (state % bound as u64) as usize
    };
    let spaces = ["", " ", "  ", "\t", "      "];
    let texts = [
        "x",
        "",
        " a  b ",
        "@ nested",
        "@< x",
        "# hash",
        "\"q\"",
        "é ünï",
        "-> a.b",
        ",",
        "}",
        "{",
        "long long long long long long long long long long long long long long long long long long",
    ];
    let connections = ["a.p -> b.q", "a.p[1]->b.q[ 2 ]", "a.b.c.p -> d.q[N+1]"];
    let (mut annotations, mut graphs) = (0, 0);
    for _ in 0..500 {
        let eol = ["\n", "\n", "\r\n"][next(3)];
        let mut body = String::new();
        for _ in 0..next(6) {
            for _ in 0..[0, 0, 1, 2, 3][next(5)] {
                body += &format!("{}@{}{eol}", spaces[next(5)], texts[next(13)]);
            }
            body += spaces[next(5)];
            body += ["", "unmatched "][next(2)];
            body += connections[next(3)];
            match next(8) {
                0 | 1 => body += eol,
                2 => body += ", ",
                3 => body += &format!(",{eol}"),
                4 => body += &format!("{}@<{}{eol}", spaces[next(5)], texts[next(13)]),
                5 => {
                    for _ in 0..2 + next(2) {
                        body += &format!("{}@<{}{eol}", spaces[next(5)], texts[next(13)]);
                    }
                }
                6 => body += &format!(" #{}{eol}", texts[next(13)]),
                _ => body += &format!(", @{}{eol}", texts[next(13)]),
            }
        }
        let text = format!(
            "topology T {{{eol}{}connections C {{{}{body}}}{}{eol}}}{eol}",
            ["", "@ g\n"][next(2)],
            [eol, " "][next(2)],
            ["", " @< gp"][next(2)],
        );
        if !parse(&text, TopEntryPoint::Module).errors().is_empty() {
            // A connection after one on its line, say: no connection graph
            continue;
        }
        let formatted = format_src(&text, TopEntryPoint::Module, FormatOptions::default())
            .unwrap_or_else(|error| panic!("{error:?}\n{text}"));
        let kept = annotated_connections(&formatted);
        assert_eq!(annotated_connections(&text), kept, "{text}\n{formatted}");
        assert_eq!(
            ast_json(&text, TopEntryPoint::Module),
            ast_json(&formatted, TopEntryPoint::Module),
            "{text}\n{formatted}"
        );
        let again = format_src(&formatted, TopEntryPoint::Module, FormatOptions::default())
            .unwrap_or_else(|error| panic!("{error:?}\n{formatted}"));
        assert_eq!(formatted, again, "{text}");
        annotations += kept.iter().filter(|line| line.starts_with('@')).count();
        graphs += 1;
    }
    // The generator makes graphs, and annotations in them
    assert!(
        graphs >= 100 && annotations >= 300,
        "{graphs} graphs, {annotations} annotations"
    );
}

/// Every character that Unicode, Rust or Java calls white space or a control
/// character, at the start, in the middle and at the end of each kind of
/// text that reaches the AST or stands at the end of a line: the formatter
/// keeps the AST and formats its output to itself (review of the pin
/// `3dc4831`: a no-break space at the end of an annotation was trimmed, as
/// `str::trim_end` does; the lexer skips spaces only, and an annotation
/// loses the characters up to U+0020 at its ends, as `String.trim` of Java).
#[test]
fn white_space_that_is_no_blank_is_kept() {
    let mut characters: Vec<char> = (0..=0xffff_u32)
        .filter_map(char::from_u32)
        .filter(|c| c.is_whitespace() || c.is_control())
        .collect();
    // Format characters that editors show as nothing
    characters.extend([
        '\u{180e}', '\u{200b}', '\u{200c}', '\u{200d}', '\u{2060}', '\u{feff}',
    ]);
    assert!(characters.contains(&'\u{a0}') && characters.contains(&'\u{3000}'));
    let places = [
        "@ {}\nconstant a = 1\n",
        "constant a = 1 @< {}\n",
        "@ {}\n@ second\nconstant a = 1 @< {}\n@< {}\n",
        "enum E {\n  @ {}\n  A @< {}\n  B\n}\n",
        "struct S {\n  @ {}\n  x: U32 @< {}\n}\n",
        "topology T {\n  connections C {\n    @ {}\n    a.p -> b.q @< {}\n    b.p -> a.q, @ {}\n    \
         a.p -> a.q\n  } @< {}\n}\n",
        "constant a = 1 # {}\n",
        "# {}\nconstant a = 1\n",
        "constant a = \"{}\"\n",
        "constant a = \"\"\"\n  {}\n  \"\"\"\n",
        "constant a = 1{}\n",
        "{}constant a = 1\n",
        "module M {{}\n  constant a = 1\n}{}\n",
        "constant a = [ 1,{} 2 ]\n",
    ];
    let (mut accepted, mut rejected) = (0, 0);
    for place in places {
        for &character in &characters {
            let texts = [
                format!("{character}"),
                format!("z{character}"),
                format!("{character}z"),
                format!("y{character}z"),
                format!("z{character} "),
                format!("z {character}"),
                format!("z{character}{character}"),
            ];
            for text in texts {
                let source = place.replace("{}", &text);
                let Ok(ast) = try_ast_json(&source, TopEntryPoint::Module) else {
                    // A tab between tokens, say: no model, nothing to keep
                    rejected += 1;
                    continue;
                };
                let name = format!("U+{:04X} in {place:?} as {text:?}", character as u32);
                let options = FormatOptions::default;
                let formatted = match format_src(&source, TopEntryPoint::Module, options()) {
                    Ok(formatted) => formatted,
                    Err(error) => panic!("{name}: {error:?}"),
                };
                let kept = try_ast_json(&formatted, TopEntryPoint::Module);
                assert!(
                    kept.as_ref() == Ok(&ast),
                    "{name}: the AST changed\n{formatted:?}"
                );
                let again = format_src(&formatted, TopEntryPoint::Module, options());
                assert!(
                    again.as_ref().ok() == Some(&formatted),
                    "{name}: not idempotent"
                );
                accepted += 1;
            }
        }
    }
    assert!(
        accepted > 5_000 && rejected > 0,
        "{accepted} accepted, {rejected} rejected"
    );
}
