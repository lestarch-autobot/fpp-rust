use crate::analysis::Analysis;
use crate::passes::{
    BuildSpecLocMap, CheckComponentDefs, CheckComponentInstanceDefs, CheckDictionaryDefs,
    CheckExprTypes, CheckFrameworkConstantValues, CheckFrameworkDefs, CheckInterfaceDefs,
    CheckPortDefs, CheckSpecLocs, CheckStateMachineDefs, CheckSystemDefs,
    CheckTemplateInterfaceArgs, CheckTopologyDefs, CheckTopologyInstances, CheckTypeUses,
    CheckUseDefCycles, CheckUses, ConstructDictionaryMap, ConstructImpliedUseMap,
    EvalConstantExprs, EvalImpliedEnumConsts, ExpandSyntaxAndEnterSymbols, FinalizeConstantExprs,
    FinalizeTypeDefs,
};
use crate::semantics::ModuleDefs;
use fpp_ast::{TransUnit, Visitor};
use fpp_core::FileReader;
use std::ops::ControlFlow;

/// Check semantics for a list of translation units
pub struct CheckSemantics;

impl CheckSemantics {
    pub fn tu_list<R: FileReader>(
        a: &mut Analysis,
        reader: R,
        tul: &mut [TransUnit],
    ) -> ControlFlow<()> {
        ExpandSyntaxAndEnterSymbols::tu_list(a, reader, tul)?;
        Self::check_expanded_tu_list(a, &tul.iter().collect::<Vec<_>>())
    }

    /// The steps of [`CheckSemantics::tu_list`] that follow
    /// [`ExpandSyntaxAndEnterSymbols::tu_list`]: check the semantics of the
    /// expanded translation units, whose symbols are entered in `a`.
    ///
    /// The passes run in the order of the reference's `CheckSemantics.tuList`.
    /// There every pass is one step of a `for` over `Result`, so the first
    /// error ends the list; here a pass reports its error and goes on (the
    /// language server collects them all), and so does the list: a compiler
    /// tool prints the first error reported, which is the same either way
    /// (`scripts/differential-pass-boundaries.py`), so there is no stop
    /// between two passes. The two stops of a compiler tool
    /// ([`Analysis::stop_after_error`]) are where going on costs more than
    /// the model is large: after the resolution of an interface and of a
    /// topology (`HISTORY.md`, "Stops").
    pub fn check_expanded_tu_list(a: &mut Analysis, tul: &[&TransUnit]) -> ControlFlow<()> {
        let _typed = crate::semantics::TypedValues::begin();
        let tul = || tul.iter().copied();
        use crate::analysis::Pass;
        ConstructImpliedUseMap.visit_trans_units(a, tul()).pass(a)?;
        CheckUses::new().visit_trans_units(a, tul()).pass(a)?;
        // The analysis CheckUseDefCycles computes is discarded: the later passes
        // see the use-def bookkeeping as it was before the cycle check
        let visited_symbol_set = std::mem::take(&mut a.visited_symbol_set);
        let use_def_symbol_set = std::mem::take(&mut a.use_def_symbol_set);
        let use_def_matching_list = std::mem::take(&mut a.use_def_matching_list);
        let result = CheckUseDefCycles::new().visit_trans_units(a, tul());
        a.visited_symbol_set = visited_symbol_set;
        a.use_def_symbol_set = use_def_symbol_set;
        a.use_def_matching_list = use_def_matching_list;
        // In an analysis that goes on (`Analysis::go_on_past_errors`),
        // every member from which a cycle is reached has ended this pass
        // and is left out of the passes below, which follow the uses of a
        // definition and end only when there is no cycle
        result.pass(a)?;
        CheckTypeUses::new().visit_trans_units(a, tul()).pass(a)?;
        CheckExprTypes::new().visit_trans_units(a, tul()).pass(a)?;
        CheckFrameworkDefs.visit_trans_units(a, tul()).pass(a)?;
        EvalImpliedEnumConsts::new()
            .visit_trans_units(a, tul())
            .pass(a)?;
        EvalConstantExprs::new()
            .with_modules(ModuleDefs::new(
                tul(),
                a.generated_expansions.iter().copied(),
            ))
            .visit_trans_units(a, tul())
            .pass(a)?;
        FinalizeTypeDefs::new()
            .visit_trans_units(a, tul())
            .pass(a)?;
        FinalizeConstantExprs::new()
            .visit_trans_units(a, tul())
            .pass(a)?;
        CheckFrameworkConstantValues.check(a).pass(a)?;
        CheckPortDefs.visit_trans_units(a, tul()).pass(a)?;
        let modules = || ModuleDefs::new(tul(), a.generated_expansions.iter().copied());
        let (interface_modules, component_modules) = (modules(), modules());
        CheckInterfaceDefs {
            modules: interface_modules,
        }
        .visit_trans_units(a, tul())
        .pass(a)?;
        CheckComponentDefs {
            modules: component_modules,
        }
        .visit_trans_units(a, tul())
        .pass(a)?;
        CheckComponentInstanceDefs
            .visit_trans_units(a, tul())
            .pass(a)?;
        CheckComponentInstanceDefs::check_id_ranges(a).pass(a)?;
        CheckStateMachineDefs.visit_trans_units(a, tul()).pass(a)?;
        CheckTopologyInstances.visit_trans_units(a, tul()).pass(a)?;
        CheckTopologyDefs.visit_trans_units(a, tul()).pass(a)?;
        CheckTemplateInterfaceArgs.check(a).pass(a)?;
        BuildSpecLocMap.visit_trans_units(a, tul()).pass(a)?;
        CheckSpecLocs.visit_trans_units(a, tul()).pass(a)?;
        CheckDictionaryDefs.visit_trans_units(a, tul()).pass(a)?;
        ConstructDictionaryMap.visit_trans_units(a, tul()).pass(a)?;
        CheckSystemDefs.visit_trans_units(a, tul()).pass(a)?;
        ControlFlow::Continue(())
    }
}

