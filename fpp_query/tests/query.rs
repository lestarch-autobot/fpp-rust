//! The query language and the filename stem, end to end through the binary.
//!
//! Every case is a rules file, because that is the only way to give the tool a
//! group. What is under test here is what a query *means*; `rules.rs` covers the
//! file's own schema and diagnostics, and `cli.rs` the process contract.

mod common;

use common::{MODEL, TempDir, group, names, query, stderr};

#[test]
fn stem_prefixes_component_and_state_machine_but_not_module() {
    let dir = TempDir::new("stem");
    let out = group(
        &dir,
        "node = \"DefArray\"\ngenerate = [\"ArrayAc.hpp\", \"ArrayAc.cpp\"]",
        MODEL,
    );
    // `module M` contributes nothing; a component and a state machine each
    // contribute a `Parent_` prefix, recursively, matching fpp-to-cpp.
    assert_eq!(
        names(&out, dir.path()),
        [
            "AArrayAc.cpp",
            "AArrayAc.hpp",
            "C_AArrayAc.cpp",
            "C_AArrayAc.hpp",
            "C_SM_AArrayAc.cpp",
            "C_SM_AArrayAc.hpp",
        ]
    );
}

/// Both presets name what `fpp-to-cpp` writes for a vector.
#[test]
fn the_presets_name_the_files_of_vectors() {
    let model = "module M { vector V = <3> U8 }
                 passive component C { vector W = <2: U8> M.V }\n";
    for preset in ["autocode", "autocode-expanded"] {
        let dir = TempDir::new(preset);
        let rules = format!("{}/presets/{preset}.toml", env!("CARGO_MANIFEST_DIR"));
        let out = query(&dir, &std::fs::read_to_string(rules).unwrap(), model);
        assert_eq!(
            names(&out, dir.path()),
            [
                "CComponentAc.cpp",
                "CComponentAc.hpp",
                "C_WVectorAc.cpp",
                "C_WVectorAc.hpp",
                "VVectorAc.cpp",
                "VVectorAc.hpp",
            ]
        );
    }
}

#[test]
fn matches_only_the_deployment_topology() {
    let dir = TempDir::new("deployment");
    let out = group(
        &dir,
        "node = \"DefTopology\"\nwhere = '$.is_deployment'\ngenerate = [\"TopologyAc.cpp\"]",
        MODEL,
    );
    // `topology T2` is not a deployment.
    assert_eq!(names(&out, dir.path()), ["T1TopologyAc.cpp"]);
}

