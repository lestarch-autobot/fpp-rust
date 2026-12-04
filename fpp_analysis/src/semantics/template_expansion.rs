use crate::semantics::{NameGroup, Scope, Symbol, SymbolInterface};
use fpp_scala::collections::collection_order;
use fpp_scala::hash::{string_hash, tuple_hash};
use rustc_hash::FxHashMap as HashMap;
use std::sync::Arc;

/// An expansion of a module template
#[derive(Debug, Clone)]
pub struct TemplateExpansion {
    /// The AST node defining the template
    pub def_node: Arc<fpp_ast::DefModuleTemplate>,
    /// The AST node expanding the template
    pub expansion: Arc<fpp_ast::SpecTemplateExpand>,
    /// Arguments bound to the parameters of this template during expansion, in
    /// the order the parameters are declared
    pub params: Vec<Symbol>,
    /// Scope where template argument symbols are entered
    pub param_scope: Scope,
    /// Scope where symbols defined in the expansion are entered
    pub scope: Scope,
    /// The scopes of the modules defined in the expansion
    pub local_scope_map: HashMap<Symbol, Scope>,
}

impl TemplateExpansion {
    /// Get the name group in which a template argument symbol is entered
    pub fn name_group(symbol: &Symbol) -> NameGroup {
        match symbol {
            Symbol::TemplateConstantArg { .. } => NameGroup::Value,
            Symbol::TemplateTypeArg { .. } => NameGroup::Type,
            Symbol::TemplateInterfaceArg { .. } => NameGroup::PortInterfaceInstance,
            _ => panic!("not a template argument symbol"),
        }
    }

    /// The positions of the parameters in the iteration order of the Scala
    /// map `params`, whose keys are pairs of a name group and a parameter
    /// name (TemplateExpansion.scala): the order of the declarations for up
    /// to four parameters, the order of the key hashes beyond.
    pub fn param_indices_in_map_order(&self) -> Vec<usize> {
        collection_order((0..self.params.len()).collect(), |index| {
            let param = &self.params[*index];
            tuple_hash(&[
                Self::name_group(param).scala_hash(),
                string_hash(&param.name().data),
            ])
        })
    }

    /// The arguments bound to the parameters, in the iteration order of the
    /// Scala map `params` (see [`Self::param_indices_in_map_order`])
    pub fn params_in_map_order(&self) -> Vec<Symbol> {
        let indices = self.param_indices_in_map_order();
        indices
            .into_iter()
            .map(|index| self.params[index].clone())
            .collect()
    }
}
