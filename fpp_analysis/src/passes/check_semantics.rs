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
    /// language server collects them all), so a compiler tool stops after
    /// every pass ([`Analysis::stop_after_error`]). The passes that resolve
    /// definitions recursively also stop inside the pass.
    pub fn check_expanded_tu_list(a: &mut Analysis, tul: &[&TransUnit]) -> ControlFlow<()> {
        let tul = || tul.iter().copied();
        ConstructImpliedUseMap.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckUses::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        // The analysis CheckUseDefCycles computes is discarded: the later passes
        // see the use-def bookkeeping as it was before the cycle check
        let visited_symbol_set = std::mem::take(&mut a.visited_symbol_set);
        let use_def_symbol_set = std::mem::take(&mut a.use_def_symbol_set);
        let use_def_matching_list = std::mem::take(&mut a.use_def_matching_list);
        let result = CheckUseDefCycles::new().visit_trans_units(a, tul());
        a.visited_symbol_set = visited_symbol_set;
        a.use_def_symbol_set = use_def_symbol_set;
        a.use_def_matching_list = use_def_matching_list;
        result?;
        a.stop_after_error()?;
        CheckTypeUses::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckExprTypes::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckFrameworkDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        EvalImpliedEnumConsts::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        EvalConstantExprs::new()
            .with_modules(ModuleDefs::new(
                tul(),
                a.generated_expansions.iter().copied(),
            ))
            .visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        FinalizeTypeDefs::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        FinalizeConstantExprs::new().visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckFrameworkConstantValues.check(a);
        a.stop_after_error()?;
        CheckPortDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        let modules = || ModuleDefs::new(tul(), a.generated_expansions.iter().copied());
        let (interface_modules, component_modules) = (modules(), modules());
        CheckInterfaceDefs {
            modules: interface_modules,
        }
        .visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckComponentDefs {
            modules: component_modules,
        }
        .visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckComponentInstanceDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckComponentInstanceDefs::check_id_ranges(a);
        a.stop_after_error()?;
        CheckStateMachineDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckTopologyInstances.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckTopologyDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckTemplateInterfaceArgs.check(a);
        a.stop_after_error()?;
        BuildSpecLocMap.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckSpecLocs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckDictionaryDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        ConstructDictionaryMap.visit_trans_units(a, tul())?;
        a.stop_after_error()?;
        CheckSystemDefs.visit_trans_units(a, tul())?;
        a.stop_after_error()?;

        ControlFlow::Continue(())
    }
}
