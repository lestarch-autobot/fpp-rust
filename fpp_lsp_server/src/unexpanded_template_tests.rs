//! The errors in templates that the model never expands. Spec-derived: the
//! reference reports none ("Implementation Gap" in Module Template
//! Definitions of the FPP specification, docs/V4.md).

use crate::navigation_sweep_tests::{scratch, workspace};
use crate::unrelated_error_tests::published;

/// What is published of `models`, each in a directory of its own
fn errors(name: &str, model: &str) -> Vec<(u32, String)> {
    let directory = scratch(&format!("unexpanded/{name}"));
    std::fs::write(directory.join("m.fpp"), model).unwrap();
    // (used by `string` without a size)
    let prelude = "constant FW_FIXED_LENGTH_STRING_SIZE = 256\ntype FwSizeStoreType = U16\n";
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