#[cfg(test)]
mod tests {
    /// Every step of the list of passes ends in `.pass(a)?`
    /// (`Analysis::after_pass`): a step that reports and is not one leaves
    /// out nothing of what depends on its error, in an analysis that goes
    /// on (fifteenth review, finding 1: three checks were called so). And
    /// no pass makes a diagnostic of its own, which `SemanticError::emit`
    /// would not count for the member it is in.
    #[test]
    fn every_step_of_the_list_is_a_pass() {
        let source = include_str!("check_semantics.rs");
        let list = source
            .split_once("pub fn check_expanded_tu_list")
            .and_then(|(_, rest)| rest.split_once("ControlFlow::Continue(())"))
            .map(|(list, _)| list)
            .expect("the list of passes");
        let code: String = (list.lines())
            .filter(|line| !line.trim_start().starts_with("//"))
            .collect::<Vec<_>>()
            .join("\n");
        // Every statement of the list is a pass, whatever it calls
        // (sixteenth review: only three patterns of a call were
        // recognized, so a check called otherwise was not seen), but
        // these, which are written here in full and call no check
        let no_checks = [
            "let _typed = crate::semantics::TypedValues::begin()",
            "let tul = || tul.iter().copied()",
            "use crate::analysis::Pass",
            "let visited_symbol_set = std::mem::take(&mut a.visited_symbol_set)",
            "let use_def_symbol_set = std::mem::take(&mut a.use_def_symbol_set)",
            "let use_def_matching_list = std::mem::take(&mut a.use_def_matching_list)",
            // (its bookkeeping is restored first: `result.pass(a)?`)
            "let result = CheckUseDefCycles::new().visit_trans_units(a, tul())",
            "a.visited_symbol_set = visited_symbol_set",
            "a.use_def_symbol_set = use_def_symbol_set",
            "a.use_def_matching_list = use_def_matching_list",
            "let modules = || ModuleDefs::new(tul(), a.generated_expansions.iter().copied())",
            "let (interface_modules, component_modules) = (modules(), modules())",
        ];
        let body = code.split_once('{').expect("the body of the list").1;
        let (mut steps, mut others) = (0, 0);
        for statement in body.split(';') {
            let statement = statement.split_whitespace().collect::<Vec<_>>().join(" ");
            if statement.is_empty() {
                continue;
            }
            if statement.ends_with(".pass(a)?") {
                steps += 1;
            } else {
                assert!(
                    no_checks.contains(&statement.as_str()),
                    "a statement of the list is no pass: {statement}"
                );
                others += 1;
            }
        }
        assert_eq!(others, no_checks.len(), "the statements that are no pass");
        assert_eq!(steps, 25, "the steps of the list");
        let passes = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("src/passes");
        let mut files = vec![passes];
        let mut read = 0;
        while let Some(path) = files.pop() {
            if path.is_dir() {
                files.extend(
                    std::fs::read_dir(&path)
                        .unwrap()
                        .flatten()
                        .map(|e| e.path()),
                );
            } else if path.extension().is_some_and(|e| e == "rs") {
                let text = std::fs::read_to_string(&path).unwrap();
                read += 1;
                assert!(
                    !text.contains(concat!("Diag", "nostic")),
                    "{} makes a diagnostic of its own",
                    path.display()
                );
            }
        }
        assert!(read > 40, "{read} files of passes");
    }
}
