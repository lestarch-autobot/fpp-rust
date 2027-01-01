//! The functions of a component test harness base class that test
//! commands, events, telemetry, parameters, time and data products
//! (`ComponentTesterBaseWriter.scala`).

use super::utils::*;
use crate::component::internal_error::internal_error;
use crate::component::utils::*;
use crate::cpp_doc::{ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::formal_params_cpp_writer;
use crate::utils::{
    add_access_tag_and_comment, wrap_class_members_in_text_log_guard, wrap_in_scope,
    wrap_in_switch, write_static_serialized_size_expr,
};
use fpp_analysis::semantics::{Command, Event, ParamKind, Type};
use fpp_ast::{AstNode, EventSeverity};
use fpp_codegen::{Line, add_blank_prefix, intersperse_blank_lines, line, lines};
use num_bigint::BigInt;

fn protected_members(comment: &str, members: Vec<ClassMember>) -> Vec<ClassMember> {
    add_access_tag_and_comment("protected", comment, members, LinesOutput::Both, None)
}

fn virtual_function(
    comment: &str,
    name: impl Into<String>,
    params: Vec<crate::cpp_doc::Param>,
    ret_type: &str,
    body: Vec<Line>,
) -> ClassMember {
    function_class_member(
        Some(comment.to_string()),
        name,
        params,
        CppType::new(ret_type),
        body,
        SvQualifier::Virtual,
    )
}

/// The assertion that `_status` is `Fw::FW_SERIALIZE_OK` after `statement`.
fn write_checked(statement: &str) -> Vec<Line> {
    lines(&format!(
        "{statement}
        |FW_ASSERT(
        |  _status == Fw::FW_SERIALIZE_OK,
        |  static_cast<FwAssertArgType>(_status)
        |);
        |"
    ))
}

/// The assertion that an identifier is not less than the base identifier.
const ID_BASE_ASSERTION: &str = "
    |const U32 idBase = this->getIdBase();
    |FW_ASSERT(
    |  id >= idBase,
    |  static_cast<FwAssertArgType>(id),
    |  static_cast<FwAssertArgType>(idBase)
    |);
    |";

fn cmd_port_variable_name(c: &ComponentCppWriterUtils) -> String {
    let port = c
        .cmd_recv_port()
        .unwrap_or_else(|| internal_error("a component with commands has a command receive port"));
    tester_port_variable_name(&port)
}

fn write_cmd_port_invocation(c: &ComponentCppWriterUtils) -> Vec<Line> {
    let var_name = cmd_port_variable_name(c);
    lines(&format!(
        r#"if (this->{var_name}[0].isConnected()) {{
        |  this->{var_name}[0].invoke(
        |    _opcode,
        |    cmdSeq,
        |    buf
        |  );
        |}}
        |else {{
        |  printf("Test Command Output port not connected!\n");
        |}}
        |"#
    ))
}

fn write_cmd_send_func(c: &ComponentCppWriterUtils, cmd: &Command) -> ClassMember {
    let cmd_name = cmd.get_name();
    let mut params = vec![
        param("const FwEnumStoreType", "instance", "The instance number"),
        cmd_seq_param(),
    ];
    params.extend(c.get_non_param_cmd_formal_params(cmd, "Fw::StringBase"));
    let cmd_formal_params = cmd_formal_params(cmd);
    let serialize_args = if cmd_formal_params.is_empty() {
        lines("Fw::CmdArgBuffer buf;")
    } else {
        let mut out = lines(
            "// Serialize arguments
            |Fw::CmdArgBuffer buf;
            |Fw::SerializeStatus _status;
            |",
        );
        out.push(Line::blank());
        out.extend(intersperse_blank_lines(
            cmd_formal_params
                .iter()
                .map(|param| {
                    let t = &c.s.a.type_map[&param.type_name.id()];
                    let var_name = &param.name.data;
                    write_checked(&match &*crate::cpp_writer_state::representation_type(t) {
                        Type::String(_) => format!(
                            "_status = {var_name}.serializeTo(buf, FW_CMD_STRING_MAX_SIZE);"
                        ),
                        _ => format!("_status = buf.serializeFrom({var_name});"),
                    })
                })
                .collect(),
        ));
        out
    };
    function(
        &format!("Send a {cmd_name} command"),
        command_send_name(&cmd_name),
        params,
        "void",
        intersperse_blank_lines(vec![
            serialize_args,
            lines(&format!(
                "// Call output command port
                |FwOpcodeType _opcode;
                |const U32 idBase = this->getIdBase();
                |_opcode = {}::{} + idBase;
                |",
                c.component_class_name,
                command_constant_name(cmd)
            )),
            write_cmd_port_invocation(c),
        ]),
    )
}

