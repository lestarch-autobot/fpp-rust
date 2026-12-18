//! The JSON encoding of the entries of a dictionary: commands, parameters,
//! events, telemetry channels, records, containers and telemetry packet sets.

use super::{DictionaryJsonEncoder, annotation, with_optional_values};
use crate::json::Json;
use fpp_analysis::semantics::big_int_scala_hash as big_int_hash;
use fpp_analysis::semantics::{
    Command, CommandEntry, ComponentInstance, ContainerEntry, EventEntry, Limits, NonParamKind,
    ParamEntry, ParamKind, RecordEntry, Throttle, TlmChannelEntry, TlmPacketSet,
};
use fpp_ast::{EventSeverity, FormalParam, FormalParamKind, TlmChannelLimit, TypeName};
use fpp_core::to_upper_case;
use fpp_scala::collections::collection_order;
use num_bigint::BigInt;

impl DictionaryJsonEncoder<'_> {
    /// The component instances of the dictionary, by base identifier and
    /// then by name.
    pub(super) fn component_instances_as_json(&self) -> Json {
        let mut instances: Vec<&ComponentInstance> =
            self.dictionary.component_instance_set.iter().collect();
        // The names are ASCII, so the order of their bytes is the order of
        // the strings of Java
        instances
            .sort_by(|a, b| (&a.base_id, &a.qualified_name).cmp(&(&b.base_id, &b.qualified_name)));
        Json::array(instances.into_iter().map(|instance| {
            Json::obj([
                ("name", Json::string(&instance.qualified_name)),
                (
                    "component",
                    Json::string(self.a.get_qualified_name(&instance.component_symbol)),
                ),
                ("baseId", Json::int(instance.base_id.clone())),
            ])
        }))
    }

    pub(super) fn command_as_json(&self, opcode: &BigInt, entry: &CommandEntry) -> Json {
        let name = format!(
            "{}.{}",
            entry.instance.qualified_name,
            entry.command.get_name()
        );
        let fields = |kind: &str, formal_params: Json| {
            Json::obj([
                ("name", Json::string(&name)),
                ("commandKind", Json::string(kind)),
                ("opcode", Json::int(opcode.clone())),
                ("formalParams", formal_params),
            ])
        };
        match &entry.command {
            Command::NonParam { node, kind } => {
                let (command_kind, priority, queue_full) = match kind {
                    NonParamKind::Async {
                        priority,
                        queue_full,
                    } => ("async", priority.clone(), Some(queue_full)),
                    NonParamKind::Guarded => ("guarded", None, None),
                    NonParamKind::Sync => ("sync", None, None),
                };
                with_optional_values(
                    fields(command_kind, self.formal_params_as_json(&node.params)),
                    [
                        ("priority", priority.map(Json::int)),
                        (
                            "queueFullBehavior",
                            queue_full.map(|q| Json::string(q.to_string())),
                        ),
                        ("annotation", annotation(&**node)),
                    ],
                )
            }
            Command::Param { node, kind } => {
                let json = match kind {
                    ParamKind::Set => fields("set", self.param_set_command_params(&node.type_name)),
                    ParamKind::Save => fields("save", Json::array([])),
                };
                with_optional_values(json, [("annotation", annotation(&**node))])
            }
        }
    }

    /// The formal parameters of the SET command of a parameter.
    fn param_set_command_params(&self, type_name: &TypeName) -> Json {
        Json::array([Json::obj([
            ("name", Json::string("val")),
            ("type", self.type_of_as_json(type_name)),
            ("ref", Json::Bool(false)),
        ])])
    }

    fn formal_params_as_json(&self, params: &[FormalParam]) -> Json {
        let params = params.iter().map(|param| {
            let json = Json::obj([
                ("name", Json::string(&param.name.data)),
                ("type", self.type_of_as_json(&param.type_name)),
                (
                    "ref",
                    Json::Bool(matches!(param.kind, FormalParamKind::Ref)),
                ),
            ]);
            with_optional_values(json, [("annotation", annotation(param))])
        });
        Json::array(params)
    }

    pub(super) fn param_as_json(&self, id: &BigInt, entry: &ParamEntry) -> Json {
        let param = &entry.param;
        let json = Json::obj([
            (
                "name",
                entry_name(&entry.instance.qualified_name, param.get_name()),
            ),
            ("type", self.type_as_json(&param.param_type)),
            ("id", Json::int(id.clone())),
        ]);
        let default = param.default.as_ref();
        with_optional_values(
            json,
            [
                ("default", default.map(|v| self.param_default_as_json(v))),
                ("annotation", annotation(&*param.node)),
            ],
        )
    }

    pub(super) fn event_as_json(&self, id: &BigInt, entry: &EventEntry) -> Json {
        let event = &entry.event;
        let node = &*event.node;
        let severity = match &node.severity {
            EventSeverity::ActivityHigh => "ACTIVITY_HI".to_string(),
            EventSeverity::ActivityLow => "ACTIVITY_LO".to_string(),
            EventSeverity::WarningHigh => "WARNING_HI".to_string(),
            EventSeverity::WarningLow => "WARNING_LO".to_string(),
            severity => to_upper_case(&severity.to_string()).replace(' ', "_"),
        };
        let json = Json::obj([
            (
                "name",
                entry_name(&entry.instance.qualified_name, event.get_name()),
            ),
            ("severity", Json::String(severity)),
            ("formalParams", self.formal_params_as_json(&node.params)),
            ("id", Json::int(id.clone())),
            ("format", Json::string(&node.format.data)),
        ]);
        with_optional_values(
            json,
            [
                ("annotation", annotation(node)),
                ("throttle", event.throttle.as_ref().map(throttle_as_json)),
            ],
        )
    }

    pub(super) fn channel_as_json(&self, id: &BigInt, entry: &TlmChannelEntry) -> Json {
        let channel = &entry.tlm_channel;
        let node = &*channel.node;
        let json = Json::obj([
            (
                "name",
                entry_name(&entry.instance.qualified_name, channel.get_name()),
            ),
            ("type", self.type_as_json(&channel.channel_type)),
            ("id", Json::int(id.clone())),
            ("telemetryUpdate", Json::string(channel.update.to_string())),
        ]);
        let format = node.format.as_ref().map(|f| Json::string(&f.data));
        let json =
            with_optional_values(json, [("format", format), ("annotation", annotation(node))]);
        if channel.low_limits.is_empty() && channel.high_limits.is_empty() {
            return json;
        }
        // The high limits come before the low limits
        let mut limits = Vec::new();
        if !channel.high_limits.is_empty() {
            limits.push((
                "high",
                self.limits_as_json(&node.high, &channel.high_limits),
            ));
        }
        if !channel.low_limits.is_empty() {
            limits.push(("low", self.limits_as_json(&node.low, &channel.low_limits)));
        }
        json.with_field("limits", Json::obj(limits))
    }

    /// The limits of a channel, in the order of the limits of its specifier.
    fn limits_as_json(&self, specifiers: &[TlmChannelLimit], limits: &Limits) -> Json {
        Json::obj(specifiers.iter().filter_map(|specifier| {
            let (_, value) = limits.get(&specifier.kind)?;
            Some((specifier.kind.to_string(), self.value_as_json(value)))
        }))
    }

    pub(super) fn record_as_json(&self, id: &BigInt, entry: &RecordEntry) -> Json {
        let record = &entry.record;
        let json = Json::obj([
            (
                "name",
                entry_name(&entry.instance.qualified_name, record.get_name()),
            ),
            ("type", self.type_as_json(&record.record_type)),
            ("array", Json::Bool(record.is_array)),
            ("id", Json::int(id.clone())),
        ]);
        with_optional_values(json, [("annotation", annotation(&*record.node))])
    }

    pub(super) fn container_as_json(&self, id: &BigInt, entry: &ContainerEntry) -> Json {
        let container = &entry.container;
        let json = Json::obj([
            (
                "name",
                entry_name(&entry.instance.qualified_name, container.get_name()),
            ),
            ("id", Json::int(id.clone())),
        ]);
        with_optional_values(
            json,
            [
                (
                    "defaultPriority",
                    container.default_priority.clone().map(Json::int),
                ),
                ("annotation", annotation(&*container.node)),
            ],
        )
    }

    /// The telemetry packet sets of the dictionary, by name.
    pub(super) fn tlm_packet_sets_as_json(&self) -> Json {
        let mut sets: Vec<(&String, &TlmPacketSet)> =
            self.dictionary.tlm_packet_set_map.iter().collect();
        sets.sort_by(|a, b| a.0.encode_utf16().cmp(b.0.encode_utf16()));
        let sets = sets
            .into_iter()
            .map(|(name, set)| self.tlm_packet_set_as_json(name, set));
        Json::array(sets)
    }

    /// A telemetry packet set. Its packets are in the iteration order of the
    /// Scala map from packet identifiers to packets.
    fn tlm_packet_set_as_json(&self, name: &str, set: &TlmPacketSet) -> Json {
        let packets = collection_order(set.packet_map.iter().collect(), |(id, _)| big_int_hash(id));
        let packets = packets.into_iter().map(|(id, packet)| {
            let members = packet.member_id_list.iter();
            let json = Json::obj([
                ("name", Json::string(packet.get_name())),
                ("id", Json::int(id.clone())),
                ("group", Json::int(packet.group)),
                (
                    "members",
                    Json::strings(members.map(|id| self.channel_name(id))),
                ),
            ]);
            with_optional_values(json, [("annotation", annotation(&*packet.node))])
        });
        let mut omitted: Vec<String> = set
            .omitted_id_set
            .iter()
            .map(|id| self.channel_name(id))
            .collect();
        omitted.sort_by(|a, b| a.encode_utf16().cmp(b.encode_utf16()));
        let json = Json::obj([
            ("name", Json::string(name)),
            ("members", Json::array(packets)),
            ("omitted", Json::strings(omitted)),
        ]);
        with_optional_values(json, [("annotation", annotation(&*set.node))])
    }

    /// The qualified name of the telemetry channel with the given identifier.
    fn channel_name(&self, id: &BigInt) -> String {
        let Some(entry) = self.dictionary.tlm_channel_entry_map.get(id) else {
            self.violated("a member of a telemetry packet is a channel of the dictionary");
            return String::new();
        };
        format!(
            "{}.{}",
            entry.instance.qualified_name,
            entry.tlm_channel.get_name()
        )
    }
}

/// The name of a dictionary entry: the name of the specifier qualified by the
/// name of the component instance.
fn entry_name(instance: &str, name: &str) -> Json {
    Json::string(format!("{instance}.{name}"))
}

fn throttle_as_json(throttle: &Throttle) -> Json {
    let every = match &throttle.every {
        Some(every) => Json::obj([
            ("seconds", Json::int(every.seconds)),
            ("useconds", Json::int(every.useconds)),
        ]),
        None => Json::Null,
    };
    Json::obj([("count", Json::int(throttle.count)), ("every", every)])
}
