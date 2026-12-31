use crate::Analysis;
use crate::errors::SemanticResult;
use crate::semantics::{PortInstanceIdentifier, Topology};
use std::sync::Arc;

/// Resolve a topology's port interface. An analysis that goes on past its
/// errors keeps the ports that are not in error, as a component keeps its
/// own: the error of a port is reported and the topology is without that
/// port.
pub fn resolve(a: &Analysis, t: &mut Topology) -> SemanticResult {
    let ports = t.ports.clone();
    for a_node in ports {
        let added =
            PortInstanceIdentifier::from_node(a, &a_node.underlying_port).and_then(|instance| {
                match instance {
                    Some(instance) => t.add_port(a_node.clone(), instance),
                    None => Ok(()),
                }
            });
        if !a.keeps_in_topology(added)? {
            t.ports.retain(|port| !Arc::ptr_eq(port, &a_node));
        }
    }
    Ok(())
}