/// The functions for testing commands.
pub fn get_cmd_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let response_param = || param("Fw::CmdResponse", "response", "The command response");
    let handle_cmd_response = virtual_function(
        "Handle a command response",
        "cmdResponseIn",
        vec![opcode_param(), cmd_seq_param(), response_param()],
        "void",
        lines(
            "CmdResponse e = { opCode, cmdSeq, response };
            |this->cmdResponseHistory->push_back(e);
            |",
        ),
    );
    let mut send_raw_cmd_body = lines(
        "const U32 idBase = this->getIdBase();
        |FwOpcodeType _opcode = opCode + idBase;
        |",
    );
    send_raw_cmd_body.extend(write_cmd_port_invocation(c));
    let send_cmd_buffers = function(
        "Send command buffers directly (used for intentional command encoding errors)",
        "sendRawCmd",
        vec![
            opcode_param(),
            cmd_seq_param(),
            param("Fw::CmdArgBuffer&", "buf", "The command argument buffer"),
        ],
        "void",
        send_raw_cmd_body,
    );
    let mut members = vec![handle_cmd_response, send_cmd_buffers];
    members.extend(
        c.non_param_cmds
            .iter()
            .map(|(_, cmd)| write_cmd_send_func(c, cmd)),
    );
    protected_members("Functions for testing commands", members)
}

/// The code that checks the number of arguments of an event for AMPCS.
fn write_event_num_args_check(event: &Event, length: usize) -> Vec<Line> {
    if length == 0 {
        return lines(
            "#if FW_AMPCS_COMPATIBLE
            |// For AMPCS, decode zero arguments
            |Fw::SerializeStatus _zero_status = Fw::FW_SERIALIZE_OK;
            |U8 _noArgs;
            |_zero_status = args.deserializeTo(_noArgs);
            |FW_ASSERT(
            |  _zero_status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_zero_status)
            |);
            |#endif
            |",
        );
    }
    let mut out = lines(
        "Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
        |
        |#if FW_AMPCS_COMPATIBLE
        |// Deserialize the number of arguments.
        |U8 _numArgs;
        |_status = args.deserializeTo(_numArgs);
        |FW_ASSERT(
        |  _status == Fw::FW_SERIALIZE_OK,
        |  static_cast<FwAssertArgType>(_status)
        |);
        |// Verify they match expected.
        |",
    );
    out.extend(match event.node.severity {
        EventSeverity::Fatal => lines(&format!(
            "FW_ASSERT(
            |  _numArgs == {length} + 1,
            |  static_cast<FwAssertArgType>(_numArgs),
            |  static_cast<FwAssertArgType>({length} + 1)
            |);
            |
            |// For FATAL, there is a stack size of 4 and a dummy entry
            |U8 stackArgLen;
            |_status = args.deserializeTo(stackArgLen);
            |FW_ASSERT(
            |    _status == Fw::FW_SERIALIZE_OK,
            |    static_cast<FwAssertArgType>(_status)
            |);
            |FW_ASSERT(
            |  stackArgLen == 4,
            |  static_cast<FwAssertArgType>(stackArgLen)
            |);
            |
            |U32 dummyStackArg;
            |_status = args.deserializeTo(dummyStackArg);
            |FW_ASSERT(
            |    _status == Fw::FW_SERIALIZE_OK,
            |    static_cast<FwAssertArgType>(_status)
            |);
            |FW_ASSERT(
            |  dummyStackArg == 0,
            |  static_cast<FwAssertArgType>(dummyStackArg)
            |);
            |"
        )),
        _ => lines(&format!(
            "FW_ASSERT(
            |  _numArgs == {length},
            |  static_cast<FwAssertArgType>(_numArgs),
            |  static_cast<FwAssertArgType>({length})
            |);"
        )),
    });
    out.push(line("#endif"));
    out
}

