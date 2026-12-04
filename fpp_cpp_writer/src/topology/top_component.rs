//! Writes the topology C++ of a component definition
//! (`ComponentCppWriter/TopComponentCppWriter.scala`), with the parts of
//! `ComponentCppWriterUtils.scala` and `PortCppWriterUtils.scala` that it
//! uses.

use super::components::{ComponentInstanceMap, PortNameMap, PortNumberMap};
use super::utils::{Context, qualifier};
use crate::cpp_doc::cpp_writer::write_params;
use crate::cpp_doc::{Param, Type};
use crate::cpp_writer_state::{
    CppWriterState, ident_from_qualified_name, ident_from_qualifier, is_primitive,
    write_qualified_name,
};
use crate::state_machine::annotation_as_string_opt;
use crate::type_cpp_writer;
use crate::utils::{wrap_in_block, wrap_in_switch, write_function_call};
use fpp_analysis::semantics::{
    Component, ComponentInstance, Connection, PortInstance, PortInstanceType, Symbol,
};
use fpp_ast::{DefPort, FormalParam, FormalParamKind, SpecialPortInstanceKind};
use fpp_codegen::{Line, indent_in, line, lines};
use std::sync::Arc;

/// The name of the parameter of a serial port.
const SERIAL_PORT_PARAM_NAME: &str = "buffer";

/// Writes the lines of a case of a port number switch, given the port
/// number and its connection.
type WriteCaseLines<'f> = &'f dyn Fn(i128, &Connection) -> Vec<Line>;

/// The writer of the topology C++ of a component.
pub struct TopComponentWriter<'c, 's, 'a> {
    c: &'c Context<'s, 'a>,
    s: &'s CppWriterState<'a>,
    component: &'c Component,
    port_name_map: &'c PortNameMap,
    component_class_name: String,
    /// The qualifier of the instance identifiers of the topology.
    instance_ids: String,
}

impl<'c, 's, 'a> TopComponentWriter<'c, 's, 'a> {
    /// The writer for a component, given the connections of its output ports.
    pub fn new(
        c: &'c Context<'s, 'a>,
        component: &'c Component,
        port_name_map: &'c PortNameMap,
    ) -> Self {
        let component_name = c.s.get_name(&component.symbol);
        let topology_qualifier = qualifier(c.t.get_qualified_name());
        let topology_qualifier_prefix = if topology_qualifier.is_empty() {
            String::new()
        } else {
            format!("::{}::", ident_from_qualifier(&topology_qualifier))
        };
        TopComponentWriter {
            c,
            s: c.s,
            component,
            port_name_map,
            component_class_name: format!("{component_name}ComponentBase"),
            instance_ids: format!("{topology_qualifier_prefix}InstanceIds"),
        }
    }

    /// The functions that tell whether the output ports are connected.
    pub fn write_is_connected_fns(&self) -> Vec<Line> {
        self.port_name_map
            .iter()
            .flat_map(|(name, map)| self.write_is_connected_fn_for_port(name, map))
            .collect()
    }

    /// The functions that invoke the output ports.
    pub fn write_out_fns(&self) -> Vec<Line> {
        self.port_name_map
            .iter()
            .filter(|(name, _)| self.invoker_required(self.port_instance(name)))
            .flat_map(|(name, map)| self.write_out_fn_for_port(name, map))
            .collect()
    }

