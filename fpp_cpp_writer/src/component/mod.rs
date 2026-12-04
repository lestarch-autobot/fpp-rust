//! Writes C++ for component definitions: the component base class
//! (`ComponentCppWriter.scala`). The parts of the class are written by the
//! sibling modules, one per Scala writer.

pub mod commands;
pub mod data_products;
pub mod events;
pub mod external_state_machines;
pub mod impl_writer;
pub mod input_ports;
pub mod internal_port;
pub mod internal_state_machines;
pub mod message_type;
pub mod output_ports;
pub mod parameters;
pub mod ports;
pub mod state_machines;
pub mod telemetry;
pub mod test;
pub mod utils;

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::hpp_writer::write_access_tag;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{ClassMember, CppDoc, LinesOutput, Member, SvQualifier, Type as CppType};
use crate::cpp_writer::{self, CppWriterResult, header_line, system_header_string};
use crate::cpp_writer_state::{CppWriterState, header_string};
use crate::utils::{
    add_access_tag_and_comment, add_separated_string, lines_class_member, lines_member,
    wrap_in_anonymous_namespace, wrap_in_for_loop_staggered, wrap_in_if, wrap_in_if_else,
    wrap_in_namespaces, wrap_in_scope, wrap_in_switch, write_function_call,
    write_static_serialized_size_expr, write_var_decl,
};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::state_machine::Kind as StateMachineKind;
use fpp_analysis::semantics::{Command, Direction, PortInstance, PortInstanceType, Symbol};
use fpp_ast::{AstNode, ComponentKind, DefComponent, ModuleMember, TransUnit};
use fpp_codegen::{Line, add_blank_prefix, intersperse_blank_lines, line, lines};
use utils::*;

/// Writes the files of the base class of a component.
pub fn write(s: &mut CppWriterState, def: &DefComponent) -> CppWriterResult {
    let symbol = symbol_of(s, def);
    let used_symbols = UsedSymbols::shallow_of_symbol(s.a, &symbol);
    let symbol_headers = s.write_include_directives(&used_symbols);
    let cpp_doc = {
        let c = ComponentCppWriterUtils::new(s, def);
        ComponentCppWriter {
            c: &c,
            symbol_headers,
        }
        .write()
    };
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

/// Applies `f` to the component definitions in a list of translation
/// units, in source order.
pub fn for_each_component(
    s: &mut CppWriterState,
    tul: &[TransUnit],
    f: &mut dyn FnMut(&mut CppWriterState, &DefComponent) -> CppWriterResult,
) -> CppWriterResult {
    fn module_members(
        s: &mut CppWriterState,
        members: &[ModuleMember],
        f: &mut dyn FnMut(&mut CppWriterState, &DefComponent) -> CppWriterResult,
    ) -> CppWriterResult {
        members.iter().try_for_each(|member| match member {
            ModuleMember::DefComponent(def) => f(s, def),
            ModuleMember::DefModule(def) => module_members(s, &def.members, f),
            ModuleMember::SpecTemplateExpand(spec) => match &spec.members {
                Some(members) => module_members(s, members, f),
                None => Ok(()),
            },
            _ => Ok(()),
        })
    }
    tul.iter().try_for_each(|tu| module_members(s, &tu.0, f))
}

/// Whether port connections are written for the component or for its tester.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mode {
    /// The component base class.
    Base,
    /// The tester base class, where the directions are reversed.
    TesterBase,
}

/// The opposite direction.
pub fn reverse_direction(direction: Direction) -> Direction {
    match direction {
        Direction::Input => Direction::Output,
        Direction::Output => Direction::Input,
    }
}