/// A predicate over the annotation lines, which live in the compiler context rather
/// than in the node's fields.
#[test]
fn annotations_are_queryable_three_ways() {
    let dir = TempDir::new("annot");
    let select = |where_: &str| {
        let out = group(
            &dir,
            &format!("node = \"DefComponent\"\nwhere = '{where_}'\ngenerate = [\"Ac.cpp\"]"),
            MODEL,
        );
        names(&out, dir.path())
    };

    // Substring of any line, exact whole line, and "has any annotation at all".
    assert_eq!(select(r#"$@ contains "static-tlm""#), ["CAc.cpp"]);
    assert_eq!(select(r#""static-tlm-packetizer" in $@"#), ["CAc.cpp"]);
    assert_eq!(select("len($@) > 0"), ["CAc.cpp"]);
    assert_eq!(select(r#"$@pre matches "static-*""#), ["CAc.cpp"]);
    // And the negations select the unannotated component instead.
    assert_eq!(select("len($@) == 0"), ["ActAc.cpp"]);
    assert_eq!(select(r#"!($@ contains "static-tlm")"#), ["ActAc.cpp"]);
}

/// The annotations of the connections of a direct connection graph
/// (nasa/fpp 3dc4831) are those of the `Connection` nodes; a query that does
/// not ask for them selects what it selects without them.
#[test]
fn the_annotations_of_a_connection_are_queryable() {
    let dir = TempDir::new("connection_annotations");
    let model = |connections: &str| {
        format!(
            "topology T {{\n  instance a\n  instance b\n  connections C {{\n{connections}  }}\n}}\n"
        )
    };
    let with = model(
        "      @ Pre\n    a.p -> b.q @< Post\n  @ Pre 1\n        @ Pre 2\n    \
         unmatched a.p[1]->b.q[1] @< Post 1\n        @< Post 2\n    \
         b.p -> a.q, @ Pre after a comma\n    b.p -> a.q # A comment\n    \
         @ Pre of the last connection\n    b.p -> b.q\n    @< Post of the last connection\n",
    );
    let without = model(
        "    a.p -> b.q\n    unmatched a.p[1]->b.q[1]\n    b.p -> a.q\n    b.p -> a.q\n    b.p -> b.q\n",
    );
    let select = |where_: &str, name: &str, model: &str| {
        let out = group(
            &dir,
            &format!(
                "node = \"Connection\"\nwhere = '{where_}'\nname = '{name}'\ngenerate = [\".x\"]"
            ),
            model,
        );
        names(&out, dir.path())
    };
    // By the line of the connection, which is not that of its first annotation
    let line = r#""c" + str($@line)"#;
    assert_eq!(
        select("true", line, &with),
        ["c11.x", "c12.x", "c14.x", "c6.x", "c9.x"]
    );
    assert_eq!(
        select(
            r#""Pre 2" in $@pre && $@post contains "Post 2""#,
            line,
            &with
        ),
        ["c9.x"]
    );
    assert_eq!(
        select(r#"$@ contains "after a comma""#, line, &with),
        ["c12.x"]
    );
    assert_eq!(select("len($@) == 0", line, &with), ["c11.x"]);
    assert_eq!(
        select("len($@pre) == 1 && len($@post) == 1", line, &with),
        ["c14.x", "c6.x"]
    );
    assert_eq!(
        select(r#"$@ contains "A comment""#, line, &with),
        [] as [&str; 0]
    );
    // Without a word on annotations: the same connections of both models
    let port = r#"$.from_port.port_name + "_" + $.to_port.port_name"#;
    for where_ in [
        "true",
        "$.is_unmatched",
        "!$.is_unmatched",
        "$^DefTopology != null",
    ] {
        let selected = select(where_, port, &with);
        assert_eq!(selected, select(where_, port, &without), "{where_}");
        assert!(!selected.is_empty(), "{where_}");
    }
    assert_eq!(select("len($@) == 0", line, &without).len(), 5);
}

#[test]
fn leaf_enum_compares_against_its_variant_name() {
    let dir = TempDir::new("enumkind");
    let out = group(
        &dir,
        "node = \"DefComponent\"\nwhere = '$.kind in [\"Active\", \"Queued\"]'\ngenerate = [\"Ac.cpp\"]",
        MODEL,
    );
    assert_eq!(names(&out, dir.path()), ["ActAc.cpp"]);
}

#[test]
fn ancestor_root_reaches_the_enclosing_definition() {
    let dir = TempDir::new("ancestor");
    let out = group(
        &dir,
        "node = \"DefArray\"\nwhere = '$^DefStateMachine != null'\ngenerate = [\"Ac.cpp\"]",
        MODEL,
    );
    assert_eq!(names(&out, dir.path()), ["C_SM_AAc.cpp"]);
}

/// An external state machine has no body and generates nothing upstream, so the
/// absent `members` option has to be distinguishable from an empty one.
#[test]
fn absent_option_distinguishes_external_state_machines() {
    let dir = TempDir::new("external");
    let out = group(
        &dir,
        "node = \"DefStateMachine\"\nwhere = '$.members != null'\ngenerate = [\"StateMachineAc.hpp\"]",
        "module M {\n  state machine External\n  state machine Bodied {\n    initial enter S\n    state S\n  }\n}\n",
    );
    assert_eq!(names(&out, dir.path()), ["BodiedStateMachineAc.hpp"]);
}

/// Many definitions collapsing onto one stem must dedup, not repeat: a duplicate
/// `add_custom_command(OUTPUT ...)` is a build error.
#[test]
fn name_expression_overrides_the_stem() {
    let dir = TempDir::new("name");
    let out = group(
        &dir,
        "node = \"DefArray\"\nname = '\"FppConstants\"'\ngenerate = [\"Ac.hpp\", \"Ac.cpp\"]",
        MODEL,
    );
    assert_eq!(
        names(&out, dir.path()),
        ["FppConstantsAc.cpp", "FppConstantsAc.hpp"]
    );
}

#[test]
fn unknown_field_names_the_alternatives() {
    let dir = TempDir::new("badfield");
    let out = group(
        &dir,
        "node = \"DefTopology\"\nwhere = '$.is_deploy'\ngenerate = [\"TopologyAc.hpp\"]",
        MODEL,
    );
    assert_eq!(out.status.code(), Some(1));
    let text = stderr(&out);
    assert!(text.contains("has no field `is_deploy`"), "{text}");
    // The real field names, rather than a guess at which was meant.
    assert!(text.contains("is_deployment"), "{text}");
}

#[test]
fn definitions_spliced_in_by_include_are_found() {
    let dir = TempDir::new("include");
    dir.write("frag.fppi", "array Inc = [2] U8\n");
    let out = group(
        &dir,
        "node = \"DefArray\"\ngenerate = [\"ArrayAc.hpp\"]",
        "module M {\n  include \"frag.fppi\"\n}\n",
    );
    assert_eq!(names(&out, dir.path()), ["IncArrayAc.hpp"]);
}

#[test]
fn included_metadata_distinguishes_spliced_definitions() {
    let dir = TempDir::new("included");
    dir.write("frag.fppi", "array Inc = [2] U8\n");
    let model = "module M {\n  array Own = [1] U8\n  include \"frag.fppi\"\n}\n";
    let select = |where_: &str| {
        let out = group(
            &dir,
            &format!("node = \"DefArray\"\nwhere = '{where_}'\ngenerate = [\"Ac.hpp\"]"),
            model,
        );
        names(&out, dir.path())
    };
    assert_eq!(select("$@included"), ["IncAc.hpp"]);
    assert_eq!(select("!$@included"), ["OwnAc.hpp"]);
}

/// A stem is model-derived, so these are reachable from the FPP source, not only
/// from a hand-written expression.
#[test]
fn a_stem_that_would_corrupt_the_list_is_rejected() {
    let dir = TempDir::new("stemchars");
    let model = "module M {\n@ tag a/b;c\npassive component C { }\n}\n";

    // A `/` or `;` straight out of an annotation; an embedded newline; and an
    // absolute path, which `Path::join` would let silently replace `-d`.
    for name in [
        "$@pre[0]",
        r#""a" + "\n" + "b""#,
        r#""a;b""#,
        r#""../../etc/pwn""#,
        "$@file",
    ] {
        let out = group(
            &dir,
            &format!("node = \"DefComponent\"\nname = '{name}'\ngenerate = [\".hpp\"]"),
            model,
        );
        assert_eq!(out.status.code(), Some(1), "name = '{name}' was accepted");
        assert!(
            stderr(&out).contains("cannot appear in a filename"),
            "name = '{name}': {}",
            stderr(&out)
        );
    }
}

#[test]
fn a_kind_that_names_nothing_requires_an_explicit_name() {
    let dir = TempDir::new("nameless");
    let model = "module M {\n  topology T {\n    connections C { a.b -> c.d }\n  }\n}\n";

    // Without a stem the emitted path would be a bare `<dir>/<suffix>` that every
    // match of the group collapses onto.
    let bare = group(&dir, "node = \"Connection\"\ngenerate = [\".hpp\"]", model);
    assert_eq!(bare.status.code(), Some(1));
    assert!(
        stderr(&bare).contains("introduces no name"),
        "{}",
        stderr(&bare)
    );

    let named = group(
        &dir,
        "node = \"Connection\"\nname = '\"conn\"'\ngenerate = [\".hpp\"]",
        model,
    );
    assert_eq!(names(&named, dir.path()), ["conn.hpp"]);
}

/// A malformed query must produce a diagnostic, never a panic or a stack overflow:
/// either of those skips the code that writes the output file, so CMake reports its
/// own `file(STRINGS)` failure instead of our error.
#[test]
fn pathological_queries_diagnose_instead_of_crashing() {
    let dir = TempDir::new("pathological");

    let deep_parens = format!("{}$.is_deployment{}", "(".repeat(3000), ")".repeat(3000));
    let long_chain = vec!["$.is_deployment"; 3000].join(" || ");
    let deep_not = format!("{}$.is_deployment", "!".repeat(3000));
    // An escape before a multi-byte character: the span must not end mid-character,
    // or the diagnostic renderer panics.
    let bad_escape = "$.name == \"\\\u{e9}\"".to_string();

    for where_ in [deep_parens, long_chain, deep_not, bad_escape] {
        let out = group(
            &dir,
            &format!("node = \"DefTopology\"\nwhere = '{where_}'\ngenerate = [\".hpp\"]"),
            MODEL,
        );
        assert_eq!(
            out.status.code(),
            Some(1),
            "expected a diagnosed failure, got {:?} for a {}-char query",
            out.status,
            where_.len()
        );
        assert!(!out.stderr.is_empty(), "a diagnostic must be printed");
    }

    // A reasonable amount of nesting is still accepted.
    let ok = format!("{}$.is_deployment{}", "(".repeat(20), ")".repeat(20));
    let out = group(
        &dir,
        &format!("node = \"DefTopology\"\nwhere = '{ok}'\ngenerate = [\"Ac.cpp\"]"),
        MODEL,
    );
    assert_eq!(names(&out, dir.path()), ["T1Ac.cpp"]);
}

#[test]
fn multi_byte_query_text_is_handled() {
    let dir = TempDir::new("utf8");
    let model = "module M {\n@ h\u{e9}llo w\u{f6}rld\npassive component C { }\n}\n";

    let out = group(
        &dir,
        "node = \"DefComponent\"\nwhere = '$@ contains \"w\u{f6}rld\"'\ngenerate = [\"Ac.cpp\"]",
        model,
    );
    assert_eq!(names(&out, dir.path()), ["CAc.cpp"]);

    // A stray multi-byte character is reported, not panicked on.
    let bad = group(
        &dir,
        "node = \"DefComponent\"\nwhere = '$.name \u{2260} \"x\"'\ngenerate = [\"Ac.cpp\"]",
        model,
    );
    assert_eq!(bad.status.code(), Some(1));
    assert!(
        stderr(&bad).contains("unexpected character"),
        "{}",
        stderr(&bad)
    );
}

/// `?` is a glob metacharacter inside `matches`, not an operator of its own.
#[test]
fn a_bare_question_mark_is_not_an_operator() {
    let dir = TempDir::new("noqmark");

    let stray = group(
        &dir,
        "node = \"DefTopology\"\nwhere = '$.is_deployment ? true'\ngenerate = [\"Ac.cpp\"]",
        MODEL,
    );
    assert_eq!(stray.status.code(), Some(1));
    assert!(
        stderr(&stray).contains("unexpected character"),
        "{}",
        stderr(&stray)
    );

    // ...while it is an ordinary single-character wildcard in a glob.
    let glob = group(
        &dir,
        "node = \"DefTopology\"\nwhere = '$.name matches \"T?\"'\ngenerate = [\"Ac.cpp\"]",
        MODEL,
    );
    assert_eq!(names(&glob, dir.path()), ["T1Ac.cpp", "T2Ac.cpp"]);
}

/// The place of `fpp-check` is said where it is another than the one shown,
/// and nowhere else. (`fpp-check` says 2.0 of the first model, 3.1 of the
/// second.)
#[test]
fn the_place_of_fpp_check_is_said_only_where_it_is_another() {
    let dir = TempDir::new("place_of_fpp_check");
    let body = "node = \"DefComponent\"\ngenerate = [\".x\"]";
    for (model, place) in [
        ("constant\nconstant b = 1\n", Some(":2:0")),
        ("module M {\n  constant a =\n}\n", None),
    ] {
        let out = group(&dir, body, model);
        assert_eq!(out.status.code(), Some(1), "{model}");
        let error = stderr(&out);
        let said: Vec<&str> = error
            .lines()
            .filter(|line| line.contains("`fpp-check` reports this at"))
            .collect();
        assert_eq!(said.len(), usize::from(place.is_some()), "{error}");
        assert!(
            place.is_none_or(|place| said[0].ends_with(place)),
            "{error}"
        );
    }

    // `fpp-check` reads no rules file, so it reports no place in one
    let out = query(&dir, "[[group]]\nwhere =\n", MODEL);
    assert_eq!(out.status.code(), Some(1));
    let error = stderr(&out);
    assert!(error.contains("rules.toml:2:8"), "{error}");
    assert!(!error.contains("fpp-check"), "{error}");
}

/// Every error of the rule language, as the whole standard error: the cases of
/// `query_errors.txt`, each the key and its query after `>>> `, then what is
/// written. (nasa/fpp has no such language to compare with.)
///
/// `FPP_UPDATE_REF=1` rewrites the file; read the difference.
#[test]
fn every_error_of_the_language_is_reported() {
    let dir = TempDir::new("language_errors");
    let file = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/query_errors.txt");
    let expected = std::fs::read_to_string(&file).unwrap();
    let mut actual = String::new();
    for case in expected.lines().filter_map(|l| l.strip_prefix(">>> ")) {
        let (key, query) = case.split_once(' ').unwrap();
        let query = query.replace("{deep}", &"(".repeat(300));
        let body = format!("node = \"DefComponent\"\n{key} = '''{query}'''\ngenerate = [\".x\"]");
        let out = group(&dir, &body, MODEL);
        let error = stderr(&out).replace(&format!("{}/", dir.path().display()), "");
        let error = error.replace(&"(".repeat(300), "{deep}");
        assert_eq!(out.status.code(), Some(1), "{case}: {error}");
        assert!(out.stdout.is_empty(), "{case}");
        let error: String = error
            .lines()
            .map(|l| format!("{}\n", l.trim_end()))
            .collect();
        actual.push_str(&format!(">>> {case}\n{error}"));
    }
    if std::env::var_os("FPP_UPDATE_REF").is_some() {
        std::fs::write(&file, actual).unwrap();
    } else {
        assert_eq!(actual, expected);
    }
}

/// `+` is between two strings or two numbers; `str()` makes a string of a number.
#[test]
fn plus_takes_two_strings_or_two_numbers() {
    let dir = TempDir::new("plus");
    let stem = |name: &str| {
        let out = group(
            &dir,
            &format!(
                "node = \"DefComponent\"\nwhere = '$.name == \"C\"'\nname = '{name}'\ngenerate = [\".x\"]"
            ),
            MODEL,
        );
        names(&out, dir.path())
    };
    assert_eq!(stem(r#"$.name + "1""#), ["C1.x"]);
    assert_eq!(stem("$.name + str(1 + 2)"), ["C3.x"]);
    assert_eq!(stem("$.name + str(true) + str($.name)"), ["CtrueC.x"]);
}

/// Each operator and function on a model where its neighbour answers
/// otherwise: `<` beside `<=`, `ends_with` beside `contains`, `lower` beside
/// `upper`, a separator of `join` beside none.
#[test]
fn each_operator_differs_from_its_neighbour() {
    let dir = TempDir::new("neighbour");
    let model = "@ one\n@ two\npassive component C { }\nactive component Act { }\n";
    let select = |where_: &str, name: &str| {
        let out = group(
            &dir,
            &format!(
                "node = \"DefComponent\"\nwhere = '{where_}'\nname = '{name}'\ngenerate = [\".x\"]"
            ),
            model,
        );
        assert!(out.status.success(), "{where_}: {}", stderr(&out));
        names(&out, dir.path())
    };
    let none: [&str; 0] = [];

    // `C` has two lines of annotation and `Act` none
    assert_eq!(select("len($@) < 2", "$.name"), ["Act.x"]);
    assert_eq!(select("len($@) <= 0", "$.name"), ["Act.x"]);
    assert_eq!(select("len($@) <= 2", "$.name"), ["Act.x", "C.x"]);
    assert_eq!(select("len($@) > 0", "$.name"), ["C.x"]);
    assert_eq!(select("len($@) >= 2", "$.name"), ["C.x"]);
    assert_eq!(select("len($@) >= 3", "$.name"), none);

    // `Act` starts with `A`, has a `c` inside and ends with `t`
    assert_eq!(select(r#"$.name starts_with "A""#, "$.name"), ["Act.x"]);
    assert_eq!(select(r#"$.name starts_with "t""#, "$.name"), none);
    assert_eq!(select(r#"$.name ends_with "ct""#, "$.name"), ["Act.x"]);
    assert_eq!(select(r#"$.name ends_with "c""#, "$.name"), none);
    assert_eq!(select(r#"$.name contains "c""#, "$.name"), ["Act.x"]);

    assert_eq!(select("true", "lower($.name)"), ["act.x", "c.x"]);
    assert_eq!(select("true", "upper($.name)"), ["ACT.x", "C.x"]);
    assert_eq!(select("len($@) > 0", r#"join($@, "_")"#), ["one_two.x"]);
}
