//! Writes C++ for the histories of a component test harness
//! (`ComponentHistory.scala`).

use super::utils::*;
use crate::component::utils::*;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::utils::{
    add_access_tag_and_comment, get_buffer_name, lines_class_member,
    wrap_class_members_in_text_log_guard, wrap_in_scope, write_member_decl,
};
use fpp_analysis::semantics::{PortInstance, Type};
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};

const HISTORY_CLASS: &str = "
    |//! \\class History
    |//! \\brief A history of port inputs
    |//!
    |template<typename T>
    |class History
    |{
    |
    |  public:
    |
    |    //! Create a History
    |    History(
    |       const U32 maxSize //!< The maximum history size
    |    ) :
    |      m_numEntries(0),
    |      m_maxSize(maxSize)
    |    {
    |      this->m_entries = new T[maxSize];
    |    }
    |
    |    //! Destroy a History
    |    ~History()
    |    {
    |      delete[] this->m_entries;
    |    }
    |
    |    //! Clear the history
    |    //!
    |    void clear()
    |    {
    |      this->m_numEntries = 0;
    |    }
    |
    |    //! Push an item onto the history
    |    //!
    |    void push_back(
    |        const T& entry //!< The item
    |    )
    |    {
    |      FW_ASSERT(this->m_numEntries < this->m_maxSize);
    |      this->m_entries[this->m_numEntries++] = entry;
    |    }
    |
    |    //! Get an item at an index
    |    //!
    |    //! \\return The item at index i
    |    const T& at(
    |        const U32 i //!< The index
    |    ) const
    |    {
    |      FW_ASSERT(i < this->m_numEntries);
    |      return this->m_entries[i];
    |    }
    |
    |    //! Get the number of entries in the history
    |    //!
    |    //! \\return The number of entries in the history
    |    U32 size() const
    |    {
    |      return this->m_numEntries;
    |    }
    |
    |  private:
    |
    |    //! The number of entries in the history
    |    U32 m_numEntries;
    |
    |    //! The maximum history size
    |    const U32 m_maxSize;
    |
    |    //! The entries
    |    T* m_entries;
    |
    |};
    |";

const PRINT_TEXT_LOG_HISTORY_ENTRY: &str = r#"const char* severityString = nullptr;
    |
    |switch (e.severity.e) {
    |  case Fw::LogSeverity::FATAL:
    |    severityString = "FATAL";
    |    break;
    |  case Fw::LogSeverity::WARNING_HI:
    |    severityString = "WARNING_HI";
    |    break;
    |  case Fw::LogSeverity::WARNING_LO:
    |    severityString = "WARNING_LO";
    |    break;
    |  case Fw::LogSeverity::COMMAND:
    |    severityString = "COMMAND";
    |    break;
    |  case Fw::LogSeverity::ACTIVITY_HI:
    |    severityString = "ACTIVITY_HI";
    |    break;
    |  case Fw::LogSeverity::ACTIVITY_LO:
    |    severityString = "ACTIVITY_LO";
    |    break;
    |  case Fw::LogSeverity::DIAGNOSTIC:
    |    severityString = "DIAGNOSTIC";
    |    break;
    |  default:
    |    severityString = "SEVERITY ERROR";
    |    break;
    |}
    |
    |fprintf(
    |  file,
    |  "EVENT: (%" PRI_FwEventIdType ") (%" PRI_FwTimeBaseStoreType ":%" PRIu32 ",%" PRIu32 ") %s: %s\n",
    |  e.id,
    |  static_cast<FwTimeBaseStoreType>(e.timeTag.getTimeBase()),
    |  e.timeTag.getSeconds(),
    |  e.timeTag.getUSeconds(),
    |  severityString,
    |  e.text.toChar()
    |);
    |"#;

/// Lines after a blank line.
fn blank_then(s: &str) -> Vec<Line> {
    let mut out = vec![Line::blank()];
    out.extend(lines(s));
    out
}

/// A commented struct after a blank line.
fn entry_struct(comment: &str, name: &str, members: Vec<Line>) -> Vec<Line> {
    let mut out = vec![Line::blank(), line(comment)];
    out.extend(wrap_in_scope(&format!("struct {name} {{"), members, "};"));
    out
}

fn hpp_lines(content: Vec<Line>) -> ClassMember {
    lines_class_member(content, LinesOutput::Hpp)
}

/// The history class.
pub fn get_class_member(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = if has_histories(c) {
        vec![hpp_lines(lines(HISTORY_CLASS))]
    } else {
        vec![]
    };
    add_access_tag_and_comment(
        "protected",
        "History class",
        members,
        LinesOutput::Hpp,
        None,
    )
}

