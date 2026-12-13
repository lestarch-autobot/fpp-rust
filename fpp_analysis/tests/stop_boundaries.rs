//! A compiler tool stops after the pass that reports the first error
//! ([`Analysis::stop_after_error`]), as the reference does.
//!
//! A tool prints only its first error, so its output does not show whether
//! the later passes ran (`scripts/differential-pass-boundaries.py`). Here
//! every diagnostic is kept: on a model with an error for each of two
//! passes, an analysis that stops reports the error of the earlier pass
//! and nothing else.

use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::{DiagnosticData, DiagnosticEmitter, Level, SourceFile};
use std::cell::RefCell;

thread_local! {
    /// The messages of the errors reported so far
    static ERRORS: RefCell<Vec<String>> = const { RefCell::new(vec![]) };
}

/// Keeps the message of every error
struct Keep;

impl DiagnosticEmitter for Keep {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        if matches!(diagnostic.level, Level::Error) {
            ERRORS.with_borrow_mut(|errors| errors.push(diagnostic.message));
        }
    }
}

enum Part {
    /// Definitions to add after the prelude
    Add(&'static str),
    /// A line of the prelude and the line to put in its place
    Replace(&'static str, &'static str),
}
use Part::{Add, Replace};

/// The passes in the order of the reference (`CheckSemantics.scala`), each
/// with a model part whose only error it reports. `ConstructImpliedUseMap`
/// reports none. The parts are those of
/// `scripts/differential-pass-boundaries.py`, which checks against the
/// reference that each part fails in its pass.
const PASSES: &[(&str, Option<Part>)] = &[
    (
        "ExpandSyntaxAndEnterSymbols",
        Some(Add("constant p00 = 0\nconstant p00 = 1\n")),
    ),
    ("ConstructImpliedUseMap", None),
    ("CheckUses", Some(Add("constant p02 = p02undefined\n"))),
    ("CheckUseDefCycles", Some(Add("constant p03 = p03\n"))),
    ("CheckTypeUses", Some(Add("enum P04: F32 { A }\n"))),
    ("CheckExprTypes", Some(Add("constant p05 = 1 + \"a\"\n"))),
    (
        "CheckFrameworkDefs",
        Some(Add("type FwAssertArgType = string\n")),
    ),
    (
        "EvalImpliedEnumConsts",
        Some(Add("enum P07 { A = 1, B }\n")),
    ),
    ("EvalConstantExprs", Some(Add("constant p08 = 1 / 0\n"))),
    ("FinalizeTypeDefs", Some(Add("array P09 = [0] U32\n"))),
    (
        "FinalizeConstantExprs",
        Some(Add("array P10A = [3] U32\n\
             module template P10M(constant b: P10A) {\n  constant c = [ 1, b ]\n  constant e = c[0][3]\n}\n\
             expand P10M(constant [2, 3, 5])\n")),
    ),
    (
        "CheckFrameworkConstantValues",
        Some(Replace(
            "constant FW_FIXED_LENGTH_STRING_SIZE = STRING_SIZE\n",
            "constant FW_FIXED_LENGTH_STRING_SIZE = -1\n",
        )),
    ),
    ("CheckPortDefs", Some(Add("port P12(a: U32, a: U32)\n"))),
    (
        "CheckInterfaceDefs",
        Some(Add(
            "port P13P\ninterface P13 {\n  sync input port p: P13P\n  sync input port p: P13P\n}\n",
        )),
    ),
    (
        "CheckComponentDefs",
        Some(Add(
            "port P14P\npassive component P14 {\n  async input port p: P14P\n}\n",
        )),
    ),
    (
        "CheckComponentInstanceDefs",
        Some(Add(
            "passive component P15C {}\ninstance p15: P15C base id 0x15000 queue size 10\n",
        )),
    ),
    (
        "CheckComponentInstanceDefs.checkIdRanges",
        Some(Add(
            "passive component P16C {\n  telemetry port tlmOut\n  time get port timeGetOut\n  telemetry T: U32\n}\n\
             instance p16a: P16C base id 0x16000\ninstance p16b: P16C base id 0x16000\n",
        )),
    ),
    (
        "CheckStateMachineDefs",
        Some(Add(
            "state machine P17 {\n  state S\n  state S\n  initial enter S\n}\n",
        )),
    ),
    (
        "CheckTopologyInstances",
        Some(Add(
            "passive component P18C {}\ninstance p18: P18C base id 0x18000\n\
             topology P18T {\n  instance p18\n  instance p18\n}\n",
        )),
    ),
    (
        "CheckTopologyDefs",
        Some(Add("port P19P\nport P19Q\n\
             passive component P19C {\n  output port o: P19P\n  sync input port i: P19Q\n}\n\
             instance p19: P19C base id 0x19000\n\
             topology P19T {\n  instance p19\n  connections C { p19.o -> p19.i }\n}\n")),
    ),
    (
        "CheckTemplateInterfaceArgs",
        Some(Add(
            "port P20P\ninterface P20I {\n  sync input port pIn: P20P\n  output port pOut: P20P\n}\n\
             passive component P20C {\n  sync input port pIn: P20P\n}\n\
             instance p20: P20C base id 0x20000\n\
             module template P20T(instance i: P20I) {\n  topology Top {\n    instance i\n  }\n}\n\
             module P20M {\n  expand P20T(instance p20)\n}\n",
        )),
    ),
    (
        "BuildSpecLocMap",
        Some(Add(
            "locate constant p21 at \"p21a.fpp\"\nlocate constant p21 at \"p21b.fpp\"\n",
        )),
    ),
    (
        "CheckSpecLocs",
        Some(Add(
            "locate constant p22 at \"p22.fpp\"\nconstant p22 = 0\n",
        )),
    ),
    (
        "CheckDictionaryDefs",
        Some(Add("dictionary constant p23 = { x = 1 }\n")),
    ),
    (
        "ConstructDictionaryMap",
        Some(Add(
            "passive component P24C {\n  time get port timeGetOut\n  telemetry port tlmOut\n  telemetry T: U32\n}\n\
             instance p24: P24C base id 0x24000\n\
             deployment topology P24T {\n  instance p24\n  telemetry packets P {\n\
             \x20   packet P group 0 {\n      p24.T\n    }\n    packet P group 1 {\n      p24.T\n    }\n\
             \x20 }\n}\n",
        )),
    ),
    (
        "CheckSystemDefs",
        Some(Add("topology P25T {}\nsystem P25S: P25T\n")),
    ),
];

/// The prelude with `parts`, in that order
fn model(parts: &[&Part]) -> String {
    let path = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../tests/generators/unit-b/prelude.fpp"
    );
    let mut prelude = std::fs::read_to_string(path).expect("the prelude");
    let mut text = String::new();
    for part in parts {
        match part {
            Add(definitions) => text += definitions,
            Replace(old, new) => {
                assert!(prelude.contains(old), "{old}");
                prelude = prelude.replace(old, new);
            }
        }
    }
    prelude + &text
}

