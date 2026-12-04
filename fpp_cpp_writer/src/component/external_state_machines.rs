//! The external state machine instances of a component base class
//! (`ComponentExternalStateMachines.scala`).

use super::message_type::MessageType;
use super::utils::*;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::cpp_writer_state::CppWriterState;
use crate::utils::{add_access_tag_and_comment, wrap_in_scope, wrap_in_switch};
use fpp_analysis::semantics::Symbol;
use fpp_ast::QueueFull;
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};

/// The state getters, overflow hooks and signal send functions.
pub fn get_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_state_getter_functions(c),
        get_overflow_hooks(c),
        get_signal_send_members(c),
    ]
    .concat()
}

/// The interfaces of the external state machines, as superclass
/// declarations.
pub fn get_sm_interfaces(c: &ComponentCppWriterUtils) -> String {
    let mut interfaces: Vec<String> = c
        .external_sm_symbols()
        .into_iter()
        .map(|symbol| format!(", public {}_Interface", c.s.write_symbol(symbol)))
        .collect();
    interfaces.sort();
    interfaces.concat()
}

/// The dispatch case, if any, for external state machine instances.
pub fn write_dispatch_case(c: &ComponentCppWriterUtils) -> Vec<Line> {
    if !c.has_external_state_machine_instances() {
        return vec![];
    }
    let case_body = [
        vec![Line::blank()],
        write_deserialize_sm_vars(),
        write_state_machine_update(c),
        lines("\nbreak;"),
    ]
    .concat();
    [
        vec![
            Line::blank(),
            line("// Handle signals to external state machines"),
        ],
        wrap_in_scope(
            &format!("case {EXTERNAL_STATE_MACHINE_CPP_CONSTANT_NAME}: {{"),
            case_body,
            "}",
        ),
    ]
    .concat()
}

/// The parameters of the function that sends a signal to an instance of
/// the external state machine `symbol`.
pub fn signal_params(s: &CppWriterState, symbol: &Symbol) -> Vec<Param> {
    let sm_name = s.write_symbol(symbol);
    let enum_name = s.get_name(symbol);
    vec![
        param(
            &format!("const {sm_name}_Interface::{enum_name}_Signals"),
            "signal",
            "The state machine signal",
        ),
        param(
            "const Fw::SmSignalBuffer&",
            "data",
            "The state machine data",
        ),
    ]
}

fn get_state_getter_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = c
        .external_state_machine_instances()
        .into_iter()
        .map(|smi| {
            let smi_name = smi.get_name();
            let symbol = sm_symbol(smi);
            let sm_name = c.s.write_symbol(&symbol);
            let sm_enum_name = format!("{sm_name}::{}_States", c.s.get_name(&symbol));
            const_function_class_member(
                Some(format!(
                    "Get the state of state machine instance {smi_name}"
                )),
                format!("{smi_name}_getState"),
                vec![],
                CppType::with_cpp_type(sm_enum_name.clone(), sm_enum_name),
                flines!("return this->m_stateMachine_{smi_name}.state;"),
                SvQualifier::NonSv,
            )
        })
        .collect();
    add_access_tag_and_comment(
        "protected",
        "State getter functions",
        members,
        LinesOutput::Both,
        None,
    )
}

