//! Writes C++ for telemetry packet sets (`TlmPacketSetCppWriter.scala`).

use crate::compute_cpp_files::file_names;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{CppDoc, LinesOutput, Member};
use crate::cpp_writer::{create_cpp_doc, write_id};
use crate::cpp_writer_state::{CppWriterState, header_string, ident_from_qualified_name};
use crate::type_cpp_writer;
use crate::utils::{
    lines_member, wrap_in_anonymous_namespace, wrap_in_named_struct, wrap_in_namespace,
    wrap_in_namespaces, wrap_in_scope, write_static_serialized_size_expr,
};
use fpp_analysis::semantics::big_int_scala_hash as big_int_hash;
use fpp_analysis::semantics::{
    Dictionary, Symbol, TlmChannelEntry, TlmChannelId, TlmPacket, TlmPacketId, TlmPacketSet,
};
use fpp_codegen::{Line, add_blank_postfix, add_blank_prefix, line, lines};
use fpp_scala::collections::collection_order;

/// What the generators of one telemetry packet set share.
struct Context<'s, 'a> {
    s: &'s CppWriterState<'a>,
    topology_symbol: &'s Symbol,
    d: &'s Dictionary,
    tps: &'s TlmPacketSet,
    /// The packets and their identifiers, sorted by name.
    packets_with_id: Vec<(TlmPacketId, &'s TlmPacket)>,
    namespace_name: String,
    file_name: String,
    /// The telemetry channels of the topology, sorted by name.
    channel_entries: Vec<&'s TlmChannelEntry>,
}

/// The document of a telemetry packet set of a topology. `symbol_headers`
/// are the include directives for the symbols that the dictionary of the
/// topology uses.
pub fn cpp_doc(
    s: &CppWriterState,
    topology_symbol: &Symbol,
    set: &fpp_ast::SpecTlmPacketSet,
    symbol_headers: Vec<String>,
) -> CppDoc {
    let name = set.name.data.as_str();
    let d = &s.a.dictionary_map[topology_symbol];
    let tps = &d.tlm_packet_set_map[name];
    let mut packets_with_id: Vec<(TlmPacketId, &TlmPacket)> = tps
        .packet_map
        .iter()
        .map(|(id, tp)| (id.clone(), tp))
        .collect();
    packets_with_id.sort_by(|a, b| a.1.get_name().cmp(b.1.get_name()));
    let top_qualified_name = format!("{}_{name}", topology_symbol.unqualified_name());
    let ids: Vec<TlmChannelId> = d.tlm_channel_entry_map.keys().cloned().collect();
    let mut channel_entries = entries_in_scala_order(d, ids);
    sort_by_channel_name(&mut channel_entries);
    let c = Context {
        s,
        topology_symbol,
        d,
        tps,
        packets_with_id,
        namespace_name: format!("{top_qualified_name}TlmPackets"),
        file_name: file_names::get_tlm_packet_set(&top_qualified_name),
        channel_entries,
    };
    create_cpp_doc(
        &format!("{name} telemetry packets"),
        &c.file_name,
        &c.get_include_guard(),
        c.get_members(symbol_headers),
        s.tool_name.as_deref(),
    )
}

/// The channel entries with the given identifiers, in the order in which a
/// Scala hash map or set iterates when these identifiers are inserted as
/// keys in the given order. The reference starts from that order.
fn entries_in_scala_order(d: &Dictionary, ids: Vec<TlmChannelId>) -> Vec<&TlmChannelEntry> {
    collection_order(ids, big_int_hash)
        .iter()
        .map(|id| &d.tlm_channel_entry_map[id])
        .collect()
}

/// Sorts channel entries by the unqualified name of the channel. The sort is
/// stable, so channels with the same name stay in dictionary order.
fn sort_by_channel_name(entries: &mut [&TlmChannelEntry]) {
    entries.sort_by(|a, b| a.tlm_channel.get_name().cmp(b.tlm_channel.get_name()));
}

fn channel_ident(entry: &TlmChannelEntry) -> String {
    ident_from_qualified_name(&entry.get_qualified_name())
}

fn write_channel_entry(entry: &TlmChannelEntry) -> Vec<Line> {
    let name = channel_ident(entry);
    lines(&format!("{{ ChannelIds::{name}, ChannelSizes::{name} }},"))
}

fn write_struct(name: &str, ll: Vec<Line>) -> Vec<Line> {
    add_blank_prefix(wrap_in_named_struct(name, add_blank_postfix(ll)))
}

fn write_namespace(name: &str, ll: Vec<Line>) -> Vec<Line> {
    add_blank_prefix(wrap_in_namespace(name, add_blank_postfix(ll)))
}

impl Context<'_, '_> {
    fn packets(&self) -> impl Iterator<Item = &TlmPacket> {
        self.packets_with_id.iter().map(|(_, tp)| *tp)
    }

