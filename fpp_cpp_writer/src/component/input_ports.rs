//! The input port instances of a component base class
//! (`ComponentInputPorts.scala`).

use super::commands;
use super::message_type::MessageType;
use super::utils::*;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::utils::{
    add_access_tag_and_comment, add_class_member_comment, add_conditional_prefix,
    lines_class_member, wrap_class_members_in_if_directive, write_function_call, write_string_size,
};
use fpp_analysis::semantics::{Direction, GeneralKind, PortInstance, PortInstanceType, Type};
use fpp_ast::{InputPortKind, QueueFull, SpecialPortInstanceKind};
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};
use num_bigint::BigInt;
use std::sync::Arc;

fn is_serial(p: &PortInstance) -> bool {
    matches!(p.get_type(), Some(PortInstanceType::Serial))
}

fn port_params_with_port_num(c: &ComponentCppWriterUtils, p: &PortInstance) -> Vec<Param> {
    let mut params = vec![port_num_param()];
    params.extend(c.get_port_function_params(p));
    params
}

/// The port getters of a component or tester base class.
pub fn generate_getters(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
    port_type: &str,
    get_port_name: &dyn Fn(&str) -> String,
    get_getter_name: &dyn Fn(&str) -> String,
    get_num_getter_name: &dyn Fn(&PortInstance) -> String,
    get_variable_name: &dyn Fn(&PortInstance) -> String,
) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        &format!("Getters for {port_type} ports"),
        c.get_port_members_with_guard(
            ports,
            |p| {
                let name = p.get_unqualified_name();
                vec![generate_getter_for_port(
                    c,
                    p,
                    port_type,
                    &get_port_name(name),
                    &get_getter_name(name),
                    &get_num_getter_name(p),
                    &get_variable_name(p),
                )]
            },
            LinesOutput::Both,
        ),
        LinesOutput::Both,
        None,
    )
}

/// The pure virtual port handlers of a component or tester base class.
pub fn generate_handlers(
    c: &ComponentCppWriterUtils,
    ports: &[PortInstance],
    get_port_name: &dyn Fn(&str) -> String,
    get_handler_name: &dyn Fn(&str) -> String,
) -> Vec<ClassMember> {
    ports
        .iter()
        .map(|p| {
            let name = p.get_unqualified_name();
            function_class_member(
                Some(format!("Handler for input port {}", get_port_name(name))),
                get_handler_name(name),
                port_params_with_port_num(c, p),
                CppType::new(c.get_port_return_type_as_string(p)),
                vec![],
                SvQualifier::PureVirtual,
            )
        })
        .collect()
}

/// The callbacks registered with the input ports.
pub fn get_callbacks(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    let functions = c.get_port_members_with_guard(
        ports,
        |p| vec![get_callback_for_port(c, p)],
        LinesOutput::Both,
    );
    let members = match ports.first() {
        None => vec![],
        Some(p) if is_serial(p) => wrap_class_members_in_if_directive(
            "#if FW_PORT_SERIALIZATION",
            functions,
            LinesOutput::Both,
        ),
        Some(_) => functions,
    };
    add_access_tag_and_comment(
        "private",
        &format!(
            "Calls for messages received on {} input ports",
            get_port_list_type_string(ports)
        ),
        members,
        LinesOutput::Both,
        None,
    )
}

/// The handler base functions of a list of input ports.
pub fn get_handler_bases(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    if ports.is_empty() {
        return vec![];
    }
    let comment = format!(
        "Port handler base-class functions for {} input ports
        |
        |Call these functions directly to bypass the corresponding ports
        |",
        get_port_list_type_string(ports)
    );
    let handler_bases = ports
        .iter()
        .map(|p| get_handler_base_for_port(c, p))
        .collect();
    let access = lines(
        "
        |#if FW_DIRECT_PORT_CALLS
        |public:
        |#else
        |protected:
        |#endif
        |",
    )
    .into_iter()
    .map(|l| l.indent_out(2))
    .collect();
    let mut members = vec![lines_class_member(access, LinesOutput::Hpp)];
    members.extend(add_class_member_comment(
        &comment,
        handler_bases,
        LinesOutput::Both,
        None,
    ));
    members
}

/// The overflow hooks of a list of async input ports.
pub fn get_overflow_hooks(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        &format!(
            "Hooks for {} async input ports
            |
            |Each of these functions is invoked when placing a message on the
            |queue would cause the queue to overlow. You should override them to provide
            |specific overflow behavior.
            |",
            get_port_list_type_string(ports)
        ),
        ports
            .iter()
            .map(|p| {
                get_virtual_overflow_hook(
                    p.get_unqualified_name(),
                    MessageType::Port,
                    port_params_with_port_num(c, p),
                )
            })
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

/// The port getters of a component base class.
pub fn get_getters(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    let type_string = get_port_list_type_string(ports);
    wrap_class_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS",
        generate_getters(
            c,
            ports,
            &format!("{type_string} input"),
            &|name| name.to_string(),
            &input_port_getter_name,
            &port_num_getter_name,
            &port_variable_name,
        ),
        LinesOutput::Both,
    )
}

