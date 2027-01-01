//! The errors in templates that the model never expands. Spec-derived: the
//! reference reports none ("Implementation Gap" in Module Template
//! Definitions of the FPP specification, docs/V4.md).

use crate::navigation_sweep_tests::{scratch, workspace};
use crate::unrelated_error_tests::published;

/// `errors_with` the constant and the type of the framework that types need
fn errors(name: &str, model: &str) -> Vec<(u32, String)> {
    // (used by `string` without a size)
    let prelude = "constant FW_FIXED_LENGTH_STRING_SIZE = 256\ntype FwSizeStoreType = U16\n";
    errors_with(name, model, prelude)
}

/// What is published of `model` and of `prelude`, in a directory of its own
fn errors_with(name: &str, model: &str, prelude: &str) -> Vec<(u32, String)> {
    let directory = scratch(&format!("unexpanded/{name}"));
    std::fs::write(directory.join("m.fpp"), model).unwrap();
    std::fs::write(directory.join("a.fpp"), prelude).unwrap();
    let state = workspace(&directory);
    (published(&state).into_iter())
        .map(|(_, line, message)| (line, message))
        .collect()
}

const PORTS: &str = "port P\ninterface I { output port out: P\nsync input port back: P }\n";

/// Lines count from 0, as published
fn one(name: &str, model: &str, line: u32, message: &str) {
    let errors = errors(name, model);
    assert_eq!(errors.len(), 1, "{name}: {errors:?}");
    assert!(
        errors[0].0 == line && errors[0].1.contains(message),
        "{name}: {errors:?}"
    );
}

#[test]
fn an_error_in_a_template_that_is_never_expanded_is_reported() {
    one(
        "undefined",
        "module M {\n module template T {\n  constant c = nosuch\n }\n}\n",
        2,
        "nosuch",
    );
    one(
        "type",
        "module template T(constant s: string) {\n constant c = s + 1\n}\n",
        1,
        "",
    );
    one(
        "cycle",
        "module template T {\n constant a = b\n constant b = a\n}\n",
        1,
        "cycle",
    );
    let topology = |connection: &str| {
        format!(
            "{PORTS}module template T(instance i: I) {{\n\
             topology Top {{\n instance i\n connections C {{\n  {connection}\n }}\n}}\n}}\n"
        )
    };
    assert_eq!(errors("valid", &topology("i.out -> i.back")), []);
    one("port", &topology("i.nosuch -> i.back"), 7, "nosuch");
    one("direction", &topology("i.back -> i.out"), 7, "direction");
}

/// Review of range types: an abstract type stood for every type parameter, so
/// what asks for a type of a kind was an error.
#[test]
fn a_use_that_some_type_allows_is_not_an_error() {
    for (index, member) in [
        "enum E: D { A, B }",
        "type R = D in [0, 3]",
        "array A = [3] D default [ 1, 2, 3 ]",
        "array A = [3] D default [ \"a\", \"b\", \"c\" ]",
        "array A = [2] D default [ [ 1, 2 ], [ 3, 4 ] ]",
        "array A = [3] D format \"{.3f}\"",
        "array A = [3] D format \"{x}\"",
        "struct S { x: D } default { x = { y = 1 } }",
        "dictionary array A = [3] D",
        "constant c = sizeof(D)",
        "vector V = <3: D> U8 default < 1 >",
        "vector V = <3> D default < 1, 2 >",
        "module Fw { port Cmd; port CmdReg; port CmdResponse; port Tlm; port Time\n\
         port PrmGet; port PrmSet; port PrmVal; type ParamValid; type Time; type Tlm }\n\
         active component C {\n\
         async input port p: P\ncommand recv port a\ncommand reg port b\n\
         command resp port c\ntelemetry port d\ntime get port e\n\
         param get port f\nparam set port g\n\
         telemetry Ch: D low { red 1 }\nparam P1: D default 5\n}",
    ]
    .iter()
    .enumerate()
    {
        let model = format!("{PORTS}module template T(type D, instance i: I) {{\n{member}\n}}\n");
        let found = errors(&format!("type_{index}"), &model);
        assert_eq!(found, [], "{member}");
    }
    let both = "module template T(type D, type E) {\n\
                array A = [3] D default \"a\"\narray B = [3] E default 1\n}\n";
    assert_eq!(errors("two_types", both), []);
}

