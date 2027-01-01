//! The telemetry channels of a component base class
//! (`ComponentTelemetry.scala`).

use super::utils::*;
use crate::annotation_cpp_writer;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::cpp_writer_state::is_primitive;
use crate::utils::{
    Radix, add_access_tag_and_comment, add_separated_string, lines_class_member, wrap_in_if,
    wrap_in_named_enum, write_enum_constant, write_string_size,
};
use fpp_analysis::semantics::{PortInstance, TlmChannel, Type};
use fpp_ast::TlmChannelUpdate;
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};
use std::sync::Arc;

/// The channel identifiers.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_channels() {
        return vec![];
    }
    let channel_ids = c
        .sorted_channels
        .iter()
        .flat_map(|(id, channel)| {
            let name = channel.get_name();
            write_enum_constant(
                &channel_id_constant_name(name),
                id,
                Some(&format!("Channel ID for {name}")),
                Radix::Hex,
            )
        })
        .collect();
    let mut content = vec![Line::blank(), line("//! Channel IDs")];
    content.extend(wrap_in_named_enum("ChannelId", channel_ids));
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

/// The telemetry write functions.
pub fn get_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_channels() {
        return vec![];
    }
    [get_serialized_write_function(c), get_write_functions(c)].concat()
}

fn port_names(port: Option<PortInstance>) -> (String, String) {
    let port = port
        .unwrap_or_else(|| internal_error("telemetry requires the telemetry and time get ports"));
    let name = port.get_unqualified_name();
    (
        output_port_is_connected_name(name),
        output_port_invoker_name(name),
    )
}

fn tlm_time_param() -> Param {
    Param {
        t: CppType::new("Fw::Time"),
        name: "_tlmTime".to_string(),
        comment: Some("Timestamp. Default: unspecified, request from getTime port".to_string()),
        default: Some("Fw::Time()".to_string()),
    }
}

fn get_serialized_write_function(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let (time_get_port_is_connected, time_get_port_invoker_name) = port_names(c.time_get_port());
    let (tlm_port_is_connected, tlm_port_invoker_name) = port_names(c.tlm_port());
    let body = wrap_in_if(
        &format!("this->{tlm_port_is_connected}(0)"),
        flines!(
            "if (
            |  this->{time_get_port_is_connected}(0) &&
            |  (_tlmTime ==  Fw::ZERO_TIME)
            |) {{
            |  this->{time_get_port_invoker_name}(0, _tlmTime);
            |}}
            |
            |FwChanIdType _id;
            |_id = this->getIdBase() + id;
            |
            |this->{tlm_port_invoker_name}(
            |  0,
            |  _id,
            |  _tlmTime,
            |  _tlmBuff
            |);
            |"
        ),
    );
    let write_telemetry_serial = const_function_class_member(
        Some(
            "Write telemetry channel given its local id and serialized value.\n\
             Warning: This is a low level telemetry interface that does not guarentee channel type safety.\n\
             \x20        It is up to the caller to make sure the serialized data matches the definition in the model.\n\
             \x20        Update on change semantics are ignored, this telemetry is always written"
                .to_string(),
        ),
        "tlmWrite",
        vec![
            param("FwChanIdType", "id", "The channel id"),
            param(
                "Fw::TlmBuffer&",
                "_tlmBuff",
                "The serialized telemetry value",
            ),
            tlm_time_param(),
        ],
        CppType::new("void"),
        body,
        SvQualifier::NonSv,
    );
    add_access_tag_and_comment(
        "protected",
        "Telemetry serialized write",
        vec![write_telemetry_serial],
        LinesOutput::Both,
        None,
    )
}