fn get_overflow_hooks(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Overflow hooks for external state machine instances
        |
        |When sending a signal to a state machine instance, if
        |the queue overflows and the instance is marked with 'hook' behavior,
        |the corresponding function here is called.
        |",
        c.external_state_machine_instances()
            .into_iter()
            .filter(|smi| smi.queue_full == QueueFull::Hook)
            .map(|smi| {
                get_virtual_overflow_hook(
                    smi.get_name(),
                    MessageType::StateMachine,
                    signal_params(c.s, &sm_symbol(smi)),
                )
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn get_signal_send_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = if c.has_external_state_machine_instances() {
        // As in the reference, all the instances are listed here, not only
        // the ones of external state machines.
        c.state_machine_instances
            .iter()
            .map(|smi| {
                let name = smi.get_name();
                let params = signal_params(c.s, &sm_symbol(smi));
                let serialize_code = flines!(
                    "ComponentIpcSerializableBuffer _msg;
                    |Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
                    |
                    |// Serialize the message ID
                    |_status = _msg.serializeFrom(static_cast<FwEnumStoreType>({EXTERNAL_STATE_MACHINE_CPP_CONSTANT_NAME}));
                    |FW_ASSERT (
                    |  _status == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_status)
                    |);
                    |
                    |// Fake port number to make message dequeue work
                    |_status = _msg.serializeFrom(static_cast<FwIndexType>(0));
                    |FW_ASSERT (
                    |  _status == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_status)
                    |);
                    |
                    |_status = _msg.serializeFrom(static_cast<FwEnumStoreType>({}));
                    |FW_ASSERT(
                    |  _status == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_status)
                    |);
                    |
                    |_status = _msg.serializeFrom(static_cast<FwEnumStoreType>(signal));
                    |FW_ASSERT(
                    |  _status == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_status)
                    |);
                    |
                    |_status = _msg.serializeFrom(data);
                    |FW_ASSERT(
                    |  _status == Fw::FW_SERIALIZE_OK,
                    |  static_cast<FwAssertArgType>(_status)
                    |);
                    |",
                    write_sm_id_name(name)
                );
                let send_logic_code = c.write_send_message_logic(
                    "_msg",
                    &smi.queue_full,
                    smi.priority.as_ref(),
                    MessageType::StateMachine,
                    name,
                    &params,
                );
                function_class_member(
                    Some(format!("Send a signal to state machine instance {name}")),
                    format!("{name}_stateMachineInvoke"),
                    params,
                    CppType::new("void"),
                    [
                        vec![Line::blank()],
                        intersperse_blank_lines(vec![serialize_code, send_logic_code]),
                    ]
                    .concat(),
                    SvQualifier::NonSv,
                )
            })
            .collect()
    } else {
        vec![]
    };
    add_access_tag_and_comment(
        "protected",
        "Functions for sending signals to external state machines",
        members,
        LinesOutput::Both,
        None,
    )
}

fn write_deserialize_sm_vars() -> Vec<Line> {
    lines(
        "// Deserialize the state machine ID to an FwEnumStoreType
        |FwEnumStoreType enumStoreSmId = 0;
        |_deserStatus = _msg.deserializeTo(enumStoreSmId);
        |FW_ASSERT(
        |  _deserStatus == Fw::FW_SERIALIZE_OK,
        |  static_cast<FwAssertArgType>(_deserStatus)
        |);
        |// Cast it to the correct type
        |SmId stateMachineId = static_cast<SmId>(enumStoreSmId);
        |
        |// Deserialize the state machine signal to an FwEnumStoreType.
        |// This value will be cast to the correct type in the
        |// switch statement that calls the state machine update function.
        |FwEnumStoreType enumStoreSmSignal = 0;
        |_deserStatus = _msg.deserializeTo(enumStoreSmSignal);
        |FW_ASSERT(
        |  _deserStatus == Fw::FW_SERIALIZE_OK,
        |  static_cast<FwAssertArgType>(_deserStatus)
        |);
        |
        |// Deserialize the state machine data
        |Fw::SmSignalBuffer data;
        |_deserStatus = _msg.deserializeTo(data);
        |FW_ASSERT(
        |  Fw::FW_SERIALIZE_OK == _deserStatus,
        |  static_cast<FwAssertArgType>(_deserStatus)
        |);
        |
        |// Make sure there was no data left over.
        |// That means the buffer size was incorrect.
        |FW_ASSERT(
        |  _msg.getDeserializeSizeLeft() == 0,
        |  static_cast<FwAssertArgType>(_msg.getDeserializeSizeLeft())
        |);
        |",
    )
}

fn write_state_machine_update(c: &ComponentCppWriterUtils) -> Vec<Line> {
    let cases = c.state_machine_instances.iter().flat_map(|smi| {
        let symbol = sm_symbol(smi);
        let sm_name = c.s.write_symbol(&symbol);
        let enum_name = c.s.get_name(&symbol);
        let name = smi.get_name();
        [
            vec![Line::blank()],
            flines!(
                "case {}: {{
                |  {sm_name}_Interface::{enum_name}_Signals signal =
                |    static_cast<{sm_name}_Interface::{enum_name}_Signals>(enumStoreSmSignal);
                |  this->m_stateMachine_{name}.update(static_cast<FwEnumStoreType>(stateMachineId), signal, data);
                |  break;
                |}}
                |",
                write_sm_id_name(name)
            ),
        ]
        .concat()
    });
    let default = lines(
        "
        |default:
        |  return MSG_DISPATCH_ERROR;
        |",
    );
    [
        vec![
            Line::blank(),
            line("// Call the state machine update function"),
        ],
        wrap_in_switch("stateMachineId", cases.chain(default).collect()),
    ]
    .concat()
}