/// The port handlers of a component base class.
pub fn get_handlers(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    let type_string = get_port_list_type_string(ports);
    add_access_tag_and_comment(
        "protected",
        &format!("Handlers to implement for {type_string} input ports"),
        generate_handlers(c, ports, &|name| name.to_string(), &input_port_handler_name),
        LinesOutput::Hpp,
        None,
    )
}

/// The pre-message hooks of a list of async input ports.
pub fn get_pre_msg_hooks(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        &format!(
            "Pre-message hooks for {} async input ports
            |
            |Each of these functions is invoked just before processing a message
            |on the corresponding port. By default, they do nothing. You can
            |override them to provide specific pre-message behavior.
            |",
            get_port_list_type_string(ports)
        ),
        ports
            .iter()
            .map(|p| {
                let name = p.get_unqualified_name();
                function_class_member(
                    Some(format!("Pre-message hook for async input port {name}")),
                    input_port_hook_name(name),
                    port_params_with_port_num(c, p),
                    CppType::new("void"),
                    lines("// Default: no-op"),
                    SvQualifier::Virtual,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn generate_getter_for_port(
    c: &ComponentCppWriterUtils,
    p: &PortInstance,
    port_type: &str,
    port_name: &str,
    getter_name: &str,
    num_getter_name: &str,
    variable_name: &str,
) -> ClassMember {
    function_class_member(
        Some(format!(
            "Get {port_type} port at index
            |
            |\\return {port_name}[portNum]
            |"
        )),
        getter_name,
        vec![port_num_param()],
        CppType::new(format!(
            "{}*",
            c.get_qualified_port_type_name(p, Direction::Input)
        )),
        flines!(
            "FW_ASSERT(
            |  (0 <= portNum) && (portNum < this->{num_getter_name}()),
            |  static_cast<FwAssertArgType>(portNum)
            |);
            |
            |return &this->{variable_name}[portNum];
            |"
        ),
        SvQualifier::NonSv,
    )
}

fn get_callback_for_port(c: &ComponentCppWriterUtils, p: &PortInstance) -> ClassMember {
    let name = p.get_unqualified_name();
    let mut params = vec![
        param(
            "Fw::PassiveComponentBase*",
            "callComp",
            "The component instance",
        ),
        port_num_param(),
    ];
    params.extend(c.get_port_function_params(p));
    function_class_member(
        Some(format!("Callback for port {name}")),
        input_port_callback_name(name),
        params,
        CppType::new(c.get_port_return_type_as_string(p)),
        write_input_port_handler_call(c, p),
        SvQualifier::Static,
    )
}

fn get_handler_base_for_port(c: &ComponentCppWriterUtils, p: &PortInstance) -> ClassMember {
    let comment = format!(
        "Handler base-class function for input port {}",
        p.get_unqualified_name()
    );
    match p.get_special_kind() {
        Some(SpecialPortInstanceKind::CommandRecv) => {
            commands::get_handler_base_for_command_port(c, comment, p)
        }
        _ => get_handler_base_for_non_command_port(c, comment, p),
    }
}

/// How the handler of an input port is called.
enum InputKind {
    Async(QueueFull, Option<BigInt>),
    Guarded,
    Sync,
}

fn input_kind(p: &PortInstance) -> Option<InputKind> {
    match p {
        PortInstance::General(general) => match &general.kind {
            GeneralKind::AsyncInput {
                priority,
                queue_full,
            } => Some(InputKind::Async(queue_full.clone(), priority.clone())),
            GeneralKind::GuardedInput => Some(InputKind::Guarded),
            GeneralKind::SyncInput => Some(InputKind::Sync),
            GeneralKind::Output => None,
        },
        PortInstance::Special(special) => match special.node.input_kind {
            Some(InputPortKind::Async) => Some(InputKind::Async(
                special.queue_full.clone().unwrap_or_else(|| {
                    internal_error("async special port has a queue full behavior")
                }),
                special.priority.clone(),
            )),
            Some(InputPortKind::Guarded) => Some(InputKind::Guarded),
            Some(InputPortKind::Sync) => Some(InputKind::Sync),
            None => None,
        },
        _ => None,
    }
}

fn get_handler_base_for_non_command_port(
    c: &ComponentCppWriterUtils,
    comment: String,
    p: &PortInstance,
) -> ClassMember {
    let return_type = c.get_port_return_type_as_string_option(p);
    let ret_val_assignment = if return_type.is_some() {
        "retVal = "
    } else {
        ""
    };
    let port_name = p.get_unqualified_name();
    let handler_name = input_port_handler_name(port_name);
    let handler_call = || {
        let mut call = vec![line("// Call handler function")];
        call.extend(write_function_call(
            &format!("{ret_val_assignment}this->{handler_name}"),
            &["portNum".to_string()],
            &c.get_port_param_names(p),
        ));
        call
    };
    let call = match input_kind(p) {
        Some(InputKind::Async(queue_full, priority)) => {
            write_async_handler_call(c, p, &queue_full, priority.as_ref())
        }
        Some(InputKind::Guarded) => [
            lines(
                "// Lock guard mutex before calling
                |this->lock();
                |",
            ),
            vec![Line::blank()],
            handler_call(),
            lines(
                "
                |// Unlock guard mutex
                |this->unLock();
                |",
            ),
        ]
        .concat(),
        Some(InputKind::Sync) => handler_call(),
        None => vec![],
    };
    function_class_member(
        Some(comment),
        input_port_handler_base_name(port_name),
        port_params_with_port_num(c, p),
        CppType::new(c.get_port_return_type_as_string(p)),
        intersperse_blank_lines(vec![
            flines!(
                "// Make sure port number is valid
                |FW_ASSERT(
                |  (0 <= portNum) && (portNum < this->{}()),
                |  static_cast<FwAssertArgType>(portNum)
                |);
                |",
                port_num_getter_name(p)
            ),
            return_type
                .as_ref()
                .map(|tn| flines!("{tn} retVal;"))
                .unwrap_or_default(),
            call,
            return_type
                .map(|_| lines("return retVal;"))
                .unwrap_or_default(),
        ]),
        SvQualifier::NonSv,
    )
}

fn write_async_handler_call(
    c: &ComponentCppWriterUtils,
    p: &PortInstance,
    queue_full: &QueueFull,
    priority: Option<&BigInt>,
) -> Vec<Line> {
    let name = p.get_unqualified_name();
    let params = c.get_port_params(p);
    let buffer_name = if is_serial(p) { "msgSerBuff" } else { "msg" };
    let declare_buffer = if is_serial(p) {
        flines!(
            "// Declare buffer for {name}
            |U8 msgBuff[this->m_msgSize];
            |Fw::ExternalSerializeBuffer {buffer_name}(
            |  msgBuff,
            |  static_cast<Fw::Serializable::SizeType>(this->m_msgSize)
            |);
            |Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
            |"
        )
    } else {
        let param_names: Vec<String> = params.iter().map(|p| p.0.clone()).collect();
        [
            vec![line("// Call pre-message hook")],
            write_function_call(
                &input_port_hook_name(name),
                &["portNum".to_string()],
                &param_names,
            ),
            flines!(
                "ComponentIpcSerializableBuffer {buffer_name};
                |Fw::SerializeStatus _status = Fw::FW_SERIALIZE_OK;
                |"
            ),
        ]
        .concat()
    };
    let serialize_arg = |n: &str, t: &Option<Arc<Type>>| {
        let serialize_expr = match t.as_deref() {
            Some(Type::String(size)) => format!(
                "{n}.serializeTo({buffer_name}, {})",
                write_string_size(c.s, size)
            ),
            _ => format!("{buffer_name}.serializeFrom({n})"),
        };
        flines!(
            "// Serialize argument {n}
            |_status = {serialize_expr};
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |"
        )
    };
    intersperse_blank_lines(vec![
        declare_buffer,
        flines!(
            "// Serialize message ID
            |_status = {buffer_name}.serializeFrom(
            |  static_cast<FwEnumStoreType>({})
            |);
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |
            |// Serialize port number
            |_status = {buffer_name}.serializeFrom(portNum);
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |",
            port_cpp_constant_name(p)
        ),
        intersperse_blank_lines(params.iter().map(|(n, _, t)| serialize_arg(n, t)).collect()),
        c.write_send_message_logic(
            buffer_name,
            queue_full,
            priority,
            MessageType::Port,
            name,
            &port_params_with_port_num(c, p),
        ),
    ])
}

fn write_input_port_handler_call(c: &ComponentCppWriterUtils, p: &PortInstance) -> Vec<Line> {
    let non_void_return = c.get_port_return_type_as_string_option(p).is_some();
    let handler_base_name = input_port_handler_base_name(p.get_unqualified_name());
    let class_name = &c.component_class_name;
    let mut out = flines!(
        "FW_ASSERT(callComp != nullptr);
        |{class_name}* compPtr = static_cast<{class_name}*>(callComp);
        |
        |"
    );
    out.extend(write_function_call(
        &add_conditional_prefix(
            non_void_return,
            "return",
            &format!("compPtr->{handler_base_name}"),
        ),
        &["portNum".to_string()],
        &c.get_port_param_names(p),
    ));
    out
}