    fn channel_entry(&self, id: &TlmChannelId) -> &TlmChannelEntry {
        &self.d.tlm_channel_entry_map[id]
    }

    fn get_include_guard(&self) -> String {
        let names = self.s.a.get_enclosing_names(self.topology_symbol);
        if names.is_empty() {
            format!("{}_HPP", self.namespace_name)
        } else {
            format!("{}_{}_HPP", names.join("_"), self.namespace_name)
        }
    }

    fn get_members(&self, symbol_headers: Vec<String>) -> Vec<Member> {
        let mut nsil = self.s.get_namespace_ident_list(self.topology_symbol);
        nsil.push(self.namespace_name.clone());
        let members = vec![
            self.get_hpp_var_member(),
            self.get_data_structures_member(),
            self.get_cpp_vars_member(),
        ];
        let mut result = vec![
            get_hpp_includes_member(),
            self.get_cpp_includes_member(symbol_headers),
        ];
        result.extend(wrap_in_namespaces(&nsil, members));
        result
    }

    fn get_cpp_includes_member(&self, symbol_headers: Vec<String>) -> Member {
        let mut headers: Vec<String> = [
            "Fw/Types/Assert.hpp",
            "Fw/Types/StringBase.hpp",
            "Fw/Time/Time.hpp",
            &self
                .s
                .get_include_path(self.topology_symbol, &self.file_name),
        ]
        .into_iter()
        .map(header_string)
        .collect();
        headers.extend(symbol_headers);
        headers.sort();
        lines_member(
            add_blank_prefix(headers.into_iter().map(line).collect()),
            LinesOutput::Cpp,
        )
    }

    fn get_cpp_vars_member(&self) -> Member {
        let mut ll = write_banner_comment("Extern variables");
        ll.extend(self.write_packet_list());
        ll.extend(self.write_omitted_channels());
        lines_member(ll, LinesOutput::Cpp)
    }

    fn get_data_structures_member(&self) -> Member {
        let definitions = [
            self.write_size_bounds(),
            self.write_channel_ids(),
            self.write_channel_sizes(),
            self.write_packet_ids(),
            self.write_packet_groups(),
            self.write_packet_data_sizes(),
            self.write_packet_entry_array_sizes(),
            self.write_packet_entry_arrays(),
            self.write_packets(),
            self.write_omitted_array_size(),
            self.write_omitted_entry_array(),
        ]
        .concat();
        let mut ll = write_banner_comment("File-local constants and variables");
        ll.extend(add_blank_prefix(wrap_in_anonymous_namespace(
            add_blank_postfix(definitions),
        )));
        lines_member(ll, LinesOutput::Cpp)
    }

    fn get_hpp_var_member(&self) -> Member {
        let mut ll = write_banner_comment("Extern variables");
        ll.extend(lines(
            "\n//! The list of packets\n\
             extern const Svc::TlmPacketizerPacketList packetList;\n\
             \n\
             //! The omitted channels\n\
             extern const Svc::TlmPacketizerPacket omittedChannels;",
        ));
        lines_member(ll, LinesOutput::Hpp)
    }

    fn write_channel_ids(&self) -> Vec<Line> {
        let write_channel_id = |entry: &&TlmChannelEntry| {
            let name = entry.get_qualified_name();
            let name_str = channel_ident(entry);
            let id_str = write_id(&self.d.reverse_tlm_channel_entry_map[*entry]);
            lines(&format!(
                "\n//! The identifier for channel {name}\n\
                 static constexpr FwChanIdType {name_str} = {id_str};"
            ))
        };
        write_struct(
            "ChannelIds",
            self.channel_entries
                .iter()
                .flat_map(write_channel_id)
                .collect(),
        )
    }

