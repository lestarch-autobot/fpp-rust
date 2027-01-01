//! What the writers of the classes of a port share
//! (`PortCppWriterUtils.scala`).

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::{Constructor, Param, Type};
use crate::cpp_writer_state::CppWriterState;
use crate::utils::comma_prefix;
use crate::{formal_params_cpp_writer, type_cpp_writer};
use fpp_analysis::semantics::{Symbol, Type as FppType};
use fpp_ast::{AstNode, DefPort, FormalParam};
use std::sync::Arc;

/// The name of the input port class of the port `name`.
pub fn get_input_port_class_name(name: &str) -> String {
    format!("Input{name}Port")
}

/// The name of the output port class of the port `name`.
pub fn get_output_port_class_name(name: &str) -> String {
    format!("Output{name}Port")
}

/// The name of the port buffer class of the port `name`.
pub fn get_port_buffer_name(name: &str) -> String {
    format!("{name}PortBuffer")
}

/// The name of the port serializer class of the port `name`.
pub fn get_port_serializer_name(name: &str) -> String {
    format!("{name}PortSerializer")
}

/// The names of the parameters, each with a prefix.
pub fn get_param_names_with_prefix(prefix: &str, port_params: &[FormalParam]) -> Vec<String> {
    port_params
        .iter()
        .map(|param| format!("{prefix}{}", param.name.data))
        .collect()
}

/// The names of the parameters, each with a prefix, as a comma-separated
/// list.
pub fn write_param_names_with_prefix(prefix: &str, port_params: &[FormalParam]) -> String {
    get_param_names_with_prefix(prefix, port_params).join(", ")
}

/// The names of the parameters as a comma-separated list.
pub fn write_param_names(port_params: &[FormalParam]) -> String {
    write_param_names_with_prefix("", port_params)
}

/// The members of a port serializer that hold the parameters.
pub fn get_serializer_param_names(port_params: &[FormalParam]) -> Vec<String> {
    get_param_names_with_prefix("_serializer.m_", port_params)
}

/// A port definition and what its class writers derive from it.
pub(super) struct PortCppWriterUtils<'a> {
    pub s: &'a CppWriterState<'a>,
    pub port_annotation: String,
    pub port_symbol: Symbol,
    pub port_name: String,
    pub port_buffer_name: String,
    pub port_serializer_name: String,
    pub port_file_name: String,
    pub port_params: &'a [FormalParam],
    pub has_string_params: bool,
    pub input_port_class_name: String,
    pub output_port_class_name: String,
    /// The parameters of the port as C++ function parameters.
    pub port_function_params: Vec<Param>,
    /// The return type as a C++ type.
    pub return_type: String,
    pub has_return_type: bool,
    pub has_string_return_type: bool,
}

impl<'a> PortCppWriterUtils<'a> {
    pub fn new(s: &'a CppWriterState<'a>, def: &'a DefPort) -> PortCppWriterUtils<'a> {
        let port_symbol = symbol_of(s, def);
        let port_name = s.get_name(&port_symbol);
        let return_fpp_type = def.return_type.as_ref().map(|t| &s.a.type_map[&t.id()]);
        let mut utils = PortCppWriterUtils {
            s,
            port_annotation: annotation_cpp_writer::as_string(def),
            port_buffer_name: get_port_buffer_name(&port_name),
            port_serializer_name: get_port_serializer_name(&port_name),
            port_file_name: file_names::get_port(&port_name),
            port_params: &def.params,
            has_string_params: false,
            input_port_class_name: get_input_port_class_name(&port_name),
            output_port_class_name: get_output_port_class_name(&port_name),
            port_function_params: formal_params_cpp_writer::write(s, &def.params, "Fw::StringBase"),
            return_type: match return_fpp_type {
                Some(t) => type_cpp_writer::get_name_with_string_type(s, t, "Fw::String"),
                None => "void".to_string(),
            },
            has_return_type: return_fpp_type.is_some(),
            has_string_return_type: return_fpp_type
                .is_some_and(|t| matches!(&**t, FppType::String(_))),
            port_symbol,
            port_name,
        };
        utils.has_string_params = def.params.iter().any(|param| utils.is_string_param(param));
        utils
    }

    /// The type of a parameter.
    pub fn param_type(&self, param: &FormalParam) -> &'a Arc<FppType> {
        &self.s.a.type_map[&param.type_name.id()]
    }

    /// The name of the C++ type of a parameter.
    pub fn param_type_name(&self, param: &FormalParam) -> String {
        type_cpp_writer::get_name_with_string_type(self.s, self.param_type(param), "Fw::StringBase")
    }

    pub fn is_string_param(&self, param: &FormalParam) -> bool {
        matches!(
            &*crate::cpp_writer_state::representation_type(self.param_type(param)),
            FppType::String(_)
        )
    }

    pub fn has_params(&self) -> bool {
        !self.port_params.is_empty()
    }

    /// Whether the port needs serialization: a port with a return type
    /// cannot be serialized.
    pub fn needs_serialization(&self) -> bool {
        !self.has_return_type
    }

    pub fn write_param_names(&self) -> String {
        write_param_names(self.port_params)
    }

    /// The parameter names appended to a comma-separated list.
    pub fn append_param_names(&self) -> String {
        comma_prefix(&self.write_param_names())
    }
}

/// The parameter that is a linear buffer.
pub(super) fn linear_buffer_function_param() -> Param {
    Param::new(Type::new("Fw::LinearBufferBase&"), "_buffer").with_comment("The serial buffer")
}

/// The parameter that is a serial buffer.
pub(super) fn serial_buffer_function_param() -> Param {
    Param::new(Type::new("Fw::SerialBufferBase&"), "_buffer").with_comment("The serial buffer")
}

/// A constructor without parameters and with an empty body.
pub(super) fn default_constructor(initializers: Vec<String>) -> Constructor {
    Constructor {
        comment: Some("Constructor".to_string()),
        params: Vec::new(),
        initializers,
        body: Vec::new(),
        is_explicit: false,
        cpp_file_name_base: None,
    }
}
