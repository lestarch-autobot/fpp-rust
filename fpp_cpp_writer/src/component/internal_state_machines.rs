//! The internal state machine instances of a component base class
//! (`ComponentInternalStateMachines.scala`).

use super::message_type::MessageType;
use super::utils::*;
use crate::annotation_cpp_writer;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::hpp_writer::write_access_tag;
use crate::cpp_doc::writer::{write_banner_comment, write_comment};
use crate::cpp_doc::{Class, ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::type_cpp_writer;
use crate::utils::{
    add_access_tag_and_comment, add_separated_string, lines_class_member, wrap_in_if,
    wrap_in_namespace_lines, wrap_in_scope, wrap_in_switch, write_static_serialized_size_expr,
    write_string_size, write_var_decl,
};
use fpp_analysis::semantics::state_machine::{StateMachine, StateMachineSymbol};
use fpp_analysis::semantics::{StateMachineInstance, Symbol, Type};
use fpp_ast::{AstNode, QueueFull, TypeName};
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};
use std::collections::BTreeMap;
use std::sync::Arc;

/// The name of the signal parameter of an action or guard function
/// (`StateMachineCppWriterUtils.signalParamName`).
const SIGNAL_PARAM_NAME: &str = "signal";

/// The name of the value parameter of an action or guard function
/// (`StateMachineCppWriterUtils.valueParamName`).
const VALUE_PARAM_NAME: &str = "value";

/// The lines for the anonymous namespace of the implementation file.
pub fn get_anonymous_namespace_lines(c: &ComponentCppWriterUtils) -> Vec<Line> {
    if c.has_internal_state_machine_instances() {
        signal_buffer_lines(c)
    } else {
        vec![]
    }
}

/// The name of the component function that implements `action` of the
/// state machine `sm`.
pub fn get_component_action_function_name(
    c: &ComponentCppWriterUtils,
    sm: &Symbol,
    action: &StateMachineSymbol,
) -> String {
    let impl_name = c.write_state_machine_impl_type(sm);
    format!("{impl_name}_action_{}", action.get_unqualified_name())
}

/// The name of the component function that implements `guard` of the
/// state machine `sm`.
pub fn get_component_guard_function_name(
    c: &ComponentCppWriterUtils,
    sm: &Symbol,
    guard: &StateMachineSymbol,
) -> String {
    let impl_name = c.write_state_machine_impl_type(sm);
    format!("{impl_name}_guard_{}", guard.get_unqualified_name())
}

/// The parameters of the component function that implements an action or
/// a guard (`symbol`) of the state machine `sm`.
pub fn get_component_function_params(
    c: &ComponentCppWriterUtils,
    sm: &Symbol,
    symbol: &StateMachineSymbol,
) -> Vec<Param> {
    let sm_name = c.write_state_machine_impl_type(sm);
    let mut params = vec![
        param("SmId", "smId", "The state machine id"),
        param(
            &format!("{sm_name}::Signal"),
            SIGNAL_PARAM_NAME,
            "The signal",
        ),
    ];
    params.extend(get_value_params(c, type_name_opt(symbol)));
    params
}

/// The private member functions.
pub fn get_private_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_send_signal_helper_functions(c),
        get_sm_dispatch_helper_functions(c),
    ]
    .concat()
}

/// The protected member functions.
pub fn get_protected_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_state_getter_functions(c),
        get_send_signal_functions(c),
        get_overflow_hooks(c),
        get_virtual_actions(c),
        get_virtual_guards(c),
    ]
    .concat()
}

/// The implementation classes of the internal state machines.
pub fn get_type_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Types for internal state machines",
        c.internal_sm_symbols()
            .into_iter()
            .map(|symbol| get_state_machine(c, symbol))
            .collect(),
        LinesOutput::Both,
        None,
    )
}

/// The dispatch case, if any, for internal state machine instances.
pub fn write_dispatch_case(c: &ComponentCppWriterUtils) -> Vec<Line> {
    if !c.has_internal_state_machine_instances() {
        return vec![];
    }
    [
        write_comment("Handle signals to internal state machines"),
        flines!(
            "case {INTERNAL_STATE_MACHINE_MSG_TYPE}:
            |  this->smDispatch(_msg);
            |  break;
            |"
        ),
    ]
    .concat()
}