fn write_event_switch_case(c: &ComponentCppWriterUtils, id: &BigInt, event: &Event) -> Vec<Line> {
    let params = &c.event_param_type_map[id];
    let mut body = write_event_num_args_check(event, params.len());
    for param in &event.node.params {
        let name = format!("_event_arg_{}", param.name.data);
        let tn = c.write_formal_param_type(param, "Fw::LogStringArg");
        let param_type = &c.s.a.type_map[&param.type_name.id()];
        let serialized_size_expr = write_static_serialized_size_expr(c.s, param_type, &tn);
        body.extend(lines(&format!(
            "
            |{tn} {name};
            |#if FW_AMPCS_COMPATIBLE
            |{{
            |  // Deserialize the argument size
            |  U8 _argSize;
            |  _status = args.deserializeTo(_argSize);
            |  FW_ASSERT(
            |    _status == Fw::FW_SERIALIZE_OK,
            |    static_cast<FwAssertArgType>(_status)
            |  );
            |  FW_ASSERT(
            |    _argSize == {serialized_size_expr},
            |    static_cast<FwAssertArgType>(_argSize),
            |    static_cast<FwAssertArgType>({serialized_size_expr})
            |  );
            |}}
            |#endif
            |"
        )));
        body.extend(write_checked(&format!(
            "_status = args.deserializeTo({name});"
        )));
    }
    let args: Vec<String> = params
        .iter()
        .map(|p| format!("_event_arg_{}", p.0))
        .collect();
    body.extend(lines(&format!(
        "this->{}({});
        |break;
        |",
        event_handler_name(event),
        args.join(", ")
    )));
    wrap_in_scope(
        &format!(
            "case {}::{}: {{",
            c.component_class_name,
            event_id_constant_name(event.get_name())
        ),
        body,
        "}",
    )
}

fn handle_event(c: &ComponentCppWriterUtils, id: &BigInt, event: &Event) -> ClassMember {
    let name = event.get_name();
    let params = &c.event_param_type_map[id];
    let mut body = if params.is_empty() {
        vec![line(format!("this->{}++;", event_size_name(name)))]
    } else {
        let names: Vec<&str> = params.iter().map(|p| p.0.as_str()).collect();
        let mut out = wrap_in_scope(
            &format!("{} _e = {{", event_entry_name(name)),
            lines(&names.join(",\n")),
            "};",
        );
        out.push(line(format!(
            "{}->push_back(_e);",
            event_history_name(name)
        )));
        out
    };
    body.push(line("this->eventsSize++;"));
    virtual_function(
        &format!("Handle event {name}"),
        event_handler_name(event),
        formal_params_cpp_writer::write(c.s, &event.node.params, "Fw::StringBase"),
        "void",
        body,
    )
}

/// The functions for testing events.
pub fn get_event_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut cases: Vec<Vec<Line>> = c
        .sorted_events
        .iter()
        .map(|(id, event)| write_event_switch_case(c, id, event))
        .collect();
    cases.push(lines(
        "default: {
        |  FW_ASSERT(false, static_cast<FwAssertArgType>(id));
        |  break;
        |}
        |",
    ));
    let mut dispatch_body = lines(&format!("args.resetDeser();\n{ID_BASE_ASSERTION}"));
    dispatch_body.extend(add_blank_prefix(wrap_in_switch(
        "id - idBase",
        intersperse_blank_lines(cases),
    )));
    let id_param = || param("FwEventIdType", "id", "The event ID");
    let severity_param = || param("const Fw::LogSeverity", "severity", "The severity");
    let dispatch_event = function(
        "Dispatch an event",
        "dispatchEvents",
        vec![
            id_param(),
            time_tag_param(),
            severity_param(),
            param("Fw::LogBuffer&", "args", "The serialized arguments"),
        ],
        "void",
        dispatch_body,
    );
    let handle_text_event = virtual_function(
        "Handle a text event",
        "textLogIn",
        vec![
            id_param(),
            time_tag_param(),
            severity_param(),
            param("const Fw::TextLogString&", "text", "The event string"),
        ],
        "void",
        lines(
            "TextLogEntry e = { id, timeTag, severity, text };
            |textLogHistory->push_back(e);
            |",
        ),
    );
    let mut members = vec![dispatch_event];
    members.extend(wrap_class_members_in_text_log_guard(
        vec![handle_text_event],
        LinesOutput::Both,
    ));
    members.extend(
        c.sorted_events
            .iter()
            .map(|(id, event)| handle_event(c, id, event)),
    );
    protected_members("Functions for testing events", members)
}

