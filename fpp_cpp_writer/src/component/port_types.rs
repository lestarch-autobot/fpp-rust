//! The types, parameters and return types of the port instances of a
//! component (the port part of `ComponentCppWriterUtils.scala`).

use super::utils::*;
use crate::cpp_doc::{ClassMember, LinesOutput, Param, Type as CppType};
use crate::type_cpp_writer;
use crate::utils::{add_conditional_prefix, wrap_class_members_in_if_directive};
use fpp_analysis::semantics::{Direction, PortInstance, PortInstanceType, Symbol, Type};
use fpp_ast::{AstNode, SpecialPortInstanceKind};
use std::sync::Arc;

impl ComponentCppWriterUtils<'_, '_> {
    /// The qualified name of the port class of a port instance.
    pub fn get_qualified_port_type_name(&self, p: &PortInstance, direction: Direction) -> String {
        let direction = capitalize(direction_string(direction));
        match p.get_type() {
            Some(PortInstanceType::DefPort(def)) => {
                let symbol = Symbol::Port(def);
                let qualifier: String = self
                    .s
                    .a
                    .get_enclosing_names(&symbol)
                    .iter()
                    .map(|name| format!("{name}::"))
                    .collect();
                format!("{qualifier}{direction}{}Port", symbol.unqualified_name())
            }
            Some(PortInstanceType::Serial) => format!("Fw::{direction}SerializePort"),
            None => String::new(),
        }
    }

    /// The members of each port, in a text logging guard for the text event
    /// port.
    pub fn get_port_members_with_guard(
        &self,
        ports: &[PortInstance],
        get_port_members: impl Fn(&PortInstance) -> Vec<ClassMember>,
        output: LinesOutput,
    ) -> Vec<ClassMember> {
        ports
            .iter()
            .flat_map(|p| {
                let members = get_port_members(p);
                if is_text_event_port(p) {
                    wrap_class_members_in_if_directive(
                        "#if FW_ENABLE_TEXT_LOGGING == 1",
                        members,
                        output,
                    )
                } else {
                    members
                }
            })
            .collect()
    }

    /// The parameter names and C++ type names of a port; the type is missing
    /// for the buffer of a serial port.
    pub fn get_port_params(&self, p: &PortInstance) -> Vec<(String, String, Option<Arc<Type>>)> {
        match p.get_type() {
            Some(PortInstanceType::Serial) => vec![(
                SERIAL_PORT_PARAM_NAME.to_string(),
                SERIAL_PORT_PARAM_TYPE.to_string(),
                None,
            )],
            _ => self.port_param_type_map[p.get_unqualified_name()]
                .iter()
                .map(|(n, tn, t)| (n.clone(), tn.clone(), Some(t.clone())))
                .collect(),
        }
    }

    /// The names of the parameters of a port.
    pub fn get_port_param_names(&self, p: &PortInstance) -> Vec<String> {
        self.get_port_params(p).into_iter().map(|p| p.0).collect()
    }

    /// The function parameters of a port.
    pub fn get_port_function_params(&self, p: &PortInstance) -> Vec<Param> {
        match p.get_type() {
            Some(PortInstanceType::Serial) => vec![
                Param::new(CppType::new("Fw::LinearBufferBase&"), "buffer")
                    .with_comment("The serialization buffer"),
            ],
            _ => self.port_param_map[p.get_unqualified_name()].clone(),
        }
    }

    /// Whether a port has parameters.
    pub fn has_port_params(&self, p: &PortInstance) -> bool {
        !self.get_port_function_params(p).is_empty()
    }

    /// The return type of a port, if it has one.
    pub fn get_port_return_type_semantic(&self, p: &PortInstance) -> Option<Arc<Type>> {
        let def = get_port_def(p)?;
        let return_type = def.return_type.as_ref()?;
        Some(self.s.a.type_map[&return_type.id()].clone())
    }

    /// The C++ return type of a port, if it has one.
    pub fn get_port_return_type_as_string_option(&self, p: &PortInstance) -> Option<String> {
        self.get_port_return_type_semantic(p)
            .map(|t| type_cpp_writer::get_name_with_string_type(self.s, &t, "Fw::String"))
    }

    /// The C++ return type of a port; `void` without one.
    pub fn get_port_return_type_as_string(&self, p: &PortInstance) -> String {
        self.get_port_return_type_as_string_option(p)
            .unwrap_or_else(|| "void".to_string())
    }

    /// The return type of the invoker of a port.
    pub fn get_invoker_return_type_as_string(&self, p: &PortInstance) -> String {
        match p.get_type() {
            Some(PortInstanceType::Serial) => "Fw::SerializeStatus".to_string(),
            _ => self.get_port_return_type_as_string(p),
        }
    }

    /// The return type of the invoker of a port.
    pub fn get_invoker_return_type(&self, p: &PortInstance) -> CppType {
        CppType::new(self.get_invoker_return_type_as_string(p))
    }

    /// Whether the invoker of a port returns a value.
    pub fn invoker_returns_non_void(&self, p: &PortInstance) -> bool {
        self.get_invoker_return_type_as_string(p) != "void"
    }

    /// An invocation of a port, returned if the invoker returns a value.
    pub fn add_return_to_invocation(&self, p: &PortInstance, s: &str) -> String {
        add_conditional_prefix(self.invoker_returns_non_void(p), "return", s)
    }

    /// Whether the base class needs an invoker for a port instance.
    pub fn invoker_required(&self, p: &PortInstance) -> bool {
        use SpecialPortInstanceKind::*;
        match p.get_special_kind() {
            Some(CommandReg | CommandResp) => self.has_commands() || self.has_parameters(),
            Some(Event | TextEvent) => self.has_events(),
            Some(ParamGet | ParamSet) => self.has_parameters(),
            Some(ProductGet | ProductRequest | ProductSend) => self.has_data_products(),
            Some(Telemetry) => self.has_telemetry(),
            _ => true,
        }
    }
}
