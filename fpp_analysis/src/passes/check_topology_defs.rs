use crate::Analysis;
use crate::analyzers::module_analyzer::visit_expansion;
use crate::errors::SemanticError;
use crate::semantics::resolve_topology;
use crate::semantics::{Connection, ConnectionPattern, Symbol};
use fpp_ast::{
    DefModule, DefTopology, SpecDirectConnectionGraph, SpecPatternConnectionGraph,
    SpecTemplateExpand, SpecTlmPacketSet, Visitor, Walkable,
};
use fpp_core::Spanned;
use std::ops::ControlFlow;
use std::sync::Arc;

/// Check topology definitions
pub struct CheckTopologyDefs;

impl CheckTopologyDefs {
    /// The length of the longest chain of imports among the topologies of
    /// the model, in time linear in the imports: each topology is asked for
    /// the topologies it imports once, and no recursion follows a chain.
    fn longest_import_chain(a: &Analysis) -> usize {
        // The length of the longest chain from a topology; `None` while the
        // topologies it imports are being measured
        let mut chains: rustc_hash::FxHashMap<Symbol, Option<usize>> = Default::default();
        let mut longest = 0;
        for start in a.partial_topology_map.keys() {
            if chains.contains_key(start) {
                continue;
            }
            // A topology and the topologies it imports that are still to
            // measure; when none is left, its own length is known
            let imports = |symbol: &Symbol| match a.partial_topology_map.get(symbol) {
                Some(top) => top.get_imported_topology_symbols(a),
                None => Vec::new(),
            };
            let mut work = vec![(start.clone(), imports(start))];
            chains.insert(start.clone(), None);
            while let Some((symbol, rest)) = work.last_mut() {
                match rest.pop() {
                    Some(imported) if !chains.contains_key(&imported) => {
                        chains.insert(imported.clone(), None);
                        let rest = imports(&imported);
                        work.push((imported, rest));
                    }
                    // Measured, or being measured (a cycle, which an earlier
                    // pass reported): its length is read below
                    Some(_) => (),
                    None => {
                        let chain = imports(symbol)
                            .iter()
                            .filter_map(|imported| chains.get(imported).copied().flatten())
                            .map(|chain| chain + 1)
                            .max()
                            .unwrap_or(0);
                        longest = longest.max(chain);
                        chains.insert(symbol.clone(), Some(chain));
                        work.pop();
                    }
                }
            }
        }
        longest
    }

    /// Visit a topology definition: resolve the topologies it imports, then its
    /// members, then the topology itself, and enter it into the topology map.
    ///
    /// The visitor hook calls this for the topologies of the model, and this
    /// calls itself for each imported topology through the definition its
    /// symbol holds, which has the same node identities as the one in the model.
    fn def_topology(&self, a: &mut Analysis, node: &DefTopology) -> ControlFlow<()> {
        let Some(symbol) = a.get_symbol(node) else {
            a.skip("the symbol of a topology");
            return ControlFlow::Continue(());
        };
        if a.refused_topologies.contains(&symbol) {
            // Reported where it was resolved: who comes to it again (its
            // own member, or one that imports it) is left out
            return ControlFlow::Break(());
        }
        if a.topology_map.contains_key(&symbol) {
            // Topology is already in the map: nothing to do
            a.early();
            return ControlFlow::Continue(());
        }
        // Topology is not in the map: visit it

        // Resolve connections on topologies imported into this topology
        let import_chain = {
            // Resolve topologies imported by top, updating a.
            let top = a
                .partial_topology_map
                .get(&symbol)
                .expect("CheckTopologyInstances entered every topology");
            let tops = top.get_imported_topology_symbols(a);
            let mut import_chain = 0;
            for ts in tops {
                let Symbol::Topology(def) = &ts else {
                    unreachable!("an imported topology has a topology symbol");
                };
                self.def_topology(a, def)?;
                if let Some(imported) = a.topology_map.get(&ts) {
                    import_chain = import_chain.max(imported.import_chain + 1);
                }
            }
            import_chain
        };
        // The developer tools refuse a chain of imports whose resolution
        // takes the square of its length; the compiler tools resolve it
        fpp_core::stack::import_chain(import_chain);

        // Visit topology members and compute unresolved top
        let prev = a.topology.replace(a.partial_topology_map[&symbol].clone());
        let result = node.walk(a, self);
        let top = a
            .topology
            .take()
            .expect("the topology under construction is set");
        a.topology = prev;
        result?;

        // Use the updated analysis to resolve top
        let mut top = top;
        top.import_chain = import_chain;
        if let Err(err) = resolve_topology::resolve(a, &mut top) {
            err.emit();
            // A topology that is not resolved to its end is not used past
            // this error (an editor): absent, never half numbered
            if a.goes_on_past_errors() && !top.numbered {
                a.refused_topologies.insert(symbol);
                return ControlFlow::Break(());
            }
        }
        a.spend(top.members() + 1);
        a.topology_map.insert(symbol, top);
        a.stop_after_error()?;
        ControlFlow::Continue(())
    }
}

