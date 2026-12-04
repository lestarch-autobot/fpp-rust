//! Writes C++ for component Google Test harness base classes
//! (`ComponentGTestBaseWriter.scala`).

use super::utils::*;
use crate::annotation_cpp_writer;
use crate::component::utils::*;
use crate::compute_cpp_files::file_names;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{
    ClassMember, CppDoc, LinesOutput, Member, Param, SvQualifier, Type as CppType,
};
use crate::cpp_writer::{self, header_line};
use crate::utils::{add_access_tag_and_comment, lines_member, wrap_in_namespaces};
use fpp_analysis::semantics::{Event, TlmChannel};
use fpp_ast::AstNode;
use fpp_codegen::{Line, add_blank_prefix, lines};
use num_bigint::BigInt;

fn file_name(c: &ComponentCppWriterUtils) -> String {
    file_names::get_component_gtest_base(&c.component_name)
}

/// The document of the Google Test harness base class of a component.
pub fn write(c: &ComponentCppWriterUtils) -> CppDoc {
    let file_name = file_name(c);
    let include_guard =
        c.s.include_guard_from_qualified_name(&c.component_symbol, &file_name);
    cpp_writer::create_cpp_doc(
        &format!(
            "{} component Google Test harness base class",
            c.component_name
        ),
        &file_name,
        &include_guard,
        get_members(c),
        c.s.tool_name.as_deref(),
    )
}

fn get_members(c: &ComponentCppWriterUtils) -> Vec<Member> {
    let gtest_class_name = gtest_class_name(c);
    let cls = class_member(
        Some(format!(
            "\\class {gtest_class_name}\n\\brief Auto-generated base for {} component Google Test harness",
            c.component_name
        )),
        gtest_class_name,
        Some(format!("public {}", tester_base_class_name(c))),
        get_class_members(c),
    );
    let mut members = vec![get_hpp_includes(c), get_cpp_includes(c)];
    members.extend(get_macros(c));
    members.extend(wrap_in_namespaces(
        &c.component_namespace_ident_list,
        vec![cls],
    ));
    members
}

fn get_hpp_includes(c: &ComponentCppWriterUtils) -> Member {
    let tester_file_name = file_names::get_component_tester_base(&c.component_name);
    let mut user_headers = [
        c.s.get_include_path(&c.component_symbol, &tester_file_name),
        "gtest/gtest.h".to_string(),
    ];
    user_headers.sort();
    lines_member(
        add_blank_prefix(user_headers.iter().map(|h| header_line(h)).collect()),
        LinesOutput::Hpp,
    )
}

fn get_cpp_includes(c: &ComponentCppWriterUtils) -> Member {
    let header = c.s.get_include_path(&c.component_symbol, &file_name(c));
    lines_member(
        add_blank_prefix(vec![header_line(&header)]),
        LinesOutput::Cpp,
    )
}

fn get_macros(c: &ComponentCppWriterUtils) -> Vec<Member> {
    let mut members = vec![];
    if has_typed_output_ports(c) {
        members.push(get_port_macros(c));
    }
    if c.has_commands() {
        members.push(macros(
            "Macros for command history assertions",
            lines(
                r"#define ASSERT_CMD_RESPONSE_SIZE(size) \
                |  this->assertCmdResponse_size(__FILE__, __LINE__, size)
                |
                |#define ASSERT_CMD_RESPONSE(index, opCode, cmdSeq, response) \
                |  this->assertCmdResponse(__FILE__, __LINE__, index, opCode, cmdSeq, response)
                |",
            ),
        ));
    }
    if c.has_events() {
        members.push(get_event_macros(c));
    }
    if c.has_telemetry() {
        members.push(get_tlm_macros(c));
    }
    if c.has_data_products() {
        if c.has_product_get_port() {
            members.push(macros(
                "Macros for product get assertions",
                lines(
                    r"#define ASSERT_PRODUCT_GET_SIZE(size) \
                    |  this->assertProductGet_size(__FILE__, __LINE__, size)
                    |
                    |#define ASSERT_PRODUCT_GET(index, id, size) \
                    |  this->assertProductGet(__FILE__, __LINE__, index, id, size)
                    |",
                ),
            ));
        }
        if c.has_product_request_port() {
            members.push(macros(
                "Macros for product request assertions",
                lines(
                    r"#define ASSERT_PRODUCT_REQUEST_SIZE(size) \
                    |  this->assertProductRequest_size(__FILE__, __LINE__, size)
                    |
                    |#define ASSERT_PRODUCT_REQUEST(index, id, size) \
                    |  this->assertProductRequest(__FILE__, __LINE__, index, id, size)
                    |",
                ),
            ));
        }
        members.push(macros(
            "Macros for product send assertions",
            lines(
                r"#define ASSERT_PRODUCT_SEND_SIZE(size) \
                |  this->assertProductSend_size(__FILE__, __LINE__, size)
                |
                |#define ASSERT_PRODUCT_SEND(index, id, priority, timeTag, procTypes, userData, dpState, dataSize, buffer) \
                |    assertProductSend(__FILE__, __LINE__, index, id, priority, timeTag, procTypes, userData, dpState, dataSize, buffer)
                |",
            ),
        ));
    }
    members
}

