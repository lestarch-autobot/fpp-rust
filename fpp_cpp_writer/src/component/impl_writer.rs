//! Writes C++ for component implementation templates
//! (`ComponentImplWriter.scala`).

use super::commands::command_annotation;
use super::message_type::MessageType;
use super::utils::*;
use super::{external_state_machines, internal_state_machines};
use crate::annotation_cpp_writer;
use crate::component::for_each_component;
use crate::component::internal_error::internal_error;
use crate::compute_cpp_files::{add_cpp_mapping, add_hpp_mapping};
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::{
    Class, ClassMember, CppDoc, LinesOutput, Member, SvQualifier, Type as CppType,
};
use crate::cpp_writer::{self, CppWriterResult, header_line};
use crate::cpp_writer_state::CppWriterState;
use crate::utils::{
    add_access_tag_and_comment, add_separated_string, lines_member, wrap_in_namespaces,
};
use fpp_analysis::semantics::state_machine::StateMachineSymbol;
use fpp_analysis::semantics::{Command, PortInstance, StateMachineInstance, Symbol};
use fpp_ast::{QueueFull, TransUnit};
use fpp_codegen::{Line, add_blank_prefix, line, lines};
use fpp_core::Spanned;
use num_bigint::BigInt;

/// Writes the implementation templates of the components in a list of
/// translation units (`ImplCppWriter`).
pub fn write_tu_list(s: &mut CppWriterState, tul: &[TransUnit]) -> CppWriterResult {
    for_each_component(s, tul, &mut |s, def| {
        let symbol = symbol_of(s, def);
        let symbol_headers = s.write_include_directives(&[symbol]);
        let cpp_doc = {
            let c = ComponentCppWriterUtils::new(s, def);
            ComponentImplWriter {
                c: &c,
                symbol_headers,
            }
            .write()
        };
        cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
    })
}

/// Computes the files that `write_tu_list` writes (`ComputeImplCppFiles`).
pub fn compute_files(s: &mut CppWriterState, tul: &[TransUnit]) -> CppWriterResult {
    for_each_component(s, tul, &mut |s, def| {
        let name = file_names::get_component_impl(&s.get_name(&symbol_of(s, def)));
        let loc = Some(def.span());
        add_hpp_mapping(s, &name, loc, "template.hpp")?;
        add_cpp_mapping(s, &name, loc, "template.cpp")
    })
}

struct ComponentImplWriter<'c, 's, 'a> {
    c: &'c ComponentCppWriterUtils<'s, 'a>,
    /// The include directives for the header of the base class.
    symbol_headers: Vec<String>,
}

fn todo() -> Vec<Line> {
    lines("// TODO")
}

fn private_members(comment: &str, members: Vec<ClassMember>) -> Vec<ClassMember> {
    add_access_tag_and_comment("private", comment, members, LinesOutput::Both, None)
}