#[test]
fn an_error_with_every_type_is_one_of_the_template() {
    let template = |member: &str| {
        format!("{PORTS}module template T(type D, instance i: I) {{\n{member}\n}}\n")
    };
    for (index, (member, message)) in [
        ("constant c = nosuch", "nosuch"),
        // (the reference rejects it with an enum, too)
        ("constant c = D.X", "symbol D is not defined"),
        ("array A = [3] U32 default \"x\"", "cannot convert string"),
        ("array A = [3] D default nosuch", "nosuch"),
        ("struct S { x: U8 } default { y = 1 }", "cannot convert"),
        ("struct S { x: D } default { y = 1 }", "cannot convert"),
        ("vector V = <3> U32 default < \"x\" >", "cannot convert"),
        (
            "topology Top {\ninstance i\nconnections C { i.nosuch -> i.back }\n}",
            "nosuch",
        ),
    ]
    .iter()
    .enumerate()
    {
        let found = errors(&format!("every_type_{index}"), &template(member));
        assert_eq!(found.len(), 1, "{member}: {found:?}");
        assert!(found[0].1.contains(message), "{member}: {found:?}");
        assert!(!found[0].1.contains("__fpp"), "{member}: {found:?}");
    }
}

/// Review of the template check: the trial with a string failed without the
/// constant for its size, and no error was one of every trial.
#[test]
fn an_error_with_every_type_needs_no_framework() {
    for (index, (member, message)) in [
        ("array A = [3] U32 default \"x\"", "cannot convert string"),
        ("struct S { x: U8 } default { y = 1 }", "cannot convert"),
        ("constant c = nosuch", "nosuch"),
        ("array A = [3] B\narray B = [3] A", "cycle"),
        (
            "topology Top {\ninstance i\nconnections C { i.back -> i.out }\n}",
            "direction",
        ),
    ]
    .iter()
    .enumerate()
    {
        let model = format!("{PORTS}module template T(type D, instance i: I) {{\n{member}\n}}\n");
        let found = errors_with(&format!("no_framework_{index}"), &model, "");
        assert_eq!(found.len(), 1, "{member}: {found:?}");
        assert!(found[0].1.contains(message), "{member}: {found:?}");
    }
}

#[test]
fn a_default_value_that_does_not_fit_is_an_error() {
    for (index, member) in [
        "array A = [3] U8 default 300",
        "array A = [2] U8 default [ 1, 300 ]",
        "struct S { x: I8 } default { x = 200 }",
        "array A = [3] U8 in [0, 5] default 9",
        "vector V = <3> U8 default < 300 >",
        "constant c = 300\narray A = [3] U8 default c",
    ]
    .iter()
    .enumerate()
    {
        for (params, kind) in [("", "none"), ("type D", "type")] {
            let model = format!("module template T({params}) {{\n{member}\n}}\n");
            let found = errors(&format!("unfit_{kind}_{index}"), &model);
            assert_eq!(found.len(), 1, "{member}, {kind}: {found:?}");
        }
    }
    let depends = "module template T(constant n: I32) {\narray A = [3] U8 default n * 300\n}\n";
    assert_eq!(errors("unfit_argument", depends), []);
}

#[test]
fn what_depends_on_an_argument_is_not_an_error() {
    let model = format!(
        "{PORTS}module Svc {{\n\
         module template T(constant n: U32, constant s: string, type D, instance i: I) {{\n\
         array A = [n] U32 default [ 1, 2, 3 ]\n\
         array B = [3] D default 0\n\
         enum E {{ X = n, Y = 1 }}\n\
         constant c = 10 / (n - 1)\n\
         struct S {{ x: U8 }} default {{ x = n + 300 }}\n\
         active component C {{ async input port p: P }}\n\
         instance c1: Svc.C base id n queue size n\n\
         instance c2: C base id n queue size n\n\
         }}\n\
         module template U {{ passive component C {{ sync input port q: P }}\n\
         instance c1: C base id 0 }}\n\
         passive component C {{ }}\n\
         }}\n"
    );
    assert_eq!(errors("depends", &model), []);
    // a use that the definition of a state machine implies, by its full name
    let model = "module template T(constant n: U32) {\n enum E { A = n }\n\
                 state machine SM {\n signal s: E\n action a\n initial enter S\n\
                 state S { on s do { a } enter S } } }\n";
    assert_eq!(errors("global", model), []);
}

#[test]
fn an_expanded_template_is_reported_once() {
    let model =
        "module template T(constant n: U32) {\n constant c = nosuch\n}\nexpand T(constant 1)\n";
    assert_eq!(errors("expanded", model).len(), 1);
    // one error of each template
    let model = "module template T { constant c = nosuch }\nmodule template U { constant c = nosuch\n constant d = nosuch }\n";
    assert_eq!(errors("two", model).len(), 2);
}