/// A group of macros: a banner comment, a blank line and the macros.
fn macros(comment: &str, content: Vec<Line>) -> Member {
    let mut out = write_banner_comment(comment);
    out.push(Line::blank());
    out.extend(content);
    lines_member(out, LinesOutput::Hpp)
}

/// The macro arguments `, _a, _b` for parameter names.
fn macro_args<'a>(names: impl Iterator<Item = &'a String>) -> String {
    names.map(|name| format!(", _{name}")).collect()
}

fn get_port_macros(c: &ComponentCppWriterUtils) -> Member {
    let mut content = lines(
        r"#define ASSERT_FROM_PORT_HISTORY_SIZE(size) \
        |  this->assertFromPortHistory_size(__FILE__, __LINE__, size)
        |",
    );
    for p in &c.typed_output_ports {
        let port_name = p.get_unqualified_name();
        let params = &c.port_param_type_map[port_name];
        let param_list = macro_args(params.iter().map(|p| &p.0));
        let history_name = from_port_history_name(port_name);
        let size_assert_fn_name = from_port_size_assertion_func_name(port_name);
        let entry_name = from_port_entry_name(port_name);
        content.push(Line::blank());
        content.extend(lines(&format!(
            r#"#define ASSERT_from_{port_name}_SIZE(size) \
            |  this->{size_assert_fn_name}(__FILE__, __LINE__, size)
            |"#
        )));
        content.push(Line::blank());
        content.extend(lines(&format!(
            r#"#define ASSERT_from_{port_name}(index{param_list}) \
            |  {{ \
            |    ASSERT_GT(this->{history_name}->size(), static_cast<U32>(index)) \
            |      << "\n" \
            |      << __FILE__ << ":" << __LINE__ << "\n" \
            |      << "  Value:    Index into history of {port_name}\n" \
            |      << "  Expected: Less than size of history (" \
            |      << this->{history_name}->size() << ")\n" \
            |      << "  Actual:   " << index << "\n"; \
            |      const {entry_name}& _e = \
            |        this->{history_name}->at(index); \
            |"#
        )));
        for (name, _, _) in params {
            content.extend(lines(&format!(
                r#"    ASSERT_EQ(_{name}, _e.{name}) \
                |      << "\n" \
                |      << __FILE__ << ":" << __LINE__ << "\n" \
                |      << "  Value:    Value of argument {name} at index " \
                |      << index \
                |      << " in history of {port_name}\n" \
                |      << "  Expected: " << _{name} << "\n" \
                |      << "  Actual:   " << _e.{name} << "\n"; \
                |"#
            )));
        }
        content.extend(lines("  }"));
    }
    macros(
        "Macros for typed user from port history assertions",
        content,
    )
}

fn get_event_macros(c: &ComponentCppWriterUtils) -> Member {
    let mut content = lines(
        r"#define ASSERT_EVENTS_SIZE(size) \
        |  this->assertEvents_size(__FILE__, __LINE__, size)
        |",
    );
    for (id, event) in &c.sorted_events {
        let param_types = &c.event_param_type_map[id];
        let params = macro_args(param_types.iter().map(|p| &p.0));
        let event_name = event.get_name();
        let size_assert_fn = event_size_assertion_func_name(event_name);
        let event_assert_fn = event_assertion_func_name(event_name);
        content.push(Line::blank());
        content.extend(lines(&format!(
            r"#define ASSERT_EVENTS_{event_name}_SIZE(size) \
            |  this->{size_assert_fn}(__FILE__, __LINE__, size)
            |"
        )));
        if !param_types.is_empty() {
            content.push(Line::blank());
            content.extend(lines(&format!(
                r"#define ASSERT_EVENTS_{event_name}(index{params}) \
                |  this->{event_assert_fn}(__FILE__, __LINE__, index{params})
                |"
            )));
        }
    }
    macros("Macros for event history assertions", content)
}

fn get_tlm_macros(c: &ComponentCppWriterUtils) -> Member {
    let mut content = lines(
        r"#define ASSERT_TLM_SIZE(size) \
        |  this->assertTlm_size(__FILE__, __LINE__, size)
        |",
    );
    for (_, channel) in &c.sorted_channels {
        let channel_name = channel.get_name();
        let size_assert_func = tlm_size_assertion_func_name(channel_name);
        let assert_func = tlm_assertion_func_name(channel_name);
        content.push(Line::blank());
        content.extend(lines(&format!(
            r"#define ASSERT_TLM_{channel_name}_SIZE(size) \
            |  this->{size_assert_func}(__FILE__, __LINE__, size)
            |
            |#define ASSERT_TLM_{channel_name}(index, value) \
            |  this->{assert_func}(__FILE__, __LINE__, index, value)
            |"
        )));
    }
    macros("Macros for telemetry history assertions", content)
}

fn get_class_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = get_constructors(c);
    if has_typed_output_ports(c) {
        members.extend(get_port_assert_functions(c));
    }
    if c.has_commands() {
        members.extend(get_cmd_assert_functions());
    }
    if c.has_events() {
        members.extend(get_event_assert_functions(c));
    }
    if c.has_telemetry() {
        members.extend(get_tlm_assert_functions(c));
    }
    if c.has_data_products() {
        if c.has_product_get_port() {
            members.extend(get_product_get_or_request_assert_functions(
                "Get", "get", "DpGet",
            ));
        }
        if c.has_product_request_port() {
            members.extend(get_product_get_or_request_assert_functions(
                "Request",
                "request",
                "DpRequest",
            ));
        }
        members.extend(get_product_send_assert_functions());
    }
    members
}

fn protected_members(comment: &str, members: Vec<ClassMember>) -> Vec<ClassMember> {
    add_access_tag_and_comment("protected", comment, members, LinesOutput::Both, None)
}

/// A constant member function that returns nothing.
fn assert_function(
    comment: impl Into<String>,
    name: impl Into<String>,
    params: Vec<Param>,
    body: Vec<Line>,
) -> ClassMember {
    const_function_class_member(
        Some(comment.into()),
        name,
        params,
        CppType::new("void"),
        body,
        SvQualifier::NonSv,
    )
}

/// An assertion with a message that states a value, the expected and the
/// actual value.
fn write_assertion(assertion: &str, value: &str, expected: &str, actual: &str) -> Vec<Line> {
    lines(&format!(
        r#"{assertion}
        |  << "\n"
        |  << __callSiteFileName << ":" << __callSiteLineNumber << "\n"
        |  << "  Value:    {value}\n"
        |  << "  Expected: " << {expected} << "\n"
        |  << "  Actual:   " << {actual} << "\n";
        |"#
    ))
}

/// An assertion that `__index` is in a history of `history_size` elements.
fn write_index_assertion(assertion: &str, value: &str, history: &str, size: &str) -> Vec<Line> {
    lines(&format!(
        r#"{assertion}
        |  << "\n"
        |  << __callSiteFileName << ":" << __callSiteLineNumber << "\n"
        |  << "  Value:    {value}\n"
        |  << "  Expected: Less than size of {history} ("
        |  << {size} << ")\n"
        |  << "  Actual:   " << __index << "\n";
        |"#
    ))
}

/// An assertion on a part of the history entry at `__index`.
fn write_entry_assertion(
    assertion: &str,
    part: &str,
    history: &str,
    expected: &str,
    actual: &str,
) -> Vec<Line> {
    lines(&format!(
        r#"{assertion}
        |  << "\n"
        |  << __callSiteFileName << ":" << __callSiteLineNumber << "\n"
        |  << "  Value:    {part} at index "
        |  << __index
        |  << " {history}\n"
        |  << "  Expected: " << {expected} << "\n"
        |  << "  Actual:   " << {actual} << "\n";
        |"#
    ))
}

/// An assertion that `size` equals the size of a history.
fn write_size_assertion(actual: &str, value: &str) -> Vec<Line> {
    write_assertion(&format!("ASSERT_EQ(size, {actual})"), value, "size", actual)
}

fn get_constructors(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let gtest_class_name = gtest_class_name(c);
    protected_members(
        "Construction and destruction",
        vec![
            constructor_class_member(
                Some(format!("Construct object {gtest_class_name}")),
                constructor_params(),
                vec![format!(
                    "{}(compName, maxHistorySize)",
                    tester_base_class_name(c)
                )],
                vec![],
            ),
            destructor_class_member(
                Some(format!("Destroy object {gtest_class_name}")),
                vec![],
                false,
            ),
        ],
    )
}

fn get_port_assert_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![assert_function(
        "From ports",
        "assertFromPortHistory_size",
        size_assertion_function_params(),
        write_size_assertion(
            "this->fromPortHistorySize",
            "Total size of all from port histories",
        ),
    )];
    members.extend(c.typed_output_ports.iter().map(|p| {
        let port_name = p.get_unqualified_name();
        let port_size = if c.port_param_type_map[port_name].is_empty() {
            from_port_history_size_name(port_name)
        } else {
            format!("{}->size()", from_port_history_name(port_name))
        };
        assert_function(
            format!("From port: {port_name}"),
            from_port_size_assertion_func_name(port_name),
            size_assertion_function_params(),
            write_size_assertion(
                &format!("this->{port_size}"),
                &format!("Size of history for {port_name}"),
            ),
        )
    }));
    protected_members("From ports", members)
}