    fn write_channel_sizes(&self) -> Vec<Line> {
        let write_channel_size = |entry: &&TlmChannelEntry| {
            let name = entry.get_qualified_name();
            let name_str = channel_ident(entry);
            let t = &entry.tlm_channel.channel_type;
            let tn = type_cpp_writer::get_name(self.s, t);
            let size_str = write_static_serialized_size_expr(self.s, t, &tn);
            lines(&format!(
                "\n//! The serialized size of channel {name}\n\
                 static constexpr FwSizeType {name_str} = {size_str};"
            ))
        };
        write_struct(
            "ChannelSizes",
            self.channel_entries
                .iter()
                .flat_map(write_channel_size)
                .collect(),
        )
    }

    fn write_num_packets(&self) -> Vec<Line> {
        let n = self.packets_with_id.len();
        lines(&format!(
            "\n// The number of packets\n\
             constexpr FwIndexType numPackets = {n};\n\
             \n\
             static_assert(\n  \
               numPackets <= Svc::MAX_PACKETIZER_PACKETS,\n  \
               \"number of packets must be less than or equal to the maximum\"\n\
             );"
        ))
    }

    fn write_omitted_array_size(&self) -> Vec<Line> {
        let size = self.tps.omitted_id_set.len();
        lines(&format!(
            "\n// The size of the array of omitted channels\n\
             constexpr FwIndexType omittedArraySize = {size};"
        ))
    }

    fn write_omitted_channels(&self) -> Vec<Line> {
        let omitted_array = if self.tps.omitted_id_set.is_empty() {
            "nullptr"
        } else {
            "omittedArray"
        };
        lines(&format!(
            "\n\nconstexpr Svc::TlmPacketizerPacket omittedChannels = {{\n  \
               {omitted_array},\n  \
               0,\n  \
               0,\n  \
               omittedArraySize\n\
             }};"
        ))
    }

    fn write_omitted_entry_array(&self) -> Vec<Line> {
        // The reference maps the set of omitted identifiers to a set of
        // channel entries and sorts its elements by name, so entries with
        // equal names keep the iteration order of that set
        // (TlmPacketSetCppWriter.scala, `writeOmittedEntryArray`)
        let ids: Vec<_> = self.tps.omitted_id_set.iter().collect();
        let entries: Vec<&TlmChannelEntry> = collection_order(ids, |id| big_int_hash(id))
            .into_iter()
            .map(|id| self.channel_entry(id))
            .collect();
        let hashes = self.s.a.tlm_channel_entry_scala_hashes(&entries);
        let entries = entries.into_iter().zip(hashes).collect();
        let mut entries: Vec<&TlmChannelEntry> = collection_order(entries, |(_, hash)| *hash)
            .into_iter()
            .map(|(entry, _)| entry)
            .collect();
        sort_by_channel_name(&mut entries);
        add_blank_prefix(Line::add_prefix_line(
            line("// The omitted channel entries"),
            wrap_in_scope(
                "constexpr Svc::TlmPacketizerChannelEntry omittedArray[omittedArraySize] = {",
                entries.into_iter().flat_map(write_channel_entry).collect(),
                "};",
            ),
        ))
    }

    fn write_packet(&self, tp: &TlmPacket) -> Vec<Line> {
        let name = tp.get_name();
        let entry_array = if tp.member_id_list.is_empty() {
            "nullptr".to_string()
        } else {
            format!("PacketEntryArrays::{name}")
        };
        lines(&format!(
            "\n// Packet {name}\n\
             constexpr Svc::TlmPacketizerPacket {name} = {{\n  \
               {entry_array},\n  \
               PacketIds::{name},\n  \
               PacketGroups::{name},\n  \
               PacketEntryArraySizes::{name}\n\
             }};"
        ))
    }

