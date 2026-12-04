use crate::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{
    Dictionary, TlmChannelEntry, TlmChannelId, TlmChannelIdentifier, TlmPacket, TlmPacketId,
    Topology,
};
use fpp_ast::{SpecTlmPacketSet, TlmPacketMember, TlmPacketSetMember};
use fpp_core::{Span, Spanned};
use indexmap::{IndexMap, IndexSet};
use num_bigint::BigInt;
use rustc_hash::{FxBuildHasher, FxHashMap as HashMap, FxHashSet as HashSet};
use std::sync::Arc;

/// An FPP telemetry packet set
#[derive(Debug, Clone)]
pub struct TlmPacketSet {
    /// The AST node
    pub node: Arc<SpecTlmPacketSet>,
    /// The map from packet IDs to packets
    pub packet_map: IndexMap<TlmPacketId, TlmPacket, FxBuildHasher>,
    /// The next default packet ID
    pub default_packet_id: TlmPacketId,
    /// The set of omitted channel IDs, in the order of the omitted list
    pub omitted_id_set: IndexSet<TlmChannelId, FxBuildHasher>,
    /// The map from each omitted channel ID to a location where the channel is
    /// marked as omitted. If the channel appears more than once in the omitted
    /// list in the source model, the map contains the last location.
    pub omitted_location_map: HashMap<TlmChannelId, Span>,
}

impl TlmPacketSet {
    /// Creates an empty packet set for a packet set specifier
    pub fn new(node: Arc<SpecTlmPacketSet>) -> TlmPacketSet {
        TlmPacketSet {
            node,
            packet_map: IndexMap::default(),
            default_packet_id: BigInt::from(0),
            omitted_id_set: IndexSet::default(),
            omitted_location_map: HashMap::default(),
        }
    }

    /// Gets the name of the packet set
    pub fn get_name(&self) -> &str {
        &self.node.name.data
    }

    /// Gets the location of the packet set specifier
    pub fn get_loc(&self) -> Span {
        self.node.span()
    }

    /// Add a telemetry packet to the set
    pub fn add_packet(&mut self, id_opt: Option<TlmPacketId>, packet: TlmPacket) -> SemanticResult {
        let next = Analysis::add_element_to_id_map(
            &mut self.packet_map,
            id_opt.unwrap_or_else(|| self.default_packet_id.clone()),
            packet,
            TlmPacket::get_loc,
        )?;
        self.default_packet_id = next;
        Ok(())
    }

    /// Gets the channels used in the packet set
    pub fn get_used_id_set(&self) -> HashSet<TlmChannelId> {
        self.packet_map
            .values()
            .flat_map(|p| p.member_id_list.iter().cloned())
            .collect()
    }

    /// Gets the used ID location map for the packet set
    pub fn get_used_id_location_map(&self) -> HashMap<TlmChannelId, Span> {
        // The reference builds the map from `packetMap.values`, a
        // `Map[TlmPacket.Id, TlmPacket]`: the last packet that uses a
        // channel gives its location (TlmPacketSet.scala)
        crate::semantics::scala_hash::big_int_map_values(&self.packet_map)
            .into_iter()
            .flat_map(|p| {
                p.member_location_map
                    .iter()
                    .map(|(id, loc)| (id.clone(), *loc))
            })
            .collect()
    }

