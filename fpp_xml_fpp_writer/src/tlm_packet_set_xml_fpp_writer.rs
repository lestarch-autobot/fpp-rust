//! Translates telemetry packet XML: ports
//! `codegen/XmlFppWriter/TlmPacketSetXmlWriter.scala`.

use crate::java;
use crate::xml::Node;
use crate::xml_fpp_writer::{File, Result, fpp_builder};
use fpp_ast::{
    SpecTlmPacket, SpecTlmPacketSet, TlmChannelIdentifier, TlmPacketMember, TlmPacketSetMember,
    TopologyMember,
};

/// Translates a telemetry packet XML file to a topology member.
pub fn write_file(file: &File) -> Result<TopologyMember> {
    spec_tlm_packet_set(file).map(TopologyMember::SpecTlmPacketSet)
}

/// Extracts a telemetry packet set member.
fn tlm_packet_set_member(file: &File, xml_node: &Node) -> Result<TlmPacketSetMember> {
    let name = file.get_attribute(xml_node, "name")?;
    let group = file.translate_integer(xml_node, "level")?;
    let members = xml_node
        .children_named("channel")
        .map(|channel| {
            tlm_channel_identifier_node(file, channel).map(TlmPacketMember::TlmChannelIdentifier)
        })
        .collect::<Result<_>>()?;
    Ok(TlmPacketSetMember::SpecTlmPacket(SpecTlmPacket {
        node_id: fpp_builder::node(),
        name: fpp_builder::name(name),
        id: fpp_builder::translate_integer_opt(xml_node, "id"),
        group,
        members,
    }))
}

/// Extracts a telemetry channel identifier: the name after the last dot is
/// the channel, and the names before it are the component instance.
fn tlm_channel_identifier(file: &File, name: &str) -> Result<TlmChannelIdentifier> {
    let mut names = java::split(name, ".");
    let Some(channel) = names.pop() else {
        return Err(file.semantic_error(format!("channel name {name} is not well-formed")));
    };
    Ok(TlmChannelIdentifier {
        node_id: fpp_builder::node(),
        component_instance: fpp_builder::qual_ident(file, names)?,
        channel_name: fpp_builder::ident(channel),
    })
}

/// Extracts a telemetry channel identifier node.
fn tlm_channel_identifier_node(file: &File, xml_node: &Node) -> Result<TlmChannelIdentifier> {
    let name = file.get_attribute(xml_node, "name")?;
    tlm_channel_identifier(file, &name)
}

/// Translates the telemetry packet set.
fn spec_tlm_packet_set(file: &File) -> Result<SpecTlmPacketSet> {
    let name = file.get_attribute(&file.elem, "name")?;
    let members = file
        .elem
        .children_named("packet")
        .map(|packet| tlm_packet_set_member(file, packet))
        .collect::<Result<_>>()?;
    let omitted = file
        .get_single_child(&file.elem, "ignore")?
        .children_named("channel")
        .map(|channel| tlm_channel_identifier_node(file, channel))
        .collect::<Result<_>>()?;
    Ok(SpecTlmPacketSet {
        node_id: fpp_builder::node(),
        name: fpp_builder::name(name),
        members,
        omitted,
    })
}