/// The parameters of the overflow hook of an internal state machine
/// instance.
pub fn hook_params() -> Vec<Param> {
    vec![
        param("SmId", "smId", "The state machine ID"),
        param("FwEnumStoreType", "signal", "The signal"),
        param("Fw::SerialBufferBase&", "buffer", "The message buffer"),
    ]
}

// ----------------------------------------------------------------------
// Helpers shared with the state machine writer
// (`StateMachineCppWriterUtils.scala`)
// ----------------------------------------------------------------------

fn state_machine<'c>(c: &'c ComponentCppWriterUtils, symbol: &Symbol) -> &'c StateMachine {
    &c.s.a.state_machine_map[symbol]
}

/// The type name, if any, of an action, a guard or a signal.
fn type_name_opt(symbol: &StateMachineSymbol) -> Option<&TypeName> {
    match symbol {
        StateMachineSymbol::Action(node) => node.type_name.as_ref(),
        StateMachineSymbol::Guard(node) => node.type_name.as_ref(),
        StateMachineSymbol::Signal(node) => node.type_name.as_ref(),
        _ => None,
    }
}

fn get_type<'c>(c: &'c ComponentCppWriterUtils, type_name: &TypeName) -> &'c Arc<Type> {
    &c.s.a.type_map[&type_name.id()]
}

fn get_value_params(c: &ComponentCppWriterUtils, type_name: Option<&TypeName>) -> Vec<Param> {
    type_name
        .map(|tn| {
            let t = get_type(c, tn);
            let name = type_cpp_writer::get_name(c.s, t);
            let param_type = if t.is_primitive() {
                name
            } else {
                format!("const {name}&")
            };
            param(&param_type, VALUE_PARAM_NAME, "The value")
        })
        .into_iter()
        .collect()
}

/// The parameters of an action or guard function of a state machine.
fn get_sm_function_params(c: &ComponentCppWriterUtils, symbol: &StateMachineSymbol) -> Vec<Param> {
    let mut params = vec![param("Signal", SIGNAL_PARAM_NAME, "The signal")];
    params.extend(get_value_params(c, type_name_opt(symbol)));
    params
}

// ----------------------------------------------------------------------
// Private functions
// ----------------------------------------------------------------------

/// The lines that handle a full queue; overrides the general ones for the
/// hook behavior.
fn write_queue_full_lines(
    c: &ComponentCppWriterUtils,
    queue_full: &QueueFull,
    hook_base_name: &str,
) -> Vec<Line> {
    match queue_full {
        QueueFull::Hook => {
            let hook_name = input_overflow_hook_name(hook_base_name, MessageType::StateMachine);
            let class_name = &c.component_class_name;
            let mut body = flines!(
                "
                |// Deserialize the state machine ID and signal
                |FwEnumStoreType smId;
                |FwEnumStoreType signal;
                |{class_name}::deserializeSmIdAndSignal(buffer, smId, signal);
                |
                |// Call the overflow hook
                |this->{hook_name}(static_cast<SmId>(smId), signal, buffer);
                |
                |// Continue execution
                |return;
                |"
            );
            body.push(Line::blank());
            wrap_in_if("qStatus == Os::Queue::Status::FULL", body)
        }
        _ => c.write_queue_full_lines(queue_full, MessageType::StateMachine, hook_base_name, &[]),
    }
}

fn get_deserialize_sm_id_and_signal() -> ClassMember {
    function_class_member(
        Some("Deserialize the state machine ID and signal from the message buffer".to_string()),
        "deserializeSmIdAndSignal",
        vec![
            param(
                "Fw::SerialBufferBase&",
                "buffer",
                "The message buffer (input and output)",
            ),
            param("FwEnumStoreType&", "smId", "The state machine ID (output)"),
            param("FwEnumStoreType&", "signal", "The signal (output)"),
        ],
        CppType::new("void"),
        lines(
            "// Move deserialization beyond the message type and port number
            |Fw::SerializeStatus status =
            |  buffer.moveDeserToOffset(ComponentIpcSerializableBuffer::DATA_OFFSET);
            |FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |
            |// Deserialize the state machine ID
            |status = buffer.deserializeTo(smId);
            |FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |
            |// Deserialize the signal
            |status = buffer.deserializeTo(signal);
            |FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |",
        ),
        SvQualifier::Static,
    )
}