    /// Gets the dictionary channels whose IDs are not in `covered_id_set`, in
    /// dictionary order
    pub fn get_uncovered_channels<'d>(
        d: &'d Dictionary,
        covered_id_set: &HashSet<TlmChannelId>,
    ) -> Vec<&'d TlmChannelEntry> {
        d.tlm_channel_entry_map
            .iter()
            .filter(|(id, _)| !covered_id_set.contains(id))
            .map(|(_, entry)| entry)
            .collect()
    }

    /// Gets the channels that the packet set specifier `node` neither uses nor
    /// marks as omitted, in dictionary order.
    ///
    /// Constructing a packet set discards it when a channel is left uncovered,
    /// so a tool that wants the uncovered channels after the fact (an editor
    /// quick fix, say) has to recover them from the specifier. Channel
    /// identifiers that name no channel of the topology are skipped: they are
    /// reported by their own diagnostic.
    pub fn get_uncovered_channels_for_node<'d>(
        a: &Analysis,
        d: &'d Dictionary,
        t: &Topology,
        node: &SpecTlmPacketSet,
    ) -> Vec<&'d TlmChannelEntry> {
        let channel_nodes = node
            .members
            .iter()
            .filter_map(|member| match member {
                TlmPacketSetMember::SpecTlmPacket(packet) => Some(packet),
                TlmPacketSetMember::SpecInclude(_) => None,
            })
            .flat_map(|packet| &packet.members)
            .filter_map(|member| match member {
                TlmPacketMember::TlmChannelIdentifier(node) => Some(node),
                TlmPacketMember::SpecInclude(_) => None,
            })
            .chain(&node.omitted);
        let covered_id_set = channel_nodes
            .filter_map(|node| {
                TlmChannelIdentifier::get_numeric_id_for_node(a, d, t, node).unwrap_or(None)
            })
            .collect();
        Self::get_uncovered_channels(d, &covered_id_set)
    }

    /// Computes the omitted channels of the packet set
    fn compute_omitted_channels(
        &mut self,
        a: &Analysis,
        d: &Dictionary,
        t: &Topology,
    ) -> SemanticResult {
        for node in &self.node.omitted.clone() {
            let Some(id) = TlmChannelIdentifier::get_numeric_id_for_node(a, d, t, node)? else {
                continue;
            };
            self.omitted_id_set.insert(id.clone());
            self.omitted_location_map.insert(id, node.span());
        }
        Ok(())
    }

    /// Checks that each channel is either used or omitted, but not both.
    ///
    /// The first channel in dictionary order that fails a check decides which
    /// error is reported, and the error lists every channel that fails the
    /// same check: a topology that forgets a packet set member typically
    /// forgets many, and one error per channel would bury the rest of the
    /// model's diagnostics.
    fn check_channel_usage(&self, d: &Dictionary, t: &Topology) -> SemanticResult {
        let used_id_set = self.get_used_id_set();
        let used_id_location_map = self.get_used_id_location_map();
        let is_used_or_omitted =
            |id: &TlmChannelId| used_id_set.contains(id) || self.omitted_id_set.contains(id);
        let is_used_and_omitted =
            |id: &TlmChannelId| used_id_set.contains(id) && self.omitted_id_set.contains(id);
        // The reference checks the channels in the order of a Scala map
        let ids: Vec<TlmChannelId> = d.tlm_channel_entry_map.keys().cloned().collect();
        let ids = fpp_scala::collections::collection_order(ids, |id| {
            crate::semantics::big_int_scala_hash(id)
        });
        let Some(first_id) = ids
            .iter()
            .find(|id| !is_used_or_omitted(id) || is_used_and_omitted(id))
        else {
            return Ok(());
        };
        // The channel that the reference reports comes first
        let first = |id: &TlmChannelId| id != first_id;
        if !is_used_or_omitted(first_id) {
            let first_entry = &d.tlm_channel_entry_map[first_id];
            let covered_id_set = used_id_set
                .iter()
                .chain(&self.omitted_id_set)
                .cloned()
                .collect();
            return Err(SemanticError::TlmPacketSetChannelsNotCovered {
                loc: self.get_loc(),
                name: self.get_name().to_string(),
                instance_loc: t
                    .look_up_component_instance_loc(&first_entry.instance)
                    .expect("component instance of a telemetry channel is in the topology"),
                channel_loc: first_entry.tlm_channel.get_loc(),
                channels: std::iter::once(first_entry.get_qualified_name())
                    .chain(
                        Self::get_uncovered_channels(d, &covered_id_set)
                            .iter()
                            .filter(|entry| **entry != first_entry)
                            .map(|entry| entry.get_qualified_name()),
                    )
                    .collect(),
            });
        }
        let mut used_and_omitted: Vec<_> = d
            .tlm_channel_entry_map
            .iter()
            .filter(|(id, _)| is_used_and_omitted(id))
            .collect();
        used_and_omitted.sort_by_key(|(id, _)| first(id));
        Err(SemanticError::TlmPacketSetChannelsUsedAndOmitted {
            loc: self.get_loc(),
            name: self.get_name().to_string(),
            channels: used_and_omitted
                .into_iter()
                .map(|(id, entry)| {
                    (
                        entry.get_qualified_name(),
                        used_id_location_map[id],
                        self.omitted_location_map[id],
                    )
                })
                .collect(),
        })
    }

    /// Completes a telemetry packet set definition
    pub fn complete(
        mut self,
        a: &Analysis,
        d: &Dictionary,
        t: &Topology,
    ) -> SemanticResult<TlmPacketSet> {
        Analysis::check_dictionary_names(
            &self.packet_map,
            "packet",
            |p| p.get_name().to_string(),
            TlmPacket::get_loc,
        )?;
        self.compute_omitted_channels(a, d, t)?;
        self.check_channel_usage(d, t)?;
        Ok(self)
    }
}