impl ComponentImplWriter<'_, '_, '_> {
    fn file_name(&self) -> String {
        file_names::get_component_impl(&self.c.component_name)
    }

    fn write(&self) -> CppDoc {
        let c = self.c;
        let file_name = self.file_name();
        let include_guard =
            c.s.include_guard_from_qualified_name(&c.component_symbol, &file_name);
        cpp_writer::create_cpp_doc_with_extensions(
            &format!("{} component implementation class", c.component_name),
            &file_name,
            &include_guard,
            self.get_members(),
            c.s.tool_name.as_deref(),
            "template.hpp",
            "template.cpp",
        )
    }

    fn get_members(&self) -> Vec<Member> {
        let c = self.c;
        let cls = Member::Class(Class {
            comment: None,
            name: c.component_impl_class_name().to_string(),
            superclass_decls: Some(format!("public {}", c.component_class_name)),
            members: self.get_class_members(),
            is_final: true,
        });
        let mut members = vec![self.get_hpp_includes(), self.get_cpp_includes()];
        members.extend(wrap_in_namespaces(
            &c.component_namespace_ident_list,
            vec![cls],
        ));
        members
    }

    fn get_hpp_includes(&self) -> Member {
        lines_member(
            add_blank_prefix(self.symbol_headers.iter().map(line).collect()),
            LinesOutput::Hpp,
        )
    }

    fn get_cpp_includes(&self) -> Member {
        let c = self.c;
        let header = c.s.get_include_path(&c.component_symbol, &self.file_name());
        lines_member(
            add_blank_prefix(vec![header_line(&header)]),
            LinesOutput::Cpp,
        )
    }

    fn get_class_members(&self) -> Vec<ClassMember> {
        [
            self.get_constructors_and_destructors(),
            self.get_handlers(),
            self.get_action_impls(),
            self.get_guard_impls(),
            self.get_overflow_hooks(),
        ]
        .concat()
    }

    fn get_constructors_and_destructors(&self) -> Vec<ClassMember> {
        add_access_tag_and_comment(
            "public",
            "Component construction and destruction",
            vec![self.get_constructor(), self.get_destructor()],
            LinesOutput::Both,
            None,
        )
    }

    fn get_constructor(&self) -> ClassMember {
        let c = self.c;
        let (initializers, body) = if c.has_external_parameters() {
            (
                vec![],
                lines(
                    "// TODO Initialize the ParamExternalDelegate
                    |// The register function can be called directly here:
                    |// E.G. this->registerExternalParameters(SomeParamExternalDelegateChild());
                    |// Or you can call the register function in a public setup method
                    |// that is called when setting up the component instance.
                    |",
                ),
            )
        } else {
            (
                vec![format!("{}(compName)", c.component_class_name)],
                vec![],
            )
        };
        constructor_class_member(
            Some(format!(
                "Construct {} object",
                c.component_impl_class_name()
            )),
            vec![param("const char* const", "compName", "The component name")],
            initializers,
            body,
        )
    }

    fn get_destructor(&self) -> ClassMember {
        destructor_class_member(
            Some(format!(
                "Destroy {} object",
                self.c.component_impl_class_name()
            )),
            vec![],
            false,
        )
    }

    fn get_handlers(&self) -> Vec<ClassMember> {
        let c = self.c;
        [
            self.get_input_port_handlers(&c.typed_input_ports),
            self.get_input_port_handlers(&c.serial_input_ports),
            self.get_command_handlers(),
            self.get_internal_interface_handlers(),
            self.get_data_product_handlers(),
        ]
        .concat()
    }

    fn get_input_port_handlers(&self, ports: &[PortInstance]) -> Vec<ClassMember> {
        let kind = get_port_list_type_string(ports);
        private_members(
            &format!("Handler implementations for {kind} input ports"),
            ports
                .iter()
                .map(|p| self.get_input_port_handler(p))
                .collect(),
        )
    }

    fn get_input_port_handler(&self, p: &PortInstance) -> ClassMember {
        let c = self.c;
        let port_name = p.get_unqualified_name();
        let to_do_msg = match c.get_port_return_type_as_string_option(p) {
            Some(_) => "// TODO return",
            None => "// TODO",
        };
        let mut params = vec![port_num_param()];
        params.extend(c.get_port_function_params(p));
        function_class_member(
            Some(add_separated_string(
                &format!("Handler implementation for {port_name}"),
                get_port_comment(p).as_deref(),
            )),
            input_port_handler_name(port_name),
            params,
            CppType::new(c.get_port_return_type_as_string(p)),
            lines(to_do_msg),
            SvQualifier::Override,
        )
    }

    fn get_command_handlers(&self) -> Vec<ClassMember> {
        let c = self.c;
        private_members(
            "Handler implementations for commands",
            c.non_param_cmds
                .iter()
                .map(|(opcode, cmd)| self.get_command_handler(opcode, cmd))
                .collect(),
        )
    }

    fn get_command_handler(&self, opcode: &BigInt, cmd: &Command) -> ClassMember {
        let mut params = vec![opcode_param(), cmd_seq_param()];
        params.extend(self.c.cmd_param_map[opcode].iter().cloned());
        function_class_member(
            Some(add_separated_string(
                &format!("Handler implementation for command {}", cmd.get_name()),
                command_annotation(cmd).as_deref(),
            )),
            command_handler_name(&cmd.get_name()),
            params,
            CppType::new("void"),
            lines(
                "// TODO
                |this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);",
            ),
            SvQualifier::Override,
        )
    }

    fn get_internal_interface_handlers(&self) -> Vec<ClassMember> {
        let c = self.c;
        private_members(
            "Handler implementations for user-defined internal interfaces",
            c.internal_ports
                .iter()
                .map(|p| {
                    let port_name = p.get_unqualified_name();
                    function_class_member(
                        Some(add_separated_string(
                            &format!("Handler implementation for {port_name}"),
                            get_port_comment(p).as_deref(),
                        )),
                        internal_interface_handler_name(port_name),
                        c.get_port_function_params(p),
                        CppType::new("void"),
                        todo(),
                        SvQualifier::Override,
                    )
                })
                .collect(),
        )
    }

    fn get_data_product_handlers(&self) -> Vec<ClassMember> {
        let c = self.c;
        let handlers = match c.product_request_port() {
            None => vec![],
            Some(_) => c
                .containers_by_name
                .iter()
                .map(|(_, container)| get_dp_recv_handler(container.get_name(), todo()))
                .collect(),
        };
        private_members("Handler implementations for data products", handlers)
    }

    fn get_action_impls(&self) -> Vec<ClassMember> {
        let c = self.c;
        let impls = c
            .internal_sm_symbols()
            .into_iter()
            .flat_map(|sm_symbol| {
                c.s.a.state_machine_map[sm_symbol]
                    .actions
                    .iter()
                    .map(move |action| self.get_action_impl(sm_symbol, action))
            })
            .collect();
        private_members("Implementations for internal state machine actions", impls)
    }

    fn get_action_impl(&self, sm_symbol: &Symbol, action: &StateMachineSymbol) -> ClassMember {
        let c = self.c;
        let StateMachineSymbol::Action(node) = action else {
            internal_error("not an action");
        };
        let sm_name = c.write_state_machine_impl_type(sm_symbol);
        function_class_member(
            Some(add_separated_string(
                &format!(
                    "Implementation for action {} of state machine {sm_name}",
                    action.get_unqualified_name()
                ),
                annotation_cpp_writer::as_string_opt(&**node).as_deref(),
            )),
            internal_state_machines::get_component_action_function_name(c, sm_symbol, action),
            internal_state_machines::get_component_function_params(c, sm_symbol, action),
            CppType::new("void"),
            todo(),
            SvQualifier::Override,
        )
    }

    fn get_guard_impls(&self) -> Vec<ClassMember> {
        let c = self.c;
        let impls = c
            .internal_sm_symbols()
            .into_iter()
            .flat_map(|sm_symbol| {
                c.s.a.state_machine_map[sm_symbol]
                    .guards
                    .iter()
                    .map(move |guard| self.get_guard_impl(sm_symbol, guard))
            })
            .collect();
        private_members("Implementations for internal state machine guards", impls)
    }

    fn get_guard_impl(&self, sm_symbol: &Symbol, guard: &StateMachineSymbol) -> ClassMember {
        let c = self.c;
        let StateMachineSymbol::Guard(node) = guard else {
            internal_error("not a guard");
        };
        let sm_name = c.write_state_machine_impl_type(sm_symbol);
        const_function_class_member(
            Some(add_separated_string(
                &format!(
                    "Implementation for guard {} of state machine {sm_name}",
                    guard.get_unqualified_name()
                ),
                annotation_cpp_writer::as_string_opt(&**node).as_deref(),
            )),
            internal_state_machines::get_component_guard_function_name(c, sm_symbol, guard),
            internal_state_machines::get_component_function_params(c, sm_symbol, guard),
            CppType::new("bool"),
            todo(),
            SvQualifier::Override,
        )
    }

    fn get_overflow_hooks(&self) -> Vec<ClassMember> {
        let c = self.c;
        [
            self.get_input_port_overflow_hooks(&c.typed_hook_ports),
            self.get_input_port_overflow_hooks(&c.serial_hook_ports),
            self.get_input_port_overflow_hooks(&c.data_product_hook_ports),
            self.get_internal_port_overflow_hooks(),
            self.get_command_overflow_hooks(),
            self.get_sm_overflow_hooks(
                "Overflow hook implementations for external state machines",
                c.external_state_machine_instances(),
            ),
            self.get_sm_overflow_hooks(
                "Overflow hook implementations for internal state machines",
                c.internal_state_machine_instances(),
            ),
        ]
        .concat()
    }

    fn get_input_port_overflow_hooks(&self, ports: &[PortInstance]) -> Vec<ClassMember> {
        let c = self.c;
        let kind = get_port_list_type_string(ports);
        private_members(
            &format!("Overflow hook implementations for {kind} input ports"),
            ports
                .iter()
                .map(|p| {
                    let mut params = vec![port_num_param()];
                    params.extend(c.get_port_function_params(p));
                    self.get_overflow_hook(p.get_unqualified_name(), MessageType::Port, params)
                })
                .collect(),
        )
    }

    fn get_internal_port_overflow_hooks(&self) -> Vec<ClassMember> {
        let c = self.c;
        private_members(
            "Overflow hook implementations for internal ports",
            c.internal_hook_ports
                .iter()
                .map(|p| {
                    self.get_overflow_hook(
                        p.get_unqualified_name(),
                        MessageType::Port,
                        c.get_port_function_params(p),
                    )
                })
                .collect(),
        )
    }

    fn get_command_overflow_hooks(&self) -> Vec<ClassMember> {
        private_members(
            "Overflow hook implementations for commands",
            self.c
                .hook_cmds
                .iter()
                .map(|(_, cmd)| {
                    self.get_overflow_hook(
                        &cmd.get_name(),
                        MessageType::Command,
                        vec![opcode_param(), cmd_seq_param()],
                    )
                })
                .collect(),
        )
    }

    fn get_sm_overflow_hooks(
        &self,
        comment: &str,
        instances: Vec<&StateMachineInstance>,
    ) -> Vec<ClassMember> {
        let c = self.c;
        private_members(
            comment,
            instances
                .into_iter()
                .filter(|smi| smi.queue_full == QueueFull::Hook)
                .map(|smi| {
                    let params = match sm_kind(smi) {
                        fpp_analysis::semantics::state_machine::Kind::External => {
                            external_state_machines::signal_params(c.s, &sm_symbol(smi))
                        }
                        fpp_analysis::semantics::state_machine::Kind::Internal => {
                            internal_state_machines::hook_params()
                        }
                    };
                    self.get_overflow_hook(smi.get_name(), MessageType::StateMachine, params)
                })
                .collect(),
        )
    }

    fn get_overflow_hook(
        &self,
        name: &str,
        message_type: MessageType,
        params: Vec<crate::cpp_doc::Param>,
    ) -> ClassMember {
        function_class_member(
            Some(format!("Overflow hook implementation for {name}")),
            input_overflow_hook_name(name, message_type),
            params,
            CppType::new("void"),
            todo(),
            SvQualifier::Override,
        )
    }
}