fn get_general_sm_dispatch_function(c: &ComponentCppWriterUtils) -> ClassMember {
    let class_name = &c.component_class_name;
    let cases = c
        .internal_state_machine_instances()
        .into_iter()
        .flat_map(|smi| {
            let sm_name = c.write_state_machine_impl_type(&sm_symbol(smi));
            let smi_name = smi.get_name();
            let sm_id_name = write_sm_id_name(smi_name);
            flines!(
                "case {sm_id_name}: {{
                |  const {sm_name}::Signal signal = static_cast<{sm_name}::Signal>(storedSignal);
                |  this->{sm_name}_smDispatch(buffer, this->m_stateMachine_{smi_name}, signal);
                |  break;
                |}}
                |"
            )
        })
        .chain(lines(
            "default:
            |  FW_ASSERT(false, static_cast<FwAssertArgType>(smId));
            |  break;
            |",
        ))
        .collect();
    function_class_member(
        Some("Dispatch a signal to a state machine instance".to_string()),
        "smDispatch",
        vec![param(
            "Fw::SerialBufferBase&",
            "buffer",
            "The message buffer",
        )],
        CppType::new("void"),
        [
            flines!(
                "// Deserialize the state machine ID and signal
                |FwEnumStoreType storedSmId;
                |FwEnumStoreType storedSignal;
                |{class_name}::deserializeSmIdAndSignal(buffer, storedSmId, storedSignal);
                |"
            ),
            write_comment("Select the target state machine instance"),
            lines("const SmId smId = static_cast<SmId>(storedSmId);"),
            wrap_in_switch("smId", cases),
        ]
        .concat(),
        SvQualifier::NonSv,
    )
}