/// The message of every error of the semantic check of `model`, which
/// stops after an error if `stop`
fn errors(model: String, stop: bool) -> Vec<String> {
    let mut ctx = fpp_core::CompilerContext::new(Keep);
    ERRORS.take();
    fpp_core::run(&mut ctx, || {
        let ast = fpp_parser::parse(
            SourceFile::new("model.fpp", model),
            |p| p.trans_unit(),
            None,
        );
        let mut a = Analysis::new();
        if stop {
            a.stop_after_error = Some(|_work| ERRORS.with_borrow(|errors| !errors.is_empty()));
        }
        let _ = CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, &mut [ast]);
    });
    ERRORS.take()
}

/// The passes that report an error, with their parts
fn failing() -> Vec<(&'static str, &'static Part)> {
    PASSES
        .iter()
        .filter_map(|(pass, part)| Some((*pass, part.as_ref()?)))
        .collect()
}

/// The passes after whose error the analysis reports no error of a later
/// pass, stop or no stop: the test below cannot fail on the stop that
/// follows one of these
const NO_LATER_ERROR: &[&str] = &[
    "CheckUseDefCycles",
    "CheckExprTypes",
    "EvalConstantExprs",
    "FinalizeTypeDefs",
    "FinalizeConstantExprs",
];

/// The passes that report a second error of their own before the analysis
/// stops. A tool prints the first only.
const SECOND_ERROR: &[&str] = &["CheckStateMachineDefs"];

/// The pairs `(earlier, later)` of passes where `later` is not the next
/// pass that reports an error: the error of each pass between the two is
/// not reported after the error of `earlier`, stop or no stop
const NOT_ADJACENT: &[(&str, &str)] = &[];

