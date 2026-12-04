//! Translates component XML and the dictionary XML files that it imports:
//! ports `codegen/XmlFppWriter/ComponentXmlFppWriter.scala`.

use crate::formal_params_xml_fpp_writer as formal_params;
use crate::java;
use crate::xml::Node;
use crate::xml_fpp_writer::{
    File, Result, construct_note, fpp_builder, get_attribute_opt, tu_member_list,
};
use fpp_ast::{
    ComponentKind, ComponentMember, DefComponent, EventSeverity, EventThrottle,
    GeneralPortInstanceKind, InputPortKind, ModuleMember, QueueFull, QueueFullSpecifier,
    SpecCommand, SpecEvent, SpecGeneralPortInstance, SpecInclude, SpecInternalPort, SpecParam,
    SpecPortInstance, SpecSpecialPortInstance, SpecTlmChannel, SpecialPortInstanceKind,
    TlmChannelLimit, TlmChannelLimitKind, TlmChannelUpdate, TypeName,
};

/// A component member generator: the label of the XML elements that it
/// translates, and the translation of one element to component members.
pub struct MemberGenerator {
    xml_name: &'static str,
    generate_members: fn(&File, &Node) -> Result<Vec<ComponentMember>>,
}

/// Translates the `import_dictionary` elements.
const INCLUDE: MemberGenerator = MemberGenerator {
    xml_name: "import_dictionary",
    generate_members: include,
};

/// Translates the `port` elements.
pub const PORT: MemberGenerator = MemberGenerator {
    xml_name: "port",
    generate_members: port,
};

/// Translates the `internal_interface` elements.
pub const INTERNAL_PORT: MemberGenerator = MemberGenerator {
    xml_name: "internal_interface",
    generate_members: internal_port,
};

/// Translates the `command` elements.
pub const COMMAND: MemberGenerator = MemberGenerator {
    xml_name: "command",
    generate_members: command,
};

/// Translates the `event` elements.
pub const EVENT: MemberGenerator = MemberGenerator {
    xml_name: "event",
    generate_members: event,
};

/// Translates the `parameter` elements.
pub const PARAM: MemberGenerator = MemberGenerator {
    xml_name: "parameter",
    generate_members: param,
};

/// Translates the `channel` elements.
pub const TLM_CHANNEL: MemberGenerator = MemberGenerator {
    xml_name: "channel",
    generate_members: tlm_channel,
};

/// Translates a component XML file.
pub fn write_component_file(file: &File) -> Result<Vec<ModuleMember>> {
    let component = def_component(file)?;
    Ok(tu_member_list(
        vec![ModuleMember::DefComponent(component)],
        file,
    ))
}

/// Translates an imported dictionary file: the members that
/// `member_generator` makes of the children of the root element.
pub fn write_imported_file(
    file: &File,
    member_generator: &MemberGenerator,
) -> Result<Vec<ComponentMember>> {
    map_children(file, Some(&file.elem), member_generator)
}

/// Extracts enum definitions in argument types.
fn translate_arg_enums(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let enums = formal_params::def_enum_list(file, xml_node)?;
    Ok(enums.into_iter().map(ComponentMember::DefEnum).collect())
}

/// Translates an optional queue full attribute.
fn translate_queue_full_opt(file: &File, xml_node: &Node) -> Result<Option<QueueFull>> {
    match get_attribute_opt(xml_node, "full").as_deref() {
        Some("assert") => Ok(Some(QueueFull::Assert)),
        Some("block") => Ok(Some(QueueFull::Block)),
        Some("drop") => Ok(Some(QueueFull::Drop)),
        Some(xml_queue_full) => {
            Err(file.semantic_error(format!("invalid queue full behavior {xml_queue_full}")))
        }
        None => Ok(None),
    }
}

/// Translates an optional queue full attribute as an AST node.
fn translate_queue_full_node_opt(
    file: &File,
    xml_node: &Node,
) -> Result<Option<QueueFullSpecifier>> {
    let queue_full = translate_queue_full_opt(file, xml_node)?;
    Ok(queue_full.map(|kind| QueueFullSpecifier {
        node_id: fpp_builder::node(),
        kind,
    }))
}

/// Translates the XML type in the attribute `data_type` of `node` to an FPP
/// type name.
fn translate_type(file: &File, node: &Node) -> Result<TypeName> {
    let xml_type = file.get_attribute(node, "data_type")?;
    file.translate_type(&xml_type, node)
}