    fn port_instance(&self, port_name: &str) -> &'c PortInstance {
        &self.component.port_map()[port_name]
    }

    fn write_instance_case(
        &self,
        write_inner_case_lines: WriteCaseLines,
        inner_default_lines: &[Line],
        component_instance: &ComponentInstance,
        port_number_map: &PortNumberMap,
    ) -> Vec<Line> {
        let ident = ident_from_qualified_name(&component_instance.qualified_name);
        let mut ll = vec![line(format!("case {}::{ident}:", self.instance_ids))];
        ll.extend(
            write_port_num_switch(write_inner_case_lines, inner_default_lines, port_number_map)
                .into_iter()
                .map(indent_in),
        );
        ll.extend(lines("  break;"));
        ll
    }

    fn write_instance_switch(
        &self,
        component_instance_map: &ComponentInstanceMap,
        write_inner_case_lines: WriteCaseLines,
        inner_default_lines: &[Line],
    ) -> Vec<Line> {
        if component_instance_map.len() == 1 {
            // In the case of one instance, omit the instance switch
            let port_number_map = component_instance_map.values().next().expect("one entry");
            return write_port_num_switch(
                write_inner_case_lines,
                inner_default_lines,
                port_number_map,
            );
        }
        let mut cases = lines(
            "default:\n\
             #ifdef FW_STRICT_ASSERTIONS\n  \
               FW_ASSERT(false, static_cast<FwAssertArgType>(instance));\n  \
               break;\n\
             #else\n  \
               // Fall through\n\
             #endif",
        );
        cases.extend(component_instance_map.iter().flat_map(|(ci, map)| {
            self.write_instance_case(write_inner_case_lines, inner_default_lines, ci, map)
        }));
        let mut ll = vec![line("const auto instance = this->getInstance();")];
        ll.extend(wrap_in_switch("instance", cases));
        ll
    }

    fn write_is_connected_fn_for_port(
        &self,
        port_name: &str,
        component_instance_map: &ComponentInstanceMap,
    ) -> Vec<Line> {
        let port_instance = self.port_instance(port_name);
        let name = format!(
            "{}::isConnected_{port_name}_OutputPort",
            self.component_class_name
        );
        let mut ll = vec![
            Line::blank(),
            line(format!("bool {name}(FwIndexType portNum) const {{")),
        ];
        let body = [
            write_port_num_assertion(&num_ports_constant_name(port_instance)),
            lines("bool result = false;"),
            self.write_instance_switch(
                component_instance_map,
                &|_, _| lines("result = true;"),
                &[],
            ),
            lines("return result;"),
        ]
        .concat();
        ll.extend(body.into_iter().map(indent_in));
        ll.push(line("}"));
        add_guard_for_port(port_instance, ll)
    }

    fn write_out_fn_body(
        &self,
        port_instance: &PortInstance,
        component_instance_map: &ComponentInstanceMap,
    ) -> Vec<Line> {
        let return_type = self.get_invoker_return_type_as_string(port_instance);
        let non_void_return = return_type != "void";
        let mut ll = write_port_num_assertion(&num_ports_constant_name(port_instance));
        if non_void_return {
            ll.push(line(format!("{return_type} _result = {{}};")));
        }
        ll.extend(self.write_instance_switch(
            component_instance_map,
            &|_, connection| self.write_out_fn_case(connection),
            &lines("FW_ASSERT(false, static_cast<FwAssertArgType>(portNum));"),
        ));
        if non_void_return {
            ll.push(line("return _result;"));
        }
        ll
    }

    fn write_out_fn_case(&self, connection: &Connection) -> Vec<Line> {
        let from_port_instance = &connection.from.port.port_instance;
        let to_port = &connection.to.port;
        let to_port_instance = &to_port.port_instance;
        let to_port_num = self.c.t.to_port_number_map[connection].to_string();
        let to_component_instance = to_port
            .interface_instance
            .get_component_instance_opt()
            .expect("topology connections are flattened");
        let function_name = format!(
            "{}.{}_handlerBase",
            write_qualified_name(&to_component_instance.qualified_name),
            to_port_instance.get_unqualified_name()
        );
        match (from_port_instance.get_type(), to_port_instance.get_type()) {
            (Some(PortInstanceType::DefPort(from_port)), Some(PortInstanceType::Serial)) => {
                self.write_typed_to_serial_connection(&from_port, &function_name, to_port_num)
            }
            (Some(PortInstanceType::Serial), Some(PortInstanceType::DefPort(to_port))) => {
                self.write_serial_to_typed_connection(&to_port, &function_name, to_port_num)
            }
            // Typed to typed connection or serial to serial connection
            _ => {
                let function_name = match to_port_instance.get_type() {
                    Some(PortInstanceType::DefPort(def)) if def.return_type.is_some() => {
                        format!("_result = {function_name}")
                    }
                    _ => function_name,
                };
                write_function_call(
                    &function_name,
                    &[to_port_num],
                    &self.get_port_param_names(from_port_instance),
                )
            }
        }
    }

    fn write_out_fn_for_port(
        &self,
        port_name: &str,
        component_instance_map: &ComponentInstanceMap,
    ) -> Vec<Line> {
        let port_instance = self.port_instance(port_name);
        let return_type = self.get_invoker_return_type_as_string(port_instance);
        let name = format!("{}::{port_name}_out", self.component_class_name);
        let mut params =
            vec![Param::new(Type::new("FwIndexType"), "portNum").with_comment("The port number")];
        params.extend(self.get_port_function_params(port_instance));
        let prototype_lines = write_params(&format!("{return_type} {name}"), &params);
        let suffix = match port_instance.get_type() {
            Some(PortInstanceType::Serial) => " {",
            _ => " const {",
        };
        let mut ll = vec![Line::blank()];
        ll.extend(Line::add_suffix(prototype_lines, suffix));
        ll.extend(
            self.write_out_fn_body(port_instance, component_instance_map)
                .into_iter()
                .map(indent_in),
        );
        ll.push(line("}"));
        add_guard_for_port(port_instance, ll)
    }

    fn write_serial_to_typed_connection(
        &self,
        to_port: &Arc<DefPort>,
        function_name: &str,
        to_port_num: String,
    ) -> Vec<Line> {
        let to_port_name = self.s.write_symbol(&Symbol::Port(to_port.clone()));
        let serializer_param_names: Vec<String> = to_port
            .params
            .iter()
            .map(|p| format!("_serializer.m_{}", p.name.data))
            .collect();
        let mut ll = if to_port.params.is_empty() {
            lines(&format!("(void) {SERIAL_PORT_PARAM_NAME};"))
        } else {
            lines(&format!(
                "{to_port_name}PortSerializer _serializer;\n\
                 Fw::SerializeStatus _status = _serializer.deserializePortArgs({SERIAL_PORT_PARAM_NAME});\n\
                 FW_ASSERT(_status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(_status));"
            ))
        };
        ll.extend(write_function_call(
            function_name,
            &[to_port_num],
            &serializer_param_names,
        ));
        wrap_in_block(ll)
    }

    fn write_typed_to_serial_connection(
        &self,
        from_port: &Arc<DefPort>,
        function_name: &str,
        to_port_num: String,
    ) -> Vec<Line> {
        let port_name = self.s.write_symbol(&Symbol::Port(from_port.clone()));
        let port_param_names: Vec<&str> = from_port
            .params
            .iter()
            .map(|p| p.name.data.as_str())
            .collect();
        let port_param_names = port_param_names.join(", ");
        let mut ll = lines(&format!("{port_name}PortBuffer _buffer;"));
        if !from_port.params.is_empty() {
            ll.extend(lines(&format!(
                "Fw::SerializeStatus _status = {port_name}PortSerializer::serializePortArgs({port_param_names}, _buffer);\n\
                 FW_ASSERT(_status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(_status));"
            )));
        }
        ll.extend(write_function_call(
            function_name,
            &[to_port_num],
            &["_buffer".to_string()],
        ));
        wrap_in_block(ll)
    }

    /// Whether the component has an invoker for a port instance
    /// (`ComponentCppWriterUtils.invokerRequired`).
    fn invoker_required(&self, port_instance: &PortInstance) -> bool {
        use SpecialPortInstanceKind::*;
        let component = self.component;
        let has_parameters = !component.param_map.is_empty();
        match port_instance.get_special_kind() {
            Some(CommandReg | CommandResp) => !component.command_map.is_empty() || has_parameters,
            Some(Event | TextEvent) => !component.event_map.is_empty(),
            Some(ParamGet | ParamSet) => has_parameters,
            Some(ProductGet | ProductRequest | ProductSend) => component.has_data_products(),
            Some(Telemetry) => !component.tlm_channel_map.is_empty(),
            _ => true,
        }
    }

    /// The C++ return type of the invoker of a port instance.
    fn get_invoker_return_type_as_string(&self, port_instance: &PortInstance) -> String {
        match port_instance.get_type() {
            Some(PortInstanceType::Serial) => "Fw::SerializeStatus".to_string(),
            Some(PortInstanceType::DefPort(def)) => match &def.return_type {
                Some(type_name) => type_cpp_writer::get_name_with_string_type(
                    self.s,
                    &self.s.a.type_map[&type_name.node_id],
                    "Fw::String",
                ),
                None => "void".to_string(),
            },
            None => "void".to_string(),
        }
    }

    /// The names of the parameters of a port instance.
    fn get_port_param_names(&self, port_instance: &PortInstance) -> Vec<String> {
        match port_instance.get_type() {
            Some(PortInstanceType::DefPort(def)) => {
                def.params.iter().map(|p| p.name.data.clone()).collect()
            }
            _ => vec![SERIAL_PORT_PARAM_NAME.to_string()],
        }
    }

    /// The parameters of a port instance as function parameters.
    fn get_port_function_params(&self, port_instance: &PortInstance) -> Vec<Param> {
        match port_instance.get_type() {
            Some(PortInstanceType::DefPort(def)) => def
                .params
                .iter()
                .map(|param| {
                    let mut p = Param::new(self.get_formal_param_type(param), &param.name.data);
                    p.comment = annotation_as_string_opt(param);
                    p
                })
                .collect(),
            _ => vec![
                Param::new(Type::new("Fw::LinearBufferBase&"), SERIAL_PORT_PARAM_NAME)
                    .with_comment("The serialization buffer"),
            ],
        }
    }

    /// The C++ type of a formal parameter
    /// (`FormalParamsCppWriter.getFormalParamType`).
    fn get_formal_param_type(&self, param: &FormalParam) -> Type {
        let t = &self.s.a.type_map[&param.type_name.node_id];
        let type_name = type_cpp_writer::get_name(self.s, t);
        Type::new(match param.kind {
            // Reference formal parameters become non-constant references
            FormalParamKind::Ref => format!("{type_name}&"),
            // Primitive value parameters are passed by value
            FormalParamKind::Value if is_primitive(t) => type_name,
            // Other value parameters become constant references
            FormalParamKind::Value => format!("const {type_name}&"),
        })
    }
}

