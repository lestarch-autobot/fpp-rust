//! Translates topology XML: ports
//! `codegen/XmlFppWriter/TopologyXmlFppWriter.scala`.

use crate::xml::Node;
use crate::xml_fpp_writer::{File, Result, fpp_builder, get_attribute_namespace, tu_member_list};
use fpp_ast::{
    Connection, DefComponentInstance, DefTopology, Expr, ModuleMember, PortInstanceIdentifier,
    QualIdent, SpecDirectConnectionGraph, SpecInstance, TopologyMember,
};

/// Translates a topology XML file: the component instances, then the
/// topology.
pub fn write_file(file: &File) -> Result<Vec<ModuleMember>> {
    let instances: Vec<DefComponentInstance> = file
        .elem
        .children_named("instance")
        .map(|node| def_component_instance(file, node))
        .collect::<Result<_>>()?;
    let top = def_topology(file)?;
    let mut members: Vec<ModuleMember> = instances
        .into_iter()
        .map(ModuleMember::DefComponentInstance)
        .collect();
    members.push(ModuleMember::DefTopology(top));
    Ok(tu_member_list(members, file))
}

/// Translates a component instance definition.
fn def_component_instance(file: &File, node: &Node) -> Result<DefComponentInstance> {
    let name = file.get_attribute(node, "name")?;
    let component_name = file.get_attribute(node, "type")?;
    let base_id = file.get_attribute(node, "base_id")?;
    let mut names = get_attribute_namespace(node).into_iter();
    let component = match names.next() {
        Some(first) => QualIdent::from_node_list(
            fpp_builder::ident(first),
            names
                .chain([component_name])
                .map(fpp_builder::ident)
                .collect(),
            false,
        ),
        None => QualIdent::from_node_list(fpp_builder::ident(component_name), Vec::new(), false),
    };
    Ok(DefComponentInstance {
        node_id: fpp_builder::node(),
        name: fpp_builder::name(name),
        component,
        base_id: fpp_builder::literal_int(base_id),
        impl_type: None,
        file: None,
        queue_size: None,
        stack_size: None,
        priority: None,
        cpu: None,
        init_specs: Vec::new(),
    })
}

/// Translates a component instance specifier.
fn spec_comp_instance(file: &File, node: &Node) -> Result<SpecInstance> {
    let name = file.get_attribute(node, "name")?;
    Ok(SpecInstance {
        node_id: fpp_builder::node(),
        instance: fpp_builder::translate_qual_ident(file, &name)?,
    })
}

/// Translates a connection endpoint.
fn endpoint(file: &File, node: &Node) -> Result<(PortInstanceIdentifier, Option<Expr>)> {
    let xml_instance = file.get_attribute(node, "component")?;
    let port = file.get_attribute(node, "port")?;
    let port_number = file.get_attribute(node, "num")?;
    let pii = PortInstanceIdentifier {
        node_id: fpp_builder::node(),
        interface_instance: fpp_builder::translate_qual_ident(file, &xml_instance)?,
        port_name: fpp_builder::ident(port),
    };
    Ok((pii, Some(fpp_builder::literal_int(port_number))))
}

/// Translates a connection.
fn connection(file: &File, node: &Node) -> Result<Connection> {
    let xml_source = file.get_single_child(node, "source")?;
    let (from_port, from_index) = endpoint(file, xml_source)?;
    let xml_target = file.get_single_child(node, "target")?;
    let (to_port, to_index) = endpoint(file, xml_target)?;
    Ok(Connection {
        node_id: fpp_builder::node(),
        is_unmatched: false,
        from_port,
        from_index,
        to_port,
        to_index,
    })
}

/// Translates the topology: the instance specifiers, then the connection
/// graph `XML`.
fn def_topology(file: &File) -> Result<DefTopology> {
    let name = file.get_attribute(&file.elem, "name")?;
    let mut members: Vec<TopologyMember> = file
        .elem
        .children_named("instance")
        .map(|node| spec_comp_instance(file, node).map(TopologyMember::SpecInstance))
        .collect::<Result<_>>()?;
    let connections = file
        .elem
        .children_named("connection")
        .map(|node| connection(file, node))
        .collect::<Result<_>>()?;
    members.push(TopologyMember::SpecDirectConnectionGraph(
        SpecDirectConnectionGraph {
            node_id: fpp_builder::node(),
            name: fpp_builder::name("XML"),
            connections,
        },
    ));
    Ok(DefTopology {
        node_id: fpp_builder::node(),
        is_deployment: false,
        name: fpp_builder::name(name),
        members,
        implements: Vec::new(),
    })
}