#[test]
fn each_part_is_an_error_of_its_own_and_the_prelude_has_none() {
    assert_eq!(errors(model(&[]), false), [""; 0]);
    let (mut seen, mut second_error) = (std::collections::BTreeSet::new(), vec![]);
    for (pass, part) in failing() {
        let alone = errors(model(&[part]), true);
        assert!(!alone.is_empty(), "{pass}");
        assert!(
            seen.insert(alone[0].clone()),
            "{pass} reports what another pass does"
        );
        if alone.len() > 1 {
            second_error.push(pass);
        }
    }
    assert_eq!(second_error, SECOND_ERROR);
}

/// With the error of a pass and the error of a later pass, the analysis
/// reports the first and stops before the second: this fails when the
/// stops between the two are removed. The later pass is the first whose
/// error an analysis that does not stop reports on the model.
#[test]
fn the_analysis_stops_after_the_pass_of_the_first_error() {
    let failing = failing();
    let (mut ran_on, mut no_later_error, mut not_adjacent) = (vec![], vec![], vec![]);
    for (index, (earlier, earlier_part)) in failing.iter().enumerate() {
        let alone = errors(model(&[earlier_part]), true);
        let pair = failing[index + 1..].iter().find_map(|(later, later_part)| {
            let later_error = errors(model(&[later_part]), true).swap_remove(0);
            let both = model(&[later_part, earlier_part]);
            let all = errors(both.clone(), false);
            assert_eq!(all[0], alone[0], "{earlier}, {later}");
            all.contains(&later_error).then_some((later, both))
        });
        let Some((later, both)) = pair else {
            if index + 1 < failing.len() {
                no_later_error.push(*earlier);
            }
            continue;
        };
        if *later != failing[index + 1].0 {
            not_adjacent.push((*earlier, *later));
        }
        if errors(both, true) != alone {
            ran_on.push(format!("{later} ran after the error of {earlier}"));
        }
    }
    assert!(ran_on.is_empty(), "{ran_on:#?}");
    assert_eq!(no_later_error, NO_LATER_ERROR);
    assert_eq!(not_adjacent, NOT_ADJACENT);
}

/// The number of passes after `ExpandSyntaxAndEnterSymbols` that an
/// analysis of `model` that stops after an error begins
fn passes_begun(model: String) -> u32 {
    let mut ctx = fpp_core::CompilerContext::new(Keep);
    ERRORS.take();
    let mut begun = 0;
    fpp_core::run(&mut ctx, || {
        let ast = fpp_parser::parse(
            SourceFile::new("model.fpp", model),
            |p| p.trans_unit(),
            None,
        );
        let mut a = Analysis::new();
        a.stop_after_error = Some(|_work| ERRORS.with_borrow(|errors| !errors.is_empty()));
        let _ = CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, &mut [ast]);
        begun = a.passes_begun;
    });
    begun
}

/// The pass that reports the first error is the last that begins. The
/// errors do not show this for every pass (`NO_LATER_ERROR`); the count of
/// the passes begun does: it fails when the stop after any pass but the
/// last is removed, since the next pass then begins.
#[test]
fn no_pass_begins_after_the_pass_of_the_first_error() {
    assert_eq!(passes_begun(model(&[])) as usize, PASSES.len() - 1);
    for (index, (pass, part)) in PASSES.iter().enumerate() {
        if let Some(part) = part {
            assert_eq!(passes_begun(model(&[part])) as usize, index, "{pass}");
        }
    }
}

/// The passes that also stop after the definition that reports an error,
/// as the reference does: its visit of the next definition is not reached
const STOP_INSIDE: &[&str] = &[
    "CheckInterfaceDefs",
    "CheckComponentDefs",
    "CheckComponentInstanceDefs",
    "CheckStateMachineDefs",
    "CheckTopologyInstances",
    "CheckTopologyDefs",
];

/// With two definitions that each have the error of one pass, the analysis
/// reports the errors of the first and none of the second: this fails when
/// a stop inside the pass is removed, though the stop after the pass
/// remains. An analysis that does not stop reports both.
#[test]
fn a_pass_stops_after_the_definition_of_the_first_error() {
    let failing = failing();
    let parts = STOP_INSIDE.iter().map(|pass| {
        let (_, part) = failing.iter().find(|(name, _)| name == pass).expect(pass);
        let Add(first) = part else { panic!("{pass}") };
        (*pass, *first)
    });
    for (pass, first) in parts.chain(LATE_IN_DEFINITION.iter().copied()) {
        // The same definitions under other names
        let second = first.replace("P1", "Q1").replace("p1", "q1");
        let alone = errors(prelude_with(first), true);
        let other = errors(prelude_with(&second), true);
        assert!(!alone.is_empty() && !other.is_empty(), "{pass}");
        let both = format!("{first}{second}");
        assert_eq!(errors(prelude_with(&both), true), alone, "{pass}");
        let all = errors(prelude_with(&both), false);
        assert!(all.len() >= alone.len() + other.len(), "{pass}: {all:#?}");
    }
}