/// The types of the history entries.
pub fn get_type_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if has_typed_output_ports(c) {
        members.push(get_port_history_types(c));
    }
    if c.has_commands() {
        members.push(get_cmd_history_types());
    }
    if c.has_events() {
        members.extend(get_event_history_types(c));
    }
    if c.has_telemetry() {
        members.push(get_tlm_history_types(c));
    }
    if c.has_data_products() {
        members.push(get_dp_history_types(c));
    }
    add_access_tag_and_comment(
        "protected",
        "History types",
        members,
        LinesOutput::Hpp,
        None,
    )
}

/// The functions that operate on the histories.
pub fn get_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if has_histories(c) {
        members.extend(get_clear_history_function(c));
    }
    if has_typed_output_ports(c) {
        members.extend(get_port_history_functions(c));
    }
    if c.has_events() {
        members.extend(get_event_history_functions(c));
    }
    if c.has_telemetry() {
        members.push(get_tlm_history_functions(c));
    }
    members
}

/// The history variables.
pub fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if has_typed_output_ports(c) {
        members.push(get_port_history_variables(c));
    }
    if c.has_commands() {
        members.push(hpp_lines(blank_then(
            "//! The command response history
            |History<CmdResponse>* cmdResponseHistory;
            |",
        )));
    }
    if c.has_events() {
        members.extend(get_event_history_variables(c));
    }
    if c.has_telemetry() {
        members.push(get_tlm_history_variables(c));
    }
    if c.has_data_products() {
        members.push(get_dp_history_variables(c));
    }
    add_access_tag_and_comment(
        "protected",
        "History member variables",
        members,
        LinesOutput::Hpp,
        None,
    )
}

fn get_clear_history_function(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut body = vec![];
    if has_typed_output_ports(c) {
        body.push(line("this->clearFromPortHistory();"));
    }
    if c.has_commands() {
        body.push(line("this->cmdResponseHistory->clear();"));
    }
    if c.has_events() {
        body.extend(lines(
            "#if FW_ENABLE_TEXT_LOGGING
            |this->textLogHistory->clear();
            |#endif
            |this->clearEvents();
            |",
        ));
    }
    if c.has_channels() {
        body.push(line("this->clearTlm();"));
    }
    if c.has_data_products() {
        if c.has_product_get_port() {
            body.push(line("this->productGetHistory->clear();"));
        }
        if c.has_product_request_port() {
            body.push(line("this->productRequestHistory->clear();"));
        }
        body.push(line("this->productSendHistory->clear();"));
    }
    add_access_tag_and_comment(
        "protected",
        "History functions",
        vec![function(
            "Clear all history",
            "clearHistory",
            vec![],
            "void",
            body,
        )],
        LinesOutput::Both,
        None,
    )
}

fn get_port_history_types(c: &ComponentCppWriterUtils) -> ClassMember {
    let content = c
        .typed_output_ports
        .iter()
        .flat_map(|p| {
            let params = &c.port_param_type_map[p.get_unqualified_name()];
            if params.is_empty() {
                return vec![];
            }
            let entry_name = from_port_entry_name(p.get_unqualified_name());
            let initializers = params
                .iter()
                .map(
                    |(n, _, t)| match &*crate::cpp_writer_state::representation_type(t) {
                        Type::String(_) => {
                            let buffer_name = get_buffer_name(n);
                            format!("{n}({buffer_name}, sizeof {buffer_name})")
                        }
                        _ => format!("{n}()"),
                    },
                )
                .collect::<Vec<_>>()
                .join(",\n");
            let mut members =
                wrap_in_scope(&format!("{entry_name}() :"), lines(&initializers), "{}");
            members.extend(
                params
                    .iter()
                    .flat_map(|(n, tn, t)| lines(&write_member_decl(c.s, tn, n, t, "", None))),
            );
            entry_struct(
                &format!("//! A history entry for port {}", tester_port_name(p)),
                &entry_name,
                members,
            )
        })
        .collect();
    hpp_lines(content)
}

fn get_port_history_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut clear_body = vec![line("this->fromPortHistorySize = 0;")];
    clear_body.extend(c.typed_output_ports.iter().map(|p| {
        let port_name = p.get_unqualified_name();
        if c.port_param_type_map[port_name].is_empty() {
            line(format!(
                "this->{} = 0;",
                from_port_history_size_name(port_name)
            ))
        } else {
            line(format!(
                "this->{}->clear();",
                from_port_history_name(port_name)
            ))
        }
    }));
    let mut members = vec![function(
        "Clear from port history",
        "clearFromPortHistory",
        vec![],
        "void",
        clear_body,
    )];
    members.extend(
        c.typed_output_ports
            .iter()
            .map(|p| push_entry_and_update_size(c, p)),
    );
    members
}