fn include(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let path = file.get_unique_child(xml_node)?.to_string();
    let fpp_path = java::replace_suffix(&path, ".xml", ".fppi");
    // The reference crashes on a path that has only separators
    let Some(file_name) = java::split(&fpp_path, "/").pop() else {
        return Err(
            file.semantic_error("java.util.NoSuchElementException: head of empty list".into())
        );
    };
    let annotation = if file_name == fpp_path {
        Vec::new()
    } else {
        vec![construct_note(&format!("original path was {path}"))]
    };
    Ok(vec![ComponentMember::SpecInclude(SpecInclude {
        node_id: fpp_builder::annotated_node((annotation, Vec::new())),
        file: fpp_builder::lit_string(file_name),
    })])
}

fn general_port(file: &File, xml_node: &Node, comment: Vec<String>) -> Result<SpecPortInstance> {
    let xml_kind = file.get_attribute(xml_node, "kind")?;
    let kind = match xml_kind.as_str() {
        "async_input" => GeneralPortInstanceKind::Input(InputPortKind::Async),
        "guarded_input" => GeneralPortInstanceKind::Input(InputPortKind::Guarded),
        "output" => GeneralPortInstanceKind::Output,
        "sync_input" => GeneralPortInstanceKind::Input(InputPortKind::Sync),
        _ => return Err(file.semantic_error(format!("invalid port kind {xml_kind}"))),
    };
    let name = file.get_attribute(xml_node, "name")?;
    let xml_port = file.get_attribute(xml_node, "data_type")?;
    let queue_full = translate_queue_full_node_opt(file, xml_node)?;
    let port = match xml_port.as_str() {
        "Serial" => None,
        _ => Some(fpp_builder::translate_qual_ident(file, &xml_port)?),
    };
    Ok(SpecPortInstance::General(SpecGeneralPortInstance {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        kind,
        name: fpp_builder::name(name),
        size: fpp_builder::translate_integer_opt(xml_node, "max_number"),
        port,
        priority: fpp_builder::translate_integer_opt(xml_node, "priority"),
        queue_full,
    }))
}

fn special_port(
    file: &File,
    xml_node: &Node,
    role: &str,
    comment: Vec<String>,
) -> Result<SpecPortInstance> {
    let kind = match role {
        "Cmd" => SpecialPortInstanceKind::CommandRecv,
        "CmdRegistration" => SpecialPortInstanceKind::CommandReg,
        "CmdResponse" => SpecialPortInstanceKind::CommandResp,
        "LogEvent" => SpecialPortInstanceKind::Event,
        "ParamGet" => SpecialPortInstanceKind::ParamGet,
        "ParamSet" => SpecialPortInstanceKind::ParamSet,
        "Telemetry" => SpecialPortInstanceKind::Telemetry,
        "LogTextEvent" => SpecialPortInstanceKind::TextEvent,
        "TimeGet" => SpecialPortInstanceKind::TimeGet,
        _ => return Err(file.semantic_error(format!("invalid role {role}"))),
    };
    let name = file.get_attribute(xml_node, "name")?;
    Ok(SpecPortInstance::Special(SpecSpecialPortInstance {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        input_kind: None,
        kind,
        name: fpp_builder::name(name),
        priority: None,
        queue_full: None,
    }))
}

fn port(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let comment = file.get_comment(xml_node)?;
    let member = match get_attribute_opt(xml_node, "role") {
        Some(role) => special_port(file, xml_node, &role, comment)?,
        None => general_port(file, xml_node, comment)?,
    };
    Ok(vec![ComponentMember::SpecPortInstance(member)])
}

fn internal_port(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let mut members = translate_arg_enums(file, xml_node)?;
    let comment = file.get_comment(xml_node)?;
    let name = file.get_attribute(xml_node, "name")?;
    let params = formal_params::formal_param_list(file, xml_node)?;
    let queue_full = translate_queue_full_opt(file, xml_node)?;
    members.push(ComponentMember::SpecInternalPort(SpecInternalPort {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        name: fpp_builder::name(name),
        params,
        priority: fpp_builder::translate_integer_opt(xml_node, "priority"),
        queue_full,
    }));
    Ok(members)
}

