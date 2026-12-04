//! The commands of a component base class (`ComponentCommands.scala`).

use super::message_type::MessageType;
use super::utils::*;
use crate::annotation_cpp_writer;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::utils::{
    Radix, add_access_tag_and_comment, add_separated_string, lines_class_member,
    wrap_in_named_enum, wrap_in_scope, wrap_in_switch, write_enum_constant, write_function_call,
};
use fpp_analysis::semantics::{Command, NonParamKind, ParamKind, PortInstance};
use fpp_ast::QueueFull;
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};
use num_bigint::BigInt;

fn has_commands_or_parameters(c: &ComponentCppWriterUtils) -> bool {
    c.has_commands() || c.has_parameters()
}

/// The opcode constants.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !has_commands_or_parameters(c) {
        return vec![];
    }
    let mut content = vec![Line::blank(), line("//! Command opcodes")];
    content.extend(wrap_in_named_enum(
        "Opcode",
        c.sorted_cmds
            .iter()
            .flat_map(|(opcode, cmd)| write_opcode_constant(opcode, cmd))
            .collect(),
    ));
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

/// The command registration function.
pub fn get_public_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !has_commands_or_parameters(c) {
        return vec![];
    }
    get_reg_function(c)
}

/// The command response function, handlers, handler base functions and
/// hooks.
pub fn get_protected_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !has_commands_or_parameters(c) {
        return vec![];
    }
    [
        get_response_function(c),
        get_handlers(c),
        get_handler_bases(c),
        get_pre_msg_hooks(c),
        get_overflow_hooks(c),
    ]
    .concat()
}

pub(crate) fn command_annotation(cmd: &Command) -> Option<String> {
    match cmd {
        Command::NonParam { node, .. } => annotation_cpp_writer::as_string_opt(&**node),
        Command::Param { .. } => None,
    }
}

fn write_opcode_constant(opcode: &BigInt, cmd: &Command) -> Vec<Line> {
    let comment = match cmd {
        Command::NonParam { .. } => command_annotation(cmd),
        Command::Param { node, kind } => Some(format!(
            "Opcode to {} parameter {}",
            get_cmd_param_kind_string(kind),
            node.name.data
        )),
    };
    write_enum_constant(
        &command_constant_name(cmd),
        opcode,
        comment.as_deref(),
        Radix::Hex,
    )
}

fn cmd_port_names(port: Option<PortInstance>) -> (String, String) {
    let port = port.unwrap_or_else(|| internal_error("commands require the command ports"));
    let name = port.get_unqualified_name();
    (
        output_port_is_connected_name(name),
        output_port_invoker_name(name),
    )
}

fn get_reg_function(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let (is_connected_name, invoker) = cmd_port_names(c.cmd_reg_port());
    let body = intersperse_blank_lines(vec![
        flines!("FW_ASSERT(this->{is_connected_name}(0));"),
        intersperse_blank_lines(
            c.sorted_cmds
                .iter()
                .map(|(_, cmd)| {
                    flines!(
                        "this->{invoker}(
                        |  0,
                        |  this->getIdBase() + {}
                        |);
                        |",
                        command_constant_name(cmd)
                    )
                })
                .collect(),
        ),
    ]);
    add_access_tag_and_comment(
        "public",
        "Command registration",
        vec![function_class_member(
            Some(
                "\\brief Register commands with the Command Dispatcher
                |
                |Connect the dispatcher first
                |"
                .to_string(),
            ),
            "regCommands",
            vec![],
            CppType::new("void"),
            body,
            SvQualifier::NonSv,
        )],
        LinesOutput::Both,
        None,
    )
}