fn get_cmd_assert_functions() -> Vec<ClassMember> {
    let history = "command response history";
    let in_history = "in command response history";
    let history_size = assert_function(
        "Assert size of command response history",
        "assertCmdResponse_size",
        size_assertion_function_params(),
        write_size_assertion(
            "this->cmdResponseHistory->size()",
            "Size of command response history",
        ),
    );
    let mut params = assertion_function_params();
    params.extend([
        opcode_param(),
        cmd_seq_param(),
        param("Fw::CmdResponse", "response", "The command response"),
    ]);
    let history_index = assert_function(
        "Assert the command response history at index",
        "assertCmdResponse",
        params,
        [
            write_index_assertion(
                "ASSERT_LT(__index, this->cmdResponseHistory->size())",
                "Index into command response history",
                history,
                "this->cmdResponseHistory->size()",
            ),
            lines("const CmdResponse& e = this->cmdResponseHistory->at(__index);"),
            write_entry_assertion(
                "ASSERT_EQ(opCode, e.opCode)",
                "Opcode",
                in_history,
                "opCode",
                "e.opCode",
            ),
            write_entry_assertion(
                "ASSERT_EQ(cmdSeq, e.cmdSeq)",
                "Command sequence number",
                in_history,
                "cmdSeq",
                "e.cmdSeq",
            ),
            write_entry_assertion(
                "ASSERT_EQ(response, e.response)",
                "Command response",
                in_history,
                "response",
                "e.response",
            ),
        ]
        .concat(),
    );
    protected_members("Commands", vec![history_size, history_index])
}

