//! Analyzed components for the unit tests of the component writers.

use super::utils::ComponentCppWriterUtils;
use crate::cpp_writer_state::CppWriterState;
use fpp_analysis::{Analysis, CheckSemantics, add_state_enums};
use fpp_ast::ModuleMember;
use fpp_core::SourceFile;

/// Analyze the model `source` and apply `f` to its first component, which
/// is defined at the top level.
///
/// The model has to be complete: a component with commands, events,
/// telemetry or parameters defines the ports they need itself.
pub fn with_component<T>(source: &str, f: impl FnOnce(&ComponentCppWriterUtils) -> T) -> T {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let result = fpp_core::run(&mut ctx, || {
        let file = SourceFile::new("model.fpp", source.to_string());
        let mut ast = fpp_parser::parse(file, |p| p.trans_unit(), None);
        add_state_enums(&mut ast);
        let mut a = Analysis::new();
        let tul = std::slice::from_mut(&mut ast);
        CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, tul).continue_value()?;
        // An analysis pass may report an error and carry on
        if a.component_map.is_empty() {
            return None;
        }
        let def = ast.0.iter().find_map(|member| match member {
            ModuleMember::DefComponent(def) => Some(def),
            _ => None,
        })?;
        let s = CppWriterState::new(&mut a);
        Some(f(&ComponentCppWriterUtils::new(&s, def)))
    });
    drop(ctx);
    result.unwrap_or_else(|| {
        panic!(
            "no analyzed component in the model:\n{}",
            String::from_utf8_lossy(&diagnostics)
        )
    })
}
