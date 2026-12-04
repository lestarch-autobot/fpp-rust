//! Tests of port instances.

use super::{Direction, PortInstance, PortInstanceType};
use crate::semantics::{Component, PortInterface, Topology};
use crate::{Analysis, CheckSemantics};
use fpp_ast::SpecialPortInstanceKind;
use fpp_core::{SourceFile, Spanned};

/// A component whose ports cover every kind that can appear in a component's
/// port interface, plus a topology that aliases one of them.
const SRC: &str = r#"
module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
}

module M {

  port P

  @ A component with one port of every kind
  active component C1 {

    output port pOut: P

    async input port pIn: P

    internal port pInternal

    command recv port cmdIn

    command reg port cmdRegOut

    command resp port cmdRespOut

  }

  passive component C2 {

    sync input port pIn: P

  }

  instance c1: C1 base id 0x100 queue size 10
  instance c2: C2 base id 0x200

  topology T {

    instance c1
    instance c2

    port a = c1.pOut

    connections C {
      c1.pOut -> c2.pIn
    }

  }

}
"#;

/// Analyze [`SRC`] and hand the resolved component `C1` and topology `T` to
/// `f`. Panics if the input produced any diagnostic.
fn with_analysis(f: impl FnOnce(&Component, &Topology)) {
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("interface_test.fpp", SRC.to_string());
        let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        let _ =
            CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, std::slice::from_mut(&mut ast));
        let component = a
            .component_map
            .values()
            .find(|c| c.node.name.data == "C1")
            .expect("component C1 was resolved");
        let topology = a
            .topology_map
            .values()
            .find(|t| t.get_name() == "T")
            .expect("topology T was resolved");
        f(component, topology);
    });
    let output = String::from_utf8(diagnostics).expect("diagnostics are UTF-8");
    assert_eq!(output, "", "expected no diagnostics");
}

fn port(port_interface: &PortInterface, name: &str) -> PortInstance {
    port_interface
        .port_map
        .get(name)
        .unwrap_or_else(|| panic!("port {} was resolved", name))
        .clone()
}

/// Every port instance shows as its unqualified name, except a topology
/// port, which also shows the port it aliases.
#[test]
fn display_is_the_unqualified_name() {
    with_analysis(|component, topology| {
        let pi = &component.port_interface;
        assert!(matches!(port(pi, "pOut"), PortInstance::General(_)));
        assert_eq!(port(pi, "pOut").to_string(), "pOut");
        assert!(matches!(port(pi, "cmdIn"), PortInstance::Special(_)));
        assert_eq!(port(pi, "cmdIn").to_string(), "cmdIn");
        assert!(matches!(port(pi, "pInternal"), PortInstance::Internal(_)));
        assert_eq!(port(pi, "pInternal").to_string(), "pInternal");

        let alias = port(&topology.port_interface, "a");
        assert!(matches!(alias, PortInstance::Topology(_)));
        assert_eq!(alias.to_string(), "a -> pOut");
    })
}

/// A topology port alias takes its name from itself and everything else
/// from the port it aliases.
#[test]
fn topology_port_delegates_to_the_underlying_port() {
    with_analysis(|_, topology| {
        let PortInstance::Topology(alias) = port(&topology.port_interface, "a") else {
            panic!("port a is a topology port");
        };
        assert_eq!(alias.get_unqualified_name(), "a");
        assert_eq!(alias.underlying_port.get_unqualified_name(), "pOut");
        assert_eq!(alias.get_loc(), alias.node.node_id.span());
        let underlying = &*alias.underlying_port;
        let aliased = PortInstance::Topology(alias.clone());
        assert_eq!(aliased.get_direction(), Some(Direction::Output));
        assert_eq!(aliased.get_array_size(), underlying.get_array_size());
        assert_eq!(aliased.get_type(), underlying.get_type());
        // Only the name differs, so the alias does not stand in for the
        // port it aliases.
        assert!(!aliased.signature_eq(underlying));
    })
}