/// The loop that initializes the port objects of a port instance.
pub fn write_port_connections(
    port: &PortInstance,
    num_getter_name: impl Fn(&PortInstance) -> String,
    variable_name: impl Fn(&PortInstance) -> String,
    callback_name: impl Fn(&str) -> String,
    print_name: impl Fn(&PortInstance) -> String,
    mode: Mode,
) -> Vec<Line> {
    let true_direction = port.get_direction().expect("port instance has a direction");
    let d = match mode {
        Mode::Base => true_direction,
        Mode::TesterBase => reverse_direction(true_direction),
    };
    let variable = variable_name(port);
    let mut loop_body = flines!("this->{variable}[port].init();");
    if d == Direction::Input {
        loop_body.extend(flines!(
            "this->{variable}[port].addCallComp(
            |  this,
            |  {}
            |);
            |this->{variable}[port].setPortNum(port);
            |",
            callback_name(port.get_unqualified_name())
        ));
    }
    loop_body.push(Line::blank());
    loop_body.extend(flines!(
        "#if FW_OBJECT_NAMES == 1
        |Fw::ObjectName portName;
        |portName.format(
        |  \"%s_{}[%\" PRI_FwIndexType \"]\",
        |  this->m_objName.toChar(),
        |  port
        |);
        |this->{variable}[port].setObjName(portName.toChar());
        |#endif
        |",
        print_name(port)
    ));
    let mut body = vec![line(format!(
        "// Connect {} port {}",
        direction_string(d),
        port.get_unqualified_name()
    ))];
    body.extend(wrap_in_for_loop_staggered(
        "FwIndexType port = 0",
        &format!(
            "port < static_cast<FwIndexType>(this->{}())",
            num_getter_name(port)
        ),
        "port++",
        loop_body,
    ));
    let guard = match (is_text_event_port(port), mode) {
        (true, Mode::Base) => Some("!FW_DIRECT_PORT_CALLS && FW_ENABLE_TEXT_LOGGING"),
        (false, Mode::Base) => Some("!FW_DIRECT_PORT_CALLS"),
        (true, Mode::TesterBase) => Some("FW_ENABLE_TEXT_LOGGING"),
        (false, Mode::TesterBase) => None,
    };
    match guard {
        Some(guard) => [flines!("#if {guard}"), body, lines("#endif")].concat(),
        None => body,
    }
}

/// The writer of a component base class.
struct ComponentCppWriter<'c, 's, 'a> {
    c: &'c ComponentCppWriterUtils<'s, 'a>,
    /// The include directives for the symbols the component uses.
    symbol_headers: Vec<String>,
}

