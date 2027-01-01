//! The events of a component base class (`ComponentEvents.scala`).

use super::utils::*;
use crate::annotation_cpp_writer;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::{ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::cpp_writer_state::is_primitive;
use crate::formal_params_cpp_writer;
use crate::utils::{
    Radix, add_access_tag_and_comment, add_separated_string, lines_class_member,
    promote_f32_to_f64, wrap_in_enum, wrap_in_if, wrap_in_named_enum, write_enum_constant,
    write_static_serialized_size_expr, write_string_size,
};
use fpp_analysis::semantics::{Event, PortInstance, Type};
use fpp_ast::{AstNode, EventSeverity};
use fpp_codegen::{Line, indent_in, intersperse_blank_lines, line, lines};
use num_bigint::BigInt;

/// The event identifiers and throttle counts.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_events() {
        return vec![];
    }
    let mut content = vec![Line::blank(), line("//! Event IDs")];
    content.extend(wrap_in_named_enum(
        "EventId",
        c.sorted_events
            .iter()
            .flat_map(|(id, event)| {
                write_enum_constant(
                    &event_id_constant_name(event.get_name()),
                    id,
                    annotation_cpp_writer::as_string_opt(&*event.node).as_deref(),
                    Radix::Hex,
                )
            })
            .collect(),
    ));
    let throttled_events = c.throttled_events();
    if !throttled_events.is_empty() {
        content.push(Line::blank());
        content.push(line(
            "//! Event throttle values: sets initial value of countdown variables",
        ));
        content.extend(wrap_in_enum(
            throttled_events
                .iter()
                .flat_map(|(_, event)| {
                    let name = event.get_name();
                    let count = event.throttle.as_ref().map_or(0, |t| i128::from(t.count));
                    write_enum_constant(
                        &event_throttle_constant_name(name),
                        &count.into(),
                        Some(&format!("Throttle reset count for {name}")),
                        Radix::Decimal,
                    )
                })
                .collect(),
        ));
    }
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

/// The event logging and throttle reset functions.
pub fn get_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [get_logging_functions(c), get_throttle_functions(c)].concat()
}

