//! The tests of the productions of `grammar/topology.rs`

use super::*;

#[test]
fn connection_ok() {
    parse_all_ok(|p| p.connection(), &["a.b -> c.d", "a.b.c -> d.e.f"]);
}

#[test]
fn def_component_instance_ok() {
    parse_all_ok(
        |p| p.def_component_instance(),
        &[
            "instance i: C base id 0x100",
            "instance i: C base id 0x100 type \"T\"",
            "instance i: C base id 0x100 type \"T\" at \"file.hpp\"",
            "instance i: C base id 0x100 type \"T\" at \"file.hpp\" queue size 10",
            "instance i: C base id 0x100 type \"T\" at \"file.hpp\" queue size 10 stack size 1024",
            "instance i: C base id 0x100 type \"T\" at \"file.hpp\" queue size 10 stack size 1024 priority 3",
            "instance i: C base id 0x100 type \"T\" at \"file.hpp\" queue size 10 stack size 1024 priority 3 cpu 0",
            "instance i: C base id 0x100 type \"T\" at \"file.hpp\" queue size 10 stack size 1024 priority 3 cpu 0 { phase 0 \"code\" }",
        ],
    );
}

// Rust-only: the base id is required
#[test]
fn def_component_instance_error() {
    parse_all_error(
        |p| p.def_component_instance(),
        &[
            "instance i: C",
            "instance i: C type \"T\"",
            "instance i: C base 0x100",
        ],
    );
}

#[test]
fn def_system_ok() {
    parse_all_ok(
        |p| p.def_system(),
        &["system S: T", "system S: M.T", "system S: M1.M2.T"],
    );
}

#[test]
fn def_tlm_packet_ok() {
    parse_all_ok(
        |p| p.spec_tlm_packet(),
        &[
            "packet P group 0 {
             include \"file.fpp\"
             a.b
             c.d
        }",
            "packet P id 0 group 0 {}",
        ],
    );
}

#[test]
fn def_tlm_packet_set_ok() {
    parse_all_ok(
        |p| p.spec_tlm_packet_set(),
        &[
            "telemetry packets P {
             @ P1
             packet P1 group 0 {
               include \"file.fpp\"
               a.b
               c.d
             }
             packet P2 id 1 group 0 {}
           }",
            "telemetry packets P {} omit {}",
            "telemetry packets P {} omit { a.b, c.d }",
        ],
    );
}

#[test]
fn def_topology_ok() {
    parse_all_ok(
        |p| p.def_topology(),
        &[
            "topology T {}",
            "deployment topology T {}",
            "topology T implements I {}",
            "topology T implements I1.I2 {}",
            "topology T implements I1.I2, I3.I4 {}",
            "topology T {
          instance i
          connections C {}
          import T
          port p = a.b
          include \"a.fpp\"
        }",
            "topology T {
          @ Pre
          instance i @< Post
        }",
            "topology T {
          telemetry packets P {}
        }",
        ],
    );
}

#[test]
fn port_instance_identifier_ok() {
    parse_all_ok(
        |p| p.port_instance_identifier(),
        &["a.b", "a.b.c", ".a.b", ".a.b.c"],
    );
}

#[test]
fn spec_instance_ok() {
    parse_all_ok(
        |p| p.spec_instance(),
        &["instance a", "instance a.b", "instance a.b.c"],
    );
}

#[test]
fn spec_connection_graph_direct_ok() {
    parse_all_ok(
        |p| p.spec_connection_graph(),
        &[
            "connections C {}",
            "connections C { a.b -> c.d }",
            "connections C { a.b -> c.d, e.f -> g.h }",
            "connections C { a.out -> c.$in }",
        ],
    );
}

#[test]
fn spec_connection_graph_direct_error() {
    // `in` is a reserved word
    parse_all_error(
        |p| p.spec_connection_graph(),
        &["connections C { a.out -> c.in }"],
    );
}

#[test]
fn spec_connection_graph_pattern_ok() {
    parse_all_ok(
        |p| p.spec_connection_graph(),
        &[
            "command connections instance a.b",
            "command connections instance a.b {}",
            "command connections instance a.b { c.d }",
        ],
    );
}

#[test]
fn spec_topology_port_ok() {
    parse_all_ok(
        |p| p.spec_top_port(),
        &["port a = a.b.c.d", "port b = c.b", "port $in = c.b"],
    );
}

#[test]
fn spec_topology_port_error() {
    // `in` is a reserved word
    parse_all_error(|p| p.spec_top_port(), &["port in = c.b"]);
}

#[test]
fn tlm_channel_identifier_ok() {
    parse_all_ok(
        |p| p.tlm_channel_identifier(),
        &["a.b", "a.b.c", ".a.b", ".a.b.c"],
    );
}