impl ComponentCppWriter<'_, '_, '_> {
    fn file_name(&self) -> String {
        file_names::get_component(&self.c.component_name)
    }

    fn kind_str(&self) -> &'static str {
        match self.c.kind() {
            ComponentKind::Active => "Active",
            ComponentKind::Passive => "Passive",
            ComponentKind::Queued => "Queued",
        }
    }

    fn base_class_name(&self) -> String {
        format!("{}ComponentBase", self.kind_str())
    }

    fn exit_constant_name(&self) -> String {
        format!("{}_COMPONENT_EXIT", self.c.component_name.to_uppercase())
    }

    fn write(&self) -> CppDoc {
        let c = self.c;
        let file_name = self.file_name();
        let include_guard =
            c.s.include_guard_from_qualified_name(&c.component_symbol, &file_name);
        cpp_writer::create_cpp_doc(
            &format!("{} component base class", c.component_name),
            &file_name,
            &include_guard,
            self.get_members(),
            c.s.tool_name.as_deref(),
        )
    }

    fn get_members(&self) -> Vec<Member> {
        let c = self.c;
        let cls = class_member(
            Some(add_separated_string(
                &format!(
                    "\\class {}\n\\brief Auto-generated base for {} component",
                    c.component_class_name, c.component_name
                ),
                annotation_cpp_writer::as_string_opt(c.component_data).as_deref(),
            )),
            c.component_class_name.clone(),
            Some(format!(
                "public Fw::{}{}",
                self.base_class_name(),
                external_state_machines::get_sm_interfaces(c)
            )),
            self.get_class_members(),
        );
        let mut members = vec![self.get_hpp_includes(), self.get_cpp_includes()];
        members.extend(self.get_static_assertion());
        members.extend(wrap_in_namespaces(
            &c.component_namespace_ident_list,
            vec![cls],
        ));
        members
    }

    fn get_hpp_includes(&self) -> Member {
        let c = self.c;
        let system_headers: Vec<Line> = if c.has_events() {
            vec![line(system_header_string("atomic"))]
        } else {
            vec![]
        };
        let mut standard_headers = vec![
            "Fw/FPrimeBasicTypes.hpp",
            "Fw/Port/InputSerializePort.hpp",
            "Fw/Port/OutputSerializePort.hpp",
            "Fw/Comp/ActiveComponentBase.hpp",
        ];
        let conditional_headers = [
            (c.has_data_products(), "Fw/Dp/DpContainer.hpp"),
            (
                c.has_guarded_input_ports || c.has_guarded_commands() || c.has_parameters(),
                "Os/Mutex.hpp",
            ),
            (
                c.has_commands() || c.has_parameters(),
                "Fw/Cmd/CmdString.hpp",
            ),
            (c.has_channels(), "Fw/Tlm/TlmString.hpp"),
            (c.has_parameters(), "Fw/Prm/PrmString.hpp"),
            (c.has_external_parameters(), "Fw/Prm/PrmExternalTypes.hpp"),
            (c.has_events(), "Fw/Log/LogString.hpp"),
            (
                c.has_internal_ports(),
                "Fw/Types/InternalInterfaceString.hpp",
            ),
        ];
        standard_headers.extend(
            conditional_headers
                .iter()
                .filter(|(condition, _)| *condition)
                .map(|(_, header)| *header),
        );
        let mut headers: Vec<String> = standard_headers.into_iter().map(header_string).collect();
        headers.extend(self.symbol_headers.iter().cloned());
        headers.sort();
        headers.dedup();
        let user_headers: Vec<Line> = headers
            .iter()
            .flat_map(|h| match h.as_str() {
                "#include \"Fw/Port/InputSerializePort.hpp\""
                | "#include \"Fw/Port/OutputSerializePort.hpp\"" => {
                    flines!("#if !FW_DIRECT_PORT_CALLS\n{h}\n#endif\n")
                }
                _ => lines(h),
            })
            .collect();
        lines_member(
            [
                add_blank_prefix(system_headers),
                add_blank_prefix(user_headers),
            ]
            .concat(),
            LinesOutput::Hpp,
        )
    }

    fn get_cpp_includes(&self) -> Member {
        let c = self.c;
        let mut headers = vec![
            "Fw/Types/Assert.hpp".to_string(),
            "Fw/Types/ExternalString.hpp".to_string(),
            "Fw/Types/String.hpp".to_string(),
            c.s.get_include_path(&c.component_symbol, &self.file_name()),
        ];
        if c.has_parameters() {
            headers.push("Fw/Prm/ParamValid.hpp".to_string());
        }
        headers.sort();
        let mut content = vec![Line::blank()];
        for header in headers {
            if header == "Fw/Types/String.hpp" {
                content.push(line("#if FW_ENABLE_TEXT_LOGGING"));
                content.push(header_line(&header));
                content.push(line("#endif"));
            } else {
                content.push(header_line(&header));
            }
        }
        lines_member(content, LinesOutput::Cpp)
    }

    fn get_static_assertion(&self) -> Vec<Member> {
        let c = self.c;
        if c.serial_input_ports.is_empty() && c.serial_output_ports.is_empty() {
            return vec![];
        }
        vec![lines_member(
            flines!(
                "
                |static_assert(
                |  FW_PORT_SERIALIZATION == 1,
                |  \"{} component requires serialization\"
                |);
                |",
                c.component_name
            ),
            LinesOutput::Hpp,
        )]
    }

    fn get_class_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        [
            // Friend classes
            self.get_friend_class_members(),
            // Constants
            self.get_constant_members(),
            // Anonymous namespace members
            self.get_anonymous_namespace_members(),
            // Types
            data_products::get_type_members(c),
            state_machines::get_type_members(c),
            // Public function members
            self.get_public_component_function_members(),
            ports::get_public_function_members(c),
            commands::get_public_function_members(c),
            parameters::get_public_function_members(c),
            // Protected function members
            self.get_protected_component_function_members(),
            ports::get_protected_function_members(c),
            internal_port::get_function_members(c),
            state_machines::get_protected_function_members(c),
            commands::get_protected_function_members(c),
            events::get_function_members(c),
            telemetry::get_function_members(c),
            parameters::get_protected_function_members(c),
            data_products::get_protected_dp_function_members(c),
            data_products::get_virtual_function_members(c),
            self.get_time_function_member(),
            self.get_mutex_operation_members(),
            // Protected/private function members
            self.get_dispatch_function_member(),
            if c.is_queued() {
                self.get_dispatch_current_members()
            } else {
                vec![]
            },
            // Private function members
            ports::get_private_function_members(c),
            state_machines::get_private_function_members(c),
            parameters::get_private_function_members(c),
            data_products::get_private_dp_function_members(c),
            // Member variables
            ports::get_variable_members(c),
            events::get_variable_members(c),
            telemetry::get_variable_members(c),
            parameters::get_variable_members(c),
            state_machines::get_variable_members(c),
            self.get_msg_size_variable_member(),
            self.get_mutex_variable_members(),
        ]
        .concat()
    }

    fn get_constant_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        let constants = [
            ports::get_constant_members(c),
            commands::get_constant_members(c),
            events::get_constant_members(c),
            telemetry::get_constant_members(c),
            parameters::get_constant_members(c),
            data_products::get_constant_members(c),
            state_machines::get_constant_members(c),
        ]
        .concat();
        if constants.is_empty() {
            return vec![];
        }
        let mut members = vec![lines_class_member(
            [
                write_access_tag("protected"),
                write_banner_comment("Constants"),
            ]
            .concat(),
            LinesOutput::Hpp,
        )];
        members.extend(constants);
        members
    }

    fn get_friend_class_members(&self) -> Vec<ClassMember> {
        let name = &self.c.component_name;
        vec![lines_class_member(
            [
                write_banner_comment("Friend classes"),
                flines!(
                    "
                    |//! Friend class tester to support autocoded test harness
                    |friend class {name}TesterBase;
                    |//! Friend class tester implementation to support white-box testing
                    |friend class {name}Tester;
                    |"
                ),
            ]
            .concat(),
            LinesOutput::Hpp,
        )]
    }

    fn get_anonymous_namespace_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        if c.is_passive() {
            return vec![];
        }
        let buff_union = self.get_buff_union();
        let ipc_buffer = get_component_ipc_serializable_buffer_class(&buff_union);
        let mut content = vec![Line::blank()];
        content.extend(wrap_in_anonymous_namespace(intersperse_blank_lines(vec![
            state_machines::get_anonymous_namespace_lines(c),
            self.get_msg_type_enum(),
            buff_union,
            ipc_buffer,
        ])));
        vec![lines_class_member(content, LinesOutput::Cpp)]
    }

    fn get_msg_type_enum(&self) -> Vec<Line> {
        let c = self.c;
        let mut names = vec![format!(
            "{} = Fw::ActiveComponentBase::ACTIVE_COMPONENT_EXIT",
            self.exit_constant_name()
        )];
        names.extend(
            c.data_product_async_input_ports
                .iter()
                .map(port_cpp_constant_name),
        );
        names.extend(c.typed_async_input_ports.iter().map(port_cpp_constant_name));
        names.extend(
            c.serial_async_input_ports
                .iter()
                .map(port_cpp_constant_name),
        );
        names.extend(
            c.async_cmds
                .iter()
                .map(|(_, cmd)| command_cpp_constant_name(cmd)),
        );
        names.extend(c.internal_ports.iter().map(internal_port_cpp_constant_name));
        if c.has_external_state_machine_instances() {
            names.push(EXTERNAL_STATE_MACHINE_CPP_CONSTANT_NAME.to_string());
        }
        if c.has_internal_state_machine_instances() {
            names.push(INTERNAL_STATE_MACHINE_MSG_TYPE.to_string());
        }
        wrap_in_scope(
            "enum MsgTypeEnum {",
            names.iter().map(|name| line(format!("{name},"))).collect(),
            "};",
        )
    }

    /// A union that lets the compiler compute the maximum serialized size
    /// of the arguments of any message on the queue.
    fn get_buff_union(&self) -> Vec<Line> {
        let c = self.c;
        let mut members = Vec::new();
        // Data product and typed async input ports
        for p in c
            .data_product_async_input_ports
            .iter()
            .chain(&c.typed_async_input_ports)
            .filter(|p| !c.get_port_params(p).is_empty())
        {
            let Some(PortInstanceType::DefPort(def)) = p.get_type() else {
                continue;
            };
            let cpp_port_name = c.s.write_symbol(&Symbol::Port(def));
            members.push(line(format!(
                "BYTE {}PortSize[{cpp_port_name}PortBuffer::CAPACITY];",
                p.get_unqualified_name()
            )));
        }
        // Command input port
        if c.cmd_recv_port().is_some() {
            members.push(line("BYTE cmdPortSize[Fw::CmdPortBuffer::CAPACITY];"));
        }
        // Internal ports: the sum of the sizes of the port arguments
        for p in &c.internal_ports {
            let PortInstance::Internal(internal) = p else {
                continue;
            };
            if internal.node.params.is_empty() {
                continue;
            }
            let name = p.get_unqualified_name();
            let sizes: Vec<String> = internal
                .node
                .params
                .iter()
                .map(|param| {
                    write_static_serialized_size_expr(
                        &c.s.a.type_map[&param.type_name.id()],
                        &c.write_internal_port_param_type(param),
                    )
                })
                .collect();
            members.push(line(format!("// Size of {name} argument list")));
            members.extend(wrap_in_scope(
                &format!("BYTE {name}IntIfSize["),
                lines(&sizes.join(" +\n")),
                "];",
            ));
        }
        if c.has_external_state_machine_instances() {
            members.extend(lines(
                "// Size of buffer for external state machine signals
                |// The external SmSignalBuffer stores the signal data
                |BYTE externalSmBufferSize[
                |  2 * sizeof(FwEnumStoreType) + Fw::SmSignalBuffer::SERIALIZED_SIZE
                |];",
            ));
        }
        if c.has_internal_state_machine_instances() {
            members.extend(lines(
                "// Size of buffer for internal state machine signals
                |// The internal SmSignalBuffer stores the state machine id, the
                |// signal id, and the signal data
                |BYTE internalSmBufferSize[SmSignalBuffer::SERIALIZED_SIZE];",
            ));
        }
        wrap_in_scope(
            "// Get the max size by constructing a union of the async input, command, and
            |// internal port serialization sizes
            |union BuffUnion {",
            members,
            "};",
        )
    }

    fn write_state_machine_init(&self, name: &str, kind: StateMachineKind) -> Line {
        let id = write_sm_id_name(name);
        line(match kind {
            StateMachineKind::External => {
                format!("this->m_stateMachine_{name}.init(static_cast<FwEnumStoreType>({id}));")
            }
            StateMachineKind::Internal => format!("this->m_stateMachine_{name}.init({id});"),
        })
    }

    fn get_public_component_function_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        let write_connections = |ports: &[PortInstance]| {
            intersperse_blank_lines(
                ports
                    .iter()
                    .map(|port| {
                        write_port_connections(
                            port,
                            port_num_getter_name,
                            port_variable_name,
                            input_port_callback_name,
                            |p| {
                                format!(
                                    "{}_{}Port",
                                    p.get_unqualified_name(),
                                    capitalize(port_direction_string(p))
                                )
                            },
                            Mode::Base,
                        )
                    })
                    .collect(),
            )
        };
        let sm_inits: Vec<Line> = c
            .state_machine_instances
            .iter()
            .map(|smi| self.write_state_machine_init(smi.get_name(), sm_kind(smi)))
            .collect();
        let queue_lines = if c.is_passive() {
            vec![]
        } else {
            let create_queue = if c.has_serial_async_input_ports() {
                lines(
                    "// Passed-in size added to port number and message type enumeration sizes.
                    |this->m_msgSize = FW_MAX(
                    |  msgSize +
                    |  static_cast<FwSizeType>(sizeof(FwIndexType)) +
                    |  static_cast<FwSizeType>(sizeof(FwEnumStoreType)),
                    |  static_cast<FwSizeType>(ComponentIpcSerializableBuffer::SERIALIZATION_SIZE)
                    |);
                    |
                    |// Create the queue
                    |Os::Queue::Status qStat = this->createQueue(queueDepth, this->m_msgSize);
                    |",
                )
            } else {
                lines(
                    "// Create the queue
                    |Os::Queue::Status qStat = this->createQueue(
                    |  queueDepth,
                    |  static_cast<FwSizeType>(ComponentIpcSerializableBuffer::SERIALIZATION_SIZE)
                    |);
                    |",
                )
            };
            [
                create_queue,
                lines(
                    "FW_ASSERT(
                    |  Os::Queue::Status::OP_OK == qStat,
                    |  static_cast<FwAssertArgType>(qStat)
                    |);
                    |",
                ),
            ]
            .concat()
        };
        let body = intersperse_blank_lines(vec![
            flines!(
                "// Initialize base class
                |Fw::{}::init(instance);
                |",
                self.base_class_name()
            ),
            Line::add_prefix_line(line("// Initialize state machine instances"), sm_inits),
            write_connections(&c.special_input_ports),
            write_connections(&c.typed_input_ports),
            write_connections(&c.serial_input_ports),
            write_connections(&c.special_output_ports),
            write_connections(&c.typed_output_ports),
            write_connections(&c.serial_output_ports),
            queue_lines,
        ]);
        add_access_tag_and_comment(
            "public",
            "Component initialization",
            vec![function_class_member(
                Some(format!("Initialize {} object", c.component_class_name)),
                "init",
                c.init_params.clone(),
                CppType::new("void"),
                body,
                SvQualifier::NonSv,
            )],
            LinesOutput::Both,
            None,
        )
    }

    fn get_protected_component_function_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        let mut initializers = vec![format!("Fw::{}ComponentBase(compName)", self.kind_str())];
        initializers.extend(c.state_machine_instances.iter().map(|smi| {
            let sm = &c.s.a.state_machine_map[&sm_symbol(smi)];
            let args = match sm_kind(smi) {
                StateMachineKind::External => "this",
                StateMachineKind::Internal if sm.has_actions() || sm.has_guards() => "*this",
                StateMachineKind::Internal => "",
            };
            format!("m_stateMachine_{}({args})", smi.get_name())
        }));
        let body = intersperse_blank_lines(vec![
            c.throttled_events()
                .iter()
                .map(|(_, event)| {
                    line(format!(
                        "this->{} = 0;",
                        event_throttle_counter_name(event.get_name())
                    ))
                })
                .collect(),
            c.throttled_events_with_timeout()
                .iter()
                .map(|(_, event)| {
                    line(format!(
                        "this->{} = Fw::Time();",
                        event_throttle_time_name(event.get_name())
                    ))
                })
                .collect(),
        ]);
        add_access_tag_and_comment(
            "protected",
            "Component construction and destruction",
            vec![
                constructor_class_member(
                    Some(format!("Construct {} object", c.component_class_name)),
                    vec![crate::cpp_doc::Param {
                        t: CppType::new("const char*"),
                        name: "compName".to_string(),
                        comment: Some("The component name".to_string()),
                        default: Some("\"\"".to_string()),
                    }],
                    initializers,
                    body,
                ),
                destructor_class_member(
                    Some(format!("Destroy {} object", c.component_class_name)),
                    vec![],
                    true,
                ),
            ],
            LinesOutput::Both,
            None,
        )
    }

    fn get_mutex_operation_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        if !(c.has_guarded_input_ports || c.has_guarded_commands()) {
            return vec![];
        }
        add_access_tag_and_comment(
            "protected",
            "Mutex operations for guarded ports
            |
            |You can override these operations to provide more sophisticated
            |synchronization
            |",
            vec![
                function_class_member(
                    Some("Lock the guarded mutex".to_string()),
                    "lock",
                    vec![],
                    CppType::new("void"),
                    lines("this->m_guardedPortMutex.lock();"),
                    SvQualifier::Virtual,
                ),
                function_class_member(
                    Some("Unlock the guarded mutex".to_string()),
                    "unLock",
                    vec![],
                    CppType::new("void"),
                    lines("this->m_guardedPortMutex.unLock();"),
                    SvQualifier::Virtual,
                ),
            ],
            LinesOutput::Both,
            None,
        )
    }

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
                            let var_decl = write_var_decl(tn, n, t);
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

    fn write_async_command_dispatch(&self, opcode: i128, cmd: &Command) -> Vec<Line> {
        let c = self.c;
        let cmd_resp_port = c.cmd_resp_port().expect("commands require a response port");
        let is_connected = output_port_is_connected_name(cmd_resp_port.get_unqualified_name());
        let params = &c.cmd_param_type_map[&opcode];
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

    fn get_dispatch_function_member(&self) -> Vec<ClassMember> {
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
                    .map(|(opcode, cmd)| self.write_async_command_dispatch(*opcode, cmd))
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

    fn get_dispatch_current_members(&self) -> Vec<ClassMember> {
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

    fn get_time_function_member(&self) -> Vec<ClassMember> {
        let Some(port) = self.c.time_get_port() else {
            return vec![];
        };
        let port_name = port.get_unqualified_name();
        let is_connected = output_port_is_connected_name(port_name);
        let invoker = output_port_invoker_name(port_name);
        add_access_tag_and_comment(
            "protected",
            "Time",
            vec![const_function_class_member(
                Some("Get the time\n\n\\\\return The current time\n".to_string()),
                "getTime",
                vec![],
                CppType::new("Fw::Time"),
                wrap_in_if_else(
                    &format!("this->{is_connected}(0)"),
                    flines!(
                        "Fw::Time _time;
                        |this->{invoker}(0, _time);
                        |return _time;
                        |"
                    ),
                    lines("return Fw::Time(TimeBase::TB_NONE, 0, 0);"),
                ),
                SvQualifier::NonSv,
            )],
            LinesOutput::Both,
            None,
        )
    }

    fn get_msg_size_variable_member(&self) -> Vec<ClassMember> {
        if !self.c.has_serial_async_input_ports() {
            return vec![];
        }
        vec![lines_class_member(
            [
                write_access_tag("private"),
                lines(
                    "
                    |//! Stores max message size
                    |FwSizeType m_msgSize;
                    |",
                ),
            ]
            .concat(),
            LinesOutput::Hpp,
        )]
    }

    fn get_mutex_variable_members(&self) -> Vec<ClassMember> {
        let c = self.c;
        let has_guarded = c.has_guarded_input_ports || c.has_guarded_commands();
        if !(has_guarded || c.has_parameters() || c.has_events_with_timeout()) {
            return vec![];
        }
        let mut content = [write_access_tag("private"), write_banner_comment("Mutexes")].concat();
        if has_guarded {
            content.extend(lines(
                "
                |//! Mutex for guarded ports
                |Os::Mutex m_guardedPortMutex;
                |",
            ));
        }
        if c.has_parameters() {
            content.extend(lines(
                "
                |//! Mutex for locking parameters during sets and saves
                |Os::Mutex m_paramLock;
                |",
            ));
        }
        if c.has_events_with_timeout() {
            content.extend(lines(
                "
                |//! Mutex for locking event throttle timeout and counter
                |Os::Mutex m_eventLock;
                |",
            ));
        }
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }
}

fn msg_dispatch_status_type() -> CppType {
    CppType::with_cpp_type(
        "MsgDispatchStatus",
        "Fw::QueuedComponentBase::MsgDispatchStatus",
    )
}

/// A message buffer class large enough for every message on the queue.
fn get_component_ipc_serializable_buffer_class(buff_union: &[Line]) -> Vec<Line> {
    let max_data_size = if buff_union.is_empty() {
        "0"
    } else {
        "sizeof(BuffUnion)"
    };
    flines!(
        "// Define a message buffer class large enough to handle all the
        |// asynchronous inputs to the component
        |class ComponentIpcSerializableBuffer :
        |  public Fw::LinearBufferBase
        |{{
        |
        |  public:
        |
        |    enum {{
        |      // Offset into data in buffer: Size of message ID and port number
        |      DATA_OFFSET = sizeof(FwEnumStoreType) + sizeof(FwIndexType),
        |      // Max data size
        |      MAX_DATA_SIZE = {max_data_size},
        |      // Max message size: Size of message id + size of port + max data size
        |      SERIALIZATION_SIZE = DATA_OFFSET + MAX_DATA_SIZE
        |    }};
        |
        |    ComponentIpcSerializableBuffer() : Fw::LinearBufferBase(m_buff, sizeof(m_buff)) {{
        |
        |    }}
        |
        |  private:
        |    // Should be the max of all the input ports serialized sizes...
        |    U8 m_buff[SERIALIZATION_SIZE];
        |
        |}};
        |"
    )
}
