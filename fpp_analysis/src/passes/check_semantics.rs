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
        a.stop_after_error()?;
        Self::check_expanded_tu_list(a, &tul.iter().collect::<Vec<_>>())
    }

    /// The steps of [`CheckSemantics::tu_list`] that follow
    /// [`ExpandSyntaxAndEnterSymbols::tu_list`]: check the semantics of the
    /// expanded translation units, whose symbols are entered in `a`.
    ///
    /// The passes run in the order of the reference's `CheckSemantics.tuList`.
    /// There every pass is one step of a `for` over `Result`, so the first
    /// error ends the list; here a pass reports its error and goes on (the
    /// language server collects them all), so a compiler tool stops
    /// ([`Analysis::stop_after_error`]) after every pass that goes on after
    /// its error. There is no stop after a pass that reports none, after
    /// one whose visit ends with its error, nor after one that stops
    /// itself after each definition: `tests/stop_boundaries.rs` fails
    /// when a stop that is here is removed.
    pub fn check_expanded_tu_list(a: &mut Analysis, tul: &[&TransUnit]) -> ControlFlow<()> {
        let _typed = crate::semantics::TypedValues::begin();
        let tul = || tul.iter().copied();
        a.passes_begun += 1;
        // No stop after this pass: it reports no error
        ConstructImpliedUseMap.visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckUses::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        // The analysis CheckUseDefCycles computes is discarded: the later passes
        // see the use-def bookkeeping as it was before the cycle check
        let visited_symbol_set = std::mem::take(&mut a.visited_symbol_set);
        let use_def_symbol_set = std::mem::take(&mut a.use_def_symbol_set);
        let use_def_matching_list = std::mem::take(&mut a.use_def_matching_list);
        let result = CheckUseDefCycles::new().visit_trans_units(a, tul());
        a.visited_symbol_set = visited_symbol_set;
        a.use_def_symbol_set = use_def_symbol_set;
        a.use_def_matching_list = use_def_matching_list;
        // The visit ends with the error of the pass: no stop
        result?;
        a.passes_begun += 1;
        CheckTypeUses::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        CheckExprTypes::new().visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckFrameworkDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        EvalImpliedEnumConsts::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        EvalConstantExprs::new()
            .with_modules(ModuleDefs::new(
                tul(),
                a.generated_expansions.iter().copied(),
            ))
            .visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        FinalizeTypeDefs::new().visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        FinalizeConstantExprs::new().visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckFrameworkConstantValues.check(a);
        a.stop_after_error()?;
        a.passes_begun += 1;
        CheckPortDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        let modules = || ModuleDefs::new(tul(), a.generated_expansions.iter().copied());
        let (interface_modules, component_modules) = (modules(), modules());
        CheckInterfaceDefs {
            modules: interface_modules,
        }
        .visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckComponentDefs {
            modules: component_modules,
        }
        .visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckComponentInstanceDefs.visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckComponentInstanceDefs::check_id_ranges(a);
        a.stop_after_error()?;
        a.passes_begun += 1;
        CheckStateMachineDefs.visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckTopologyInstances.visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckTopologyDefs.visit_trans_units(a, tul())?;
        a.passes_begun += 1;
        CheckTemplateInterfaceArgs.check(a);
        a.stop_after_error()?;
        a.passes_begun += 1;
        BuildSpecLocMap.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        CheckSpecLocs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        CheckDictionaryDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        ConstructDictionaryMap.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        a.passes_begun += 1;
        CheckSystemDefs.visit_trans_units(a, tul())?;
        // No stop here: no pass follows, and the tool looks for an error itself
        ControlFlow::Continue(())
    }
}