/// Definitions whose error the pass reports at the end of the definition
/// (the resolution of an interface or a topology, the init specifiers of
/// an instance), where the pass has a stop of its own
const LATE_IN_DEFINITION: &[(&str, &str)] = &[
    (
        "CheckInterfaceDefs",
        "port P13P\ninterface P13A { sync input port p: P13P }\ninterface P13B { sync input port p: P13P }\n\
         interface P13 {\n  import P13A\n  import P13B\n}\n",
    ),
    (
        "CheckComponentInstanceDefs",
        "passive component P15C {}\ninstance p15: P15C base id 0x15000 {\n  phase 0 \"a\"\n  phase 0 \"b\"\n}\n",
    ),
    (
        "CheckTopologyDefs",
        "port P19P\npassive component P19C {\n  output port o: P19P\n  sync input port i: P19P\n}\n\
         instance p19: P19C base id 0x19000\n\
         topology P19T {\n  instance p19\n  connections C {\n    p19.o[0] -> p19.i\n    p19.o[0] -> p19.i\n  }\n}\n",
    ),
];

/// The prelude with `definitions` after it
fn prelude_with(definitions: &str) -> String {
    model(&[]) + definitions
}

/// An interface and a topology with two errors each: one that the visit of
/// the members reports and one that the resolution reports after it
const EARLY_AND_LATE: &[(&str, &str)] = &[
    (
        "CheckInterfaceDefs",
        "port P13P\ninterface P13A { sync input port p: P13P }\ninterface P13B { sync input port p: P13P }\n\
         interface P13 {\n  sync input port d: P13P\n  sync input port d: P13P\n  import P13A\n  import P13B\n}\n",
    ),
    (
        "CheckTopologyDefs",
        "port P19P\nport P19Q\n\
         passive component P19C {\n  output port o: P19P\n  sync input port i: P19P\n  sync input port j: P19Q\n}\n\
         instance p19: P19C base id 0x19000\n\
         topology P19T {\n  instance p19\n  connections C {\n    p19.o[0] -> p19.i\n    p19.o[0] -> p19.i\n    \
         p19.o[1] -> p19.j\n  }\n}\n",
    ),
];

/// The resolution of a definition does not begin after an error of its
/// members: this fails when the stop between the two is removed, though
/// the stop after the resolution remains
#[test]
fn a_definition_is_not_resolved_after_an_error_of_its_members() {
    for (pass, definition) in EARLY_AND_LATE {
        let stopped = errors(prelude_with(definition), true);
        let all = errors(prelude_with(definition), false);
        assert_eq!(stopped.len(), 1, "{pass}: {stopped:#?}");
        assert_eq!(all.len(), 2, "{pass}: {all:#?}");
        assert_eq!(stopped[0], all[0], "{pass}");
    }
}

/// The next definition is not visited after an error of the resolution of
/// a definition: this fails when the stop after the resolution is removed,
/// though the stop after the visit of the members remains (it lets the
/// members of the next definition report their error first)
#[test]
fn no_definition_is_visited_after_an_error_of_a_resolution() {
    let failing = failing();
    for (pass, late) in LATE_IN_DEFINITION {
        if !EARLY_AND_LATE.iter().any(|(name, _)| name == pass) {
            continue;
        }
        let (_, part) = failing.iter().find(|(name, _)| name == pass).expect(pass);
        let Add(early) = part else { panic!("{pass}") };
        // The definitions of the part under other names
        let early = early.replace("P1", "Q1").replace("p1", "q1");
        let alone = errors(prelude_with(late), true);
        assert_eq!(alone.len(), 1, "{pass}: {alone:#?}");
        let both = format!("{late}{early}");
        assert_eq!(errors(prelude_with(&both), true), alone, "{pass}");
        let all = errors(prelude_with(&both), false);
        assert_eq!(all.len(), 2, "{pass}: {all:#?}");
    }
}
