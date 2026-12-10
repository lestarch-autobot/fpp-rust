//! The format string and severity of an event, and the lines that send a
//! message to the queue of a component (`ComponentCppWriterUtils.scala`).

use super::*;
use fpp_core::to_upper_case;
use num_bigint::BigInt;

impl<'s, 'a> ComponentCppWriterUtils<'s, 'a> {
    /// The format string of an event.
    pub fn write_event_format(&self, event: &Event) -> String {
        let mut params = event.node.params.iter();
        event
            .format
            .0
            .iter()
            .map(|part| match part {
                FormatPart::Literal(text) => format_cpp_writer::escape_percent(text),
                FormatPart::FormatReplacement(field) => {
                    let param = params
                        .next()
                        .unwrap_or_else(|| internal_error("one parameter per format field"));
                    let t = &self.s.a.type_map[&param.type_name.id()];
                    format_cpp_writer::write_field(&field.kind, t)
                }
            })
            .collect()
    }

    /// The lines that handle a full queue after sending a message.
    pub fn write_queue_full_lines(
        &self,
        queue_full: &QueueFull,
        message_type: MessageType,
        hook_base_name: &str,
        hook_params: &[Param],
    ) -> Vec<Line> {
        match queue_full {
            QueueFull::Drop => lines(
                "if (qStatus == Os::Queue::Status::FULL) {
                |  this->incNumMsgDropped();
                |  return;
                |}
                |",
            ),
            QueueFull::Hook => {
                let hook_name = input_overflow_hook_name(hook_base_name, message_type);
                let hook_arguments = param_names(hook_params).join(", ");
                flines!(
                    "if (qStatus == Os::Queue::Status::FULL) {{
                    |  this->{hook_name}({hook_arguments});
                    |  return;
                    |}}
                    |"
                )
            }
            _ => vec![],
        }
    }

    /// The lines that send a message to the queue and check the result.
    pub fn write_send_message_logic(
        &self,
        buffer_name: &str,
        queue_full: &QueueFull,
        priority: Option<&BigInt>,
        message_type: MessageType,
        hook_base_name: &str,
        hook_params: &[Param],
    ) -> Vec<Line> {
        intersperse_blank_lines(vec![
            write_queue_send_lines(buffer_name, queue_full, priority),
            self.write_queue_full_lines(queue_full, message_type, hook_base_name, hook_params),
            write_queue_assert(),
        ])
    }
}

/// The lines that send a message buffer to the queue.
pub fn write_queue_send_lines(
    buffer_name: &str,
    queue_full: &QueueFull,
    priority: Option<&BigInt>,
) -> Vec<Line> {
    let queue_blocking = match queue_full {
        QueueFull::Block => "BLOCKING",
        _ => "NONBLOCKING",
    };
    let priority = priority.cloned().unwrap_or_default();
    flines!(
        "// Send message
        |Os::Queue::BlockingType _block = Os::Queue::{queue_blocking};
        |Os::Queue::Status qStatus = this->m_queue.send({buffer_name}, {priority}, _block);"
    )
}

/// The assertion that sending a message succeeded.
pub fn write_queue_assert() -> Vec<Line> {
    lines(
        "FW_ASSERT(
        |  qStatus == Os::Queue::OP_OK,
        |  static_cast<FwAssertArgType>(qStatus)
        |);
        |",
    )
}