/// The throttle counters.
pub fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let no_timeout = c
        .throttled_events_no_timeout()
        .into_iter()
        .map(|(_, event)| {
            let name = event.get_name();
            flines!(
                "
            |//! Throttle for {name}
            |std::atomic<FwIndexType> {};
            |",
                event_throttle_counter_name(name)
            )
        });
    let with_timeout = c
        .throttled_events_with_timeout()
        .into_iter()
        .map(|(_, event)| {
            let name = event.get_name();
            flines!(
                "
                |//! Throttle for {name}
                |FwIndexType {};
                |
                |//! Throttle time for {name}
                |Fw::Time {};
                |",
                event_throttle_counter_name(name),
                event_throttle_time_name(name)
            )
        });
    add_access_tag_and_comment(
        "private",
        "Counter values for event throttling",
        no_timeout
            .chain(with_timeout)
            .map(|content| lines_class_member(content, LinesOutput::Hpp))
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn port_names(port: Option<PortInstance>) -> (String, String) {
    let port =
        port.unwrap_or_else(|| internal_error("events require the event and time get ports"));
    let name = port.get_unqualified_name();
    (
        output_port_is_connected_name(name),
        output_port_invoker_name(name),
    )
}

fn write_code_for_throttling_event_and_getting_time(
    c: &ComponentCppWriterUtils,
    event: &Event,
) -> Vec<Line> {
    let name = event.get_name();
    let throttle_counter = event_throttle_counter_name(name);
    let throttle_constant = event_throttle_constant_name(name);
    let (time_get_port_is_connected, time_get_port_invoker) = port_names(c.time_get_port());
    let id_constant = event_id_constant_name(name);
    let time_name = event_throttle_time_name(name);
    let every = event.throttle.as_ref().map(|t| &t.every);
    intersperse_blank_lines(vec![
        // A throttle without timeout is checked before getting the time
        match every {
            Some(None) => flines!(
                "// Check throttle value
                |if (this->{throttle_counter} >= {throttle_constant}) {{
                |  return;
                |}}
                |else {{
                |  this->{throttle_counter}++;
                |}}
                |"
            ),
            _ => vec![],
        },
        flines!(
            "// Get the time
            |Fw::Time _logTime;
            |if (this->{time_get_port_is_connected}(0)) {{
            |  this->{time_get_port_invoker}(0, _logTime);
            |}}
            |
            |const FwEventIdType _id = this->getIdBase() + {id_constant};
            |"
        ),
        // A throttle with timeout needs the time
        match every {
            Some(Some(interval)) => flines!(
                "// Check throttle value & throttle timeout
                |{{
                |  Os::ScopeLock scopedLock(this->m_eventLock);
                |
                |  if (this->{throttle_counter} >= {throttle_constant}) {{
                |    // The counter has overflowed, check if time interval has passed
                |    if (Fw::TimeInterval(this->{time_name}, _logTime) >= Fw::TimeInterval({}, {})) {{
                |      // Reset the count
                |      this->{throttle_counter} = 0;
                |    }} else {{
                |      // Throttle the event
                |      return;
                |    }}
                |  }}
                |
                |  // Reset the throttle time if needed
                |  if (this->{throttle_counter} == 0) {{
                |    // This is the first event, reset the throttle time
                |    this->{time_name} = _logTime;
                |  }}
                |
                |  // Increment the count
                |  this->{throttle_counter}++;
                |}}
                |",
                interval.seconds,
                interval.useconds
            ),
            _ => vec![],
        },
    ])
}

fn write_code_for_emitting_event(
    c: &ComponentCppWriterUtils,
    id: &BigInt,
    event: &Event,
) -> Vec<Line> {
    let (event_port_is_connected, event_port_invoker_name) = port_names(c.event_port());
    let param_types = &c.event_param_type_map[id];
    let has_params = !param_types.is_empty();
    let num_params = param_types.len();
    let severity = write_severity(event);
    let status_decl = "Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;";
    let mut log_buff = vec![line("Fw::LogBuffer _logBuff;")];
    if has_params {
        log_buff.push(line(status_decl));
    }
    let mut num_args = lines("#if FW_AMPCS_COMPATIBLE");
    if !has_params {
        num_args.push(line(status_decl));
    }
    if matches!(event.node.severity, EventSeverity::Fatal) && has_params {
        num_args.extend(flines!(
            "// Serialize the number of arguments
            |_status = _logBuff.serializeFrom(static_cast<U8>({num_params} + 1));
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |
            |// For FATAL, add stack size of 4 and a dummy entry. No support for stacks yet.
            |_status = _logBuff.serializeFrom(static_cast<U8>(4));
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |
            |_status = _logBuff.serializeFrom(static_cast<U32>(0));
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |"
        ));
    } else {
        num_args.extend(flines!(
            "// Serialize the number of arguments
            |_status = _logBuff.serializeFrom(static_cast<U8>({num_params}));
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |"
        ));
    }
    num_args.extend(lines("#endif"));
    let serialize_params = intersperse_blank_lines(
        param_types
            .iter()
            .map(|(name, type_name, t)| {
                let underlying = crate::cpp_writer_state::representation_type(t);
                let mut serialize = match &*underlying {
                    Type::String(size) => flines!(
                        "_status = {name}.serializeTo(
                        |  _logBuff,
                        |  FW_MIN(static_cast<FwSizeType>(FW_LOG_STRING_MAX_SIZE), {})
                        |);",
                        write_string_size(c.s, size)
                    ),
                    _ => flines!(
                        "#if FW_AMPCS_COMPATIBLE
                        |// Serialize the argument size
                        |_status = _logBuff.serializeFrom(
                        |  static_cast<U8>({})
                        |);
                        |FW_ASSERT(
                        |  _status == Fw::FW_SERIALIZE_OK,
                        |  static_cast<FwAssertArgType>(_status)
                        |);
                        |#endif
                        |_status = _logBuff.serializeFrom({name});
                        |",
                        write_static_serialized_size_expr(c.s, t, type_name)
                    ),
                };
                serialize.extend(lines(
                    "FW_ASSERT(
                    |  _status == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_status)
                    |);
                    |",
                ));
                serialize
            })
            .collect(),
    );
    let mut out = vec![line("// Emit the event on the log port")];
    out.extend(wrap_in_if(
        &format!("this->{event_port_is_connected}(0)"),
        intersperse_blank_lines(vec![
            log_buff,
            num_args,
            serialize_params,
            flines!(
                "this->{event_port_invoker_name}(
                |  0,
                |  _id,
                |  _logTime,
                |  Fw::LogSeverity::{severity},
                |  _logBuff
                |);
                |"
            ),
        ]),
    ));
    out
}

/// How a parameter of an event is passed to the format of a text event.
enum TextArg {
    String,
    Primitive,
    Other,
}