fn write_event_assert_funcs(
    c: &ComponentCppWriterUtils,
    id: &BigInt,
    event: &Event,
) -> Vec<ClassMember> {
    let event_name = event.get_name();
    let param_types = &c.event_param_type_map[id];
    let events_size = if param_types.is_empty() {
        event_size_name(event_name)
    } else {
        format!("{}->size()", event_history_name(event_name))
    };
    let mut members = vec![assert_function(
        format!("Event: {event_name}"),
        event_size_assertion_func_name(event_name),
        size_assertion_function_params(),
        write_size_assertion(
            &format!("this->{events_size}"),
            &format!("Size of history for event {event_name}"),
        ),
    )];
    if param_types.is_empty() {
        return members;
    }
    let mut params = assertion_function_params();
    params.extend(event.node.params.iter().map(|param| Param {
        t: CppType::new(write_cpp_type(
            c,
            &c.s.a.type_map[&param.type_name.id()],
            None,
        )),
        name: param.name.data.clone(),
        comment: annotation_cpp_writer::as_string_opt(param),
        default: None,
    }));
    let entry_name = event_entry_name(event_name);
    let history_name = event_history_name(event_name);
    let mut body = write_index_assertion(
        &format!("ASSERT_GT(this->{events_size}, __index)"),
        &format!("Index into history of event {event_name}"),
        "history",
        &format!("this->{events_size}"),
    );
    body.extend(lines(&format!(
        "const {entry_name}& _e =
        |  this->{history_name}->at(__index);
        |"
    )));
    for (name, type_name, _) in param_types {
        let event_value = write_event_value(&format!("_e.{name}"), type_name);
        body.extend(write_entry_assertion(
            &format!(
                "{}({name}, {event_value})",
                write_event_assert_eq(type_name)
            ),
            &format!("Value of argument {name}"),
            &format!("in history of event {event_name}"),
            name,
            &event_value,
        ));
    }
    members.push(assert_function(
        format!("Event: {event_name}"),
        event_assertion_func_name(event_name),
        params,
        body,
    ));
    members
}