/// The functions for testing telemetry.
pub fn get_tlm_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut cases: Vec<Vec<Line>> = c
        .sorted_channels
        .iter()
        .map(|(_, channel)| {
            let channel_name = channel.get_name();
            let channel_type = c.write_channel_type(&channel.channel_type, "Fw::TlmString");
            wrap_in_scope(
                &format!(
                    "case {}::{}: {{",
                    c.component_class_name,
                    channel_id_constant_name(channel_name)
                ),
                lines(&format!(
                    r#"{channel_type} arg;
                    |const Fw::SerializeStatus _status = val.deserializeTo(arg);
                    |
                    |if (_status != Fw::FW_SERIALIZE_OK) {{
                    |  printf("Error deserializing {channel_name}: %d\n", _status);
                    |  return;
                    |}}
                    |
                    |this->{}(timeTag, arg);
                    |break;
                    |"#,
                    tlm_handler_name(channel_name)
                )),
                "}",
            )
        })
        .collect();
    cases.push(wrap_in_scope(
        "default: {",
        lines(
            "FW_ASSERT(false, static_cast<FwAssertArgType>(id));
            |break;
            |",
        ),
        "}",
    ));
    let mut dispatch_body = lines(&format!("val.resetDeser();\n{ID_BASE_ASSERTION}"));
    dispatch_body.extend(add_blank_prefix(wrap_in_switch(
        "id - idBase",
        intersperse_blank_lines(cases),
    )));
    let mut members = vec![function(
        "Dispatch telemetry",
        "dispatchTlm",
        vec![
            param("FwChanIdType", "id", "The channel id"),
            time_tag_param(),
            param("Fw::TlmBuffer&", "val", "The channel value"),
        ],
        "void",
        dispatch_body,
    )];
    members.extend(c.sorted_channels.iter().map(|(_, channel)| {
        let channel_name = channel.get_name();
        let channel_type = write_cpp_type(c, &channel.channel_type, Some("Fw::StringBase"));
        function(
            &format!("Handle channel {channel_name}"),
            tlm_handler_name(channel_name),
            vec![
                time_tag_param(),
                param(&channel_type, "val", "The channel value"),
            ],
            "void",
            lines(&format!(
                "{} e = {{ timeTag, val }};
                |this->{}->push_back(e);
                |this->tlmSize++;
                |",
                tlm_entry_name(channel_name),
                tlm_history_name(channel_name)
            )),
        )
    }));
    protected_members("Functions for testing telemetry", members)
}

/// The functions for testing time.
pub fn get_time_functions() -> Vec<ClassMember> {
    protected_members(
        "Functions to test time",
        vec![function(
            "Set the test time for events and telemetry",
            "setTestTime",
            vec![time_tag_param()],
            "void",
            lines("this->m_testTime = timeTag;"),
        )],
    )
}

/// The functions for testing parameters.
pub fn get_prm_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let class_name = &c.component_class_name;
    let instance_and_cmd_seq = || {
        vec![
            param("FwEnumStoreType", "instance", "The component instance"),
            cmd_seq_param(),
        ]
    };
    let members = c
        .sorted_params
        .iter()
        .flat_map(|(_, prm)| {
            let param_name = prm.get_name();
            let param_type = c.write_param_type(&prm.param_type, "Fw::StringBase");
            let delegate = if prm.is_external {
                "paramTesterDelegate."
            } else {
                ""
            };
            let param_var = format!("{delegate}{}", param_variable_name(param_name));
            let validity_flag = format!("{delegate}{}", param_validity_flag_name(param_name));
            let port_var = cmd_port_variable_name(c);
            let set_constant_name = param_command_constant_name(param_name, &ParamKind::Set);
            let save_constant_name = param_command_constant_name(param_name, &ParamKind::Save);
            let write_invocation = || {
                lines(&format!(
                    r#"if (not this->{port_var}[0].isConnected()) {{
                    |  printf("Test Command Output port not connected!\n");
                    |}}
                    |else {{
                    |  this->{port_var}[0].invoke(
                    |    _prmOpcode,
                    |    cmdSeq,
                    |    args
                    |  );
                    |}}
                    |"#
                ))
            };
            let mut send_body = lines(&format!(
                "// Build command for parameter set
                |Fw::CmdArgBuffer args;
                |FW_ASSERT(
                |  args.serializeFrom(this->{param_var}) == Fw::FW_SERIALIZE_OK
                |);
                |
                |const U32 idBase = this->getIdBase();
                |FwOpcodeType _prmOpcode =  {class_name}::{set_constant_name} + idBase;
                |"
            ));
            send_body.push(Line::blank());
            send_body.extend(write_invocation());
            let mut save_body = lines(&format!(
                "Fw::CmdArgBuffer args;
                |const U32 idBase = this->getIdBase();
                |FwOpcodeType _prmOpcode = {class_name}::{save_constant_name} + idBase;
                |"
            ));
            save_body.push(Line::blank());
            save_body.extend(write_invocation());
            [
                function(
                    &format!("Set parameter {param_name}"),
                    param_set_name(param_name),
                    vec![
                        param(
                            &format!("const {param_type}&"),
                            "val",
                            "The parameter value",
                        ),
                        param("Fw::ParamValid", "valid", "The parameter valid flag"),
                    ],
                    "void",
                    lines(&format!(
                        "this->{param_var} = val;
                        |this->{validity_flag} = valid;
                        |"
                    )),
                ),
                function(
                    &format!("Send parameter {param_name}"),
                    param_send_name(param_name),
                    instance_and_cmd_seq(),
                    "void",
                    send_body,
                ),
                function(
                    &format!("Save parameter {param_name}"),
                    param_save_name(param_name),
                    instance_and_cmd_seq(),
                    "void",
                    save_body,
                ),
            ]
        })
        .collect();
    protected_members("Functions to test parameters", members)
}

