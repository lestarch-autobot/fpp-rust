use crate::Analysis;
use crate::errors::SemanticResult;
use crate::semantics::{InterfaceInstance, Symbol, Topology};
use fpp_ast::AstNode;
use fpp_core::Span;

/// Resolve a topology.
///
/// The reference iterates over the three maps of direct instances, Scala
/// `Map`s (ResolveTopologyInstances.scala): an instance that several of
/// them add keeps the location of the first.
pub fn resolve(a: &Analysis, t: &mut Topology) -> SemanticResult {
    let tops: Vec<(Symbol, Span)> = Topology::in_map_order(&t.direct_topologies);
    for (ti, loc) in tops {
        let ii = InterfaceInstance::from_topology(&a.topology_map[&ti]);
        t.add_instance(ii, loc);
    }

    let comps: Vec<(Symbol, Span)> = Topology::in_map_order(&t.direct_component_instances);
    for (ci, loc) in comps {
        // An instance whose definition failed to check is not in the map
        if let Some(ci) = a.component_instance_map.get(&ci) {
            let ii = InterfaceInstance::from_component_instance(ci.clone());
            t.add_instance(ii, loc);
        } else {
            a.skip("a component instance of a topology");
        }
    }

    let instances: Vec<(Symbol, Span)> = Topology::in_map_order(&t.direct_template_args);
    for (tip, loc) in instances {
        let Symbol::TemplateInterfaceArg { param_def, value } = &tip else {
            unreachable!("a direct template argument is a template interface argument");
        };
        let Some(ii) = a.get_interface_instance(value.id())? else {
            continue;
        };
        let Some(iface) = a.get_interface(param_def.interface.id())? else {
            continue;
        };
        let ii = InterfaceInstance::from_template_arg(param_def.clone(), iface, ii);
        t.add_instance(ii, loc);
    }

    Ok(())
}