fn command(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let xml_kind = file.get_attribute(xml_node, "kind")?;
    let kind = match xml_kind.as_str() {
        "async" => InputPortKind::Async,
        "guarded" => InputPortKind::Guarded,
        "sync" => InputPortKind::Sync,
        _ => return Err(file.semantic_error(format!("invalid command kind {xml_kind}"))),
    };
    let mut members = translate_arg_enums(file, xml_node)?;
    let comment = file.get_comment(xml_node)?;
    let name = file.get_attribute(xml_node, "mnemonic")?;
    let params = formal_params::formal_param_list(file, xml_node)?;
    let queue_full = translate_queue_full_node_opt(file, xml_node)?;
    members.push(ComponentMember::SpecCommand(SpecCommand {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        kind,
        name: fpp_builder::name(name),
        params,
        opcode: fpp_builder::translate_integer_opt(xml_node, "opcode"),
        priority: fpp_builder::translate_integer_opt(xml_node, "priority"),
        queue_full,
    }));
    Ok(members)
}

fn event(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let mut members = translate_arg_enums(file, xml_node)?;
    let comment = file.get_comment(xml_node)?;
    let name = file.get_attribute(xml_node, "name")?;
    let params = formal_params::formal_param_list(file, xml_node)?;
    let xml_severity = file.get_attribute(xml_node, "severity")?;
    let severity = match xml_severity.as_str() {
        "ACTIVITY_HI" => EventSeverity::ActivityHigh,
        "ACTIVITY_LO" => EventSeverity::ActivityLow,
        "COMMAND" => EventSeverity::Command,
        "DIAGNOSTIC" => EventSeverity::Diagnostic,
        "FATAL" => EventSeverity::Fatal,
        "WARNING_HI" => EventSeverity::WarningHigh,
        "WARNING_LO" => EventSeverity::WarningLow,
        _ => return Err(file.semantic_error(format!("invalid severity {xml_severity}"))),
    };
    let xml_format = file.get_attribute(xml_node, "format_string")?;
    let (format, mut note) = fpp_builder::translate_format_opt(Some(&xml_format));
    note.extend(comment);
    let throttle = fpp_builder::translate_integer_opt(xml_node, "throttle");
    members.push(ComponentMember::SpecEvent(SpecEvent {
        node_id: fpp_builder::annotated_node((note, Vec::new())),
        name: fpp_builder::name(name),
        params,
        severity,
        id: fpp_builder::translate_integer_opt(xml_node, "id"),
        format: fpp_builder::lit_string(format.unwrap_or_else(|| "{}".to_string())),
        throttle: throttle.map(|count| EventThrottle {
            node_id: fpp_builder::node(),
            count,
            every: None,
        }),
    }));
    Ok(members)
}

fn param(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let def_enum = fpp_builder::def_enum_opt(file, xml_node)?;
    let comment = file.get_comment(xml_node)?;
    let name = file.get_attribute(xml_node, "name")?;
    let type_name = translate_type(file, xml_node)?;
    let xml_default = get_attribute_opt(xml_node, "default");
    let default = match &xml_default {
        Some(xml_default) => fpp_builder::translate_value(file, xml_default, &type_name)?,
        None => None,
    };
    let mut note = match (&xml_default, &default) {
        (Some(xml_default), None) => vec![construct_note(&format!(
            "could not translate default value {xml_default}"
        ))],
        _ => Vec::new(),
    };
    note.extend(comment);
    let mut members: Vec<ComponentMember> =
        def_enum.into_iter().map(ComponentMember::DefEnum).collect();
    members.push(ComponentMember::SpecParam(SpecParam {
        node_id: fpp_builder::annotated_node((note, Vec::new())),
        name: fpp_builder::name(name),
        type_name,
        default,
        id: fpp_builder::translate_integer_opt(xml_node, "id"),
        set_opcode: fpp_builder::translate_integer_opt(xml_node, "set_opcode"),
        save_opcode: fpp_builder::translate_integer_opt(xml_node, "save_opcode"),
        is_external: get_attribute_opt(xml_node, "external").is_some(),
    }));
    Ok(members)
}

