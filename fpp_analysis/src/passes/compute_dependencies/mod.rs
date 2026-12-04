//! Dependency analysis (`fpp-depend`).
//!
//! Ports `analysis/ComputeDependencies` of the Scala implementation. The
//! dependencies of a model are the files that the location specifiers of the
//! model name for the definitions that the model uses, and the dependencies
//! of those files in turn. The results are the dependency fields of
//! [`Analysis`].

mod add_dependencies;
mod build_spec_loc_map;
mod framework;

pub use build_spec_loc_map::*;
pub use framework::*;

use crate::Analysis;
use crate::passes::ConstructImpliedUseMap;
use crate::passes::expand_syntax_and_enter_symbols::ReaderRef;
use add_dependencies::AddDependencies;
use fpp_ast::{TransUnit, Visitor};
use fpp_core::FileReader;
use std::ops::ControlFlow;

/// Compute the dependencies of a list of translation units
pub struct ComputeDependencies;

impl ComputeDependencies {
    /// Compute the dependencies of `tul`, and record them in the dependency
    /// fields of `a`. The files that `a.input_file_set` names are not
    /// dependencies. Files are read with `reader`.
    ///
    /// The include specifiers of `tul` are resolved. The dependency files are
    /// parsed and kept in `a.dependency_tu_map`.
    pub fn tu_list<R: FileReader>(
        a: &mut Analysis,
        reader: &R,
        tul: &mut [TransUnit],
    ) -> ControlFlow<()> {
        a.level += 1;
        for tu in tul.iter_mut() {
            crate::resolve_includes(a, ReaderRef(reader), tu)?;
        }
        if a.level == 1 {
            a.direct_dependency_file_set = a.included_file_set();
        }
        BuildSpecLocMap.visit_trans_units(a, tul.iter())?;
        ConstructImpliedUseMap.visit_trans_units(a, tul.iter())?;
        AddDependencies { reader }.visit_trans_units(a, tul.iter())?;
        // An included file is not a dependency
        for file in a.included_file_set() {
            a.dependency_file_set.remove(&file);
        }
        a.level -= 1;
        ControlFlow::Continue(())
    }
}