/// The functions for testing data products.
pub fn get_dp_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if let Some(port) = c.product_get_port() {
        let params = c.get_port_function_params(&port);
        members.push(function(
            "Push an entry on the product get history",
            "pushProductGetEntry",
            params.iter().take(2).cloned().collect(),
            "void",
            lines(
                "DpGet e = { id, dataSize };
                |this->productGetHistory->push_back(e);",
            ),
        ));
        members.push(virtual_function(
            "Handle a data product get from the component under test\n\
             \n\
             By default, (1) call pushProductGetEntry; (2) do not allocate a buffer\n\
             and return FAILURE. You can override this behavior, e.g., to call\n\
             pushProductGetEntry, allocate a buffer and return SUCCESS.",
            "productGet_handler",
            params,
            "Fw::Success::T",
            lines(
                "(void) buffer;
                |this->pushProductGetEntry(id, dataSize);
                |return Fw::Success::FAILURE;
                |",
            ),
        ));
    }
    if let Some(port) = c.product_request_port() {
        members.push(function(
            "Push an entry on the product request history",
            "pushProductRequestEntry",
            c.get_port_function_params(&port),
            "void",
            lines(
                "DpRequest e = { id, dataSize };
                |this->productRequestHistory->push_back(e);",
            ),
        ));
        members.push(virtual_function(
            "Handle a data product request from the component under test\n\
             \n\
             By default, call pushProductRequestEntry. You can override\n\
             this behavior.",
            "productRequest_handler",
            c.get_port_function_params(&port),
            "void",
            lines("this->pushProductRequestEntry(id, dataSize);"),
        ));
    }
    if let Some(port) = c.product_recv_port() {
        let port_num_getter = tester_port_num_getter_name(&port);
        let var_name = tester_port_variable_name(&port);
        members.push(function(
            "Send a data product response to the component under test",
            "sendProductResponse",
            c.get_port_function_params(&port),
            "void",
            lines(&format!(
                "FW_ASSERT(this->{port_num_getter}() > 0);
                |FW_ASSERT(this->{var_name}[0].isConnected());
                |this->{var_name}[0].invoke(id, buffer, status);"
            )),
        ));
    }
    let product_send_port = c.product_send_port().unwrap_or_else(|| {
        internal_error("a component with data products has a product send port")
    });
    members.push(function(
        "Push an entry on the product send history",
        "pushProductSendEntry",
        c.get_port_function_params(&product_send_port),
        "void",
        lines(
            "DpSend e = { id, buffer };
            |this->productSendHistory->push_back(e);",
        ),
    ));
    members.push(virtual_function(
        "Handle a data product send from the component under test\n\
         \n\
         By default, call pushProductSendEntry. You can override\n\
         this behavior.",
        "productSend_handler",
        c.get_port_function_params(&product_send_port),
        "void",
        lines("this->pushProductSendEntry(id, buffer);"),
    ));
    protected_members("Functions for testing data products", members)
}