/// The first update flags and the last values of the channels updated on
/// change.
pub fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let channels = c.update_on_change_channels();
    let flags = channels
        .iter()
        .map(|(_, channel)| {
            let name = channel.get_name();
            lines_class_member(
                flines!(
                    "
                    |//! Initialized to true; cleared when channel {name} is first updated
                    |bool {} = true;
                    |",
                    channel_update_flag_name(name)
                ),
                LinesOutput::Hpp,
            )
        })
        .collect();
    let storage = channels
        .iter()
        .map(|(_, channel)| {
            let name = channel.get_name();
            lines_class_member(
                flines!(
                    "
                    |//! Records the last emitted value for channel {name}
                    |{} {} = {{}};
                    |",
                    c.write_channel_type(&channel.channel_type, "Fw::TlmString"),
                    channel_storage_name(name)
                ),
                LinesOutput::Hpp,
            )
        })
        .collect();
    [
        add_access_tag_and_comment(
            "private",
            "First update flags for telemetry channels",
            flags,
            LinesOutput::Hpp,
            None,
        ),
        add_access_tag_and_comment(
            "private",
            "Last value storage for telemetry channels",
            storage,
            LinesOutput::Hpp,
            None,
        ),
    ]
    .concat()
}

fn get_write_function(c: &ComponentCppWriterUtils, channel: &TlmChannel) -> ClassMember {
    let name = channel.get_name();
    let (tlm_port_is_connected, _) = port_names(c.tlm_port());
    let id_constant_name = channel_id_constant_name(name);
    let on_change = matches!(channel.update, TlmChannelUpdate::OnChange);
    let check_change = if on_change {
        let update_flag_name = channel_update_flag_name(name);
        let storage_name = channel_storage_name(name);
        flines!(
            "// Check to see if it is the first time
            |if (not this->{update_flag_name}) {{
            |  // Check to see if value has changed. If not, don't write it.
            |  if (arg == this->{storage_name}) {{
            |    return;
            |  }}
            |  else {{
            |    this->{storage_name} = arg;
            |  }}
            |}}
            |else {{
            |  this->{update_flag_name} = false;
            |  this->{storage_name} = arg;
            |}}
            |"
        )
    } else {
        vec![]
    };
    let serialize = match &*crate::cpp_writer_state::representation_type(&channel.channel_type) {
        Type::String(size) => flines!(
            "Fw::SerializeStatus _stat = arg.serializeTo(
            |  _tlmBuff,
            |  FW_MIN(static_cast<FwSizeType>(FW_TLM_STRING_MAX_SIZE), {})
            |);
            |",
            write_string_size(c.s, size)
        ),
        _ => lines("Fw::SerializeStatus _stat = _tlmBuff.serializeFrom(arg);"),
    };
    let body = intersperse_blank_lines(vec![
        check_change,
        wrap_in_if(
            &format!("this->{tlm_port_is_connected}(0)"),
            [
                lines("Fw::TlmBuffer _tlmBuff;"),
                serialize,
                flines!(
                    "FW_ASSERT(
                    |  _stat == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_stat)
                    |);
                    |
                    |this->tlmWrite(
                    |  {id_constant_name},
                    |  _tlmBuff,
                    |  _tlmTime
                    |);
                    |"
                ),
            ]
            .concat(),
        ),
    ]);
    let comment = Some(add_separated_string(
        &format!("Write telemetry channel {name}"),
        annotation_cpp_writer::as_string_opt(&*channel.node).as_deref(),
    ));
    let params = vec![
        param(
            &write_channel_param(c, &channel.channel_type),
            "arg",
            "The telemetry value",
        ),
        tlm_time_param(),
    ];
    let function_name = format!("tlmWrite_{name}");
    let ret_type = CppType::new("void");
    if on_change {
        function_class_member(
            comment,
            function_name,
            params,
            ret_type,
            body,
            SvQualifier::NonSv,
        )
    } else {
        const_function_class_member(
            comment,
            function_name,
            params,
            ret_type,
            body,
            SvQualifier::NonSv,
        )
    }
}

fn get_write_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Telemetry write functions",
        c.sorted_channels
            .iter()
            .map(|(_, channel)| get_write_function(c, channel))
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn write_channel_param(c: &ComponentCppWriterUtils, t: &Arc<Type>) -> String {
    let type_name = c.write_channel_type(t, "Fw::StringBase");
    if is_primitive(t) {
        type_name
    } else {
        format!("const {type_name}&")
    }
}
