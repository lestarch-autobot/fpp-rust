//! Apply general port numbering

use super::port_numbering_state::PortNumberingState;
use crate::Analysis;
use crate::semantics::{Direction, PortInstanceIdentifier, Topology};

// Number an input port array
fn number_input_port_array(t: &mut Topology, pii: &PortInstanceIdentifier) {
    let pi = &pii.port_instance;
    for c in t.get_connections_to(pii) {
        match t.get_port_number(pi, &c) {
            Some(_n) => {}
            None => t.assign_port_number(pi, &c, 0),
        }
    }
}

// Number an output port array
fn number_output_port_array(t: &mut Topology, pii: &PortInstanceIdentifier) {
    let pi = &pii.port_instance;
    let cs = t.get_connections_from(pii);
    let used_port_numbers = t.get_used_port_numbers(pi, &cs);
    let mut state = PortNumberingState::initial(used_port_numbers);
    for c in cs {
        match t.get_port_number(pi, &c) {
            Some(_n) => {}
            None => {
                let (s1, n) = state.get_port_number();
                state = s1;
                t.assign_port_number(pi, &c, n);
            }
        }
    }
}

/// Apply general numbering
pub fn apply(a: &Analysis, t: &mut Topology) {
    // Fold over instances and ports
    for ii in t.component_interface_instances() {
        let Some(ci) = ii.get_component_instance_opt() else {
            continue;
        };
        for pi in ci.component(a).port_interface.port_map.values() {
            let pii = PortInstanceIdentifier::shared(a, &ii, pi);
            match pi.get_direction() {
                Some(Direction::Input) => number_input_port_array(t, &pii),
                Some(Direction::Output) => number_output_port_array(t, &pii),
                None => {}
            }
        }
    }
}
