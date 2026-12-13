//! Lookups of the definitions that an AST node or a symbol refers to.

use crate::analysis::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{
    Component, ComponentInstance, Dictionary, Interface, InterfaceInstance, Symbol,
    SymbolInterface, Topology,
};
use fpp_ast::AstNode;
use fpp_core::Spanned;

impl Analysis {
    /// The result of a lookup that finds nothing because the use did not
    /// resolve or its definition failed to check. That error is already
    /// reported; [`Analysis::skipped`] lets a tool verify that it was.
    fn unresolved<T>(&self) -> SemanticResult<Option<T>> {
        self.skip("a use that did not resolve");
        Ok(None)
    }

    /// Gets a component from the component map
    pub fn get_component(&self, id: fpp_core::Node) -> SemanticResult<Option<Component>> {
        match self.use_def_map.get(&id) {
            Some(symbol @ Symbol::Component(_)) => Ok(self.component_map.get(symbol).cloned()),
            Some(symbol) => Err(Analysis::invalid_symbol(
                symbol,
                id,
                "not a component symbol",
            )),
            None => self.unresolved(),
        }
    }

    /// Gets a component instance symbol from the use-def map
    pub fn get_component_instance_symbol(
        &self,
        id: fpp_core::Node,
    ) -> SemanticResult<Option<Symbol>> {
        match self.use_def_map.get(&id) {
            Some(symbol @ Symbol::ComponentInstance(_)) => Ok(Some(symbol.clone())),
            Some(symbol) => Err(Analysis::invalid_symbol(
                symbol,
                id,
                "not a component instance symbol",
            )),
            None => self.unresolved(),
        }
    }

    /// Gets a component instance from the component instance map
    pub fn get_component_instance(
        &self,
        id: fpp_core::Node,
    ) -> SemanticResult<Option<ComponentInstance>> {
        Ok(self
            .get_component_instance_symbol(id)?
            .and_then(|cis| self.component_instance_map.get(&cis).cloned()))
    }

    /// Gets the use represented by a use. A use that refers to a bound template
    /// parameter represents the use appearing in the template argument, resolved
    /// recursively; any other use represents itself.
    pub(crate) fn get_represented_use(&self, id: fpp_core::Node) -> fpp_core::Node {
        match self.use_def_map.get(&id) {
            Some(symbol) if symbol.is_template_arg() => self.get_represented_use(symbol.node()),
            _ => id,
        }
    }

    /// Gets the symbol represented by a use, stripping off any bound template
    /// parameters. Returns `None` if the represented use refers to no symbol,
    /// for example if the template argument is a literal value or a primitive
    /// type name.
    pub fn get_represented_symbol(&self, id: fpp_core::Node) -> Option<&Symbol> {
        self.use_def_map.get(&self.get_represented_use(id))
    }

