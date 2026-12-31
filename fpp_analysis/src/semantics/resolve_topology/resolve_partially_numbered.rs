//! Resolve a partially numbered topology

use super::pattern_resolver;
use crate::Analysis;
use crate::errors::SemanticResult;
use crate::semantics::{
    ComponentInstance, Connection, ConnectionPattern, Endpoint, Symbol, Topology, TopologyPort,
};
use fpp_scala::collections::{Collection, collection_order, string_map_values};
use fpp_scala::hash::{case_object_hash, string_hash};
use indexmap::IndexMap;
use std::collections::{BTreeMap, VecDeque};

/// Check that connection instances are legal. A connection in error is
/// left out of the topology of an analysis that goes on past its errors
/// ([`Analysis::keeps_in_topology`]).
fn check_connection_instances(a: &Analysis, t: &mut Topology) -> SemanticResult {
    let check_connection = |t: &Topology, c: &Connection| -> SemanticResult {
        let from_instance = &c.from.port.interface_instance;
        let to_instance = &c.to.port.interface_instance;
        t.look_up_instance_at(from_instance, c.from.loc)?;
        t.look_up_instance_at(to_instance, c.to.loc)?;
        Ok(())
    };
    // The maps and sets of a topology are Scala hashed collections: the
    // functions of this module visit them in the order of the reference
    // (ResolvePartiallyNumbered.scala)
    let mut in_error = Vec::new();
    for c in string_map_values(&t.connection_map).into_iter().flatten() {
        if !a.keeps_in_topology(check_connection(t, c))? {
            in_error.push((c.from.loc, c.to.loc));
        }
    }
    if !in_error.is_empty() {
        for connections in t.connection_map.values_mut() {
            connections.retain(|c| !in_error.contains(&(c.from.loc, c.to.loc)));
        }
    }
    Ok(())
}

/// Check that the instances of the ports are legal. A port in error is
/// left out, as a connection is.
fn check_port_instances(a: &Analysis, t: &mut Topology) -> SemanticResult {
    let check_port = |t: &Topology, i: &TopologyPort| -> SemanticResult {
        t.look_up_instance_at(&i.pii.interface_instance, i.get_underlying_port_loc())?;
        Ok(())
    };
    let mut in_error = Vec::new();
    for port in string_map_values(&t.port_map) {
        if !a.keeps_in_topology(check_port(t, port))? {
            in_error.push(port.node.clone());
        }
    }
    for node in in_error {
        t.remove_port(&node);
    }
    Ok(())
}

/// Check the instances of a pattern
///
/// A pattern names component instances, which may be in the topology directly,
/// through an imported subtopology, or through a bound port interface instance
/// template parameter.
fn check_pattern_instances(t: &Topology, pattern: &ConnectionPattern) -> SemanticResult {
    // Check the source
    {
        let (instance, loc) = &pattern.source;
        t.look_up_component_instance_at(instance, *loc)?;
    }
    // Check the targets
    for (instance, loc) in &pattern.targets {
        t.look_up_component_instance_at(instance, *loc)?;
    }
    Ok(())
}

/// Compute the transitively imported topologies
fn compute_transitive_imports(a: &Analysis, t: &mut Topology) {
    // The reference folds `tis.union(t.transitiveImportSet) + ts` over the
    // imported topologies (ResolvePartiallyNumbered.scala)
    let set_of = |symbols: &[Symbol]| {
        let mut set = Collection::new();
        for symbol in symbols {
            set.insert(symbol.clone(), a.topology_map[symbol].symbol_hash);
        }
        set
    };
    let mut tis = Collection::new();
    for ts in t.get_imported_topology_symbols(a) {
        tis.concat_set(set_of(&a.topology_map[&ts].transitive_import_set));
        let hash = a.topology_map[&ts].symbol_hash;
        tis.insert(ts, hash);
    }
    // The set of every topology stays in memory, and the reference builds
    // each anew as well: keep it as small as its elements
    t.transitive_import_set = tis.into_ordered();
    t.transitive_import_set.shrink_to_fit();
}