/// Translates the limits of the telemetry channel `channel` in the
/// attributes of `xml_node` for `direction`: `low` or `high`.
fn translate_limits(
    file: &File,
    xml_node: &Node,
    direction: &str,
    type_name: &TypeName,
    channel: &str,
) -> Result<Vec<TlmChannelLimit>> {
    let kinds = [
        (TlmChannelLimitKind::Red, "red"),
        (TlmChannelLimitKind::Orange, "orange"),
        (TlmChannelLimitKind::Yellow, "yellow"),
    ];
    let mut limits = Vec::new();
    for (kind, name) in kinds {
        let Some(xml_value) = get_attribute_opt(xml_node, &format!("{direction}_{name}")) else {
            continue;
        };
        let value =
            fpp_builder::translate_value(file, &xml_value, type_name)?.ok_or_else(|| {
                file.semantic_error(format!("non-numeric type in limit for channel {channel}"))
            })?;
        limits.push(TlmChannelLimit {
            node_id: fpp_builder::node(),
            kind,
            value,
        });
    }
    Ok(limits)
}

fn tlm_channel(file: &File, xml_node: &Node) -> Result<Vec<ComponentMember>> {
    let def_enum = fpp_builder::def_enum_opt(file, xml_node)?;
    let name = file.get_attribute(xml_node, "name")?;
    let comment = file.get_comment(xml_node)?;
    let type_name = translate_type(file, xml_node)?;
    let update = match get_attribute_opt(xml_node, "update").as_deref() {
        None => None,
        Some("always") => Some(TlmChannelUpdate::Always),
        Some("on_change") => Some(TlmChannelUpdate::OnChange),
        Some(xml_update) => {
            return Err(file.semantic_error(format!("invalid update specifier {xml_update}")));
        }
    };
    let low = translate_limits(file, xml_node, "low", &type_name, &name)?;
    let high = translate_limits(file, xml_node, "high", &type_name, &name)?;
    let xml_format = get_attribute_opt(xml_node, "format_string");
    let (format, mut note) = fpp_builder::translate_format_opt(xml_format.as_deref());
    note.extend(comment);
    let mut members: Vec<ComponentMember> =
        def_enum.into_iter().map(ComponentMember::DefEnum).collect();
    members.push(ComponentMember::SpecTlmChannel(SpecTlmChannel {
        node_id: fpp_builder::annotated_node((note, Vec::new())),
        name: fpp_builder::name(name),
        type_name,
        id: fpp_builder::translate_integer_opt(xml_node, "id"),
        update,
        format: format.map(fpp_builder::lit_string),
        low,
        high,
    }));
    Ok(members)
}

/// Maps a member generator onto the children of an XML node.
fn map_children(
    file: &File,
    node: Option<&Node>,
    member_generator: &MemberGenerator,
) -> Result<Vec<ComponentMember>> {
    let mut members = Vec::new();
    for child in node
        .iter()
        .flat_map(|node| node.children_named(member_generator.xml_name))
    {
        members.extend((member_generator.generate_members)(file, child)?);
    }
    Ok(members)
}

/// Extracts component members.
fn component_member_list(file: &File) -> Result<Vec<ComponentMember>> {
    let mut members = map_children(file, Some(&file.elem), &INCLUDE)?;
    let generators = [
        ("ports", PORT),
        ("internal_interfaces", INTERNAL_PORT),
        ("commands", COMMAND),
        ("events", EVENT),
        ("parameters", PARAM),
        ("telemetry", TLM_CHANNEL),
    ];
    for (name, member_generator) in generators {
        let node = file.get_single_child_opt(&file.elem, name)?;
        members.extend(map_children(file, node, &member_generator)?);
    }
    Ok(members)
}

/// Translates a component kind.
fn translate_kind(file: &File, xml_kind: &str) -> Result<ComponentKind> {
    match xml_kind {
        "active" => Ok(ComponentKind::Active),
        "passive" => Ok(ComponentKind::Passive),
        "queued" => Ok(ComponentKind::Queued),
        _ => Err(file.semantic_error(format!("invalid component kind {xml_kind}"))),
    }
}

/// Translates the component.
fn def_component(file: &File) -> Result<DefComponent> {
    let comment = file.get_comment(&file.elem)?;
    let xml_kind = file.get_attribute(&file.elem, "kind")?;
    let kind = translate_kind(file, &xml_kind)?;
    let name = file.get_attribute(&file.elem, "name")?;
    let members = component_member_list(file)?;
    Ok(DefComponent {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        kind,
        name: fpp_builder::name(name),
        members,
    })
}