fn get_event_assert_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![assert_function(
        "Assert the size of event history",
        "assertEvents_size",
        size_assertion_function_params(),
        write_size_assertion("this->eventsSize", "Total size of all event histories"),
    )];
    members.extend(
        c.sorted_events
            .iter()
            .flat_map(|(id, event)| write_event_assert_funcs(c, id, event)),
    );
    protected_members("Events", members)
}

fn channel_history_size(channel: &TlmChannel) -> ClassMember {
    let channel_name = channel.get_name();
    let size = format!("this->{}->size()", tlm_history_name(channel_name));
    assert_function(
        format!("Channel: {channel_name}"),
        tlm_size_assertion_func_name(channel_name),
        size_assertion_function_params(),
        write_assertion(
            &format!("ASSERT_EQ({size}, size)"),
            &format!("Size of history for telemetry channel {channel_name}"),
            "size",
            &size,
        ),
    )
}

fn channel_index(c: &ComponentCppWriterUtils, channel: &TlmChannel) -> ClassMember {
    let channel_name = channel.get_name();
    let history_name = tlm_history_name(channel_name);
    let entry_name = tlm_entry_name(channel_name);
    let assert_eq = write_assert_eq(&channel.channel_type);
    let value = write_value("_e.arg", &channel.channel_type);
    let mut params = assertion_function_params();
    params.push(param(
        &write_cpp_type(c, &channel.channel_type, None),
        "val",
        "The channel value",
    ));
    let mut body = write_index_assertion(
        &format!("ASSERT_LT(__index, this->{history_name}->size())"),
        &format!("Index into history of telemetry channel {channel_name}"),
        "history",
        &format!("this->{history_name}->size()"),
    );
    body.extend(lines(&format!(
        "const {entry_name}& _e =
        |  this->{history_name}->at(__index);
        |"
    )));
    body.extend(write_entry_assertion(
        &format!("{assert_eq}(val, {value})"),
        "Value",
        &format!("on telemetry channel {channel_name}"),
        "val",
        "_e.arg",
    ));
    assert_function(
        format!("Channel: {channel_name}"),
        tlm_assertion_func_name(channel_name),
        params,
        body,
    )
}

fn get_tlm_assert_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if c.has_channels() {
        members.push(assert_function(
            "Assert the size of telemetry history",
            "assertTlm_size",
            size_assertion_function_params(),
            write_size_assertion("this->tlmSize", "Total size of all telemetry histories"),
        ));
    }
    members.extend(
        c.sorted_channels
            .iter()
            .flat_map(|(_, channel)| [channel_history_size(channel), channel_index(c, channel)]),
    );
    protected_members("Telemetry", members)
}