    /// Gets the symbol represented by a symbol. See
    /// [`Analysis::get_represented_symbol`].
    pub(crate) fn get_represented_symbol_for_symbol<'a>(
        &'a self,
        symbol: &'a Symbol,
    ) -> Option<&'a Symbol> {
        if symbol.is_template_arg() {
            self.get_represented_symbol(symbol.node())
        } else {
            Some(symbol)
        }
    }

    /// Gets the topology symbol represented by a symbol, if there is one
    pub fn get_represented_topology_symbol<'a>(&'a self, symbol: &'a Symbol) -> Option<&'a Symbol> {
        self.get_represented_symbol_for_symbol(symbol)
            .filter(|represented| matches!(represented, Symbol::Topology(_)))
    }

    /// Gets the component instance represented by a use. Strip off any template
    /// args.
    ///
    /// An error is reported at the use and names the symbol the use refers to,
    /// which for a bound parameter is the parameter; its note points at the
    /// represented definition. Returns `None` if the use, or the template
    /// argument it stands for, is unresolved, or if it names a component
    /// instance whose definition failed to check (both already reported).
    pub fn get_represented_component_instance(
        &self,
        id: fpp_core::Node,
    ) -> SemanticResult<Option<ComponentInstance>> {
        let Some(symbol) = self.use_def_map.get(&id) else {
            return self.unresolved();
        };
        match self.get_represented_symbol(id) {
            Some(cis @ Symbol::ComponentInstance(_)) => {
                match self.component_instance_map.get(cis) {
                    Some(instance) => Ok(Some(instance.clone())),
                    None => self.unresolved(),
                }
            }
            None => self.unresolved(),
            Some(represented) => Err(SemanticError::InvalidSymbol {
                name: symbol.name().data.clone(),
                loc: id.span(),
                msg: "not a component instance symbol".to_string(),
                def_loc: represented.node().span(),
            }),
        }
    }

    /// Gets an interface instance symbol from the use-def map
    pub fn get_interface_instance_symbol(
        &self,
        id: fpp_core::Node,
    ) -> SemanticResult<Option<Symbol>> {
        match self.use_def_map.get(&id) {
            Some(
                symbol @ (Symbol::ComponentInstance(_)
                | Symbol::Topology(_)
                | Symbol::TemplateInterfaceArg { .. }),
            ) => Ok(Some(symbol.clone())),
            Some(symbol) => Err(Analysis::invalid_symbol(
                symbol,
                id,
                "not a component instance or topology symbol",
            )),
            None => self.unresolved(),
        }
    }

    /// Gets an interface instance from the topology or component instance map
    pub fn get_interface_instance(
        &self,
        id: fpp_core::Node,
    ) -> SemanticResult<Option<InterfaceInstance>> {
        let Some(iis) = self.get_interface_instance_symbol(id)? else {
            return self.unresolved();
        };
        match &iis {
            Symbol::ComponentInstance(_) => match self.component_instance_map.get(&iis) {
                Some(instance) => Ok(Some(InterfaceInstance::from_component_instance(
                    instance.clone(),
                ))),
                None => self.unresolved(),
            },
            Symbol::Topology(_) => match self.topology_map.get(&iis) {
                Some(t) => Ok(Some(InterfaceInstance::from_topology(t))),
                None => Err(Analysis::invalid_symbol(
                    &iis,
                    id,
                    "this topology could not be resolved before it was used here",
                )),
            },
            Symbol::TemplateInterfaceArg { param_def, value } => {
                let Some(ii) = self.get_interface_instance(value.id())? else {
                    return self.unresolved();
                };
                let Some(iface) = self.get_interface(param_def.interface.id())? else {
                    return self.unresolved();
                };
                Ok(Some(InterfaceInstance::from_template_arg(
                    param_def.clone(),
                    iface,
                    ii,
                )))
            }
            // `get_interface_instance_symbol` gives no other kind
            _ => self.unresolved(),
        }
    }

    /// Gets an interface symbol from the use-def map
    pub fn get_interface_symbol(&self, id: fpp_core::Node) -> SemanticResult<Option<Symbol>> {
        match self.use_def_map.get(&id) {
            Some(symbol @ Symbol::Interface(_)) => Ok(Some(symbol.clone())),
            Some(symbol) => Err(Analysis::invalid_symbol(
                symbol,
                id,
                "not a interface symbol",
            )),
            None => self.unresolved(),
        }
    }

    /// Gets an interface from the interface definition map
    pub fn get_interface(&self, id: fpp_core::Node) -> SemanticResult<Option<Interface>> {
        Ok(self
            .get_interface_symbol(id)?
            .and_then(|symbol| self.interface_map.get(&symbol).cloned()))
    }

    /// Gets a template symbol from the use-def map
    pub fn get_template_symbol(&self, id: fpp_core::Node) -> SemanticResult<Option<Symbol>> {
        match self.use_def_map.get(&id) {
            Some(symbol @ Symbol::Template(_)) => Ok(Some(symbol.clone())),
            Some(symbol) => Err(Analysis::invalid_symbol(
                symbol,
                id,
                "not a template symbol",
            )),
            None => self.unresolved(),
        }
    }

    /// Gets a topology symbol from the use-def map
    pub fn get_topology_symbol(&self, id: fpp_core::Node) -> SemanticResult<Option<Symbol>> {
        match self.use_def_map.get(&id) {
            Some(symbol @ Symbol::Topology(_)) => Ok(Some(symbol.clone())),
            Some(symbol) => Err(Analysis::invalid_symbol(
                symbol,
                id,
                "not a topology symbol",
            )),
            None => self.unresolved(),
        }
    }

    /// Gets a topology from the topology map
    pub fn get_topology(&self, id: fpp_core::Node) -> SemanticResult<Option<Topology>> {
        match self.get_topology_symbol(id)? {
            Some(symbol) => Ok(self.topology_map.get(&symbol).cloned()),
            None => self.unresolved(),
        }
    }

    /// Gets a dictionary from the dictionary map
    pub fn get_dictionary(&self, id: fpp_core::Node) -> SemanticResult<Option<Dictionary>> {
        match self.get_topology_symbol(id)? {
            Some(symbol) => Ok(self.dictionary_map.get(&symbol).cloned()),
            None => self.unresolved(),
        }
    }
}