fn push_history_entry(c: &ComponentCppWriterUtils, p: &PortInstance) -> Vec<Line> {
    let port_name = p.get_unqualified_name();
    let mut out = vec![line(format!("{} _e;", from_port_entry_name(port_name)))];
    out.extend(
        c.get_port_param_names(p)
            .iter()
            .map(|n| line(format!("_e.{n} = {n};"))),
    );
    out.push(line(format!(
        "this->{}->push_back(_e);",
        from_port_history_name(port_name)
    )));
    out
}

fn push_entry_and_update_size(c: &ComponentCppWriterUtils, p: &PortInstance) -> ClassMember {
    let port_name = p.get_unqualified_name();
    let mut body = if c.port_param_type_map[port_name].is_empty() {
        vec![line(format!(
            "this->{}++;",
            from_port_history_size_name(port_name)
        ))]
    } else {
        push_history_entry(c, p)
    };
    body.push(line("this->fromPortHistorySize++;"));
    function(
        &format!(
            "Push an entry on the history for {}",
            input_port_name(port_name)
        ),
        from_port_push_entry_name(port_name),
        c.get_port_function_params(p),
        "void",
        body,
    )
}

fn get_port_history_variables(c: &ComponentCppWriterUtils) -> ClassMember {
    let mut variables = vec![lines(
        "//! The total number of port entries
        |U32 fromPortHistorySize;
        |",
    )];
    variables.extend(c.typed_output_ports.iter().map(|p| {
        let port_name = p.get_unqualified_name();
        let input_name = input_port_name(port_name);
        if c.get_port_params(p).is_empty() {
            lines(&format!(
                "//! The size of history for {input_name}
                |U32 {};
                |",
                from_port_history_size_name(port_name)
            ))
        } else {
            lines(&format!(
                "//! The history for {input_name}
                |History<{}>* {};
                |",
                from_port_entry_name(port_name),
                from_port_history_name(port_name)
            ))
        }
    }));
    let mut content = vec![Line::blank()];
    content.extend(intersperse_blank_lines(variables));
    hpp_lines(content)
}

fn get_cmd_history_types() -> ClassMember {
    hpp_lines(entry_struct(
        "//! A type representing a command response",
        "CmdResponse",
        lines(
            "FwOpcodeType opCode;
            |U32 cmdSeq;
            |Fw::CmdResponse response;
            |",
        ),
    ))
}

fn get_dp_history_types(c: &ComponentCppWriterUtils) -> ClassMember {
    let id_and_size = || {
        lines(
            "FwDpIdType id;
            |FwSizeType size;
            |",
        )
    };
    let mut content = vec![];
    if c.has_product_get_port() {
        content.extend(entry_struct(
            "//! A type representing a data product get",
            "DpGet",
            id_and_size(),
        ));
    }
    if c.has_product_request_port() {
        content.extend(entry_struct(
            "//! A type representing a data product request",
            "DpRequest",
            id_and_size(),
        ));
    }
    content.extend(entry_struct(
        "// A type representing a data product send",
        "DpSend",
        lines(
            "FwDpIdType id;
            |Fw::Buffer buffer;
            |",
        ),
    ));
    hpp_lines(content)
}

fn get_dp_history_variables(c: &ComponentCppWriterUtils) -> ClassMember {
    let mut content = vec![];
    if c.has_product_get_port() {
        content.extend(blank_then(
            "//! The data product get history
            |History<DpGet>* productGetHistory;",
        ));
    }
    if c.has_product_request_port() {
        content.extend(blank_then(
            "//! The data product request history
            |History<DpRequest>* productRequestHistory;",
        ));
    }
    content.extend(blank_then(
        "//! The data product send history
        |History<DpSend>* productSendHistory;
        |",
    ));
    hpp_lines(content)
}

fn get_event_history_types(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let text_log_history = hpp_lines(entry_struct(
        "//! A history entry for text log events",
        "TextLogEntry",
        lines(
            "U32 id;
            |Fw::Time timeTag;
            |Fw::LogSeverity severity;
            |Fw::TextLogString text;
            |",
        ),
    ));
    let event_histories = c
        .sorted_events
        .iter()
        .flat_map(|(_, event)| {
            let params = c.get_event_param_types(event, "Fw::LogStringArg");
            if params.is_empty() {
                return vec![];
            }
            let event_name = event.get_name();
            entry_struct(
                &format!("//! A history entry for event {event_name}"),
                &event_entry_name(event_name),
                params
                    .iter()
                    .map(|(name, tn, _)| line(format!("{tn} {name};")))
                    .collect(),
            )
        })
        .collect();
    let mut members =
        wrap_class_members_in_text_log_guard(vec![text_log_history], LinesOutput::Hpp);
    members.push(hpp_lines(event_histories));
    members
}