fn get_handlers(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Command handlers to implement",
        c.non_param_cmds
            .iter()
            .map(|(opcode, cmd)| {
                let name = cmd.get_name();
                let mut params = vec![opcode_param(), cmd_seq_param()];
                params.extend(c.cmd_param_map[opcode].iter().cloned());
                function_class_member(
                    Some(add_separated_string(
                        &format!("Handler for command {name}"),
                        command_annotation(cmd).as_deref(),
                    )),
                    command_handler_name(&name),
                    params,
                    CppType::new("void"),
                    vec![],
                    SvQualifier::PureVirtual,
                )
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn write_async_handler_base_body(
    c: &ComponentCppWriterUtils,
    cmd: &Command,
    priority: Option<&BigInt>,
    queue_full: &QueueFull,
) -> Vec<Line> {
    let name = cmd.get_name();
    let hook_name = input_port_hook_name(&name);
    let cpp_constant_name = command_cpp_constant_name(cmd);
    intersperse_blank_lines(vec![
        flines!(
            "// Call pre-message hook
            |this->{hook_name}(opCode,cmdSeq);
            |
            |// Defer deserializing arguments to the message dispatcher
            |// to avoid deserializing and reserializing just for IPC
            |ComponentIpcSerializableBuffer msg;
            |Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
            |
            |// Serialize for IPC
            |_status = msg.serializeFrom(static_cast<FwEnumStoreType>({cpp_constant_name}));
            |FW_ASSERT (
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |
            |// Fake port number to make message dequeue work
            |FwIndexType port = 0;
            |"
        ),
        intersperse_blank_lines(
            ["port", "opCode", "cmdSeq", "args"]
                .iter()
                .map(|s| {
                    flines!(
                        "_status = msg.serializeFrom({s});
                        |FW_ASSERT (
                        |  _status == Fw::FW_SERIALIZE_OK,
                        |  static_cast<FwAssertArgType>(_status)
                        |);
                        |"
                    )
                })
                .collect(),
        ),
        c.write_send_message_logic(
            "msg",
            queue_full,
            priority,
            MessageType::Command,
            &name,
            &[opcode_param(), cmd_seq_param()],
        ),
    ])
}

fn write_sync_or_guarded_handler_base_body(
    c: &ComponentCppWriterUtils,
    opcode: &BigInt,
    cmd: &Command,
) -> Vec<Line> {
    let cmd_param_types = &c.cmd_param_type_map[opcode];
    let cmd_is_guarded = matches!(non_param_cmd_kind(cmd), NonParamKind::Guarded);
    let handler_name = command_handler_name(&cmd.get_name());
    let (is_connected_name, invoker) = cmd_port_names(c.cmd_resp_port());
    let guarded = |s: &str| if cmd_is_guarded { lines(s) } else { vec![] };
    let param_names: Vec<String> = cmd_param_types.iter().map(|p| p.0.clone()).collect();
    intersperse_blank_lines(vec![
        if cmd_param_types.is_empty() {
            vec![]
        } else {
            lines(
                "// Deserialize the arguments
                |Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
                |
                |// Reset the buffer
                |args.resetDeser();
                |",
            )
        },
        intersperse_blank_lines(
            cmd_param_types
                .iter()
                .map(|(n, tn, _)| {
                    flines!(
                        "{tn} {n};
                        |_status = args.deserializeTo({n});
                        |if (_status != Fw::FW_SERIALIZE_OK) {{
                        |  if (this->{is_connected_name}(0)) {{
                        |    this->{invoker}(
                        |      0,
                        |      opCode,
                        |      cmdSeq,
                        |      Fw::CmdResponse::FORMAT_ERROR
                        |    );
                        |  }}
                        |  return;
                        |}}
                        |"
                    )
                })
                .collect(),
        ),
        flines!(
            "#if FW_CMD_CHECK_RESIDUAL
            |// Make sure there was no data left over.
            |// That means the argument buffer size was incorrect.
            |if (args.getDeserializeSizeLeft() != 0) {{
            |  if (this->{is_connected_name}(0)) {{
            |    this->{invoker}(
            |      0,
            |      opCode,
            |      cmdSeq,
            |      Fw::CmdResponse::FORMAT_ERROR
            |    );
            |  }}
            |  return;
            |}}
            |#endif
            |"
        ),
        guarded("this->lock();"),
        write_function_call(
            &format!("this->{handler_name}"),
            &["opCode, cmdSeq".to_string()],
            &param_names,
        ),
        guarded("this->unLock();"),
    ])
}

fn cmd_handler_params() -> Vec<Param> {
    vec![
        opcode_param(),
        cmd_seq_param(),
        param("Fw::CmdArgBuffer&", "args", "The command argument buffer"),
    ]
}

/// The handler base function of the command receive port, which selects
/// the handler base function of a command by opcode.
pub fn get_handler_base_for_command_port(
    c: &ComponentCppWriterUtils,
    comment: String,
    p: &PortInstance,
) -> ClassMember {
    let mut params = vec![port_num_param()];
    params.extend(cmd_handler_params());
    let mut cases = intersperse_blank_lines(
        c.sorted_cmds
            .iter()
            .map(|(_, cmd)| write_handler_call_for_command(cmd))
            .collect(),
    );
    cases.extend(lines(
        "default:
        |  // Unknown opcode: ignore it
        |  break;",
    ));
    let mut body = lines(
        "
        |const U32 idBase = this->getIdBase();
        |FW_ASSERT(opCode >= idBase, static_cast<FwAssertArgType>(opCode), static_cast<FwAssertArgType>(idBase));
        |
        |// Select base class function based on opcode
        |",
    );
    body.extend(wrap_in_switch("opCode - idBase", cases));
    function_class_member(
        Some(comment),
        input_port_handler_base_name(p.get_unqualified_name()),
        params,
        CppType::new("void"),
        body,
        SvQualifier::NonSv,
    )
}

fn get_handler_base_for_non_param_command(
    c: &ComponentCppWriterUtils,
    opcode: &BigInt,
    cmd: &Command,
) -> ClassMember {
    let name = cmd.get_name();
    let body = match non_param_cmd_kind(cmd) {
        NonParamKind::Async {
            priority,
            queue_full,
        } => write_async_handler_base_body(c, cmd, priority.as_ref(), queue_full),
        _ => write_sync_or_guarded_handler_base_body(c, opcode, cmd),
    };
    function_class_member(
        Some(add_separated_string(
            &format!("Base-class handler function for command {name}"),
            command_annotation(cmd).as_deref(),
        )),
        command_handler_base_name(&name),
        cmd_handler_params(),
        CppType::new("void"),
        body,
        SvQualifier::NonSv,
    )
}

fn write_handler_call_for_command(cmd: &Command) -> Vec<Line> {
    let body = match cmd {
        Command::NonParam { .. } => flines!(
            "this->{}(
            |  opCode,
            |  cmdSeq,
            |  args
            |);
            |break;
            |",
            command_handler_base_name(&cmd.get_name())
        ),
        Command::Param { node, kind } => {
            let handler_name = param_handler_name(&node.name.data, kind);
            let args = match kind {
                ParamKind::Set => "args",
                ParamKind::Save => "",
            };
            flines!(
                "Fw::CmdResponse _cstat = this->{handler_name}({args});
                |this->cmdResponse_out(
                |  opCode,
                |  cmdSeq,
                |  _cstat
                |);
                |break;
                |"
            )
        }
    };
    wrap_in_scope(
        &format!("case {}: {{", command_constant_name(cmd)),
        body,
        "}",
    )
}

fn get_handler_bases(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Command handler base-class functions
        |
        |Call these functions directly to bypass the command input port
        |",
        c.non_param_cmds
            .iter()
            .map(|(opcode, cmd)| get_handler_base_for_non_param_command(c, opcode, cmd))
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_response_function(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let (is_connected_name, invoker) = cmd_port_names(c.cmd_resp_port());
    add_access_tag_and_comment(
        "protected",
        "Command response",
        vec![function_class_member(
            Some("Emit command response".to_string()),
            "cmdResponse_out",
            vec![
                opcode_param(),
                cmd_seq_param(),
                param("Fw::CmdResponse", "response", "The command response"),
            ],
            CppType::new("void"),
            flines!(
                "FW_ASSERT(this->{is_connected_name}(0));
                |this->{invoker}(0, opCode, cmdSeq, response);
                |"
            ),
            SvQualifier::NonSv,
        )],
        LinesOutput::Both,
        None,
    )
}

fn get_pre_msg_hooks(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Pre-message hooks for async commands
        |
        |Each of these functions is invoked just before processing the
        |corresponding command. By default they do nothing. You can
        |override them to provide specific pre-command behavior.
        |",
        c.async_cmds
            .iter()
            .map(|(_, cmd)| {
                let name = cmd.get_name();
                function_class_member(
                    Some(format!("Pre-message hook for command {name}")),
                    input_port_hook_name(&name),
                    vec![opcode_param(), cmd_seq_param()],
                    CppType::new("void"),
                    lines(
                        "// Defaults to no-op; can be overridden
                        |(void) opCode;
                        |(void) cmdSeq;
                        |",
                    ),
                    SvQualifier::Virtual,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_overflow_hooks(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Overflow hooks for async commands
        |
        |Each of these functions is invoked after an overflow event
        |on a queue when the command is marked with 'hook' overflow
        |behavior.
        |",
        c.hook_cmds
            .iter()
            .map(|(_, cmd)| {
                get_virtual_overflow_hook(
                    &cmd.get_name(),
                    MessageType::Command,
                    vec![opcode_param(), cmd_seq_param()],
                )
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}