fn write_code_for_emitting_text_event(c: &ComponentCppWriterUtils, event: &Event) -> Vec<Line> {
    let (text_event_port_is_connected, text_event_port_invoker) = port_names(c.text_event_port());
    let format = c.write_event_format(event);
    let severity = write_severity(event);
    let params: Vec<_> = event
        .node
        .params
        .iter()
        .map(|param| {
            let t = &c.s.a.type_map[&param.type_name.id()];
            let kind = match **t {
                Type::String(_) => TextArg::String,
                _ if is_primitive(t) => TextArg::Primitive,
                _ => TextArg::Other,
            };
            (&param.name.data, t, kind)
        })
        .collect();
    let to_strings: Vec<Line> = params
        .iter()
        .filter(|(_, _, kind)| matches!(kind, TextArg::Other))
        .flat_map(|(name, _, _)| {
            flines!(
                "Fw::String {name}Str;
                |{name}.toString({name}Str);
                |"
            )
        })
        .collect();
    let mut format_args = vec![format!("\"{} \"", event.get_name())];
    format_args.extend(params.iter().map(|(name, t, kind)| match kind {
        TextArg::String => format!("{name}.toChar()"),
        TextArg::Primitive => promote_f32_to_f64(t, name),
        TextArg::Other => format!("{name}Str.toChar()"),
    }));
    let format_call = [
        lines(
            "Fw::TextLogString _logString;
            |(void) _logString.format(
            |  _formatString,
            |#if FW_OBJECT_NAMES == 1
            |  this->m_objName.toChar(),
            |#endif
            |",
        ),
        lines(&format_args.join(",\n"))
            .into_iter()
            .map(indent_in)
            .collect(),
        lines(");"),
    ]
    .concat();
    [
        lines(
            "// Emit the event on the text log port
            |#if FW_ENABLE_TEXT_LOGGING
            |",
        ),
        wrap_in_if(
            &format!("this->{text_event_port_is_connected}(0)"),
            intersperse_blank_lines(vec![
                flines!(
                    "#if FW_OBJECT_NAMES == 1
                    |const char* _formatString =
                    |  \"(%s) %s: {format}\";
                    |#else
                    |const char* _formatString =
                    |  \"%s: {format}\";
                    |#endif
                    |"
                ),
                to_strings,
                format_call,
                flines!(
                    "this->{text_event_port_invoker}(
                    |  0,
                    |  _id,
                    |  _logTime,
                    |  Fw::LogSeverity::{severity},
                    |  _logString
                    |);
                    |"
                ),
            ]),
        ),
        lines("#endif"),
    ]
    .concat()
}

fn get_logging_function(c: &ComponentCppWriterUtils, id: &BigInt, event: &Event) -> ClassMember {
    let comment = Some(add_separated_string(
        &format!("Log event {}", event.get_name()),
        annotation_cpp_writer::as_string_opt(&*event.node).as_deref(),
    ));
    let params = formal_params_cpp_writer::write(c.s, &event.node.params, "Fw::StringBase");
    let body = intersperse_blank_lines(vec![
        write_code_for_throttling_event_and_getting_time(c, event),
        write_code_for_emitting_event(c, id, event),
        write_code_for_emitting_text_event(c, event),
    ]);
    let ret_type = CppType::new("void");
    let name = event_log_name(event);
    if event.throttle.is_some() {
        function_class_member(comment, name, params, ret_type, body, SvQualifier::NonSv)
    } else {
        const_function_class_member(comment, name, params, ret_type, body, SvQualifier::NonSv)
    }
}

fn get_logging_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Event logging functions",
        c.sorted_events
            .iter()
            .map(|(id, event)| get_logging_function(c, id, event))
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_throttle_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let reset_function = |event: &Event, body: Vec<Line>| {
        function_class_member(
            Some(format!("Reset throttle value for {}", event.get_name())),
            format!("{}_ThrottleClear", event_log_name(event)),
            vec![],
            CppType::new("void"),
            body,
            SvQualifier::NonSv,
        )
    };
    let no_timeout = c
        .throttled_events_no_timeout()
        .into_iter()
        .map(|(_, event)| {
            reset_function(
                event,
                flines!(
                    "// Reset throttle counter
                |this->{} = 0;
                |",
                    event_throttle_counter_name(event.get_name())
                ),
            )
        });
    let with_timeout = c
        .throttled_events_with_timeout()
        .into_iter()
        .map(|(_, event)| {
            reset_function(
                event,
                flines!(
                    "{{
                    |  Os::ScopeLock scopedLock(this->m_eventLock);
                    |
                    |  // Reset throttle counter
                    |  this->{} = 0;
                    |
                    |  // Reset the throttle time
                    |  this->{} = Fw::Time(0, 0);
                    |}}
                    |",
                    event_throttle_counter_name(event.get_name()),
                    event_throttle_time_name(event.get_name())
                ),
            )
        });
    add_access_tag_and_comment(
        "protected",
        "Event throttle reset functions",
        no_timeout.chain(with_timeout).collect(),
        LinesOutput::Both,
        None,
    )
}

fn event_throttle_constant_name(name: &str) -> String {
    format!("{}_THROTTLE", event_id_constant_name(name))
}

fn event_log_name(event: &Event) -> String {
    format!("log_{}_{}", write_severity(event), event.get_name())
}
