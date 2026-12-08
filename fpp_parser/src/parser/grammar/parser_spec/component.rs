//! The tests of the productions of `grammar/component.rs`

use super::*;

#[test]
fn def_component_ok() {
    parse_all_ok(
        |p| p.def_component(),
        &[
            "active component C { }",
            "passive component C { }",
            "queued component C { }",
            "active component C {
          constant a = 0
          struct S { x: U32 }
          async command C
          param p: U32
          async input port p: P
          telemetry T: U32
          array A = [10] U32
          enum E { X = 0, Y = 1 }
          event E severity activity low format \"Event E\"
          include \"a.fpp\"
          internal port P
          state machine S
          state machine instance s1: S
          state machine instance s2: S
        }",
            "active component C {
          @ Pre
          constant a = 0 @< Post
          @ Pre
          constant b = 0 @< Post
        }",
        ],
    );
}

#[test]
fn spec_command_ok() {
    parse_all_ok(
        |p| p.spec_command(),
        &[
            "async command C",
            "guarded command C",
            "sync command C",
            "async command C()",
            "async command C(x: U32)",
            "async command C(x: U32) opcode 0x100",
            "async command C(x: U32) opcode 0x100 priority 10",
            "async command C assert",
            "async command C block",
            "async command C drop",
        ],
    );
}

#[test]
fn spec_container_ok() {
    parse_all_ok(
        |p| p.spec_container(),
        &[
            "product container C",
            "product container C id 0x100",
            "product container C id 0x100 default priority 10",
        ],
    );
}

#[test]
fn spec_event_ok() {
    parse_all_ok(
        |p| p.spec_event(),
        &[
            "event E severity activity high format \"event E\"",
            "event E severity activity low format \"event E\"",
            "event E severity command format \"event E\"",
            "event E severity diagnostic format \"event E\"",
            "event E severity fatal format \"event E\"",
            "event E severity warning high format \"event E\"",
            "event E severity warning low format \"event E\"",
            "event E () severity activity high format \"event E\"",
            "event E (x: U32) severity activity high format \"x={}\"",
            "event E severity activity high id 0x100 format \"event E\"",
            "event E (x: U32) severity activity high id 0x100 format \"x={}\"",
            "event E (x: U32) severity activity high id 0x100 format \"x={}\" throttle 10",
            "event E (x: U32) severity activity high id 0x100 format \"x={}\" throttle 10 every {seconds=10,useconds=11}",
        ],
    );
}

#[test]
fn spec_internal_port_ok() {
    parse_all_ok(
        |p| p.spec_internal_port(),
        &[
            "internal port P",
            "internal port P()",
            "internal port P(x: U32)",
            "internal port P(x: U32) priority 10",
            "internal port P(x: U32) priority 10 assert",
        ],
    );
}

#[test]
fn spec_param_ok() {
    parse_all_ok(
        |p| p.spec_param(),
        &[
            "param P: U32",
            "param P: U32 default 0",
            "param P: U32 default 0 id 0x100",
            "param P: U32 default 0 id 0x100 set opcode 0x00",
            "param P: U32 default 0 id 0x100 set opcode 0x00 save opcode 0x01",
        ],
    );
}

#[test]
fn spec_port_instance_general_ok() {
    parse_all_ok(
        |p| p.spec_port_instance(),
        &[
            "async input port p: a",
            "async input port p: a.b",
            "async input port p: serial",
            "guarded input port p: a",
            "output port p: T",
            "sync input port p: T",
            "async input port p: [10] T",
            "async input port p: [10] T priority 10",
            "async input port p: [10] T priority 10 assert",
        ],
    );
}

#[test]
fn spec_port_instance_special_ok() {
    parse_all_ok(
        |p| p.spec_port_instance(),
        &[
            "async product recv port p",
            "command recv port p",
            "command reg port p",
            "command resp port p",
            "event port p",
            "guarded product recv port p",
            "param get port p",
            "param set port p",
            "product get port p",
            "product recv port p",
            "product request port p",
            "product send port p",
            "sync product recv port p",
            "telemetry port p",
            "text event port p",
            "time get port p",
        ],
    );
}

#[test]
fn spec_port_matching_ok() {
    parse_all_ok(|p| p.spec_port_matching(), &["match p1 with p2"]);
}

#[test]
fn spec_record_ok() {
    parse_all_ok(
        |p| p.spec_record(),
        &[
            "product record R: U32",
            "product record R: U32 array",
            "product record R: U32 id 0x100",
        ],
    );
}

#[test]
fn spec_state_machine_instance_ok() {
    parse_all_ok(
        |p| p.spec_state_machine_instance(),
        &["state machine instance s: S"],
    );
}

#[test]
fn spec_tlm_channel_ok() {
    parse_all_ok(
        |p| p.spec_tlm_channel(),
        &[
            "telemetry C: U32",
            "telemetry C: U32 id 0x00",
            "telemetry C: U32 id 0x00 update always",
            "telemetry C: U32 id 0x00 update on change",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\"",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low {}",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low { red 0 }",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low { red 0, orange 0 }",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low { red 0, orange 0, yellow 0 }",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low {} \\
             high {}",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low { red 0 } \\
             high { red 0 }",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low { red 0, orange 0 } \\
             high { red 0, orange 0 }",
            "telemetry C: U32 id 0x00 \\
             update on change \\
             format \"{} counts\" \\
             low { red 0, orange 0, yellow 0 } \\
             high { red 0, orange 0, yellow 0 }",
        ],
    );
}