    fn write_packet_data_sizes(&self) -> Vec<Line> {
        let write_packet_data_size = |tp: &TlmPacket| {
            let name = tp.get_name();
            let data_size = if tp.member_id_list.is_empty() {
                "0".to_string()
            } else {
                let sizes: Vec<String> = tp
                    .member_id_list
                    .iter()
                    .map(|id| format!("ChannelSizes::{}", channel_ident(self.channel_entry(id))))
                    .collect();
                sizes.join("\n  + ")
            };
            lines(&format!(
                "\n//! The data size for packet {name}\n\
                 static constexpr FwSizeType {name} = {data_size};\n\
                 \n\
                 static_assert(\n  \
                   {name} <= SizeBounds::packetMaxDataSize,\n  \
                   \"packet data must fit in max data size\"\n\
                 );"
            ))
        };
        write_struct(
            "PacketDataSizes",
            self.packets().flat_map(write_packet_data_size).collect(),
        )
    }

    fn write_packet_entry_array(&self, tp: &TlmPacket) -> Vec<Line> {
        let name = tp.get_name();
        add_blank_prefix(Line::add_prefix_line(
            line(format!("// The channel entries for packet {name}")),
            wrap_in_scope(
                &format!(
                    "constexpr Svc::TlmPacketizerChannelEntry {name}[PacketEntryArraySizes::{name}] = {{"
                ),
                tp.member_id_list
                    .iter()
                    .flat_map(|id| write_channel_entry(self.channel_entry(id)))
                    .collect(),
                "};",
            ),
        ))
    }

    fn write_packet_entry_array_sizes(&self) -> Vec<Line> {
        let write_size = |tp: &TlmPacket| {
            let name = tp.get_name();
            let size = tp.member_id_list.len();
            lines(&format!(
                "\n// The entry array size for packet {name}\n\
                 static constexpr FwIndexType {name} = {size};"
            ))
        };
        write_struct(
            "PacketEntryArraySizes",
            self.packets().flat_map(write_size).collect(),
        )
    }

    fn write_packet_entry_arrays(&self) -> Vec<Line> {
        write_namespace(
            "PacketEntryArrays",
            self.packets()
                .flat_map(|tp| self.write_packet_entry_array(tp))
                .collect(),
        )
    }

    fn write_packet_groups(&self) -> Vec<Line> {
        let write_packet_group = |tp: &TlmPacket| {
            let name = tp.get_name();
            let group = tp.group;
            lines(&format!(
                "\n//! The group for packet {name}\n\
                 static constexpr FwIndexType {name} = {group};"
            ))
        };
        write_struct(
            "PacketGroups",
            self.packets().flat_map(write_packet_group).collect(),
        )
    }

    fn write_packet_ids(&self) -> Vec<Line> {
        let write_packet_id = |(id, tp): &(TlmPacketId, &TlmPacket)| {
            let name = tp.get_name();
            let id_str = write_id(id);
            lines(&format!(
                "\n//! The identifier for packet {name}\n\
                 static constexpr FwTlmPacketizeIdType {name} = {id_str};"
            ))
        };
        write_struct(
            "PacketIds",
            self.packets_with_id
                .iter()
                .flat_map(write_packet_id)
                .collect(),
        )
    }

    fn write_packet_list(&self) -> Vec<Line> {
        let array_body: Vec<Line> = self
            .packets()
            .map(|tp| line(format!("&Packets::{},", tp.get_name())))
            .collect();
        let mut body = if array_body.is_empty() {
            lines("{},")
        } else {
            wrap_in_scope("{", array_body, "},")
        };
        body.push(line("Packets::numPackets"));
        add_blank_prefix(wrap_in_scope(
            "constexpr Svc::TlmPacketizerPacketList packetList = {",
            body,
            "};",
        ))
    }

    fn write_packets(&self) -> Vec<Line> {
        let mut ll = self.write_num_packets();
        ll.extend(self.packets().flat_map(|tp| self.write_packet(tp)));
        write_namespace("Packets", ll)
    }