impl<'ast> Visitor<'ast> for CheckTopologyDefs {
    type Break = ();
    type State = Analysis;

    fn visit_member(
        &self,
        a: &mut Analysis,
        member: fpp_core::Node,
        visit: impl FnOnce(&mut Analysis) -> ControlFlow<()>,
    ) -> ControlFlow<()> {
        a.member(member, visit)
    }

    /// The developer tools refuse a model with a chain of imports longer
    /// than their bound before any topology is resolved: the resolution
    /// takes the square of the length. The compiler tools resolve it.
    fn visit_trans_units(
        &self,
        a: &mut Self::State,
        i: impl Iterator<Item = &'ast fpp_ast::TransUnit>,
    ) -> ControlFlow<Self::Break> {
        if fpp_core::stack::bounded() {
            fpp_core::stack::import_chain(Self::longest_import_chain(a));
        }
        for tu in i {
            self.visit_trans_unit(a, tu)?;
        }
        ControlFlow::Continue(())
    }

    /// The members generated by a template expansion are members of the
    /// enclosing module, so analyze them here.
    fn visit_spec_template_expand(
        &self,
        a: &mut Self::State,
        node: &'ast SpecTemplateExpand,
    ) -> ControlFlow<Self::Break> {
        visit_expansion(self, a, node)
    }

    fn visit_def_module(
        &self,
        a: &mut Self::State,
        node: &'ast DefModule,
    ) -> ControlFlow<Self::Break> {
        node.walk(a, self)
    }

    fn visit_def_topology(
        &self,
        a: &mut Self::State,
        node: &'ast DefTopology,
    ) -> ControlFlow<Self::Break> {
        self.def_topology(a, node)
    }

    fn visit_spec_direct_connection_graph(
        &self,
        a: &mut Self::State,
        node: &'ast SpecDirectConnectionGraph,
    ) -> ControlFlow<Self::Break> {
        for ast in &node.connections {
            match Connection::from_ast(a, ast) {
                Ok(Some(c)) => {
                    let top = a
                        .topology
                        .as_mut()
                        .expect("a topology is under construction");
                    top.add_local_connection(&node.name.data, c);
                }
                // An endpoint names an instance that is unresolved or whose
                // definition failed to check (already reported)
                Ok(None) => {}
                Err(err) => err.emit(),
            }
        }
        ControlFlow::Continue(())
    }

    fn visit_spec_pattern_connection_graph(
        &self,
        a: &mut Self::State,
        node: &'ast SpecPatternConnectionGraph,
    ) -> ControlFlow<Self::Break> {
        let pattern = Arc::new(node.clone());
        let result = ConnectionPattern::from_spec_connection_graph(a, &pattern).and_then(|p| {
            let Some(p) = p else {
                // The pattern names an instance that is unresolved or whose
                // definition failed to check (already reported)
                return Ok(());
            };
            let top = a
                .topology
                .as_mut()
                .expect("a topology is under construction");
            top.add_pattern(&node.kind, p)
        });
        if let Err(err) = result {
            err.emit();
        }
        ControlFlow::Continue(())
    }

    fn visit_spec_tlm_packet_set(
        &self,
        a: &mut Self::State,
        node: &'ast SpecTlmPacketSet,
    ) -> ControlFlow<Self::Break> {
        let top = a
            .topology
            .as_ref()
            .expect("a topology is under construction");
        if !top.node().is_deployment {
            SemanticError::InvalidTlmPacketSet {
                loc: node.span(),
                name: node.name.data.clone(),
                msg: "only a deployment topology may specify a telemetry packet set".to_string(),
            }
            .emit();
        }
        ControlFlow::Continue(())
    }
}