/// The special port map holds special port instances, so the special kind
/// of an entry is available without a fallible match.
#[test]
fn special_port_map_holds_special_port_instances() {
    with_analysis(|component, _| {
        let map = component.special_port_map();
        assert_eq!(map.len(), 3);
        for (kind, pi) in map {
            assert_eq!(&pi.get_special_kind(), kind);
            // The same instance is in the port map under its own name.
            assert_eq!(
                port(&component.port_interface, pi.get_unqualified_name()).get_node_id(),
                pi.get_node_id()
            );
        }
        let cmd_in = map
            .get(&SpecialPortInstanceKind::CommandRecv)
            .expect("the command recv port was resolved");
        assert_eq!(cmd_in.get_unqualified_name(), "cmdIn");
        assert_eq!(cmd_in.get_direction(), Direction::Input);
    })
}

/// An internal port has neither a direction nor a type, and may not be
/// connected.
#[test]
fn internal_port_may_not_be_connected() {
    with_analysis(|component, _| {
        let pi = port(&component.port_interface, "pInternal");
        assert_eq!(pi.get_direction(), None);
        assert_eq!(pi.get_type(), None);
        assert_eq!(pi.get_array_size(), 1);
        assert!(pi.get_import_node_ids().is_empty());
        // An internal port cannot be imported, so an import specifier
        // leaves it unchanged.
        let node = pi.get_node_id();
        assert_eq!(pi.with_import_specifier(node).get_import_locs(), vec![]);
        assert!(pi.require_connection_at(pi.get_loc()).is_err());
    })
}

/// A port interface keeps its ports in the order they were added, so the
/// checks that walk it report the first offending port in that order.
#[test]
fn ports_are_walked_in_insertion_order() {
    with_analysis(|component, _| {
        let pi = &component.port_interface;
        let names: Vec<&str> = pi.port_map.keys().map(String::as_str).collect();
        // The component declares no imports, so it holds its ports in the
        // order it declares them.
        assert_eq!(
            names,
            vec![
                "pOut",
                "pIn",
                "pInternal",
                "cmdIn",
                "cmdRegOut",
                "cmdRespOut"
            ]
        );
        let kinds: Vec<SpecialPortInstanceKind> = pi.special_port_map.keys().cloned().collect();
        assert_eq!(
            kinds,
            vec![
                SpecialPortInstanceKind::CommandRecv,
                SpecialPortInstanceKind::CommandReg,
                SpecialPortInstanceKind::CommandResp
            ]
        );
    })
}

/// A port type shows as the qualified name of its definition, so two port
/// definitions with the same unqualified name are told apart in a type
/// mismatch; the type's Display is the unqualified name.
#[test]
fn port_types_show_their_qualified_names() {
    const PORTS: &str = r#"
module M { port P }
module N { port P }

passive component C1 { output port pOut: M.P }
passive component C2 { sync input port pIn: N.P }

instance c1: C1 base id 0x100
instance c2: C2 base id 0x200

topology T {
  instance c1
  instance c2
  connections X { c1.pOut -> c2.pIn }
}
"#;
    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new("port_types.fpp", PORTS.to_string());
        let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        let _ =
            CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, std::slice::from_mut(&mut ast));
        let component = a
            .component_map
            .values()
            .find(|c| c.node.name.data == "C1")
            .expect("component C1 was resolved");
        let ty = port(&component.port_interface, "pOut").get_type();
        assert_eq!(PortInstanceType::show(&a, &ty), "M.P");
        assert_eq!(ty.expect("pOut has a type").to_string(), "P");
        assert_eq!(PortInstanceType::show(&a, &None), "none");
    });
    let output = String::from_utf8(diagnostics).expect("diagnostics are UTF-8");
    assert!(
        output.contains("cannot connect port types M.P and N.P"),
        "unexpected diagnostics: {output}"
    );
}