/// The severity of an event as the suffix of an `Fw::LogSeverity` constant.
pub fn write_severity(event: &Event) -> String {
    match event.node.severity {
        EventSeverity::ActivityHigh => "ACTIVITY_HI".to_string(),
        EventSeverity::ActivityLow => "ACTIVITY_LO".to_string(),
        EventSeverity::WarningHigh => "WARNING_HI".to_string(),
        EventSeverity::WarningLow => "WARNING_LO".to_string(),
        ref severity => to_upper_case(&severity.to_string()).replace(' ', "_"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn text(lines: &[Line]) -> Vec<String> {
        lines.iter().map(ToString::to_string).collect()
    }

    #[test]
    fn only_a_blocking_queue_send_blocks() {
        let block = text(&write_queue_send_lines(
            "msg",
            &QueueFull::Block,
            Some(&3.into()),
        ));
        assert_eq!(
            block,
            [
                "// Send message",
                "Os::Queue::BlockingType _block = Os::Queue::BLOCKING;",
                "Os::Queue::Status qStatus = this->m_queue.send(msg, 3, _block);",
            ]
        );
        for queue_full in [QueueFull::Assert, QueueFull::Drop, QueueFull::Hook] {
            let send = text(&write_queue_send_lines("msg", &queue_full, None));
            assert_eq!(
                send[1..],
                [
                    "Os::Queue::BlockingType _block = Os::Queue::NONBLOCKING;",
                    "Os::Queue::Status qStatus = this->m_queue.send(msg, 0, _block);",
                ]
            );
        }
    }

    #[test]
    fn the_queue_assertion_reports_the_status() {
        assert_eq!(
            text(&write_queue_assert()),
            [
                "FW_ASSERT(",
                "  qStatus == Os::Queue::OP_OK,",
                "  static_cast<FwAssertArgType>(qStatus)",
                ");",
            ]
        );
    }

    /// A passive component with the ports that events need and three events.
    const EVENTS: &str = "
        module Fw {
          port Time
          port Log
          port LogText
          enum LogSeverity { X }
        }
        constant FW_FIXED_LENGTH_STRING_SIZE = 256
        type FwSizeStoreType = U16
        enum E { A, B }
        passive component C {
          time get port timeGetOut
          event port eventOut
          text event port textEventOut
          event Plain(a: U32, b: F64, c: string, d: E, e: bool) severity activity high \
            format \"100% {} {.2f} {} {} {}\"
          event Hex(a: U8, b: U8, c: I64, d: F32) severity warning low format \"{x} {c}{d} {e}\"
          event None severity fatal format \"no fields\"
          event Command severity command format \"c\"
          event Diagnostic severity diagnostic format \"d\"
        }
    ";

    /// `f` of the event of the component of [`EVENTS`] that is named `name`.
    fn of_event<T>(name: &str, f: impl Fn(&ComponentCppWriterUtils, &Event) -> T) -> T {
        crate::component::fixture::with_component(EVENTS, |c| {
            let (_, event) = c
                .sorted_events
                .iter()
                .find(|(_, event)| event.get_name() == name)
                .unwrap();
            f(c, event)
        })
    }

    #[test]
    fn an_event_format_has_a_printf_field_per_parameter() {
        let format = |name| of_event(name, |c, event| c.write_event_format(event));
        assert_eq!(format("Plain"), "100%% %\" PRIu32 \" %.2f %s %s %d");
        assert_eq!(format("Hex"), "%\" PRIx8 \" %c%\" PRIi64 \" %e");
        assert_eq!(format("None"), "no fields");
    }

    #[test]
    fn severities_are_the_constants_of_the_log_severity() {
        let severity = |name| of_event(name, |_, event| write_severity(event));
        assert_eq!(severity("Plain"), "ACTIVITY_HI");
        assert_eq!(severity("Hex"), "WARNING_LO");
        assert_eq!(severity("None"), "FATAL");
        assert_eq!(severity("Command"), "COMMAND");
        assert_eq!(severity("Diagnostic"), "DIAGNOSTIC");
    }

    #[test]
    fn a_full_queue_drops_calls_the_hook_or_asserts() {
        let hook_params = [port_num_param(), opcode_param()];
        let full = |queue_full: QueueFull, message_type| {
            of_event("None", |c, _| {
                text(&c.write_queue_full_lines(&queue_full, message_type, "x", &hook_params))
            })
        };
        assert_eq!(
            full(QueueFull::Drop, MessageType::Port),
            [
                "if (qStatus == Os::Queue::Status::FULL) {",
                "  this->incNumMsgDropped();",
                "  return;",
                "}",
            ]
        );
        assert_eq!(
            full(QueueFull::Hook, MessageType::Command),
            [
                "if (qStatus == Os::Queue::Status::FULL) {",
                "  this->x_cmdOverflowHook(portNum, opCode);",
                "  return;",
                "}",
            ]
        );
        // Blocking never sees a full queue; assert leaves it to the assertion
        assert!(full(QueueFull::Block, MessageType::Port).is_empty());
        assert!(full(QueueFull::Assert, MessageType::Port).is_empty());
    }

    #[test]
    fn sending_a_message_sends_handles_a_full_queue_and_asserts() {
        let sent = of_event("None", |c, _| {
            text(&c.write_send_message_logic(
                "msg",
                &QueueFull::Drop,
                Some(&7.into()),
                MessageType::Port,
                "x",
                &[],
            ))
        });
        assert_eq!(
            sent[2],
            "Os::Queue::Status qStatus = this->m_queue.send(msg, 7, _block);"
        );
        assert_eq!(sent[3], "");
        assert_eq!(sent[4], "if (qStatus == Os::Queue::Status::FULL) {");
        assert_eq!(sent[9], "FW_ASSERT(");
    }
}
