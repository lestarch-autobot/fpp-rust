//! Resolve unconnected ports

use crate::Analysis;
use crate::semantics::{PortInstanceIdentifier, Topology};

/// Compute the unconnected ports of t
pub fn resolve(a: &Analysis, t: &mut Topology) {
    // Fold over instances and ports
    for ii in t.component_interface_instances() {
        let Some(ci) = ii.get_component_instance_opt() else {
            continue;
        };
        for pi in ci.component(a).port_interface.port_map.values() {
            let pii = PortInstanceIdentifier::shared(a, &ii, pi);
            let direction = pi.get_direction();
            let n = t.get_connections_at(&pii).len();
            if let (Some(_), 0) = (direction, n) {
                t.unconnected_port_set.insert(pii);
            }
        }
    }
}
