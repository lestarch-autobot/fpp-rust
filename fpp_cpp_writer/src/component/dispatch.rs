//! The message dispatch of a queued or active component: `doDispatch` and
//! `dispatchCurrentMessages` (the dispatch part of
//! `ComponentCppWriter.scala`).

use super::*;
use num_bigint::BigInt;

impl ComponentCppWriter<'_, '_, '_> {
    fn write_async_port_dispatch(&self, p: &PortInstance) -> Vec<Line> {
        let c = self.c;
        let name = p.get_unqualified_name();
        let handler_name = input_port_handler_name(name);
        let body = match p.get_type() {
            Some(PortInstanceType::Serial) => flines!(
                "// Deserialize serialized buffer into new buffer
                |U8 handBuff[this->m_msgSize];
                |Fw::ExternalSerializeBuffer serHandBuff(
                |  handBuff,
                |  static_cast<Fw::Serializable::SizeType>(this->m_msgSize)
                |);
                |_deserStatus = _msg.deserializeTo(serHandBuff);
                |FW_ASSERT(
                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_deserStatus)
                |);
                |this->{handler_name}(portNum, serHandBuff);
                |
                |break;
                |"
            ),
            _ => {
                let deserialize = intersperse_blank_lines(
                    c.port_param_type_map[name]
                        .iter()
                        .map(|(n, tn, t)| {
                            let var_decl = write_var_decl(c.s, tn, n, t);
                            flines!(
                                "// Deserialize argument {n}
                                |{var_decl}
                                |_deserStatus = _msg.deserializeTo({n});
                                |FW_ASSERT(
                                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                                |  static_cast<FwAssertArgType>(_deserStatus)
                                |);
                                |"
                            )
                        })
                        .collect(),
                );
                [
                    deserialize,
                    vec![line("// Call handler function")],
                    write_function_call(
                        &format!("this->{handler_name}"),
                        &["portNum".to_string()],
                        &c.get_port_param_names(p),
                    ),
                    vec![Line::blank()],
                    lines("break;"),
                ]
                .concat()
            }
        };
        let mut out = vec![line(format!("// Handle async input port {name}"))];
        out.extend(wrap_in_scope(
            &format!("case {}: {{", port_cpp_constant_name(p)),
            body,
            "}",
        ));
        out
    }

    fn write_async_command_dispatch(&self, opcode: &BigInt, cmd: &Command) -> Vec<Line> {
        let c = self.c;
        let cmd_resp_port = c
            .cmd_resp_port()
            .unwrap_or_else(|| internal_error("commands require a response port"));
        let is_connected = output_port_is_connected_name(cmd_resp_port.get_unqualified_name());
        let params = &c.cmd_param_type_map[opcode];
        let param_names: Vec<String> = params.iter().map(|(n, _, _)| n.clone()).collect();
        let call = [
            vec![line("// Call handler function")],
            write_function_call(
                &format!("this->{}", command_handler_name(&cmd.get_name())),
                &["_opCode, _cmdSeq".to_string()],
                &param_names,
            ),
        ]
        .concat();
        let body = intersperse_blank_lines(vec![
            lines(
                "// Deserialize opcode
                |FwOpcodeType _opCode = 0;
                |_deserStatus = _msg.deserializeTo(_opCode);
                |FW_ASSERT (
                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_deserStatus)
                |);
                |
                |// Deserialize command sequence
                |U32 _cmdSeq = 0;
                |_deserStatus = _msg.deserializeTo(_cmdSeq);
                |FW_ASSERT (
                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_deserStatus)
                |);
                |
                |// Deserialize command argument buffer
                |Fw::CmdArgBuffer args;
                |_deserStatus = _msg.deserializeTo(args);
                |FW_ASSERT (
                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_deserStatus)
                |);
                |
                |// Reset buffer
                |args.resetDeser();
                |",
            ),
            intersperse_blank_lines(
                params
                    .iter()
                    .map(|(n, tn, _)| {
                        flines!(
                            "// Deserialize argument {n}
                            |{tn} {n};
                            |_deserStatus = args.deserializeTo({n});
                            |if (_deserStatus != Fw::FW_SERIALIZE_OK) {{
                            |  if (this->{is_connected}(0)) {{
                            |    this->cmdResponse_out(
                            |        _opCode,
                            |        _cmdSeq,
                            |        Fw::CmdResponse::FORMAT_ERROR
                            |    );
                            |  }}
                            |  // Don't crash the task if bad arguments were passed from the ground
                            |  break;
                            |}}
                            |"
                        )
                    })
                    .collect(),
            ),
            flines!(
                "// Make sure there was no data left over.
                |// That means the argument buffer size was incorrect.
                |#if FW_CMD_CHECK_RESIDUAL
                |if (args.getDeserializeSizeLeft() != 0) {{
                |  if (this->{is_connected}(0)) {{
                |    this->cmdResponse_out(_opCode, _cmdSeq, Fw::CmdResponse::FORMAT_ERROR);
                |  }}
                |  // Don't crash the task if bad arguments were passed from the ground
                |  break;
                |}}
                |#endif
                |"
            ),
            call,
            lines("break;"),
        ]);
        let mut out = vec![line(format!("// Handle command {}", cmd.get_name()))];
        out.extend(wrap_in_scope(
            &format!("case {}: {{", command_cpp_constant_name(cmd)),
            body,
            "}",
        ));
        out
    }

    fn write_internal_port_dispatch(&self, p: &PortInstance) -> Vec<Line> {
        let c = self.c;
        let name = p.get_unqualified_name();
        let call = [
            vec![line("// Call handler function")],
            write_function_call(
                &format!("this->{}", internal_interface_handler_name(name)),
                &[],
                &c.get_port_param_names(p),
            ),
        ]
        .concat();
        let body = intersperse_blank_lines(vec![
            intersperse_blank_lines(
                c.port_param_type_map[name]
                    .iter()
                    .map(|(n, tn, _)| {
                        flines!(
                            "{tn} {n};
                            |_deserStatus = _msg.deserializeTo({n});
                            |
                            |// Internal interface should always deserialize
                            |FW_ASSERT(
                            |  Fw::FW_SERIALIZE_OK == _deserStatus,
                            |  static_cast<FwAssertArgType>(_deserStatus)
                            |);
                            |"
                        )
                    })
                    .collect(),
            ),
            lines(
                "// Make sure there was no data left over.
                |// That means the buffer size was incorrect.
                |FW_ASSERT(
                |  _msg.getDeserializeSizeLeft() == 0,
                |  static_cast<FwAssertArgType>(_msg.getDeserializeSizeLeft())
                |);
                |",
            ),
            call,
            lines("break;"),
        ]);
        let mut out = vec![line(format!("// Handle internal interface {name}"))];
        out.extend(wrap_in_scope(
            &format!("case {}: {{", internal_port_cpp_constant_name(p)),
            body,
            "}",
        ));
        out
    }

    pub(super) fn get_dispatch_function_member(&self) -> Vec<ClassMember> {
        let c = self.c;
        if c.is_passive() {
            return vec![];
        }
        let assert_msg_status = lines(
            "FW_ASSERT(
            |  _msgStatus == Os::Queue::OP_OK,
            |  static_cast<FwAssertArgType>(_msgStatus)
            |);
            |",
        );
        let dispatch_all = |ports: &[PortInstance]| {
            intersperse_blank_lines(
                ports
                    .iter()
                    .map(|p| self.write_async_port_dispatch(p))
                    .collect(),
            )
        };
        let cases = intersperse_blank_lines(vec![
            dispatch_all(&c.data_product_async_input_ports),
            dispatch_all(&c.typed_async_input_ports),
            dispatch_all(&c.serial_async_input_ports),
            intersperse_blank_lines(
                c.async_cmds
                    .iter()
                    .map(|(opcode, cmd)| self.write_async_command_dispatch(opcode, cmd))
                    .collect(),
            ),
            intersperse_blank_lines(
                c.internal_ports
                    .iter()
                    .map(|p| self.write_internal_port_dispatch(p))
                    .collect(),
            ),
            state_machines::write_dispatch_cases(c),
            lines(
                "default:
                |  return MSG_DISPATCH_ERROR;
                |",
            ),
        ]);
        let body = [
            if c.has_serial_async_input_ports() {
                lines(
                    "U8 _msgBuff[this->m_msgSize];
                    |Fw::ExternalSerializeBuffer _msg(
                    |  _msgBuff,
                    |  static_cast<Fw::Serializable::SizeType>(this->m_msgSize)
                    |);
                    |",
                )
            } else {
                lines("ComponentIpcSerializableBuffer _msg;")
            },
            flines!(
                "FwQueuePriorityType _priority = 0;
                |
                |Os::Queue::Status _msgStatus = this->m_queue.receive(
                |  _msg,
                |  Os::Queue::{}BLOCKING,
                |  _priority
                |);
                |",
                if c.is_queued() { "NON" } else { "" }
            ),
            if c.is_queued() {
                wrap_in_if_else(
                    "Os::Queue::Status::EMPTY == _msgStatus",
                    lines("return Fw::QueuedComponentBase::MSG_DISPATCH_EMPTY;"),
                    assert_msg_status,
                )
            } else {
                assert_msg_status
            },
            lines(
                "
                |// Reset to beginning of buffer
                |_msg.resetDeser();
                |
                |FwEnumStoreType _desMsg = 0;
                |Fw::SerializeStatus _deserStatus = _msg.deserializeTo(_desMsg);
                |FW_ASSERT(
                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_deserStatus)
                |);
                |
                |MsgTypeEnum _msgType = static_cast<MsgTypeEnum>(_desMsg);
                |",
            ),
            vec![Line::blank()],
            wrap_in_if(
                &format!("_msgType == {}", self.exit_constant_name()),
                lines("return MSG_DISPATCH_EXIT;"),
            ),
            lines(
                "
                |FwIndexType portNum = 0;
                |_deserStatus = _msg.deserializeTo(portNum);
                |FW_ASSERT(
                |  _deserStatus == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_deserStatus)
                |);
                |",
            ),
            vec![Line::blank()],
            wrap_in_switch("_msgType", cases),
            vec![Line::blank()],
            lines("return MSG_DISPATCH_OK;"),
        ]
        .concat();
        add_access_tag_and_comment(
            if c.is_queued() {
                "protected"
            } else {
                "private"
            },
            "Message dispatch functions",
            vec![function_class_member(
                Some("Called in the message loop to dispatch a message from the queue".to_string()),
                "doDispatch",
                vec![],
                msg_dispatch_status_type(),
                body,
                SvQualifier::Virtual,
            )],
            LinesOutput::Both,
            None,
        )
    }

    pub(super) fn get_dispatch_current_members(&self) -> Vec<ClassMember> {
        let body = lines(
            "// Dispatch all current messages unless ERROR or EXIT occur
            |const FwSizeType currentMessageCount = this->m_queue.getMessagesAvailable();
            |MsgDispatchStatus messageStatus = MsgDispatchStatus::MSG_DISPATCH_EMPTY;
            |for (FwSizeType i = 0; i < currentMessageCount; i++) {
            |  messageStatus = this->doDispatch();
            |  if (messageStatus != QueuedComponentBase::MSG_DISPATCH_OK) {
            |    break;
            |  }
            |}
            |return messageStatus;",
        );
        add_access_tag_and_comment(
            "protected",
            "Helper functions for dispatching current messages",
            vec![function_class_member(
                Some("Dispatch all current messages unless ERROR or EXIT occurs".to_string()),
                "dispatchCurrentMessages",
                vec![],
                msg_dispatch_status_type(),
                body,
                SvQualifier::NonSv,
            )],
            LinesOutput::Both,
            None,
        )
    }
}
