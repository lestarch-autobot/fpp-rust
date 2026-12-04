//! Utilities for writing C++ topology definitions
//! (`TopologyCppWriter/TopologyCppWriterUtils.scala`).

use crate::cpp_writer_state::{CppWriterState, write_qualified_name};
use fpp_analysis::semantics::{Component, ComponentInstance, Symbol, Topology};
use fpp_ast::{ComponentKind, DefTopology};
use fpp_codegen::{Line, lines};

/// What the generators of one topology share: the definition, its analysis
/// and the instance lists derived from them.
pub struct Context<'s, 'a> {
    /// The writer state.
    pub s: &'s CppWriterState<'a>,
    /// The symbol of the definition.
    pub symbol: Symbol,
    /// The name of the topology.
    pub name: &'s str,
    /// The topology.
    pub t: &'s Topology,
    /// The component instances, sorted by qualified name.
    pub instances: Vec<ComponentInstance>,
    /// The component instances, sorted by base identifier, then by name.
    pub instances_by_base_id: Vec<ComponentInstance>,
}

impl<'s, 'a> Context<'s, 'a> {
    /// The context of a topology definition.
    pub fn new(s: &'s CppWriterState<'a>, def: &'s DefTopology) -> Context<'s, 'a> {
        let symbol = s.a.symbol_map[&def.node_id].clone();
        let t = &s.a.topology_map[&symbol];
        let instances: Vec<ComponentInstance> = t.component_instance_map().into_keys().collect();
        let mut instances_by_base_id = instances.clone();
        // The sort is stable, so instances with equal base identifiers stay
        // in name order
        instances_by_base_id.sort_by(|a, b| a.base_id.cmp(&b.base_id));
        Context {
            s,
            symbol,
            name: &def.name.data,
            t,
            instances,
            instances_by_base_id,
        }
    }

    /// The namespaces that enclose the topology.
    pub fn namespace_ident_list(&self) -> Vec<String> {
        self.s.get_namespace_ident_list(&self.symbol)
    }

    /// The component that an instance instantiates.
    pub fn component(&self, ci: &ComponentInstance) -> &'s Component {
        ci.get_component(self.s.a)
            .expect("a component instance has a component")
    }

    /// Whether an instance is an instance of an active component.
    pub fn is_active(&self, ci: &ComponentInstance) -> bool {
        self.component(ci).node.kind == ComponentKind::Active
    }

    /// Whether an instance is an instance of a passive component.
    pub fn is_passive(&self, ci: &ComponentInstance) -> bool {
        self.component(ci).node.kind == ComponentKind::Passive
    }

    /// The qualified name of the component of an instance.
    pub fn get_component_name(&self, ci: &ComponentInstance) -> String {
        self.s.a.get_qualified_name(&ci.component_symbol)
    }

    /// The qualified C++ name of the component of an instance.
    pub fn get_component_name_as_qual_ident(&self, ci: &ComponentInstance) -> String {
        write_qualified_name(&self.get_component_name(ci))
    }
}

/// The code of an init specifier of an instance for a phase, if there is one.
pub fn get_code_for_phase(phase: i32, ci: &ComponentInstance) -> Option<&str> {
    ci.init_specifier_map
        .get(&i128::from(phase))
        .map(|is| is.node.code.data.as_str())
}

/// The code of an init specifier of an instance for a phase, as lines.
pub fn get_code_lines_for_phase(phase: i32, ci: &ComponentInstance) -> Option<Vec<Line>> {
    get_code_for_phase(phase, ci).map(lines)
}

/// The qualifier of a dot-separated qualified name.
pub fn qualifier(qualified_name: &str) -> Vec<String> {
    let mut idents: Vec<String> = qualified_name.split('.').map(str::to_string).collect();
    idents.pop();
    idents
}