/// The name of the constant for the number of ports of a port instance.
fn num_ports_constant_name(port_instance: &PortInstance) -> String {
    let direction = port_instance
        .get_direction()
        .expect("a port in a connection has a direction");
    format!(
        "NUM_{}_{}_PORTS",
        port_instance.get_unqualified_name().to_uppercase(),
        direction.to_string().to_uppercase()
    )
}

/// Text event ports exist only when text logging is enabled.
fn add_guard_for_port(port_instance: &PortInstance, port_lines: Vec<Line>) -> Vec<Line> {
    if port_instance.get_special_kind() != Some(SpecialPortInstanceKind::TextEvent) {
        return port_lines;
    }
    let mut ll = vec![Line::blank(), line("#if FW_ENABLE_TEXT_LOGGING == 1")];
    ll.extend(port_lines);
    ll.extend(lines("\n#endif"));
    ll
}

fn write_port_num_assertion(num_ports: &str) -> Vec<Line> {
    lines(&format!(
        "FW_ASSERT(\n  \
           (0 <= portNum) && (portNum < {num_ports}),\n  \
           static_cast<FwAssertArgType>(portNum),\n  \
           static_cast<FwAssertArgType>({num_ports})\n\
         );"
    ))
}

fn write_port_num_switch(
    write_case_lines: WriteCaseLines,
    default_lines: &[Line],
    port_number_map: &PortNumberMap,
) -> Vec<Line> {
    let mut cases: Vec<Line> = Vec::new();
    for (n, connection) in port_number_map {
        cases.push(line(format!("case {n}:")));
        cases.extend(write_case_lines(*n, connection).into_iter().map(indent_in));
        cases.extend(lines("  break;"));
    }
    cases.extend(lines("default:"));
    cases.extend(default_lines.iter().cloned().map(indent_in));
    cases.extend(lines("  break;"));
    wrap_in_switch("portNum", cases)
}