fn get_event_history_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut clear_body = vec![line("this->eventsSize = 0;")];
    clear_body.extend(c.sorted_events.iter().map(|(id, event)| {
        let event_name = event.get_name();
        if c.event_param_type_map[id].is_empty() {
            line(format!("this->{} = 0;", event_size_name(event_name)))
        } else {
            line(format!(
                "this->{}->clear();",
                event_history_name(event_name)
            ))
        }
    }));
    let clear_history = function(
        "Clear event history",
        "clearEvents",
        vec![],
        "void",
        clear_body,
    );
    let print_entry = function_class_member(
        Some("Print a text log history entry".to_string()),
        "printTextLogHistoryEntry",
        vec![
            Param::new(CppType::new("const TextLogEntry&"), "e"),
            Param::new(CppType::new("FILE*"), "file"),
        ],
        CppType::new("void"),
        lines(PRINT_TEXT_LOG_HISTORY_ENTRY),
        SvQualifier::Static,
    );
    let print_history = function(
        "Print the text log history",
        "printTextLogHistory",
        vec![Param::new(CppType::new("FILE* const"), "file")],
        "void",
        lines(
            "for (U32 i = 0; i < this->textLogHistory->size(); i++) {
            |  this->printTextLogHistoryEntry(
            |    this->textLogHistory->at(i),
            |    file
            |  );
            |}
            |",
        ),
    );
    let mut members = vec![clear_history];
    members.extend(wrap_class_members_in_text_log_guard(
        vec![print_entry, print_history],
        LinesOutput::Both,
    ));
    members
}

fn get_event_history_variables(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let events_size = hpp_lines(blank_then(
        "//! The total number of events seen
        |U32 eventsSize;
        |",
    ));
    let text_log_history = hpp_lines(blank_then(
        "//! The history of text log events
        |History<TextLogEntry>* textLogHistory;
        |",
    ));
    let event_histories = c
        .sorted_events
        .iter()
        .flat_map(|(id, event)| {
            let event_name = event.get_name();
            if c.event_param_type_map[id].is_empty() {
                blank_then(&format!(
                    "//! Size of history for event {event_name}
                    |U32 {};
                    |",
                    event_size_name(event_name)
                ))
            } else {
                blank_then(&format!(
                    "//! The history of {event_name} events
                    |History<{}>* {};
                    |",
                    event_entry_name(event_name),
                    event_history_name(event_name)
                ))
            }
        })
        .collect();
    let mut members = vec![events_size];
    members.extend(wrap_class_members_in_text_log_guard(
        vec![text_log_history],
        LinesOutput::Hpp,
    ));
    members.push(hpp_lines(event_histories));
    members
}

fn get_tlm_history_types(c: &ComponentCppWriterUtils) -> ClassMember {
    let content = c
        .sorted_channels
        .iter()
        .flat_map(|(_, channel)| {
            let channel_name = channel.get_name();
            let channel_type = c.write_channel_type(&channel.channel_type, "Fw::TlmString");
            entry_struct(
                &format!("//! A history entry for telemetry channel {channel_name}"),
                &tlm_entry_name(channel_name),
                lines(&format!(
                    "Fw::Time timeTag;
                    |{channel_type} arg;
                    |"
                )),
            )
        })
        .collect();
    hpp_lines(content)
}

fn get_tlm_history_functions(c: &ComponentCppWriterUtils) -> ClassMember {
    let mut body = vec![line("this->tlmSize = 0;")];
    body.extend(c.sorted_channels.iter().map(|(_, channel)| {
        line(format!(
            "this->{}->clear();",
            tlm_history_name(channel.get_name())
        ))
    }));
    function("Clear telemetry history", "clearTlm", vec![], "void", body)
}

fn get_tlm_history_variables(c: &ComponentCppWriterUtils) -> ClassMember {
    let mut content = blank_then(
        "//! The total number of telemetry inputs seen
        |U32 tlmSize;
        |",
    );
    content.extend(c.sorted_channels.iter().flat_map(|(_, channel)| {
        let channel_name = channel.get_name();
        blank_then(&format!(
            "//! The history of {channel_name} values
            |History<{}>* {};
            |",
            tlm_entry_name(channel_name),
            tlm_history_name(channel_name)
        ))
    }));
    hpp_lines(content)
}