fn get_overflow_hooks(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Overflow hooks for internal state machine instances
        |
        |When sending a signal to a state machine instance, if
        |the queue overflows and the instance is marked with 'hook' behavior,
        |the corresponding function here is called.
        |",
        c.internal_state_machine_instances()
            .into_iter()
            .filter(|smi| smi.queue_full == QueueFull::Hook)
            .map(|smi| {
                get_virtual_overflow_hook(smi.get_name(), MessageType::StateMachine, hook_params())
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn get_send_signal_finish_function(
    c: &ComponentCppWriterUtils,
    smi: &StateMachineInstance,
) -> ClassMember {
    let name = smi.get_name();
    function_class_member(
        Some("Finish sending a signal to a state machine".to_string()),
        format!("{name}_sendSignalFinish"),
        vec![param(
            "Fw::LinearBufferBase&",
            "buffer",
            "The buffer with the data to send",
        )],
        CppType::new("void"),
        intersperse_blank_lines(vec![
            write_queue_send_lines("buffer", &smi.queue_full, smi.priority.as_ref()),
            write_queue_full_lines(c, &smi.queue_full, name),
            write_queue_assert(),
        ]),
        SvQualifier::NonSv,
    )
}

fn get_send_signal_function(
    c: &ComponentCppWriterUtils,
    smi: &StateMachineInstance,
    signal: &StateMachineSymbol,
) -> ClassMember {
    let sm_name = c.write_state_machine_impl_type(&sm_symbol(smi));
    let signal_name = signal.get_unqualified_name();
    let smi_name = smi.get_name();
    let sm_id_name = write_sm_id_name(smi_name);
    let signal_arg = format!("static_cast<FwEnumStoreType>({sm_name}::Signal::{signal_name})");
    let type_name = type_name_opt(signal);
    let serialize_lines = match type_name {
        Some(tn) => {
            let serialize_expr =
                match &*crate::cpp_writer_state::representation_type(get_type(c, tn)) {
                    Type::String(size) => format!(
                        "{VALUE_PARAM_NAME}.serializeTo(buffer, {})",
                        write_string_size(c.s, size)
                    ),
                    _ => format!("buffer.serializeFrom({VALUE_PARAM_NAME})"),
                };
            flines!(
                "// Serialize the signal data
                |const Fw::SerializeStatus status = {serialize_expr};
                |FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
                |"
            )
        }
        None => vec![],
    };
    function_class_member(
        Some(format!(
            "Send signal {signal_name} to state machine {smi_name}"
        )),
        format!("{smi_name}_sendSignal_{signal_name}"),
        get_value_params(c, type_name),
        CppType::new("void"),
        [
            flines!(
                "ComponentIpcSerializableBuffer buffer;
                |// Serialize the message type, port number, state ID, and signal
                |this->sendSignalStart({sm_id_name}, {signal_arg}, buffer);
                |"
            ),
            serialize_lines,
            flines!(
                "// Send the message and handle overflow
                |this->{smi_name}_sendSignalFinish(buffer);
                |"
            ),
        ]
        .concat(),
        SvQualifier::NonSv,
    )
}

fn get_send_signal_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Signal send functions",
        c.internal_state_machine_instances()
            .into_iter()
            .flat_map(|smi| {
                state_machine(c, &sm_symbol(smi))
                    .signals
                    .iter()
                    .map(move |signal| get_send_signal_function(c, smi, signal))
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn has_signals(c: &ComponentCppWriterUtils) -> bool {
    c.internal_sm_symbols()
        .into_iter()
        .any(|symbol| !state_machine(c, symbol).signals.is_empty())
}

fn get_send_signal_helper_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = if has_signals(c) {
        std::iter::once(get_send_signal_start_function())
            .chain(
                c.internal_state_machine_instances()
                    .into_iter()
                    .map(|smi| get_send_signal_finish_function(c, smi)),
            )
            .collect()
    } else {
        vec![]
    };
    add_access_tag_and_comment(
        "private",
        "Send signal helper functions",
        members,
        LinesOutput::Both,
        None,
    )
}

fn get_send_signal_start_function() -> ClassMember {
    function_class_member(
        Some("Start sending a signal to a state machine".to_string()),
        "sendSignalStart",
        vec![
            param("SmId", "smId", "The state machine ID (input)"),
            param("FwEnumStoreType", "signal", "The signal (input)"),
            param(
                "Fw::SerialBufferBase&",
                "buffer",
                "The message buffer (output)",
            ),
        ],
        CppType::new("void"),
        flines!(
            "Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
            |
            |// Serialize the message type
            |status = buffer.serializeFrom(static_cast<FwEnumStoreType>({INTERNAL_STATE_MACHINE_MSG_TYPE}));
            |FW_ASSERT (status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |
            |// Serialize the port number
            |status = buffer.serializeFrom(static_cast<FwIndexType>(0));
            |FW_ASSERT (status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |
            |// Serialize the state machine ID
            |status = buffer.serializeFrom(static_cast<FwEnumStoreType>(smId));
            |FW_ASSERT (status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |
            |// Serialize the signal
            |status = buffer.serializeFrom(static_cast<FwEnumStoreType>(signal));
            |FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |"
        ),
        SvQualifier::NonSv,
    )
}

fn get_sm_dispatch_helper_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = if c.has_internal_state_machine_instances() {
        [
            get_general_sm_dispatch_function(c),
            get_deserialize_sm_id_and_signal(),
        ]
        .into_iter()
        .chain(
            c.internal_sm_symbols()
                .into_iter()
                .map(|symbol| get_specialized_sm_dispatch_function(c, symbol)),
        )
        .collect()
    } else {
        vec![]
    };
    add_access_tag_and_comment(
        "private",
        "Helper functions for state machine dispatch",
        members,
        LinesOutput::Both,
        None,
    )
}

fn get_specialized_sm_dispatch_function(
    c: &ComponentCppWriterUtils,
    sm_symbol: &Symbol,
) -> ClassMember {
    let sm_name = c.write_state_machine_impl_type(sm_symbol);
    let cases = state_machine(c, sm_symbol)
        .signals
        .iter()
        .flat_map(|signal| {
            let signal_name = signal.get_unqualified_name();
            let type_name = type_name_opt(signal);
            let send_signal_args = type_name.map(|_| VALUE_PARAM_NAME).unwrap_or_default();
            let deserialize_lines = match type_name {
                Some(tn) => {
                    let t = get_type(c, tn);
                    let cpp_type_name = type_cpp_writer::get_name(c.s, t);
                    flines!(
                        "// Deserialize the data
                        |{}
                        |const Fw::SerializeStatus status = buffer.deserializeTo(value);
                        |FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
                        |",
                        write_var_decl(c.s, &cpp_type_name, VALUE_PARAM_NAME, t)
                    )
                }
                None => vec![],
            };
            wrap_in_scope(
                &format!("case {sm_name}::Signal::{signal_name}: {{"),
                [
                    deserialize_lines,
                    flines!(
                        "// Assert no data left in buffer
                        |FW_ASSERT(buffer.getDeserializeSizeLeft() == 0, static_cast<FwAssertArgType>(buffer.getDeserializeSizeLeft()));
                        |// Call the sendSignal function for sm and {signal_name}
                        |sm.sendSignal_{signal_name}({send_signal_args});
                        |break;
                        |"
                    ),
                ]
                .concat(),
                "}",
            )
        })
        .chain(lines(
            "default:
            |  FW_ASSERT(false, static_cast<FwAssertArgType>(signal));
            |  break;
            |",
        ))
        .collect();
    function_class_member(
        Some(format!(
            "Dispatch a signal to a state machine instance of type {sm_name}"
        )),
        format!("{sm_name}_smDispatch"),
        vec![
            param("Fw::SerialBufferBase&", "buffer", "The message buffer"),
            param(&format!("{sm_name}&"), "sm", "The state machine"),
            param(&format!("{sm_name}::Signal"), "signal", "The signal"),
        ],
        CppType::new("void"),
        wrap_in_switch("signal", cases),
        SvQualifier::NonSv,
    )
}

fn get_state_getter_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let class_name = &c.component_class_name;
    add_access_tag_and_comment(
        "protected",
        "State getter functions",
        c.internal_state_machine_instances()
            .into_iter()
            .map(|smi| {
                let smi_name = smi.get_name();
                let sm_name = c.write_state_machine_impl_type(&sm_symbol(smi));
                const_function_class_member(
                    Some(format!(
                        "Get the state of state machine instance {smi_name}"
                    )),
                    format!("{smi_name}_getState"),
                    vec![],
                    CppType::with_cpp_type(
                        format!("{sm_name}::State"),
                        format!("{class_name}::{sm_name}::State"),
                    ),
                    flines!("return this->m_stateMachine_{smi_name}.getState();"),
                    SvQualifier::NonSv,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_virtual_actions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Functions to implement for internal state machine actions",
        c.internal_sm_symbols()
            .into_iter()
            .flat_map(|sm_symbol| {
                let sm_name = c.write_state_machine_impl_type(sm_symbol);
                state_machine(c, sm_symbol)
                    .actions
                    .iter()
                    .map(move |action| {
                        let StateMachineSymbol::Action(node) = action else {
                            internal_error("not an action");
                        };
                        function_class_member(
                            Some(add_separated_string(
                                &format!(
                                    "Implementation for action {} of state machine {sm_name}",
                                    action.get_unqualified_name()
                                ),
                                annotation_cpp_writer::as_string_opt(&**node).as_deref(),
                            )),
                            get_component_action_function_name(c, sm_symbol, action),
                            get_component_function_params(c, sm_symbol, action),
                            CppType::new("void"),
                            vec![],
                            SvQualifier::PureVirtual,
                        )
                    })
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn get_virtual_guards(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Functions to implement for internal state machine guards",
        c.internal_sm_symbols()
            .into_iter()
            .flat_map(|sm_symbol| {
                let sm_name = c.write_state_machine_impl_type(sm_symbol);
                state_machine(c, sm_symbol).guards.iter().map(move |guard| {
                    let StateMachineSymbol::Guard(node) = guard else {
                        internal_error("not a guard");
                    };
                    const_function_class_member(
                        Some(add_separated_string(
                            &format!(
                                "Implementation for guard {} of state machine {sm_name}",
                                guard.get_unqualified_name()
                            ),
                            annotation_cpp_writer::as_string_opt(&**node).as_deref(),
                        )),
                        get_component_guard_function_name(c, sm_symbol, guard),
                        get_component_function_params(c, sm_symbol, guard),
                        CppType::new("bool"),
                        vec![],
                        SvQualifier::PureVirtual,
                    )
                })
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

// ----------------------------------------------------------------------
// The serialized size of the signal buffer (`SignalBufferWriter`)
// ----------------------------------------------------------------------

fn signal_buffer_lines(c: &ComponentCppWriterUtils) -> Vec<Line> {
    let (signal_types, signal_string_size) = signal_types_and_string_size(c);
    let has_signal_types = !signal_types.is_empty();
    let mut body = vec![];
    if has_signal_types {
        body.extend(get_signal_type_union(&signal_types, &signal_string_size));
    }
    body.extend(get_serialized_size_constant(has_signal_types));
    body.push(Line::blank());
    [
        write_comment("Constant definitions for the state machine signal buffer"),
        wrap_in_namespace_lines(&["SmSignalBuffer".to_string()], body),
    ]
    .concat()
}

/// The size expressions of the signal types with their C++ type names,
/// sorted by name, and the signal string size.
///
/// The reference collects the types in a `Set[Type]`
/// (ComponentInternalStateMachines.scala:630) and sorts its elements by
/// name (line 658). Two types of one definition are different elements of
/// the set if they were read at different points of the finalization of the
/// type definitions, and then the name appears twice. The types are compared
/// here by their Scala hash, which holds every field of the Scala value.
/// Elements with one name give the same line, so their order in the set
/// does not reach the output.
fn signal_types_and_string_size(c: &ComponentCppWriterUtils) -> (Vec<(String, String)>, String) {
    fn max(s1: String, s2: String) -> String {
        if s1 == "0" || s1 == s2 {
            s2
        } else if s2 == "0" {
            s1
        } else {
            format!("FW_MAX({s1}, {s2})")
        }
    }
    let mut string_size = "0".to_string();
    let mut types = BTreeMap::new();
    for symbol in c.internal_sm_symbols() {
        for signal in &state_machine(c, symbol).signals {
            let Some(tn) = type_name_opt(signal) else {
                continue;
            };
            let t = crate::cpp_writer_state::representation_type(get_type(c, tn));
            match &*t {
                Type::String(size) => {
                    string_size = max(string_size, write_string_size(c.s, size));
                    types.insert(("string".to_string(), 0), String::new());
                }
                _ => {
                    let name = type_cpp_writer::get_name(c.s, &t);
                    let size = write_static_serialized_size_expr(c.s, &t, &name);
                    types.insert((name, c.s.a.type_scala_hash(&t)), size);
                }
            }
        }
    }
    let types = types
        .into_iter()
        .map(|((name, _), size)| (name, size))
        .collect();
    (types, string_size)
}

fn get_serialized_size_constant(has_signal_types: bool) -> Vec<Line> {
    let mut terms = vec!["2 * sizeof(FwEnumStoreType)"];
    if has_signal_types {
        terms.push("sizeof(SignalTypeUnion)");
    }
    let sum = format!("{};", terms.join(" +\n"));
    [
        write_comment("The serialized size"),
        vec![line("static constexpr FwSizeType SERIALIZED_SIZE =")],
        lines(&sum)
            .into_iter()
            .map(fpp_codegen::indent_in)
            .collect(),
    ]
    .concat()
}

fn get_signal_type_union(signal_types: &[(String, String)], string_size: &str) -> Vec<Line> {
    let members = signal_types
        .iter()
        .map(|(cpp_type, size_expr)| {
            let type_ident = cpp_type.replace("::", "_");
            let size_expr = if cpp_type == "string" {
                format!("Fw::StringBase::STATIC_SERIALIZED_SIZE({string_size})")
            } else {
                size_expr.clone()
            };
            line(format!("BYTE size_of_{type_ident}[{size_expr}];"))
        })
        .collect();
    [
        write_comment("Union for computing the max size of a signal type"),
        wrap_in_scope("union SignalTypeUnion {", members, "};"),
    ]
    .concat()
}

// ----------------------------------------------------------------------
// The state machine implementations (`StateMachineWriter`)
// ----------------------------------------------------------------------

fn get_state_machine(c: &ComponentCppWriterUtils, sm_symbol: &Symbol) -> ClassMember {
    let sm = state_machine(c, sm_symbol);
    let has_actions_or_guards = sm.has_actions() || sm.has_guards();
    let sm_class_name = c.write_state_machine_impl_type(sm_symbol);
    let class_name = &c.component_class_name;
    let component_name = &c.component_name;
    let access_tag = |tag| lines_class_member(write_access_tag(tag), LinesOutput::Hpp);

    let mut members = vec![lines_class_member(
        [
            write_banner_comment("Friend classes"),
            flines!(
                "
                |//! Autocoded test harness for the enclosing component
                |friend class {component_name}TesterBase;
                |//! Test implementation for the enclosing component
                |friend class {component_name}Tester;
                |
                |"
            ),
        ]
        .concat(),
        LinesOutput::Hpp,
    )];
    if has_actions_or_guards {
        members.push(access_tag("public"));
        members.push(constructor_class_member(
            Some("Constructor".to_string()),
            vec![param(
                &format!("{class_name}&"),
                "component",
                "The enclosing component",
            )],
            vec!["m_component(component)".to_string()],
            vec![],
        ));
    }
    members.push(access_tag("public"));
    members.push(function_class_member(
        Some("Initialize the state machine".to_string()),
        "init",
        vec![param(
            &format!("{class_name}::SmId"),
            "smId",
            "The state machine id",
        )],
        CppType::new("void"),
        lines("this->initBase(static_cast<FwEnumStoreType>(smId));"),
        SvQualifier::NonSv,
    ));
    members.push(access_tag("public"));
    members.push(const_function_class_member(
        Some("Get the state machine id".to_string()),
        "getId",
        vec![],
        CppType::new(format!("{class_name}::SmId")),
        flines!("return static_cast<{class_name}::SmId>(this->m_id);"),
        SvQualifier::NonSv,
    ));
    if sm.has_actions() {
        members.push(access_tag("private"));
        members.extend(sm.actions.iter().map(|action| {
            let action_name = action.get_unqualified_name();
            let component_function = get_component_action_function_name(c, sm_symbol, action);
            let args = write_component_args(action);
            function_class_member(
                Some(format!("Implementation for action {action_name}")),
                format!("action_{action_name}"),
                get_sm_function_params(c, action),
                CppType::new("void"),
                flines!("this->m_component.{component_function}({args});"),
                SvQualifier::NonSv,
            )
        }));
    }
    if sm.has_guards() {
        members.push(access_tag("private"));
        members.extend(sm.guards.iter().map(|guard| {
            let guard_name = guard.get_unqualified_name();
            let component_function = get_component_guard_function_name(c, sm_symbol, guard);
            let args = write_component_args(guard);
            const_function_class_member(
                Some(format!("Implementation for guard {guard_name}")),
                format!("guard_{guard_name}"),
                get_sm_function_params(c, guard),
                CppType::new("bool"),
                flines!("return this->m_component.{component_function}({args});"),
                SvQualifier::NonSv,
            )
        }));
    }
    if has_actions_or_guards {
        members.push(access_tag("private"));
        members.push(lines_class_member(
            flines!(
                "
                |//! The enclosing component
                |{class_name}& m_component;
                |"
            ),
            LinesOutput::Hpp,
        ));
    }
    ClassMember::Class(Class {
        comment: Some(format!("Implementation of state machine {sm_class_name}")),
        name: sm_class_name,
        superclass_decls: Some(format!(
            "public {}StateMachineBase",
            c.s.write_symbol(sm_symbol)
        )),
        members,
        is_final: false,
    })
}

/// The arguments of the call of the component function that implements
/// an action or a guard.
fn write_component_args(symbol: &StateMachineSymbol) -> String {
    match type_name_opt(symbol) {
        Some(_) => format!("this->getId(), {SIGNAL_PARAM_NAME}, {VALUE_PARAM_NAME}"),
        None => format!("this->getId(), {SIGNAL_PARAM_NAME}"),
    }
}