    fn write_size_bounds(&self) -> Vec<Line> {
        if self.packets_with_id.is_empty() {
            return Vec::new();
        }
        write_struct(
            "SizeBounds",
            lines(
                "\n// The size of a packet header\n\
                 static constexpr FwSizeType packetHeaderSize = Fw::Time::SERIALIZED_SIZE +\n  \
                   sizeof(FwTlmPacketizeIdType) + sizeof(FwPacketDescriptorType);\n\
                 \n\
                 // A packet header must fit in a com buffer\n\
                 static_assert(\n  \
                   packetHeaderSize <= FW_COM_BUFFER_MAX_SIZE,\n  \
                   \"packet header must fit in com buffer\"\n\
                 );\n\
                 \n\
                 // The max data size in a com buffer\n\
                 static constexpr FwSizeType packetMaxDataSize = FW_COM_BUFFER_MAX_SIZE - packetHeaderSize;",
            ),
        )
    }
}

fn get_hpp_includes_member() -> Member {
    lines_member(
        add_blank_prefix(vec![line(header_string(
            "Svc/TlmPacketizer/TlmPacketizerTypes.hpp",
        ))]),
        LinesOutput::Hpp,
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::test_support::{find_symbol, with_analysis};

    const MODEL: &str = r#"
module Fw {
  port Time
  port Tlm
}
passive component C {
  time get port timeGetOut
  telemetry port tlmOut
  telemetry B: U32
  telemetry A: U32
  telemetry D: U32
  telemetry C: U32
}
instance x: C base id 0x200
instance w: C base id 0x100
deployment topology T {
  instance x
  instance w
  telemetry packets P {
    packet One group 1 { w.A }
  } omit { x.A, x.B, x.C, x.D, w.B, w.C, w.D }
}
"#;

    /// Runs `f` with the dictionary of the topology `T` of the model.
    fn with_dictionary(f: impl FnOnce(&Dictionary)) {
        with_analysis(MODEL, |a| {
            let symbol = find_symbol(a, "T", |s| matches!(s, Symbol::Topology(_)));
            f(&a.dictionary_map[&symbol]);
        });
    }

    fn ids<const N: usize>(ids: [u32; N]) -> Vec<TlmChannelId> {
        ids.into_iter().map(TlmChannelId::from).collect()
    }

    fn idents(entries: &[&TlmChannelEntry]) -> Vec<String> {
        entries.iter().map(|entry| channel_ident(entry)).collect()
    }

    #[test]
    fn up_to_four_identifiers_keep_their_insertion_order() {
        with_dictionary(|d| {
            let entries = entries_in_scala_order(d, ids([0x202, 0x100, 0x201, 0x103]));
            assert_eq!(idents(&entries), ["x_D", "w_B", "x_A", "w_C"]);
        });
    }

    #[test]
    fn more_than_four_identifiers_are_in_hash_order() {
        with_dictionary(|d| {
            let ids: Vec<TlmChannelId> = d.tlm_channel_entry_map.keys().cloned().collect();
            let reversed: Vec<TlmChannelId> = ids.iter().rev().cloned().collect();
            let entries = entries_in_scala_order(d, ids);
            assert_eq!(entries.len(), 8);
            // The order of a hash set does not depend on the insertion order
            assert_eq!(
                idents(&entries),
                idents(&entries_in_scala_order(d, reversed))
            );
        });
    }

    #[test]
    fn sorting_by_channel_name_is_stable() {
        with_dictionary(|d| {
            let mut entries = entries_in_scala_order(d, ids([0x202, 0x101, 0x201, 0x102, 0x200]));
            let before = idents(&entries);
            sort_by_channel_name(&mut entries);
            let after = idents(&entries);
            let names: Vec<&str> = after.iter().map(|ident| &ident[2..]).collect();
            assert!(names.is_sorted(), "{names:?}");
            // Channels with the same name keep their relative order
            for name in ["A", "D"] {
                let same_name = |idents: &[String]| -> Vec<String> {
                    let with_name = idents.iter().filter(|ident| ident.ends_with(name));
                    with_name.cloned().collect()
                };
                assert_eq!(same_name(&before), same_name(&after));
            }
        });
    }

    #[test]
    fn a_channel_entry_names_its_identifier_and_size() {
        with_dictionary(|d| {
            let lines = write_channel_entry(&d.tlm_channel_entry_map[&TlmChannelId::from(0x100)]);
            let text: Vec<String> = lines.iter().map(Line::to_string).collect();
            assert_eq!(text, ["{ ChannelIds::w_B, ChannelSizes::w_B },"]);
        });
    }
}
