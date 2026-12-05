//! Utilities for writing C++ topology definitions
//! (`TopologyCppWriter/TopologyCppWriterUtils.scala`).

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::{CppWriterState, write_qualified_name};
use fpp_analysis::semantics::{
    Component, ComponentInstance, Connection, PortInstanceIdentifier, Symbol, Topology,
};
use fpp_ast::{ComponentKind, DefTopology};
use fpp_codegen::{Line, lines};
use fpp_core::Spanned;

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

    /// Checks what the generators take for granted from the analysis: each
    /// connection has a port number at both ends, and connects two component
    /// instances of the topology that have a component. Reports a violation
    /// as an internal error, so that the accessors below cannot fail.
    pub fn check_analysis(&self, def: &DefTopology) -> CppWriterResult {
        let has_component = |ci: &ComponentInstance| ci.get_component(self.s.a).is_some();
        let is_instance = |port: &PortInstanceIdentifier| {
            let ci = port.interface_instance.get_component_instance_opt();
            ci.is_some_and(|ci| self.instances.contains(ci))
        };
        let is_resolved = |connection: &Connection| {
            is_instance(&connection.from.port)
                && is_instance(&connection.to.port)
                && self.t.from_port_number_map.contains_key(connection)
                && self.t.to_port_number_map.contains_key(connection)
        };
        if self.instances.iter().all(has_component)
            && self.t.connection_map.values().flatten().all(is_resolved)
        {
            return Ok(());
        }
        def.span()
            .error(format!(
                "internal error: topology {} is not resolved",
                self.name
            ))
            .emit();
        Err(CppWriterError::Reported)
    }

    /// The namespaces that enclose the topology.
    pub fn namespace_ident_list(&self) -> Vec<String> {
        self.s.get_namespace_ident_list(&self.symbol)
    }

    /// The component that an instance instantiates.
    pub fn component(&self, ci: &ComponentInstance) -> &'s Component {
        ci.get_component(self.s.a)
            .expect("checked by check_analysis")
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

/// The component instance at an end of a connection.
pub fn component_instance(port: &PortInstanceIdentifier) -> &ComponentInstance {
    let instance = port.interface_instance.get_component_instance_opt();
    instance.expect("checked by check_analysis")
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::test_support::{find_symbol, with_analysis};

    const MODEL: &str = r#"
port Run
module M {
  passive component P { }
  active component A { async input port run: Run }
  queued component Q { async input port run: Run }
}
instance p: M.P base id 0x300
instance a: M.A base id 0x100 queue size 10 stack size 1024 priority 1 {
  phase 2 """
  first();
  second();
  """
}
module N { instance q: M.Q base id 0x100 queue size 10 }
module T {
  module U {
    topology Top {
      instance p
      instance a
      instance N.q
    }
  }
}
"#;

    /// Runs `f` with the context of the topology `Top` of the model.
    fn with_context(f: impl FnOnce(&Context)) {
        with_analysis(MODEL, |a| {
            let symbol = find_symbol(a, "Top", |s| matches!(s, Symbol::Topology(_)));
            let Symbol::Topology(def) = &symbol else {
                unreachable!("find_symbol selected a topology")
            };
            let s = CppWriterState::new(a);
            f(&Context::new(&s, def));
        });
    }

    fn names(instances: &[ComponentInstance]) -> Vec<&str> {
        instances
            .iter()
            .map(ComponentInstance::get_qualified_name)
            .collect()
    }

    #[test]
    fn instances_are_sorted_by_name_and_by_base_identifier() {
        with_context(|c| {
            assert_eq!(names(&c.instances), ["N.q", "a", "p"]);
            // Equal base identifiers stay in name order
            assert_eq!(names(&c.instances_by_base_id), ["N.q", "a", "p"]);
            assert_eq!(c.namespace_ident_list(), ["T", "U"]);
        });
    }

    #[test]
    fn the_component_of_an_instance_gives_its_kind_and_name() {
        with_context(|c| {
            let [q, a, p] = &c.instances[..] else {
                panic!("the topology has three instances")
            };
            assert!(c.is_active(a) && !c.is_passive(a));
            assert!(c.is_passive(p) && !c.is_active(p));
            assert!(!c.is_active(q) && !c.is_passive(q));
            assert_eq!(c.get_component_name(q), "M.Q");
            assert_eq!(c.get_component_name_as_qual_ident(q), "M::Q");
        });
    }

    #[test]
    fn the_code_of_a_phase_is_that_of_its_init_specifier() {
        with_context(|c| {
            let a = &c.instances[1];
            assert_eq!(get_code_for_phase(2, a), Some("first();\nsecond();\n"));
            let code: Vec<String> = get_code_lines_for_phase(2, a)
                .expect("phase 2 has code")
                .iter()
                .map(Line::to_string)
                .collect();
            assert_eq!(code, ["first();", "second();"]);
            assert_eq!(get_code_for_phase(1, a), None);
            assert!(get_code_lines_for_phase(2, &c.instances[2]).is_none());
        });
    }

    #[test]
    fn the_qualifier_drops_the_last_identifier() {
        assert_eq!(qualifier("A.B.c"), ["A", "B"]);
        assert!(qualifier("c").is_empty());
        assert!(qualifier("").is_empty());
    }
}