/// Resolve the connection patterns of t
fn resolve_patterns(a: &Analysis, t: &mut Topology) -> SemanticResult {
    let patterns = collection_order(t.pattern_map.iter().collect(), |(kind, _)| {
        case_object_hash(&format!("{kind:?}"))
    });
    let patterns: Vec<ConnectionPattern> = patterns.into_iter().map(|(_, p)| p.clone()).collect();
    for p in patterns {
        let instances: Vec<ComponentInstance> = t.component_instance_map().into_keys().collect();
        check_pattern_instances(t, &p)?;
        let connections = pattern_resolver::resolve(a, &p, &instances)?;
        for (name, c) in connections {
            // Skip this connection if it already exists
            // For example, it could be imported
            if !t.connection_exists_between(&c.from.port, &c.to.port) {
                t.add_local_connection(&name, c);
            }
        }
    }
    Ok(())
}

/// Resolve the imported connections of t
fn resolve_imported_connections(a: &Analysis, t: &mut Topology) {
    // Check whether an instance exists
    let endpoint_exists = |t: &Topology, endpoint: &Endpoint| -> bool {
        let instance = &endpoint.port.interface_instance;
        // A connection imported from a subtopology names the component
        // instance directly, so an instance that is in this topology only
        // through a bound template parameter still counts
        let component_instance_exists = || match instance.get_component_instance_opt() {
            Some(ci) => t.look_up_component_instance_loc(ci).is_some(),
            None => false,
        };
        t.instance_map.contains_key(instance) || component_instance_exists()
    };
    // Check whether a connection exists
    let exists = |t: &Topology, connection: &Connection| -> bool {
        endpoint_exists(t, &connection.from) && endpoint_exists(t, &connection.to)
    };
    // Import connections from transitively imported topologies
    let symbols: Vec<Symbol> = t.transitive_import_set.to_vec();
    for s in symbols {
        let graphs = &a.topology_map[&s].local_connection_map;
        for (name, cs) in collection_order(graphs.iter().collect(), |(name, _)| string_hash(name)) {
            for c in cs {
                if exists(t, c) {
                    t.add_connection(name, c.clone());
                }
            }
        }
    }
}

/// Resolve connections to interface instances of t to component instances
fn resolve_interfaces_to_component_instances(a: &Analysis, t: &mut Topology) -> SemanticResult {
    fn visit_connection(
        a: &Analysis,
        tt: &mut Topology,
        graph_name: &str,
        c: &Connection,
    ) -> SemanticResult {
        tt.add_local_connection(
            graph_name,
            Connection::with_unmatched(
                c.from.get_underlying_endpoint(a)?,
                c.to.get_underlying_endpoint(a)?,
                c.is_unmatched,
            ),
        );
        Ok(())
    }

    fn visit_connection_graph(
        a: &Analysis,
        tt: &mut Topology,
        graph: (&String, &VecDeque<Connection>),
    ) -> SemanticResult {
        let (graph_name, connections) = graph;
        for c in connections {
            visit_connection(a, tt, graph_name, c)?;
        }
        Ok(())
    }

    // Clear out connections of T and reprocess them
    // Resolve all port instance identifiers to their 'true' component instance port
    let local_connection_map = std::mem::take(&mut t.local_connection_map);
    t.connection_map = IndexMap::default();
    t.unmatched_connection_set = Vec::new();
    t.output_connection_map = BTreeMap::new();
    t.input_connection_map = BTreeMap::new();
    t.from_port_number_map = BTreeMap::new();
    t.to_port_number_map = BTreeMap::new();
    for graph in &local_connection_map {
        visit_connection_graph(a, t, graph)?;
    }
    Ok(())
}

/// Resolve the instances of t
fn resolve_instances(a: &Analysis, t: &mut Topology) {
    for from_symbol in t.get_imported_topology_symbols(a) {
        t.add_shared_instances(&a.topology_map[&from_symbol].instance_map);
    }
}

/// Resolve this topology to a partially numbered topology
pub fn resolve(a: &Analysis, t: &mut Topology) -> SemanticResult {
    compute_transitive_imports(a, t);
    resolve_instances(a, t);
    check_port_instances(a, t)?;
    check_connection_instances(a, t)?;
    resolve_interfaces_to_component_instances(a, t)?;
    resolve_imported_connections(a, t);
    resolve_patterns(a, t)?;
    Ok(())
}