/// The assertion functions for the product get history (`Get`, `get`,
/// `DpGet`) or the product request history.
fn get_product_get_or_request_assert_functions(
    upper: &str,
    lower: &str,
    entry_name: &str,
) -> Vec<ClassMember> {
    let history = format!("product {lower} history");
    let in_history = format!("in {history}");
    let size = format!("this->product{upper}History->size()");
    let history_size = assert_function(
        format!("Assert size of {history}"),
        format!("assertProduct{upper}_size"),
        size_assertion_function_params(),
        write_size_assertion(&size, &format!("Size of {history}")),
    );
    let mut params = assertion_function_params();
    params.extend([
        param("FwDpIdType", "id", "The container ID"),
        param("FwSizeType", "size", "The size of the requested buffer"),
    ]);
    let history_index = assert_function(
        format!("Assert the {history} at index"),
        format!("assertProduct{upper}"),
        params,
        [
            write_index_assertion(
                &format!("ASSERT_LT(__index, {size})"),
                &format!("Index into {history}"),
                &history,
                &size,
            ),
            lines(&format!(
                "const {entry_name}& e = this->product{upper}History->at(__index);"
            )),
            write_entry_assertion("ASSERT_EQ(id, e.id)", "Id", &in_history, "id", "e.id"),
            write_entry_assertion(
                "ASSERT_EQ(size, e.size)",
                "Size",
                &in_history,
                "size",
                "e.size",
            ),
        ]
        .concat(),
    );
    protected_members(
        &format!("Data Product {upper}"),
        vec![history_size, history_index],
    )
}

fn get_product_send_assert_functions() -> Vec<ClassMember> {
    let history_size = assert_function(
        "Assert size of product send history",
        "assertProductSend_size",
        size_assertion_function_params(),
        write_size_assertion(
            "this->productSendHistory->size()",
            "Size of product send history",
        ),
    );
    let mut params = assertion_function_params();
    params.extend([
        param("FwDpIdType", "id", "The expected container ID (input)"),
        param(
            "FwDpPriorityType",
            "priority",
            "The expected priority (input)",
        ),
        param(
            "const Fw::Time&",
            "timeTag",
            "The expected time tag (input)",
        ),
        param(
            "Fw::DpCfg::ProcType::SerialType",
            "procTypes",
            "The expected processing types (input)",
        ),
        param(
            "const Fw::DpContainer::Header::UserData&",
            "userData",
            "The expected user data (input)",
        ),
        param(
            "Fw::DpState",
            "dpState",
            "The expected data product state (input)",
        ),
        param("FwSizeType", "dataSize", "The expected data size (input)"),
        param(
            "Fw::Buffer&",
            "historyBuffer",
            "The buffer from the history (output)",
        ),
    ]);
    let history_index = assert_function(
        "Assert the product send history at index\n\
         \n\
         This function sets the output buffer, deserializes and checks the\n\
         data product header, and sets the deserialization pointer to the start\n\
         of the data payload. User-written code can then check the data payload.\n",
        "assertProductSend",
        params,
        [
            write_index_assertion(
                "ASSERT_LT(__index, this->productSendHistory->size())",
                "Index into product send history",
                "product send history",
                "this->productSendHistory->size()",
            ),
            lines(
                "const DpSend& e = this->productSendHistory->at(__index);
                |// Set the history buffer output
                |historyBuffer = e.buffer;
                |// Check the container id
                |",
            ),
            write_assertion(
                "ASSERT_EQ(e.id, id)",
                r#"Container ID at index " << __index << " in product send history"#,
                "id",
                "e.id",
            ),
            lines(
                "// Check the header
                |Fw::TestUtil::DpContainerHeader header;
                |header.deserialize(__callSiteFileName, __callSiteLineNumber, historyBuffer);
                |header.check(
                |    __callSiteFileName,
                |    __callSiteLineNumber,
                |    historyBuffer,
                |    id,
                |    priority,
                |    timeTag,
                |    procTypes,
                |    userData,
                |    dpState,
                |    dataSize
                |);
                |",
            ),
        ]
        .concat(),
    );
    protected_members("Data Product Send", vec![history_size, history_index])
}
